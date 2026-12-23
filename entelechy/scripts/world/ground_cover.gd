class_name GroundCover
extends Node3D
## Grass, ferns, flowers, stones, stumps and fallen logs around the camera. Pure decoration:
## no collision, no save data, placed from the chunk's own terrain on worker threads and
## kept out of machine cells.

const CELL: int = 16 # quarter-chunk batches, so mesh LODs follow the camera closely
const GRASS: PackedStringArray = ["grass_short", "grass_tall", "grass_dry"]
const PER_M2: float = 5.0

var chunks: ChunkManager = null
var buildings: Dictionary = {}
var structures: Dictionary = {}
var density: float = 1.0
var distance: float = 60.0

var _done: Dictionary = {} # Vector2i -> Node3D
var _jobs: Dictionary = {} # Vector2i -> {task, out}
var _stale: Dictionary = {}


func setup(cm: ChunkManager, b: BuildManager, building_map: Dictionary) -> void:
	chunks = cm
	buildings = building_map
	cm.chunk_unloaded.connect(_drop)
	cm.resource_exhausted.connect(func(c: Vector2i) -> void: _stale[c] = true)
	cm.reshaped.connect(func(c: Vector2i) -> void: _stale[c] = true)
	b.cell_changed.connect(func(cell: Vector2i) -> void:
		for ox: int in [-1, 1]:
			for oz: int in [-1, 1]:
				_stale[WorldGen.chunk_of(Vector3(cell.x + 0.5 + ox, 0, cell.y + 0.5 + oz))] = true)


func configure(new_density: float, new_distance: float) -> void:
	(WorldAssets.mesh("grass_short").surface_get_material(0) as ShaderMaterial).set_shader_parameter("fade_end", maxf(new_distance, 1.0))
	distance = new_distance
	if not is_equal_approx(density, new_density):
		density = new_density
		for c: Vector2i in _done:
			_stale[c] = true


func update(eye: Vector3) -> void:
	for c: Vector2i in _jobs.keys():
		var job: Dictionary = _jobs[c]
		if WorkerThreadPool.is_task_completed(job["task"]):
			WorkerThreadPool.wait_for_task_completion(job["task"])
			_jobs.erase(c)
			_drop(c)
			if chunks.has_chunk(c):
				_spawn(c, job["out"])
			break # one per frame
	if density <= 0.0:
		return
	var fc: Vector2i = WorldGen.chunk_of(eye)
	var r: int = ceili(distance / WorldGen.CHUNK_SIZE)
	for c: Vector2i in _done.keys():
		if maxi(absi(c.x - fc.x), absi(c.y - fc.y)) > r + 1:
			_drop(c)
	if _jobs.size() >= 3:
		return
	var best: Vector2i = fc
	var best_d: float = INF
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var c: Vector2i = fc + Vector2i(dx, dz)
			if _jobs.has(c) or (_done.has(c) and not _stale.has(c)) or not chunks.has_chunk(c):
				continue
			var lo: Vector3 = Vector3(c.x * WorldGen.CHUNK_SIZE, eye.y, c.y * WorldGen.CHUNK_SIZE)
			var d: float = eye.distance_to(eye.clamp(lo, lo + Vector3(32, 0, 32)))
			if d < best_d and d < distance:
				best_d = d
				best = c
	if best_d < INF:
		_start(best)


func _drop(c: Vector2i) -> void:
	if _done.has(c):
		(_done[c] as Node3D).queue_free()
		_done.erase(c)


func _start(c: Vector2i) -> void:
	_stale.erase(c)
	var chunk: Chunk = chunks.get_chunk(c)
	var solid: Dictionary = {}
	for cell: Vector2i in buildings:
		if absi(cell.x - c.x * 32 - 16) < 20 and absi(cell.y - c.y * 32 - 16) < 20:
			for part: Vector2i in BuildingDB.cells_of(cell, buildings[cell]):
				solid[part] = true
	for key: Vector3i in structures:
		if key.z == 0 and absi(key.x - c.x * 32 - 16) < 20 and absi(key.y - c.y * 32 - 16) < 20:
			solid[Vector2i(key.x, key.y)] = true
	var out: Dictionary = {}
	var args: Array = [c, chunk.terrain, solid, chunk.stumps.duplicate(), density, chunks.gen.water_level(), out]
	_jobs[c] = {"task": WorkerThreadPool.add_task(GroundCover.scatter.bindv(args)), "out": out}


func _exit_tree() -> void:
	for c: Vector2i in _jobs:
		WorkerThreadPool.wait_for_task_completion(_jobs[c]["task"])
	_jobs.clear()


## Fills `out`: "mesh|qx|qz" -> [transform buffer, colour per instance]. Thread-safe.
static func scatter(c: Vector2i, terrain: Array, solid: Dictionary, stumps: Array, dens: float, water: float, out: Dictionary) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(c) ^ 0x5bd1e995
	var origin: Vector3 = Vector3(c.x * 32, 0, c.y * 32)
	var hs: PackedVector3Array = terrain[Mesh.ARRAY_VERTEX]
	var ns: PackedVector3Array = terrain[Mesh.ARRAY_NORMAL]
	var ws: PackedColorArray = terrain[Mesh.ARRAY_COLOR]
	var side: int = int(32.0 * sqrt(PER_M2 * dens))
	var gap: float = 32.0 / side
	for iz in side:
		for ix in side:
			var x: float = (ix + rng.randf()) * gap
			var z: float = (iz + rng.randf()) * gap
			var roll: float = rng.randf()
			var pick: float = rng.randf()
			var yaw: float = rng.randf() * TAU
			var thin: float = rng.randf()
			var k: int = int(z) * 33 + int(x)
			var w: Color = ws[k]
			var n: Vector3 = ns[k]
			var chance: float = (1.0 - w.a * 0.9) * (1.0 - w.b * 0.75) * (1.0 - w.r * 0.72) * clampf((n.y - 0.76) * 9.0, 0.0, 1.0)
			if roll > chance:
				continue
			var y: float = _surface(hs, x, z)
			if y < water + 0.9 or _blocked(solid, origin.x + x, origin.z + z):
				continue
			var wild: float = w.g + (pick - 0.5) * 0.5
			var kind: int = 0
			if wild > 0.62:
				kind = 2
			elif pick > 0.45 and wild > 0.3:
				kind = 1
			var s: float = lerpf(0.75, 1.3, thin) * (1.0 - w.r * 0.2)
			var dry: float = clampf(w.g * 1.5 - 0.42 + (roll / maxf(chance, 0.01) - 0.5) * 0.25, 0.0, 1.0)
			var tint: Color = Color(0.115, 0.165, 0.042).lerp(Color(0.30, 0.265, 0.105), dry * dry)
			tint.a = thin
			_put(out, GRASS[kind], x, y, z, yaw, s, s * lerpf(0.8, 1.2, pick), tint)
	_extras(rng, origin, hs, ns, ws, solid, dens, water, out)
	for p: Vector3 in stumps:
		if not _blocked(solid, p.x, p.z, 0.6):
			_put(out, "stump", p.x - origin.x, p.y, p.z - origin.z, p.x, 0.62, 0.62, Color.WHITE)


static func _extras(rng: RandomNumberGenerator, origin: Vector3, hs: PackedVector3Array, ns: PackedVector3Array, ws: PackedColorArray, solid: Dictionary, dens: float, water: float, out: Dictionary) -> void:
	for i in int(150.0 * minf(dens, 1.2)):
		var x: float = rng.randf_range(0.2, 31.8)
		var z: float = rng.randf_range(0.2, 31.8)
		var a: float = rng.randf()
		var b: float = rng.randf()
		var yaw: float = rng.randf() * TAU
		var k: int = int(z) * 33 + int(x)
		var w: Color = ws[k]
		var y: float = _surface(hs, x, z)
		if y < water + 0.2 or ns[k].y < 0.72 or _blocked(solid, origin.x + x, origin.z + z, 0.35):
			continue
		if a < 0.02 + w.a * 0.55 + w.b * 0.25:
			var s: float = lerpf(0.4, 1.9, b * b)
			_put(out, "stone_%d" % (i % 2), x, y, z, yaw, s, s, Color.WHITE)
		elif y < water + 1.5:
			continue
		elif w.r > 0.45 and a > 0.62:
			_put(out, "fern_%d" % (i % 2), x, y, z, yaw, lerpf(0.8, 1.9, b), lerpf(0.9, 1.9, b), Color.WHITE)
		elif w.r < 0.4 and w.g < 0.45 and a > 0.9:
			for q in 4:
				var fx: float = clampf(x + rng.randf_range(-0.5, 0.5), 0.0, 31.9)
				var fz: float = clampf(z + rng.randf_range(-0.5, 0.5), 0.0, 31.9)
				_put(out, "flower", fx, _surface(hs, fx, fz), fz, rng.randf() * TAU, 1.5, 1.5, Color.WHITE)
	var lx: float = rng.randf_range(5, 27)
	var lz: float = rng.randf_range(5, 27)
	var lw: Color = ws[int(lz) * 33 + int(lx)]
	if rng.randf() < lw.r * 0.6 and ns[int(lz) * 33 + int(lx)].y > 0.97 and not _blocked(solid, origin.x + lx, origin.z + lz, 2.2) \
			and Vector2(origin.x + lx, origin.z + lz).length() > 14.0:
		var ls: float = rng.randf_range(0.55, 0.85)
		_put(out, "log", lx, _surface(hs, lx, lz), lz, rng.randf() * TAU, ls, ls, Color.WHITE)


## Height on the rendered triangle, not on the smooth function, so nothing hovers.
static func _surface(hs: PackedVector3Array, x: float, z: float) -> float:
	var ix: int = mini(int(x), 31)
	var iz: int = mini(int(z), 31)
	var fx: float = x - ix
	var fz: float = z - iz
	var k: int = iz * 33 + ix
	if fx + fz <= 1.0:
		return hs[k].y + (hs[k + 1].y - hs[k].y) * fx + (hs[k + 33].y - hs[k].y) * fz
	return hs[k + 34].y + (hs[k + 33].y - hs[k + 34].y) * (1.0 - fx) + (hs[k + 1].y - hs[k + 34].y) * (1.0 - fz)


static func _blocked(solid: Dictionary, x: float, z: float, r: float = 0.2) -> bool:
	if solid.is_empty():
		return false
	return solid.has(Vector2i(floori(x - r), floori(z - r))) or solid.has(Vector2i(floori(x + r), floori(z - r))) \
		or solid.has(Vector2i(floori(x - r), floori(z + r))) or solid.has(Vector2i(floori(x + r), floori(z + r)))


static func _put(out: Dictionary, file: String, x: float, y: float, z: float, yaw: float, s: float, sy: float, tint: Color) -> void:
	var key: String = "%s|%d|%d" % [file, int(x) / CELL, int(z) / CELL]
	if not out.has(key):
		out[key] = PackedFloat32Array()
	var c: float = cos(yaw) * s
	var n: float = sin(yaw) * s
	# MultiMesh buffer layout: 3x4 transform by rows, then custom data.
	out[key].append_array( # untyped on purpose: a typed packed array would be a copy
		PackedFloat32Array([c, 0, n, x, 0, sy, 0, y, -n, 0, c, z, tint.r, tint.g, tint.b, tint.a]))


func _spawn(c: Vector2i, out: Dictionary) -> void:
	var holder: Node3D = Node3D.new()
	holder.position = Vector3(c.x * 32, 0, c.y * 32)
	for key: String in out:
		var file: String = key.get_slice("|", 0)
		var buf: PackedFloat32Array = out[key]
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = WorldAssets.mesh(file)
		mm.instance_count = buf.size() / 16
		mm.buffer = buf
		var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mi.multimesh = mm
		if file.begins_with("grass") or file == "flower":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			mi.visibility_range_end = distance + 40.0
			mi.visibility_range_end_margin = 8.0
			mi.lod_bias = 2.0
		holder.add_child(mi)
	add_child(holder)
	_done[c] = holder
