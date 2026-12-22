extends TestCase
## Whole-application flow, headless: menu -> new game -> gather -> craft -> build ->
## drive -> crush -> save -> quit -> continue. Uses the real Main, WorldView, Interaction.
## Requires the native bridge. Each ore takes 480 ticks at 30 rpm.

const SAVE: String = "user://test_flow/world.json"

var app: Main = null


func before_each() -> void:
	SaveManager.delete_all(SAVE)
	SimBridge.provider = null
	app = Main.new()
	app.save_path = SAVE
	tree.root.add_child(app)


func after_each() -> void:
	SimBridge.provider = null
	if app != null:
		app.quit_to_menu()
		app.free()
		app = null
	SaveManager.delete_all(SAVE)


func _start(seed_value: int, mode: String) -> void:
	app.new_game(seed_value, mode)
	eq(app.state, Main.State.LOADING, "loading state after new game")
	app.finish_loading_blocking()
	eq(app.state, Main.State.PLAYING, "playing once the area is streamed")


## Gather through the same interaction path the mouse uses until `item` reaches `want`.
func _gather_until(item: String, want: int) -> void:
	var inter: Interaction = app.world.interaction
	for c: Vector2i in app.world.chunks.chunks.keys():
		var ch: Chunk = app.world.chunks.get_chunk(c)
		if ch == null:
			continue
		for id: String in ch.resources.keys():
			if app.session.inventory.count(item) >= want:
				return
			var def: Dictionary = ItemDB.RESOURCES[ch.resources[id]["kind"]]
			if def["item"] != item:
				continue
			while ch.resources.has(id) and app.session.inventory.count(item) < want:
				inter.hover = {"type": "resource", "id": id}
				inter._gather_cd = 0.0
				inter.primary_press()


func _press_building(cell: Vector2i) -> void:
	var inter: Interaction = app.world.interaction
	inter.hover = {"type": "building", "cell": cell, "kind": app.session.buildings[cell]["kind"]}
	inter.primary_press()


func test_full_survival_loop_with_save_and_reload() -> void:
	_start(42, GameSession.MODE_SURVIVAL)
	await frames(2)
	var s: GameSession = app.session
	var w: WorldView = app.world
	eq(s.inventory.count("wood"), 0, "start with nothing")

	# Gather (trees, rocks, ore) through the interaction code.
	_gather_until("wood", 15)
	_gather_until("stone", 9)
	_gather_until("ore", 6)
	check(s.inventory.count("wood") >= 9, "wood gathered")
	check(s.inventory.count("stone") >= 7, "stone gathered")
	check(s.inventory.count("ore") >= 6, "ore gathered")
	check(s.depleted.size() > 0, "depleted resources are tracked for saving")

	# Craft.
	for kind: String in ["crank", "shaft", "gears", "shaft", "crusher"]:
		var r: Dictionary = Crafting.craft(s, kind)
		check(r["ok"], "craft %s: %s" % [kind, r.get("reason", "")])
	eq(s.inventory.count("crusher"), 1, "crusher crafted")

	# Build an oriented straight line on the flat starting plateau.
	for i in 5:
		var kind: String = ["crank", "shaft", "gears", "shaft", "crusher"][i]
		var p: Dictionary = w.build.place(kind, Vector2i(-4 + i, 0), 0)
		check(p["ok"], "place %s: %s" % [kind, p["reason"]])
	eq(s.inventory.count("crank"), 0, "placing consumes the item")
	await frames(1)

	# Feed, drive, crush.
	var cc: Vector2i = Vector2i(0, 0)
	var ore_before: int = s.inventory.count("ore")
	for _i in 3:
		_press_building(cc)
	eq(int(s.crushers[cc]["hopper"]), 3, "three ore in the hopper")
	eq(s.inventory.count("ore"), ore_before - 3, "ore leaves the inventory")
	_press_building(Vector2i(-4, 0))
	check(w.sim.is_crank_driven(Vector2i(-4, 0)), "holding the crank drives it")
	w.sim.advance(MechSim.TICK)
	var snap: Dictionary = w.sim.snapshot_for(cc)
	check(is_equal_approx(snap["rpm"], -30.0), "signed output rpm")
	check(is_equal_approx(snap["torque"], 6.0), "output torque")
	check(is_equal_approx(snap["power"], 6.0 * PI), "output watts")
	for part in [[-4, "Main", 6.0], [-3, "Main", 6.0], [-2, "Sun", 6.0], [-2, "Ring", -3.0], [-1, "Main", -3.0], [0, "A", -3.0], [0, "B", 3.0]]:
		var model: Node3D = w.build.nodes[Vector2i(part[0], 0)]
		var pivot := model.find_child("Pivot_" + str(part[1]), true, false) as Node3D
		check(pivot != null and pivot.get_child_count() > 0 and absf(pivot.rotation_degrees.x - float(part[2])) < 0.001, "rendered pivot after one tick %s" % [part])
		if pivot != null:
			print("MOTION ", part, " observed degrees ", pivot.rotation_degrees.x)
	for _i in 3 * 480 - 1:
		w.sim.advance(MechSim.TICK)
	w.interaction.release_primary()
	check(not w.sim.is_crank_driven(Vector2i(-4, 0)), "releasing the crank stops it")
	eq(int(s.crushers[cc]["output"]), 3, "three pieces crushed")
	eq(int(s.crushers[cc]["hopper"]), 0, "hopper empty")
	_press_building(cc)
	eq(s.inventory.count("crushed_ore"), 3, "output collected into the inventory")

	# Leave a piece of work in the crusher so the native state is saved too.
	_press_building(cc)
	_press_building(Vector2i(-4, 0))
	w.sim.advance(MechSim.TICK)
	check(s.crushers[cc]["state"][1] > 0, "native partial progress")
	w.interaction.release_primary()
	w.rig.focus = Vector3(3.0, 2.0, 4.0)

	# Save, leave, continue.
	check(app.save_game(), "save succeeds")
	var expected_inv: Dictionary = s.inventory.to_dict()
	var expected_buildings: Dictionary = s.buildings.duplicate(true)
	var expected_depleted: Dictionary = s.depleted.duplicate()
	var expected_state: PackedInt64Array = s.crushers[cc]["state"].duplicate()
	var a_depleted_id: String = String(s.depleted.keys()[0])
	app.quit_to_menu()
	eq(app.state, Main.State.MENU, "back at the menu")
	check(app.world == null and app.session == null, "world and session released")
	await frames(2)

	check(app.continue_game(), "continue works")
	app.finish_loading_blocking()
	var t: GameSession = app.session
	eq(t.inventory.to_dict(), expected_inv, "inventory restored")
	eq(t.buildings, expected_buildings, "buildings restored")
	eq(t.depleted, expected_depleted, "depleted restored")
	eq(t.crushers[cc]["state"], expected_state, "native crusher state restored bit for bit")
	eq(int(t.crushers[cc]["hopper"]), 1, "hopper restored")
	check(app.world.build.nodes.has(Vector2i(-4, 0)), "machines are rebuilt in the scene")
	var chunk_of_it: Vector2i = Vector2i(int(a_depleted_id.split(":")[0]), int(a_depleted_id.split(":")[1]))
	if app.world.chunks.has_chunk(chunk_of_it) and int(t.depleted[a_depleted_id]) == 0:
		check(app.world.chunks.get_resource(a_depleted_id).is_empty(), "a harvested tree stays gone after reload")
	check(not t.dirty, "a freshly loaded game is clean")


func test_creative_builds_for_free_and_cannot_craft() -> void:
	_start(7, GameSession.MODE_CREATIVE)
	check(app.session.is_creative(), "creative mode")
	for i in 3:
		var kind: String = ["crank", "shaft", "crusher"][i]
		check(app.world.build.place(kind, Vector2i(-4 + i, 0), 0)["ok"], "free %s" % kind)
	check(not Crafting.craft(app.session, "gears")["ok"], "crafting is refused in creative")
	eq(app.session.inventory.count("wood"), 0, "inventory untouched")
	_press_building(Vector2i(-2, 0))
	eq(int(app.session.crushers[Vector2i(-2, 0)]["hopper"]), 1, "creative feeds the crusher for free")


func test_corrupt_save_is_refused_and_reported() -> void:
	_start(5, GameSession.MODE_SURVIVAL)
	check(app.save_game(), "baseline save")
	app.quit_to_menu()
	var f: FileAccess = FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string("{ definitely not a save")
	f = null
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.backup_path(SAVE)))
	app.show_menu()
	eq(app._save_info()["state"], "damaged", "menu knows the save is damaged")
	check(not app.continue_game(), "Continue refuses a damaged save")
	eq(app.state, Main.State.MENU, "still at the menu")
	check(app.world == null, "no half-loaded world")
	check(AppLog.error_count() > 0, "the failure was logged")


func test_damaged_main_with_good_backup_continues() -> void:
	_start(5, GameSession.MODE_SURVIVAL)
	app.session.inventory.add("wood", 4)
	check(app.save_game(), "first save")
	app.session.inventory.add("wood", 1)
	check(app.save_game(), "second save creates a backup")
	app.quit_to_menu()
	var f: FileAccess = FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string("garbage")
	f = null
	check(app.continue_game(), "backup is used")
	eq(app.session.inventory.count("wood"), 4, "state of the backup")


func test_pause_resume_and_state_guards() -> void:
	app.pause()
	eq(app.state, Main.State.MENU, "cannot pause from the menu")
	check(not app.save_game(), "nothing to save from the menu")
	_start(11, GameSession.MODE_SURVIVAL)
	app.pause()
	eq(app.state, Main.State.PAUSED, "paused")
	check(app.pause_menu.visible, "pause menu visible")
	app.resume()
	eq(app.state, Main.State.PLAYING, "resumed")
	check(not app.pause_menu.visible, "pause menu hidden")


func test_new_game_replaces_the_old_world_without_leaks() -> void:
	_start(1, GameSession.MODE_SURVIVAL)
	var first: WorldView = app.world
	_start(2, GameSession.MODE_CREATIVE)
	await frames(2)
	check(not is_instance_valid(first), "old world freed")
	var worlds: int = 0
	for c: Node in app.get_children():
		if c is WorldView:
			worlds += 1
	eq(worlds, 1, "exactly one world in the scene")
	eq(app.session.world_seed, 2, "new session in use")


func test_walking_streams_chunks_and_session_remembers_position() -> void:
	_start(9, GameSession.MODE_SURVIVAL)
	var w: WorldView = app.world
	var built_before: int = w.chunks.total_built
	w.rig.focus = Vector3(300.0, 0.0, 120.0)
	for _i in 120:
		w.chunks.update_focus(w.rig.stream_point())
		OS.delay_msec(4) # chunk data is computed on worker threads
	check(w.chunks.total_built > built_before, "new chunks were built on the way")
	check(w.chunks.total_evicted > 0, "old chunks were released")
	check(w.chunks.loaded_count() <= 150, "memory stays bounded (%d chunks)" % w.chunks.loaded_count())
	w.rig.write_session(app.session)
	check(app.session.focus.distance_to(Vector3(300.0, 0.0, 120.0)) < 5.0, "the session stores the camera focus")
