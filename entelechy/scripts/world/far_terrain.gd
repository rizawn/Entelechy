class_name FarTerrain
extends Node3D
## The land beyond the loaded chunks: square tiles in levels, each level four times larger and
## coarser than the last, centred on the camera focus. A tile is cut out (in the shader) where
## the next finer level is loaded, so there is never a hole or a double surface.
## Levels 0 and 1 also carry impostors of the very trees the near chunks will show.

const TILE: int = 128
const SIDE: int = 33
const RADIUS: int = 4
const MASK: int = 64
const MAX_LEVELS: int = 6
const JOBS: int = 8
const TREE_RADIUS_DEFAULT: int = 4

var chunks: ChunkManager = null
var tree_radius: int = TREE_RADIUS_DEFAULT

var _levels: Array[Dictionary] = [] # {size, tiles, mat, mask, tex, dirty}
var _plain: WorldGen = null # threads read this one, never the ground the player digs in
var _jobs: Dictionary = {} # Vector3i(x, z, level) -> {task, out}
var _patches: Dictionary = {} # chunk -> its open patch as seen from far away
var _moved: Dictionary = {} # loaded chunks whose ground was changed since the far land was made
var _stale: Dictionary = {} # tiles of level 1 where something was felled; the old one stays until the new one is there
var _centre: Vector3i = Vector3i(1 << 30, 0, 0)


func setup(cm: ChunkManager) -> void:
	chunks = cm
	var tree_mat: ShaderMaterial = WorldAssets.mesh("far_fir").surface_get_material(0) # one atlas for all species
	for i in MAX_LEVELS:
		var mask: Image = Image.create(MASK, MASK, false, Image.FORMAT_R8)
		var tex: ImageTexture = ImageTexture.create_from_image(mask)
		var mat: ShaderMaterial = WorldAssets.ground_material().duplicate()
		mat.set_shader_parameter("cut_loaded", true)
		mat.set_shader_parameter("paint_river", 6.0 if i == 0 else 4.5)
		mat.set_shader_parameter("paint_from", 0.45 if i == 0 else 0.0)
		mat.set_shader_parameter("loaded_mask", tex)
		mat.set_shader_parameter("mask_info", Vector4(32.0 if i == 0 else float(tile_size(i - 1)), MASK, 0, 0))
		var trees: ShaderMaterial = tree_mat.duplicate()
		trees.set_shader_parameter("loaded_mask", tex)
		trees.set_shader_parameter("mask_info", mat.get_shader_parameter("mask_info"))
		_levels.append({"size": tile_size(i), "tiles": {}, "mat": mat, "trees": trees, "mask": mask, "tex": tex, "dirty": false})
	# Edge skirts show only where the neighbour belongs to a coarser level.
	for i in MAX_LEVELS:
		var m: ShaderMaterial = WorldAssets.ground_material() if i == 0 else _levels[i - 1]["mat"]
		m.set_shader_parameter("own_mask", _levels[i]["tex"])
		m.set_shader_parameter("own_cell", float(_levels[i]["mat"].get_shader_parameter("mask_info").x))
	for c: Vector2i in cm.chunks:
		_mark(0, c, true)
	for on: bool in [true, false]:
		(cm.chunk_loaded if on else cm.chunk_unloaded).connect(func(c: Vector2i) -> void:
			_mark(0, c, on)
			if is_instance_valid(_patches.get(c)):
				(_patches[c] as Node3D).visible = not on)
	cm.reshaped.connect(func(c: Vector2i) -> void: _moved[c] = true)
	cm.chunk_unloaded.connect(func(c: Vector2i) -> void:
		if _moved.erase(c): # from now on the far land shows it
			_plain = null
			_renew(c))
	cm.resource_exhausted.connect(_renew)


## The tiles above this chunk are made again.
func _renew(c: Vector2i) -> void:
	_free_tile(0, Vector2i(floori(c.x / 4.0), floori(c.y / 4.0)))
	_stale[Vector2i(floori(c.x / 16.0), floori(c.y / 16.0))] = true
	_centre.x = 1 << 30


static func tile_size(level: int) -> int:
	return TILE << (2 * level)


func _mark(level: int, c: Vector2i, on: bool) -> void:
	if level >= MAX_LEVELS:
		return
	var l: Dictionary = _levels[level]
	(l["mask"] as Image).set_pixel(posmod(c.x, MASK), posmod(c.y, MASK), Color.WHITE if on else Color.BLACK)
	l["dirty"] = true


## Levels needed so the land reaches the horizon from a camera `altitude` above it.
static func level_count(altitude: float) -> int:
	var n: int = 3
	while n < MAX_LEVELS and altitude > tile_size(n - 1) * 0.35:
		n += 1
	return n


func pending() -> int:
	return _jobs.size()


## Distance up to which far trees are guaranteed to exist; shaders fade them out before it.
func tree_end() -> float:
	return maxf(tree_radius * TILE, mini(tree_radius - 2, 2) * tile_size(1))


func update(focus: Vector3, altitude: float) -> void:
	var spawned: int = 0
	for key: Vector3i in _jobs.keys():
		var job: Dictionary = _jobs[key]
		if WorkerThreadPool.is_task_completed(job["task"]):
			WorkerThreadPool.wait_for_task_completion(job["task"])
			_jobs.erase(key)
			_spawn(key, job["out"])
			spawned += 1
			if spawned >= 3:
				break
	var count: int = level_count(altitude)
	var here: Vector3i = Vector3i(floori(focus.x / TILE), floori(focus.z / TILE), count)
	if here != _centre:
		_centre = here
		for i in MAX_LEVELS:
			var s: int = _levels[i]["size"]
			var f: Vector2i = Vector2i(floori(focus.x / s), floori(focus.z / s))
			for t: Vector2i in (_levels[i]["tiles"] as Dictionary).keys():
				if i >= count or maxi(absi(t.x - f.x), absi(t.y - f.y)) > RADIUS + 1:
					_free_tile(i, t)
	# Nearest missing tile first, finest level first.
	for i in count:
		if _jobs.size() >= JOBS:
			break
		var s: int = _levels[i]["size"]
		var f: Vector2i = Vector2i(floori(focus.x / s), floori(focus.z / s))
		for ring in RADIUS + 1:
			for dz in range(-ring, ring + 1):
				for dx in range(-ring, ring + 1):
					if maxi(absi(dx), absi(dz)) != ring or _jobs.size() >= JOBS:
						continue
					var key: Vector3i = Vector3i(f.x + dx, f.y + dz, i)
					if not _jobs.has(key) and not (_levels[i]["tiles"] as Dictionary).has(Vector2i(key.x, key.y)):
						_start(key, (i == 0 and ring <= tree_radius) or (i == 1 and ring <= mini(tree_radius - 2, 2)))
	if _jobs.is_empty() and not _stale.is_empty():
		var t: Vector2i = _stale.keys()[0]
		_stale.erase(t)
		if (_levels[1]["tiles"] as Dictionary).has(t):
			_start(Vector3i(t.x, t.y, 1), true)
	for l: Dictionary in _levels:
		if l["dirty"]:
			(l["tex"] as ImageTexture).update(l["mask"])
			l["dirty"] = false


func _start(key: Vector3i, trees: bool) -> void:
	var out: Dictionary = {}
	if _plain == null:
		_plain = chunks.gen.untouched()
		_plain.edits = chunks.gen.edits.duplicate()
	var g: WorldGen = _plain
	_jobs[key] = {"task": WorkerThreadPool.add_task(func() -> void: FarTerrain.compute(key, g, trees, out)), "out": out}


## Thread-safe: plain data only.
static func compute(key: Vector3i, gen: WorldGen, trees: bool, out: Dictionary) -> void:
	var size: float = tile_size(key.z)
	var step: float = size / (SIDE - 1)
	var ox: float = key.x * size
	var oz: float = key.y * size
	var m: int = SIDE + 2
	var hs: PackedFloat32Array = PackedFloat32Array()
	hs.resize(m * m)
	for iz in m:
		for ix in m:
			hs[iz * m + ix] = gen.height(ox + (ix - 1) * step, oz + (iz - 1) * step, step)
	var v: PackedVector3Array = PackedVector3Array()
	var n: PackedVector3Array = PackedVector3Array()
	var c: PackedColorArray = PackedColorArray()
	for iz in SIDE:
		for ix in SIDE:
			var q: int = (iz + 1) * m + ix + 1
			v.append(Vector3(ix * step, hs[q], iz * step))
			n.append(Vector3(hs[q - 1] - hs[q + 1], 2.0 * step, hs[q - m] - hs[q + m]).normalized())
			c.append(gen.ground_weights(ox + ix * step, oz + iz * step, hs[q]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_INDEX] = Chunk.grid_indices(SIDE)
	if key.z <= 1: # further away a field is smaller than a triangle
		Chunk._ore(arrays, Vector2(ox, oz), step, SIDE, gen)
	out["terrain"] = arrays
	out["skirt"] = Chunk._skirt(arrays, SIDE, 4)
	if not trees:
		return
	var found: Array = []
	var per: int = int(size) / WorldGen.CHUNK_SIZE
	for cz in per:
		for cx in per:
			for r: Dictionary in gen.chunk_resources(Vector2i(key.x * per + cx, key.y * per + cz)):
				if Deposits.is_patch(r["kind"]):
					if key.z == 0:
						(out.get_or_add("patches", {}) as Dictionary).get_or_add(Vector2i(key.x * per + cx, key.y * per + cz), []).append(r)
				elif r["kind"] in Chunk.TREES:
					var sp: String = WorldAssets.tree_name(r["pos"]) if r["kind"] == "tree" else "linden_b"
					if sp != "dead":
						# Stand on this coarse tile's own surface, not on the exact height.
						var p: Vector3 = r["pos"]
						var fx: float = (p.x - ox) / step
						var fz: float = (p.z - oz) / step
						var q: int = (int(fz) + 1) * m + int(fx) + 1
						var tx: float = fx - int(fx)
						p.y = lerpf(lerpf(hs[q], hs[q + 1], tx), lerpf(hs[q + m], hs[q + m + 1], tx), fz - int(fz)) - 0.2
						found.append([r["id"], sp, p, r["yaw"], r["scale"]])
	out["trees"] = found


func _spawn(key: Vector3i, out: Dictionary) -> void:
	var t: Vector2i = Vector2i(key.x, key.y)
	var l: Dictionary = _levels[key.z]
	var s: float = l["size"]
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.position = Vector3(t.x * s, 0, t.y * s)
	var mesh: ArrayMesh = ArrayMesh.new()
	for part: String in ["terrain", "skirt"]:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out[part], [], {}, Chunk.ORE_FORMAT)
		mesh.surface_set_material(mesh.get_surface_count() - 1, l["mat"])
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_free_tile(key.z, t)
	(l["tiles"] as Dictionary)[t] = mi
	_mark(key.z + 1, t, true)
	for c: Vector2i in out.get("patches", {}):
		_show_patch(mi, c, out["patches"][c])
	var by_species: Dictionary = {}
	for tr: Array in out.get("trees", []):
		if int(chunks.depleted.get(tr[0], 1)) > 0:
			by_species.get_or_add(tr[1], []).append(tr)
	for sp: String in by_species:
		var list: Array = by_species[sp]
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = WorldAssets.mesh("far_" + sp)
		mm.instance_count = list.size()
		for i in list.size():
			var k: float = list[i][4]
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, list[i][3]).scaled(Vector3(k, k, k)), (list[i][2] as Vector3) - mi.position))
		var trees: MultiMeshInstance3D = MultiMeshInstance3D.new()
		trees.multimesh = mm
		trees.material_override = l["trees"]
		trees.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_child(trees)


## An open patch keeps its full look to the end of the finest level; the loaded chunk replaces it.
func _show_patch(tile: MeshInstance3D, c: Vector2i, pieces: Array) -> void:
	pieces = pieces.filter(func(r: Dictionary) -> bool: return int(chunks.depleted.get(r["id"], 1)) > 0)
	if pieces.is_empty():
		return
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = WorldAssets.resource_mesh(pieces[0]["kind"])
	mm.instance_count = pieces.size()
	for i in pieces.size():
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, pieces[i]["yaw"]).scaled(Vector3.ONE * float(pieces[i]["scale"])), (pieces[i]["pos"] as Vector3) - tile.position + Vector3.UP * 0.1))
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visible = not chunks.chunks.has(c)
	tile.add_child(node)
	_patches[c] = node


func _free_tile(level: int, t: Vector2i) -> void:
	var tiles: Dictionary = _levels[level]["tiles"]
	if tiles.has(t):
		(tiles[t] as Node).queue_free()
		tiles.erase(t)
		_mark(level + 1, t, false)


func _exit_tree() -> void:
	for key: Vector3i in _jobs:
		WorkerThreadPool.wait_for_task_completion(_jobs[key]["task"])
	_jobs.clear()
