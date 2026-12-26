class_name ChunkManager
extends Node3D
## Streams terrain chunks around a focus point: builds the nearest missing chunks under a
## per-update budget and evicts chunks that left the (hysteresis-padded) radius.
## Only the chunks near the player ever exist, so the world is unbounded by construction.

signal chunk_loaded(coord: Vector2i)
signal chunk_unloaded(coord: Vector2i)
## A resource was used up; its chunk looks different from now on.
signal resource_exhausted(coord: Vector2i)
## The player changed the ground of a chunk.
signal reshaped(coord: Vector2i)

var gen: WorldGen = WorldGen.new()
## Shared with GameSession.depleted: resource id -> remaining hits.
var depleted: Dictionary = {}
var _fields: Dictionary = {}
var _far: Dictionary = {} # the same for what a drill draws from in a chunk that is not loaded: working a chunk out costs milliseconds
var render_distance: int = 4
var max_builds_per_update: int = 2
var chunks: Dictionary = {}
var total_built: int = 0
var total_evicted: int = 0

var _focus_chunk: Vector2i = Vector2i(1 << 30, 1 << 30)
var _wanted: Array[Vector2i] = []
var _dirty: bool = true
## Compute chunk data on worker threads (the running game); off = build in place (tests).
var threaded: bool = false
var _jobs: Dictionary = {} # Vector2i -> {task: int, out: Dictionary}


func setup(generator: WorldGen, depleted_ref: Dictionary, distance: int) -> void:
	gen = generator
	depleted = depleted_ref
	_fields.clear()
	_far.clear()
	var worked: Dictionary = {}
	for id: String in depleted:
		if Fields.is_id(id):
			var f: Dictionary = Fields.find(gen, id)
			if not f.is_empty():
				worked[f["id"]] = Fields.used(f, depleted)
	gen.worked = worked
	set_render_distance(distance)


func set_render_distance(distance: int) -> void:
	var d: int = clampi(distance, Settings.RENDER_DISTANCE_MIN, Settings.RENDER_DISTANCE_MAX)
	if d != render_distance:
		render_distance = d
		_dirty = true


func loaded_count() -> int:
	return chunks.size()


func pending_count() -> int:
	return _wanted.size()


func has_chunk(c: Vector2i) -> bool:
	return chunks.has(c)


func get_chunk(c: Vector2i) -> Chunk:
	return chunks.get(c) as Chunk


## Recompute what is wanted for `pos`, evict what is too far, then build up to `budget`
## chunks (default max_builds_per_update). Returns how many chunks were built.
func update_focus(pos: Vector3, budget: int = -1) -> int:
	var fc: Vector2i = WorldGen.chunk_of(pos)
	if fc != _focus_chunk or _dirty:
		_focus_chunk = fc
		_dirty = false
		_replan()
	if threaded and budget < 0:
		return _update_threaded()
	var limit: int = max_builds_per_update if budget < 0 else budget
	var built: int = 0
	while built < limit and not _wanted.is_empty():
		var c: Vector2i = _wanted.pop_front()
		if chunks.has(c):
			continue
		_build(c)
		built += 1
	return built


## Keep a few of the nearest missing chunks computing, and turn finished ones into nodes.
func _update_threaded() -> int:
	var built: int = 0
	for c: Vector2i in _jobs.keys():
		var job: Dictionary = _jobs[c]
		if not WorkerThreadPool.is_task_completed(job["task"]) or built >= max_builds_per_update:
			continue
		WorkerThreadPool.wait_for_task_completion(job["task"])
		_jobs.erase(c)
		if not chunks.has(c) and (c - _focus_chunk).length_squared() <= (render_distance + 1) * (render_distance + 1) + 1:
			_build(c, job["out"])
			built += 1
	while _jobs.size() < 6 and not _wanted.is_empty():
		var c: Vector2i = _wanted.pop_front()
		if chunks.has(c) or _jobs.has(c):
			continue
		var out: Dictionary = {}
		var g: WorldGen = gen
		var task: int = WorkerThreadPool.add_task(func() -> void: out.merge(Chunk.compute(c, g)))
		_jobs[c] = {"task": task, "out": out}
	return built


## Sets new ground heights, grid vertex -> metres, and shows them. Blocks for the few chunks that are
## being computed, because they read the same heights.
func reshape(heights: Dictionary) -> void:
	for c: Vector2i in _jobs:
		while not WorkerThreadPool.is_task_completed(_jobs[c]["task"]):
			OS.delay_usec(200)
	var lo: Vector2i = heights.keys()[0]
	var hi: Vector2i = lo
	for v: Vector2i in heights:
		gen.edits[v] = heights[v]
		lo = lo.min(v)
		hi = hi.max(v)
	var from: Vector2i = WorldGen.chunk_of(Vector3(lo.x - 1, 0, lo.y - 1))
	var to: Vector2i = WorldGen.chunk_of(Vector3(hi.x + 1, 0, hi.y + 1))
	for z in range(from.y, to.y + 1):
		for x in range(from.x, to.x + 1):
			var c: Vector2i = Vector2i(x, z)
			if chunks.has(c):
				(chunks[c] as Chunk).regrade(gen, lo, hi)
				reshaped.emit(c)
			elif _jobs.has(c):
				_jobs[c]["out"].clear()
				_jobs[c]["out"].merge(Chunk.compute(c, gen))


func _exit_tree() -> void:
	for c: Vector2i in _jobs:
		WorkerThreadPool.wait_for_task_completion(_jobs[c]["task"])
	_jobs.clear()


## Blocking helper (tests, loading screen fallback): build everything wanted around pos.
func load_all_around(pos: Vector3) -> int:
	var total: int = 0
	var n: int = update_focus(pos, 1_000_000)
	total += n
	return total


func _replan() -> void:
	var r: int = render_distance
	var keep_r2: int = (r + 1) * (r + 1) + 1
	var evict: Array[Vector2i] = []
	for c: Vector2i in chunks:
		var d: Vector2i = c - _focus_chunk
		if d.x * d.x + d.y * d.y > keep_r2:
			evict.append(c)
	for c: Vector2i in evict:
		_evict(c)
	_wanted.clear()
	var want_r2: int = r * r + 1
	for dz in range(-r - 1, r + 2):
		for dx in range(-r - 1, r + 2):
			if dx * dx + dz * dz <= want_r2:
				var c: Vector2i = _focus_chunk + Vector2i(dx, dz)
				if not chunks.has(c) and not _jobs.has(c):
					_wanted.append(c)
	var f: Vector2i = _focus_chunk
	_wanted.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return (a - f).length_squared() < (b - f).length_squared())


func _build(c: Vector2i, data: Dictionary = {}) -> void:
	var chunk: Chunk = Chunk.new()
	chunk.build(c, gen, depleted, data)
	add_child(chunk)
	chunks[c] = chunk
	total_built += 1
	chunk_loaded.emit(c)


func _evict(c: Vector2i) -> void:
	var chunk: Chunk = chunks[c]
	chunks.erase(c)
	remove_child(chunk)
	chunk.free()
	total_evicted += 1
	chunk_unloaded.emit(c)


## True when every chunk within `radius` chunks of `pos` is loaded.
func is_ready_around(pos: Vector3, radius: int) -> bool:
	var fc: Vector2i = WorldGen.chunk_of(pos)
	for dz in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			if dx * dx + dz * dz <= radius * radius + 1 and not chunks.has(fc + Vector2i(dx, dz)):
				return false
	return true


func terrain_height(x: float, z: float) -> float:
	return gen.height(x, z)


## First terrain hit along a ray, or null. Heightfield march with bisection refinement.
func raycast_terrain(origin: Vector3, dir: Vector3, max_dist: float = 200.0) -> Variant:
	var d: Vector3 = dir.normalized()
	var step: float = 1.0
	var t: float = 0.0
	var prev_above: bool = origin.y >= gen.height(origin.x, origin.z)
	if not prev_above:
		return null
	var prev_t: float = 0.0
	while t < max_dist:
		t += step
		var p: Vector3 = origin + d * t
		var above: bool = p.y >= gen.height(p.x, p.z)
		if not above:
			var lo: float = prev_t
			var hi: float = t
			for _i in 12:
				var mid: float = (lo + hi) * 0.5
				var pm: Vector3 = origin + d * mid
				if pm.y >= gen.height(pm.x, pm.z):
					lo = mid
				else:
					hi = mid
			var hit: Vector3 = origin + d * hi
			hit.y = gen.height(hit.x, hit.z)
			return hit
		prev_t = t
	return null


## Nearest gatherable/decor under a ray. Returns {} or {id, kind, pos, t, chunk}.
func raycast_resources(origin: Vector3, dir: Vector3, max_dist: float = 120.0) -> Dictionary:
	var d: Vector3 = dir.normalized()
	var seen: Dictionary = {}
	var t: float = 0.0
	while t <= max_dist + 4.0:
		var p: Vector3 = origin + d * minf(t, max_dist)
		var c: Vector2i = WorldGen.chunk_of(p)
		if not seen.has(c):
			seen[c] = true
		t += 4.0
	var best: Dictionary = {}
	var best_t: float = max_dist
	for c: Vector2i in seen:
		var chunk: Chunk = chunks.get(c) as Chunk
		if chunk == null:
			continue
		for id: String in chunk.resources:
			var r: Dictionary = chunk.resources[id]
			var def: Dictionary = ItemDB.RESOURCES[r["kind"]]
			var sc: float = r["scale"]
			var center: Vector3 = (r["pos"] as Vector3) + (def["pick_center"] as Vector3) * sc
			var radius: float = float(def["pick_radius"]) * sc
			var hit_t: float = _ray_sphere(origin, d, center, radius)
			if hit_t >= 0.0 and hit_t < best_t:
				best_t = hit_t
				best = {"id": id, "kind": r["kind"], "pos": r["pos"], "t": hit_t, "chunk": c}
	return best


static func _ray_sphere(o: Vector3, d: Vector3, center: Vector3, radius: float) -> float:
	var oc: Vector3 = o - center
	var b: float = oc.dot(d)
	var c: float = oc.dot(oc) - radius * radius
	var disc: float = b * b - c
	if disc < 0.0:
		return -1.0
	var t: float = -b - sqrt(disc)
	if t < 0.0:
		t = -b + sqrt(disc)
	return t


## Resource data by id (loaded chunks only), or {}.
func get_resource(id: String) -> Dictionary:
	var c: Vector2i = _chunk_of_id(id)
	var chunk: Chunk = chunks.get(c) as Chunk
	if chunk == null or not chunk.resources.has(id):
		return {}
	return chunk.resources[id]


static func _chunk_of_id(id: String) -> Vector2i:
	var parts: PackedStringArray = id.split(":")
	if parts.size() != 3:
		return Vector2i(1 << 29, 1 << 29)
	return Vector2i(int(parts[0]), int(parts[1]))


## True when a trunk or rock stands where a walker with feet at this height would be. Whoever is
## already inside may walk outwards.
func solid_at(p: Vector3, from: Vector3) -> bool:
	for off: Vector2 in [Vector2(-1.5, -1.5), Vector2(1.5, 1.5), Vector2(1.5, -1.5), Vector2(-1.5, 1.5)]:
		var c: Vector2i = WorldGen.chunk_of(Vector3(p.x + off.x, 0.0, p.z + off.y))
		if (off.x < 0.0 or off.y < 0.0) and c == WorldGen.chunk_of(Vector3(p.x + 1.5, 0.0, p.z + 1.5)):
			continue # the same chunk again
		var chunk: Chunk = chunks.get(c) as Chunk
		if chunk == null:
			continue
		for id: String in chunk.resources:
			var r: Dictionary = chunk.resources[id]
			var solid: Vector2 = r["solid"]
			var at: Vector3 = r["pos"]
			if solid.x <= 0.0 or p.y > at.y + solid.y - BuildParts.STEP_UP:
				continue
			var gap: float = Vector2(p.x - at.x, p.z - at.z).length()
			if gap < solid.x + CameraRig.PLAYER_RADIUS and gap < Vector2(from.x - at.x, from.z - at.z).length():
				return true
	return false


## True when a gatherable/decor object sits too close to a 1 m building cell centre. A drill may
## stand on an open patch.
func blocks_cell(cell: Vector2i, on_patch: bool = false) -> bool:
	var center: Vector3 = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	var chunk: Chunk = chunks.get(WorldGen.chunk_of(center)) as Chunk
	if chunk == null:
		return true # never build into unloaded terrain
	for id: String in chunk.resources:
		var r: Dictionary = chunk.resources[id]
		var def: Dictionary = ItemDB.RESOURCES[r["kind"]]
		if Deposits.is_patch(r["kind"]) and (on_patch or float(r["scale"]) < 0.8): # loose pieces on a field are in nobody's way
			continue
		var p: Vector3 = r["pos"]
		var reach: float = float(def["block_radius"]) * float(r["scale"]) + 0.5
		var dx: float = p.x - center.x
		var dz: float = p.z - center.z
		if dx * dx + dz * dz < reach * reach:
			return true
	return false


## Apply one gather action. Returns {ok, item, amount, remaining, kind} or {ok: false, reason}.
func gather(id: String) -> Dictionary:
	var c: Vector2i = _chunk_of_id(id)
	var chunk: Chunk = chunks.get(c) as Chunk
	if chunk == null or not chunk.resources.has(id):
		return {"ok": false, "reason": "Resource is not available"}
	var kind: String = chunk.resources[id]["kind"]
	var def: Dictionary = ItemDB.RESOURCES[kind]
	if int(def["hits"]) <= 0:
		return {"ok": false, "reason": "Nothing to gather here"}
	var remaining: int = chunk.hit(id)
	depleted[id] = remaining
	if remaining <= 0:
		resource_exhausted.emit(c)
	return {"ok": true, "item": def["item"], "amount": int(def["per_hit"]),
		"remaining": remaining, "kind": kind}


## All that grows and lies in a chunk and has not been taken, loaded or not.
func growth(c: Vector2i) -> Array:
	var chunk: Chunk = get_chunk(c)
	if chunk != null:
		return chunk.resources.keys().map(func(id: String) -> Dictionary: return {"id": id, "kind": chunk.resources[id]["kind"], "pos": chunk.resources[id]["pos"]})
	return gen.chunk_resources(c).filter(func(r: Dictionary) -> bool: return int(depleted.get(r["id"], 1)) > 0)


## One of them is gone at once, with all that was still in it.
func clear(id: String) -> void:
	var c: Vector2i = _chunk_of_id(id)
	var chunk: Chunk = get_chunk(c)
	if chunk != null and chunk.resources.has(id):
		chunk.resources[id]["remaining"] = 1
		chunk.hit(id)
	depleted[id] = 0
	resource_exhausted.emit(c)


## The field with this number, {} for none. Fields do not change, so each is worked out once.
func field(id: String) -> Dictionary:
	if not _fields.has(id):
		_fields[id] = Fields.find(gen, id)
	return _fields[id]


## Takes ore out of a field and shows it on the ground every tenth of the way. The answer is how much there was.
func dig(id: String, n: int, depth: int) -> int:
	var f: Dictionary = field(id)
	if f.is_empty():
		return 0
	var got: int = Fields.take(f, depleted, n, depth)
	_show_worked(f)
	return got


func _show_worked(f: Dictionary) -> void:
	var gone: float = Fields.used(f, depleted)
	if float(gen.worked.get(f["id"], 0.0)) == gone:
		return
	var now: Dictionary = gen.worked.duplicate()
	now[f["id"]] = gone
	gen.worked = now
	for c: Vector2i in chunks:
		if (WorldGen.chunk_origin(c) + Vector2(16, 16)).distance_to(f["pos"]) < 45.0:
			(chunks[c] as Chunk).repaint(gen)


## A drill takes one hit from a resource, loaded or not. False when nothing is left.
func draw(id: String) -> bool:
	if get_chunk(_chunk_of_id(id)) != null:
		return gather(id)["ok"]
	if not _far.has(id):
		_far[id] = Deposits.find(gen, id)
	var r: Dictionary = _far[id]
	if r.is_empty() or left(id, r["kind"]) <= 0:
		return false
	depleted[id] = left(id, r["kind"]) - 1
	return true


func left(id: String, kind: String) -> int:
	return int(depleted.get(id, ItemDB.RESOURCES[kind]["hits"]))
