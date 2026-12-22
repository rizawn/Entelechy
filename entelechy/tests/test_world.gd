extends TestCase
## Deterministic world generation, chunk meshes and resource placement.

const SEEDS: Array[int] = [1, 42, 20260101, 999999999]


func test_height_is_deterministic_per_seed() -> void:
	var a: WorldGen = WorldGen.new(42)
	var b: WorldGen = WorldGen.new(42)
	var c: WorldGen = WorldGen.new(43)
	var same: bool = true
	var differs: bool = false
	for i in 200:
		var x: float = -400.0 + i * 4.3
		var z: float = 300.0 - i * 3.7
		if a.height(x, z) != b.height(x, z):
			same = false
		if absf(a.height(x, z) - c.height(x, z)) > 0.01:
			differs = true
	check(same, "same seed gives identical heights")
	check(differs, "different seed gives a different landscape")


func test_spawn_plateau_is_flat_and_stable() -> void:
	for s: int in SEEDS:
		var g: WorldGen = WorldGen.new(s)
		for ix in range(-28, 29, 4):
			for iz in range(-28, 29, 4):
				var dist: float = sqrt(float(ix * ix + iz * iz))
				if dist < WorldGen.FLAT_R - 1.0:
					near(g.height(ix, iz), WorldGen.PLATEAU_H, 0.0001, "seed %d flat at %d,%d" % [s, ix, iz])
		check(g.cell_relief(Vector2i(0, 0)) < 0.001, "seed %d spawn cell is level" % s)


func test_terrain_has_relief_far_from_spawn() -> void:
	var g: WorldGen = WorldGen.new(42)
	var lo: float = 1000.0
	var hi: float = -1000.0
	for i in 400:
		var h: float = g.height(150.0 + i * 3.0, -200.0 + i * 1.7)
		lo = minf(lo, h)
		hi = maxf(hi, h)
	check(hi - lo > 4.0, "landscape has hills (range %.1f m)" % (hi - lo))


func test_resources_deterministic_and_valid() -> void:
	for s: int in SEEDS:
		var g1: WorldGen = WorldGen.new(s)
		var g2: WorldGen = WorldGen.new(s)
		for cx in range(-2, 3):
			for cz in range(-2, 3):
				var c: Vector2i = Vector2i(cx, cz)
				var r1: Array[Dictionary] = g1.chunk_resources(c)
				var r2: Array[Dictionary] = g2.chunk_resources(c)
				eq(r1.size(), r2.size(), "seed %d chunk %s same count" % [s, c])
				var ids: Dictionary = {}
				var origin: Vector2 = WorldGen.chunk_origin(c)
				for i in r1.size():
					var r: Dictionary = r1[i]
					if i < r2.size():
						check(r["pos"] == r2[i]["pos"] and r["kind"] == r2[i]["kind"], "resource %d identical" % i)
					check(not ids.has(r["id"]), "unique id %s" % r["id"])
					ids[r["id"]] = true
					check(ItemDB.is_resource_kind(r["kind"]), "known kind")
					var p: Vector3 = r["pos"]
					check(p.x >= origin.x and p.x <= origin.x + 32.0 and p.z >= origin.y and p.z <= origin.y + 32.0,
						"resource inside its chunk")
					check(sqrt(p.x * p.x + p.z * p.z) >= WorldGen.SAFE_R, "nothing inside the spawn safe radius")
					near(p.y, g1.height(p.x, p.z), 0.0001, "resource sits on the ground")


func test_resources_keep_spacing() -> void:
	var g: WorldGen = WorldGen.new(7)
	for cx in range(-1, 2):
		for cz in range(-1, 2):
			var res: Array[Dictionary] = g.chunk_resources(Vector2i(cx, cz))
			for i in res.size():
				for j in range(i + 1, res.size()):
					var a: Vector3 = res[i]["pos"]
					var b: Vector3 = res[j]["pos"]
					check(Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) >= WorldGen.MIN_SPACING - 0.001,
						"min spacing between %d and %d" % [i, j])


func test_starting_area_has_every_basic_resource() -> void:
	for s: int in SEEDS:
		var g: WorldGen = WorldGen.new(s)
		var kinds: Dictionary = {}
		for cx in range(-1, 2):
			for cz in range(-1, 2):
				for r: Dictionary in g.chunk_resources(Vector2i(cx, cz)):
					kinds[r["kind"]] = int(kinds.get(r["kind"], 0)) + 1
		for k: String in ["tree", "rock", "ore"]:
			check(kinds.has(k), "seed %d has %s near spawn" % [s, k])


func test_chunk_mesh_layout_and_winding() -> void:
	var g: WorldGen = WorldGen.new(42)
	var chunk: Chunk = Chunk.new()
	chunk.build(Vector2i(0, 0), g, {})
	var mesh: ArrayMesh = chunk.terrain_instance.mesh
	var arrays: Array = mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	eq(verts.size(), WorldGen.VERTS * WorldGen.VERTS, "33x33 vertices")
	eq(idx.size(), 32 * 32 * 6, "two triangles per quad")
	var all_down: bool = true
	for t in range(0, idx.size(), 3):
		var a: Vector3 = verts[idx[t]]
		var b: Vector3 = verts[idx[t + 1]]
		var c: Vector3 = verts[idx[t + 2]]
		# Godot front faces are clockwise: seen from above the cross product points down.
		if (b - a).cross(c - a).y >= 0.0:
			all_down = false
	check(all_down, "every terrain triangle is clockwise from above (front-facing up)")
	var aabb: AABB = mesh.get_aabb()
	check(aabb.size.x > 31.9 and aabb.size.z > 31.9, "mesh covers the chunk")
	chunk.free()


func test_chunk_resource_nodes_match_generator() -> void:
	var g: WorldGen = WorldGen.new(42)
	var chunk: Chunk = Chunk.new()
	chunk.build(Vector2i(0, 0), g, {})
	var expected: int = g.chunk_resources(Vector2i(0, 0)).size()
	eq(chunk.resources.size(), expected, "one node per generated resource")
	for id: String in chunk.resources:
		var r: Dictionary = chunk.resources[id]
		check(is_instance_valid(r["node"]), "node exists for %s" % id)
	chunk.free()


func test_depleted_resources_are_not_rebuilt() -> void:
	var g: WorldGen = WorldGen.new(42)
	var first: Array[Dictionary] = g.chunk_resources(Vector2i(0, 0))
	var victim: String = ""
	for r: Dictionary in first:
		if r["kind"] == "tree":
			victim = r["id"]
			break
	check(victim != "", "chunk has a tree to deplete")
	var chunk: Chunk = Chunk.new()
	chunk.build(Vector2i(0, 0), g, {victim: 0})
	check(not chunk.resources.has(victim), "depleted tree stays gone after a rebuild")
	eq(chunk.resources.size(), first.size() - 1, "only that tree is missing")
	chunk.free()
	var chunk2: Chunk = Chunk.new()
	chunk2.build(Vector2i(0, 0), g, {victim: 1})
	check(chunk2.resources.has(victim), "partly harvested tree is still there")
	eq(int(chunk2.resources[victim]["remaining"]), 1, "remaining hits restored")
	chunk2.free()
