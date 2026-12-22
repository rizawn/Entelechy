extends TestCase
## Chunk streaming: bounded memory, eviction, regeneration, ordering, picking.

var cm: ChunkManager = null


func before_each() -> void:
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(WorldGen.new(42), {}, 3)


func after_each() -> void:
	if cm != null:
		cm.free()
		cm = null


func _upper_bound(r: int) -> int:
	return (2 * (r + 2) + 1) * (2 * (r + 2) + 1)


func test_initial_load_is_nearest_first_and_budgeted() -> void:
	eq(cm.update_focus(Vector3.ZERO, 2), 2, "budget limits builds per update")
	check(cm.has_chunk(Vector2i(0, 0)) or cm.has_chunk(Vector2i(-1, -1)), "nearest chunks come first")
	check(cm.pending_count() > 0, "the rest is still queued")
	cm.load_all_around(Vector3.ZERO)
	eq(cm.pending_count(), 0, "everything wanted is loaded")
	check(cm.loaded_count() > 20, "a render distance of 3 loads a disc of chunks")
	check(cm.is_ready_around(Vector3.ZERO, 3), "ready radius reported")


func test_walking_far_keeps_chunk_count_bounded() -> void:
	var peak: int = 0
	for i in 40:
		var p: Vector3 = Vector3(i * 24.0, 0.0, i * 11.0)
		cm.update_focus(p, 1000)
		peak = maxi(peak, cm.loaded_count())
	check(peak <= _upper_bound(3), "peak %d chunks is bounded by the render distance" % peak)
	check(cm.total_evicted > 20, "old chunks were evicted (%d)" % cm.total_evicted)
	eq(cm.get_child_count(), cm.loaded_count(), "no orphaned chunk nodes stay in the tree")
	var near_focus: Vector2i = WorldGen.chunk_of(Vector3(39 * 24.0, 0.0, 39 * 11.0))
	check(cm.has_chunk(near_focus), "the chunk under the player is loaded")
	check(not cm.has_chunk(Vector2i(0, 0)), "the spawn chunk is gone after walking away")


func test_evicted_chunk_regenerates_identically() -> void:
	cm.load_all_around(Vector3.ZERO)
	var c: Vector2i = Vector2i(0, 0)
	var before_ids: Array = cm.get_chunk(c).resources.keys()
	before_ids.sort()
	var before_mesh: PackedVector3Array = cm.get_chunk(c).terrain_instance.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	cm.update_focus(Vector3(2000, 0, 2000), 100000)
	check(not cm.has_chunk(c), "evicted when far away")
	cm.update_focus(Vector3(10, 0, 10), 100000)
	check(cm.has_chunk(c), "back after returning")
	var after_ids: Array = cm.get_chunk(c).resources.keys()
	after_ids.sort()
	eq(after_ids, before_ids, "same resources after regeneration")
	var after_mesh: PackedVector3Array = cm.get_chunk(c).terrain_instance.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	check(after_mesh == before_mesh, "same terrain mesh after regeneration")


func test_render_distance_changes_apply() -> void:
	cm.set_render_distance(5)
	cm.load_all_around(Vector3.ZERO)
	var big: int = cm.loaded_count()
	# Eviction is hysteresis-padded (keeps radius+1), so drop by more than one step.
	cm.set_render_distance(Settings.RENDER_DISTANCE_MIN)
	cm.update_focus(Vector3.ZERO, 100000)
	check(cm.loaded_count() < big, "smaller distance evicts chunks (%d -> %d)" % [big, cm.loaded_count()])
	cm.set_render_distance(99)
	eq(cm.render_distance, Settings.RENDER_DISTANCE_MAX, "distance is clamped")
	cm.set_render_distance(-5)
	eq(cm.render_distance, Settings.RENDER_DISTANCE_MIN, "distance is clamped from below")


func test_signals_match_loading_and_eviction() -> void:
	var loaded: Array[Vector2i] = []
	var unloaded: Array[Vector2i] = []
	cm.chunk_loaded.connect(func(c: Vector2i) -> void: loaded.append(c))
	cm.chunk_unloaded.connect(func(c: Vector2i) -> void: unloaded.append(c))
	cm.load_all_around(Vector3.ZERO)
	eq(loaded.size(), cm.loaded_count(), "one signal per chunk")
	cm.update_focus(Vector3(5000, 0, 0), 100000)
	eq(unloaded.size(), cm.total_evicted, "one unload signal per eviction")


func test_spawn_is_walkable_and_ground_picking_works() -> void:
	cm.load_all_around(Vector3.ZERO)
	var hit: Variant = cm.raycast_terrain(Vector3(0, 10, 0), Vector3(0.3, -1.0, 0.2))
	check(hit != null, "ray down hits the terrain")
	var p: Vector3 = hit
	near(p.y, cm.terrain_height(p.x, p.z), 0.01, "hit lies on the surface")
	check(cm.raycast_terrain(Vector3(0, 10, 0), Vector3(0, 1, 0), 50.0) == null, "ray into the sky misses")
	check(cm.raycast_terrain(Vector3(0, -50, 0), Vector3(0, 1, 0)) == null, "ray from underground is ignored")


func test_resource_picking_and_gathering() -> void:
	cm.load_all_around(Vector3.ZERO)
	var tree_id: String = ""
	var tree_pos: Vector3 = Vector3.ZERO
	for c: Vector2i in cm.chunks:
		var ch: Chunk = cm.get_chunk(c)
		for id: String in ch.resources:
			if ch.resources[id]["kind"] == "tree":
				tree_id = id
				tree_pos = ch.resources[id]["pos"]
				break
		if tree_id != "":
			break
	check(tree_id != "", "found a tree")
	var origin: Vector3 = tree_pos + Vector3(0, 6, 9)
	var target: Vector3 = tree_pos + Vector3(0, 2.0, 0)
	var picked: Dictionary = cm.raycast_resources(origin, target - origin, 60.0)
	check(not picked.is_empty() and picked["kind"] == "tree", "ray at the tree finds a tree")
	var hits: int = int(ItemDB.RESOURCES["tree"]["hits"])
	for i in hits:
		var r: Dictionary = cm.gather(tree_id)
		check(r["ok"], "gather %d succeeds" % i)
		eq(int(r["amount"]), int(ItemDB.RESOURCES["tree"]["per_hit"]), "amount per hit")
	eq(int(cm.depleted[tree_id]), 0, "depletion recorded for saving")
	check(cm.get_resource(tree_id).is_empty(), "exhausted tree is removed from the chunk")
	check(not cm.gather(tree_id)["ok"], "cannot gather an exhausted tree")
	check(not cm.gather("garbage")["ok"], "malformed id is rejected")
	check(not cm.gather("999:999:3")["ok"], "id in an unloaded chunk is rejected")


func test_blocks_cell_matches_resources_and_unloaded_terrain() -> void:
	cm.load_all_around(Vector3.ZERO)
	check(cm.blocks_cell(Vector2i(100000, 100000)), "unloaded terrain blocks building")
	var found_block: bool = false
	for c: Vector2i in cm.chunks:
		for id: String in cm.get_chunk(c).resources:
			var p: Vector3 = cm.get_chunk(c).resources[id]["pos"]
			if cm.blocks_cell(Vector2i(floori(p.x), floori(p.z))):
				found_block = true
				break
		if found_block:
			break
	check(found_block, "the cell under a resource is blocked")
	check(not cm.blocks_cell(Vector2i(0, 0)), "the spawn cell is free")
