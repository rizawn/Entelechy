extends TestCase
## Placement rules, removal refunds.

var cm: ChunkManager = null
var bm: BuildManager = null
var session: GameSession = null


func before_each() -> void:
	session = GameSession.create_new(42, GameSession.MODE_SURVIVAL)
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(WorldGen.new(42), session.depleted, 2)
	cm.load_all_around(Vector3.ZERO)
	bm = BuildManager.new()
	tree.root.add_child(bm)
	bm.setup(session, cm)


func after_each() -> void:
	if bm != null:
		bm.free()
	if cm != null:
		cm.free()
	bm = null
	cm = null


static func _b(kind: String, rot: int = 0) -> Dictionary:
	return {"kind": kind, "rot": rot}


static func _line(kinds: Array, rot: int = 0, origin: Vector2i = Vector2i.ZERO) -> Dictionary:
	var out: Dictionary = {}
	var step: Vector2i = BuildingDB.dir_of(rot)
	for i in kinds.size():
		out[origin + step * i] = _b(kinds[i], rot)
	return out


# ------------------------------------------------------------------ placement

func test_creative_places_anywhere_valid_and_free() -> void:
	session.mode = GameSession.MODE_CREATIVE
	var r: Dictionary = bm.place("crank", Vector2i(0, 0), 0)
	check(r["ok"], "creative place without items")
	eq(session.inventory.count("crank"), 0, "nothing is consumed in creative")
	check(session.buildings.has(Vector2i(0, 0)), "recorded in the session")
	check(bm.nodes.has(Vector2i(0, 0)), "model spawned")
	check(session.dirty, "session marked dirty")


func test_survival_needs_and_consumes_items() -> void:
	var denied: Dictionary = bm.place("shaft", Vector2i(0, 0), 0)
	check(not denied["ok"], "no item, no machine")
	check(session.buildings.is_empty(), "nothing placed")
	session.inventory.add("shaft", 2)
	check(bm.place("shaft", Vector2i(0, 0), 0)["ok"], "place with an item")
	eq(session.inventory.count("shaft"), 1, "one consumed")


func test_placement_rules() -> void:
	session.mode = GameSession.MODE_CREATIVE
	check(not bm.check_place("nonsense", Vector2i(0, 0), 0)["ok"], "unknown kind")
	check(not bm.check_place("shaft", Vector2i(0, 0), 4)["ok"], "rotation too high")
	check(not bm.check_place("shaft", Vector2i(0, 0), -1)["ok"], "rotation negative")
	check(not bm.check_place("shaft", Vector2i(900000, 900000), 0)["ok"], "unloaded chunk")
	for kind: String in ["shaft", "wall"]:
		check(String(bm.check_place(kind, Vector2i(GameSession.COORD_LIMIT, 0), 0)["reason"]).contains("Too far"), "%s beyond what a save can hold" % kind)
	check(bm.place("shaft", Vector2i(0, 0), 0)["ok"], "first one fits")
	check(not bm.check_place("shaft", Vector2i(0, 0), 0)["ok"], "occupied cell")
	check(bm.check_place("shaft", Vector2i(1, 0), 0)["ok"], "level neighbour is fine")


func test_placement_blocked_by_resources_and_slopes() -> void:
	session.mode = GameSession.MODE_CREATIVE
	var blocked: Variant = null
	var steep: Variant = null
	for c: Vector2i in cm.chunks:
		for id: String in cm.get_chunk(c).resources:
			var p: Vector3 = cm.get_chunk(c).resources[id]["pos"]
			var cell: Vector2i = Vector2i(floori(p.x), floori(p.z))
			if cm.blocks_cell(cell) and blocked == null:
				blocked = cell
	var cell_c: Vector2i = Vector2i.ZERO
	for x in range(-60, 61, 3):
		for z in range(-60, 61, 3):
			cell_c = Vector2i(x, z)
			if steep == null and cm.has_chunk(WorldGen.chunk_of(Vector3(x + 0.5, 0, z + 0.5))) \
					and cm.gen.cell_relief(cell_c) > BuildParts.MAX_RELIEF:
				steep = cell_c
	check(blocked != null, "found a resource-blocked cell")
	if blocked != null:
		var r: Dictionary = bm.check_place("shaft", blocked, 0)
		check(not r["ok"], "cannot build on a resource")
	check(steep != null, "found a steep cell in the loaded area")
	if steep != null:
		check(not bm.check_place("shaft", steep, 0)["ok"], "cannot build on a slope")


func test_building_limit() -> void:
	session.mode = GameSession.MODE_CREATIVE
	for i in BuildingDB.MAX_BUILDINGS:
		session.buildings[Vector2i(1000 + i, 1000)] = _b("shaft")
	check(not bm.check_place("shaft", Vector2i(0, 0), 0)["ok"], "limit blocks placing")


func test_removal_refunds_in_survival() -> void:
	session.inventory.add("crusher", 1)
	check(bm.place("crusher", Vector2i(2, 2), 0)["ok"], "placed")
	var e: Dictionary = session.crusher_entry(Vector2i(2, 2))
	e["in"] = {"ore": 5}
	e["out"] = {"crushed_ore": 3}
	check(bm.remove(Vector2i(2, 2))["ok"], "removed")
	eq(session.inventory.count("crusher"), 1, "machine returned")
	eq(session.inventory.count("ore"), 5, "hopper ore returned")
	eq(session.inventory.count("crushed_ore"), 3, "output returned")
	check(not session.crushers.has(Vector2i(2, 2)), "crusher state dropped")
	check(not bm.remove(Vector2i(2, 2))["ok"], "second removal fails")


func test_removal_in_creative_gives_nothing() -> void:
	session.mode = GameSession.MODE_CREATIVE
	bm.place("shaft", Vector2i(0, 0), 1)
	bm.remove(Vector2i(0, 0))
	eq(session.inventory.count("shaft"), 0, "no refund in creative")


func test_raycast_buildings_and_rotation_node() -> void:
	session.mode = GameSession.MODE_CREATIVE
	bm.place("shaft", Vector2i(0, 0), 1)
	var y: float = cm.gen.cell_height(Vector2i(0, 0))
	var hit: Dictionary = bm.raycast_buildings(Vector3(0.5, y + 5.0, 0.5), Vector3.DOWN)
	check(not hit.is_empty() and hit["cell"] == Vector2i(0, 0), "ray from above hits the machine")
	var miss: Dictionary = bm.raycast_buildings(Vector3(5.5, y + 5.0, 5.5), Vector3.DOWN)
	check(miss.is_empty(), "ray elsewhere misses")
	near(bm.nodes[Vector2i(0, 0)].rotation.y, -PI * 0.5, 0.0001, "rot 1 turns the model towards +Z")


## The inspector reads a machine in the very frame it is placed, before the network is rebuilt.
func test_inspect_before_rebuild() -> void:
	session.mode = GameSession.MODE_CREATIVE
	var sim: MechSim = MechSim.new()
	sim.setup(session, bm)
	bm.place("shaft", Vector2i(0, 0), 0)
	sim.advance(1.0 / 60.0)
	bm.place("shaft", Vector2i(1, 0), 0)
	eq(sim.fault_of(Vector2i(1, 0)), "", "no fault before the rebuild")
	eq(Inspector.describe(session, sim, Vector2i(1, 0))["title"], "Shaft", "described")
	bm.remove(Vector2i(0, 0))
	eq(sim.diagnose(Vector2i(1, 0)).left(13), "NOT CONNECTED", "asked right after its neighbour is gone")
	sim.free()


func test_preview_ghost_lifecycle() -> void:
	bm.show_preview("crank", Vector2i(0, 0), 0, true)
	check(bm.has_preview(), "preview shown")
	bm.show_preview("crank", Vector2i(1, 0), 2, false)
	bm.hide_preview()
	await frames(1)
	check(not bm.has_preview(), "preview removed")


func test_building_nodes_follow_chunk_loading() -> void:
	session.mode = GameSession.MODE_CREATIVE
	bm.place("shaft", Vector2i(0, 0), 0)
	check(bm.nodes[Vector2i(0, 0)].visible, "visible while its chunk is loaded")
	cm.update_focus(Vector3(5000, 0, 5000), 100000)
	check(not bm.nodes[Vector2i(0, 0)].visible, "hidden when its chunk is evicted")
	cm.update_focus(Vector3.ZERO, 100000)
	check(bm.nodes[Vector2i(0, 0)].visible, "visible again after it streams back")
	eq(session.buildings.size(), 1, "the saved building never left the session")
