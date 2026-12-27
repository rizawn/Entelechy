class_name Chunk
extends Node3D
## One streamed 32 m terrain tile with its vegetation and gatherable resources.
## Fully reconstructible from (seed, coord, depleted); owns no persistent state.

const TREES: PackedStringArray = ["tree", "latex_tree"]

var coord: Vector2i = Vector2i.ZERO
## resource id -> {kind, pos: Vector3, scale: float, yaw: float, node: MeshInstance3D, remaining: int}
var resources: Dictionary = {}
var terrain_instance: MeshInstance3D = null
## Terrain surface arrays, kept for ground cover placement.
var terrain: Array = []
## Where harvested trees stood.
var stumps: Array[Vector3] = []


## Everything heavy about a chunk, as plain data. Touches no nodes, so it may run on a
## worker thread.
const ORE_FORMAT: int = Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
static var tree_end: float = 1024.0 # FarTerrain.tree_end()
static var tree_lod: float = 1.0


static func compute(c: Vector2i, gen: WorldGen) -> Dictionary:
	return {"terrain": _terrain_arrays(WorldGen.chunk_origin(c), gen), "resources": gen.chunk_resources(c)}


func build(c: Vector2i, gen: WorldGen, depleted: Dictionary, data: Dictionary = {}) -> void:
	coord = c
	name = "Chunk_%d_%d" % [c.x, c.y]
	var origin: Vector2 = WorldGen.chunk_origin(c)
	position = Vector3(origin.x, 0.0, origin.y)
	if data.is_empty():
		data = compute(c, gen)
	terrain = data["terrain"]
	terrain_instance = MeshInstance3D.new()
	terrain_instance.name = "Terrain"
	terrain_instance.mesh = _terrain_mesh(terrain)
	add_child(terrain_instance)
	for r: Dictionary in data["resources"]:
		var id: String = r["id"]
		var kind: String = r["kind"]
		var def: Dictionary = ItemDB.RESOURCES[kind]
		var remaining: int = int(def["hits"])
		if depleted.has(id):
			remaining = int(depleted[id])
			if remaining <= 0:
				if kind in TREES:
					stumps.append(r["pos"])
				continue
		var node: MeshInstance3D = MeshInstance3D.new()
		node.name = "%s_%d" % [kind, int(r["index"])]
		node.mesh = WorldAssets.resource_mesh(kind, r["pos"])
		var sc: float = r["scale"]
		node.position = (r["pos"] as Vector3) - position
		node.rotation.y = r["yaw"]
		if kind == "rock" or kind == "ore" or Deposits.is_patch(kind):
			# Lean with the slope so scanned rocks stay embedded.
			var n: Vector3 = _slope(node.position.x, node.position.z)
			node.basis = Basis(Quaternion(Vector3.UP, n)) * node.basis
		node.scale = Vector3(sc, sc, sc)
		if kind == "bush":
			node.lod_bias = 2.0
		if kind in TREES: # seen from high up they thin out like the far trees around them
			_tree_ranges(node, r["yaw"])
		add_child(node)
		resources[id] = {
			"kind": kind, "pos": r["pos"], "scale": sc, "yaw": r["yaw"],
			"node": node, "remaining": remaining, "solid": _solid(kind, node.mesh, sc),
		}


static func _tree_ranges(node: MeshInstance3D, yaw: float) -> void:
	node.visibility_range_end = tree_end * lerpf(0.55, 0.95, fposmod(yaw * 7.13, 1.0))
	node.lod_bias = tree_lod


## Shows changed settings on the trees that already stand.
func apply_settings() -> void:
	for r: Dictionary in resources.values():
		if r["kind"] in TREES:
			_tree_ranges(r["node"], r["yaw"])


## (radius, height) a walker cannot pass through; zero for bushes, patches and small stones.
static func _solid(kind: String, mesh: Mesh, sc: float) -> Vector2:
	if kind in TREES:
		return Vector2(0.3 * sc, 4.0)
	if kind != "rock" and kind != "ore":
		return Vector2.ZERO
	var box: AABB = mesh.get_aabb()
	return Vector2(minf(box.size.x, box.size.z) * 0.42, box.end.y) * sc


## Takes over new heights of the vertices from lo to hi, without building the chunk again.
func regrade(gen: WorldGen, lo: Vector2i, hi: Vector2i) -> void:
	var n: int = WorldGen.VERTS
	var origin: Vector2i = coord * WorldGen.CHUNK_SIZE
	var fresh: Array = terrain.duplicate() # a thread may still be planting grass on the old one
	var verts: PackedVector3Array = fresh[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = fresh[Mesh.ARRAY_NORMAL]
	var cols: PackedColorArray = fresh[Mesh.ARRAY_COLOR]
	for z in range(maxi(lo.y - 1 - origin.y, 0), mini(hi.y + 1 - origin.y, n - 1) + 1):
		for x in range(maxi(lo.x - 1 - origin.x, 0), mini(hi.x + 1 - origin.x, n - 1) + 1):
			var at: Vector2i = origin + Vector2i(x, z)
			var h: float = gen.height(at.x, at.y)
			verts[z * n + x] = Vector3(x, h, z)
			norms[z * n + x] = Vector3(gen.height(at.x - 1, at.y) - gen.height(at.x + 1, at.y), 2.0, gen.height(at.x, at.y - 1) - gen.height(at.x, at.y + 1)).normalized()
			cols[z * n + x] = gen.ground_weights(at.x, at.y, h)
	_ore(fresh, Vector2(origin), WorldGen.STEP, n, gen)
	fresh[Mesh.ARRAY_VERTEX] = verts
	fresh[Mesh.ARRAY_NORMAL] = norms
	fresh[Mesh.ARRAY_COLOR] = cols
	terrain = fresh
	terrain_instance.mesh = _terrain_mesh(terrain)
	var area: Rect2 = Rect2(lo - Vector2i.ONE, hi - lo + Vector2i(2, 2))
	for id: String in resources:
		var r: Dictionary = resources[id]
		if area.has_point(Vector2(r["pos"].x, r["pos"].z)):
			r["pos"] = Vector3(r["pos"].x, gen.height(r["pos"].x, r["pos"].z), r["pos"].z)
			(r["node"] as Node3D).position.y = r["pos"].y


## Normal of the terrain vertex nearest to a chunk-local point.
func _slope(x: float, z: float) -> Vector3:
	var n: int = WorldGen.VERTS
	return (terrain[Mesh.ARRAY_NORMAL] as PackedVector3Array)[
		clampi(roundi(z / WorldGen.STEP), 0, n - 1) * n + clampi(roundi(x / WorldGen.STEP), 0, n - 1)]


static func _terrain_arrays(origin: Vector2, gen: WorldGen) -> Array:
	var n: int = WorldGen.VERTS
	# One sample beyond every edge: normals are then the same on both sides of a seam.
	var m: int = n + 2
	var hs: PackedFloat32Array = PackedFloat32Array()
	hs.resize(m * m)
	for iz in m:
		for ix in m:
			hs[iz * m + ix] = gen.height(origin.x + (ix - 1) * WorldGen.STEP, origin.y + (iz - 1) * WorldGen.STEP)
	var verts: PackedVector3Array = PackedVector3Array()
	var norms: PackedVector3Array = PackedVector3Array()
	var cols: PackedColorArray = PackedColorArray()
	verts.resize(n * n)
	norms.resize(n * n)
	cols.resize(n * n)
	for iz in n:
		for ix in n:
			var q: int = (iz + 1) * m + ix + 1
			var k: int = iz * n + ix
			var h: float = hs[q]
			verts[k] = Vector3(ix * WorldGen.STEP, h, iz * WorldGen.STEP)
			norms[k] = Vector3(hs[q - 1] - hs[q + 1], 2.0 * WorldGen.STEP, hs[q - m] - hs[q + m]).normalized()
			cols[k] = gen.ground_weights(origin.x + ix * WorldGen.STEP, origin.y + iz * WorldGen.STEP, h)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = grid_indices(n)
	_ore(arrays, origin, WorldGen.STEP, n, gen)
	return arrays


## Colour and share of ore at every vertex, for terrain.gdshader; bare ground below it. Nothing where there is none.
static func _ore(arrays: Array, origin: Vector2, step: float, n: int, gen: WorldGen) -> void:
	var fields: Array[Dictionary] = Fields.near(gen, origin, origin + Vector2.ONE * step * (n - 1))
	arrays[Mesh.ARRAY_CUSTOM0] = null
	if fields.is_empty():
		return
	var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var ore: PackedByteArray = PackedByteArray()
	ore.resize(n * n * 4)
	var any: bool = false
	for iz in n:
		for ix in n:
			var c: Color = Fields.paint(gen, fields, origin.x + ix * step, origin.y + iz * step)
			if c.a > 0.0:
				any = true
				var k: int = iz * n + ix
				ore.encode_u32(k * 4, c.to_abgr32())
				cols[k].b = maxf(cols[k].b, c.a)
				cols[k].r *= 1.0 - c.a
	if any:
		arrays[Mesh.ARRAY_COLOR] = cols
		arrays[Mesh.ARRAY_CUSTOM0] = ore


## The ground again after a drill has taken a tenth more of a field.
func repaint(gen: WorldGen) -> void:
	terrain = terrain.duplicate()
	_ore(terrain, WorldGen.chunk_origin(coord), WorldGen.STEP, WorldGen.VERTS, gen)
	terrain_instance.mesh = _terrain_mesh(terrain)


static func grid_indices(n: int) -> PackedInt32Array:
	var idx: PackedInt32Array = PackedInt32Array()
	idx.resize((n - 1) * (n - 1) * 6)
	var w: int = 0
	for iz in n - 1:
		for ix in n - 1:
			var a: int = iz * n + ix
			# Godot treats clockwise winding (seen from the front, here from above) as front.
			for v: int in [a, a + 1, a + n, a + 1, a + n + 1, a + n]:
				idx[w] = v
				w += 1
	return idx


func _terrain_mesh(arrays: Array) -> ArrayMesh:
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, ORE_FORMAT)
	mesh.surface_set_material(0, WorldAssets.ground_material())
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _skirt(arrays, WorldGen.VERTS, 4))
	mesh.surface_set_material(1, WorldAssets.ground_material())
	return mesh


## Vertical rim that closes the gap to a coarser neighbour tile.
static func _skirt(arrays: Array, n: int, ratio: int) -> Array:
	var sv: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var sn: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var sc: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var v: PackedVector3Array = PackedVector3Array()
	var nr: PackedVector3Array = PackedVector3Array()
	var c: PackedColorArray = PackedColorArray()
	var uv: PackedVector2Array = PackedVector2Array()
	var idx: PackedInt32Array = PackedInt32Array()
	for side in 4:
		var at: Callable = func(i: int) -> int: return [i, n * (n - 1) + n - 1 - i, (n - 1 - i) * n, i * n + n - 1][side]
		for i in n:
			var k: int = at.call(i)
			var i0: int = mini(i / ratio * ratio, n - 1 - ratio)
			var coarse: float = lerpf(sv[at.call(i0)].y, sv[at.call(i0 + ratio)].y, float(i - i0) / ratio)
			var o: int = v.size()
			v.append(sv[k])
			v.append(Vector3(sv[k].x, coarse if coarse > sv[k].y else coarse - 0.3, sv[k].z))
			for _j in 2:
				uv.append([Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)][side])
			nr.append(sn[k])
			nr.append(sn[k])
			c.append(sc[k])
			c.append(sc[k])
			if i < n - 1:
				idx.append_array(PackedInt32Array([o, o + 1, o + 2, o + 2, o + 1, o + 3, o, o + 2, o + 1, o + 2, o + 3, o + 1]))
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = v
	out[Mesh.ARRAY_NORMAL] = nr
	out[Mesh.ARRAY_COLOR] = c
	out[Mesh.ARRAY_TEX_UV] = uv
	out[Mesh.ARRAY_INDEX] = idx
	return out


## Reduce the remaining hits of a gatherable. Returns the new remaining count, or -1
## when the id is unknown or not gatherable.
func hit(id: String) -> int:
	if not resources.has(id):
		return -1
	var r: Dictionary = resources[id]
	r["remaining"] = maxi(int(r["remaining"]) - 1, 0)
	if int(r["remaining"]) <= 0:
		_retire(r)
		resources.erase(id)
		return 0
	# A partly harvested resource shrinks a little so progress is visible.
	var node2: MeshInstance3D = r["node"]
	var def: Dictionary = ItemDB.RESOURCES[r["kind"]]
	var frac: float = float(r["remaining"]) / float(def["hits"])
	if r["kind"] in TREES:
		_shake(node2)
		return int(r["remaining"])
	var s: float = float(r["scale"]) * lerpf(0.7, 1.0, frac)
	if is_inside_tree():
		node2.create_tween().tween_property(node2, "scale", Vector3(s, s, s), 0.06).set_delay(Viewmodel.HIT_TIME)
	else:
		node2.scale = Vector3(s, s, s)
	return int(r["remaining"])


func _shake(node: MeshInstance3D) -> void:
	if not is_inside_tree():
		return
	var axis: Vector3 = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
	if node.has_meta("shake") and (node.get_meta("shake") as Tween).is_valid():
		(node.get_meta("shake") as Tween).kill()
	else:
		node.set_meta("rest", node.basis)
	var rest: Basis = node.get_meta("rest")
	var tw: Tween = node.create_tween()
	node.set_meta("shake", tw)
	tw.tween_interval(Viewmodel.HIT_TIME) # the axe has to arrive first
	tw.tween_method(func(t: float) -> void:
		node.basis = Basis(axis, sin(t * 22.0) * 0.012 * (1.0 - t)) * rest, 0.0, 1.0, 0.7)


## The resource is gone from the game at once; a felled tree still topples visibly.
func _retire(r: Dictionary) -> void:
	var node: MeshInstance3D = r["node"]
	if not is_inside_tree():
		node.queue_free()
		return
	if not r["kind"] in TREES:
		node.create_tween().tween_callback(node.queue_free).set_delay(Viewmodel.HIT_TIME)
		return
	stumps.append(r["pos"])
	WorldAssets.set_highlight(node, false)
	var a: float = float(r["yaw"])
	var axis: Vector3 = Vector3(cos(a), 0, sin(a))
	var rest: Basis = node.basis
	var tw: Tween = node.create_tween()
	tw.tween_interval(Viewmodel.HIT_TIME)
	tw.tween_method(func(t: float) -> void:
		node.basis = Basis(axis, t * t * PI * 0.48) * rest, 0.0, 1.0, 1.5)
	tw.tween_interval(1.2)
	tw.tween_property(node, "position:y", node.position.y - 2.5, 1.2)
	tw.tween_callback(node.queue_free)
