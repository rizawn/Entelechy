extends TestCase
## Whole-application flow, headless: menu -> new game -> gather -> craft -> build ->
## drive -> crush -> save -> quit -> continue. Uses the real Main, WorldView, Interaction.
## Requires the native bridge.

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

	# Craft (the roadmap is tested on its own: open the gear stage here).
	Quests.grant_legacy(s)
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
	eq(int(s.crushers[cc]["in"].get("ore", 0)), 3, "three ore in the hopper")
	eq(s.inventory.count("ore"), ore_before - 3, "ore leaves the inventory")
	_press_building(Vector2i(-4, 0))
	check(w.sim.is_crank_driven(Vector2i(-4, 0)), "holding the crank drives it")
	for _i in 240:
		w.sim.advance(MechSim.TICK)
	near(w.sim.rpm_of(cc), -0.5 * w.sim.rpm_of(Vector2i(-4, 0)), 0.05, "gears halve and reverse")
	for part in [[-4, "Main", -4, 1.0], [-3, "Main", -3, 1.0], [-2, "Ring", -2, 1.0], [-1, "Main", -1, 1.0], [0, "A", 0, 1.0], [0, "B", 0, -1.0]]:
		var pivot := w.build.nodes[Vector2i(part[0], 0)].find_child("Pivot_" + str(part[1]), true, false) as Node3D
		near(angle_difference(pivot.rotation.x, w.sim.angle_of(Vector2i(part[2], 0)) * part[3]), 0.0, 0.001, "the model shows the simulated angle %s" % [part])
	var guard: int = 0
	while int(s.crushers[cc]["out"].get("crushed_ore", 0)) < 3 and guard < 6000:
		w.sim.advance(MechSim.TICK)
		guard += 1
	w.interaction.release_primary()
	check(not w.sim.is_crank_driven(Vector2i(-4, 0)), "releasing the crank stops it")
	eq(int(s.crushers[cc]["out"].get("crushed_ore", 0)), 3, "three pieces crushed")
	eq(int(s.crushers[cc]["in"].get("ore", 0)), 0, "hopper empty")
	_press_building(cc)
	eq(s.inventory.count("crushed_ore"), 3, "output collected into the inventory")

	# Leave a piece of work in the crusher so the native state is saved too.
	_press_building(cc)
	_press_building(Vector2i(-4, 0))
	for _i in 60:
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
	eq(int(t.crushers[cc]["in"].get("ore", 0)), 1, "hopper restored")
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
	eq(int(app.session.crushers[Vector2i(-2, 0)]["in"].get("ore", 0)), 1, "creative feeds the crusher for free")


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


func test_closing_the_window_asks_before_losing_play() -> void:
	_start(5, GameSession.MODE_SURVIVAL)
	check(app.session.dirty, "a new world is unsaved")
	check(not app.request_close(), "the first close stops")
	eq(app.state, Main.State.PAUSED, "at the pause menu")
	eq(app.pause_menu.exit_text(), PauseMenu.ARMED_TEXT, "which says why")
	check(app.save_game(true), "saving from there")
	check(not app.pause_menu.exit_armed(), "disarms it")


func test_reach_limits_building_and_crates() -> void:
	_start(5, GameSession.MODE_CREATIVE)
	var inter: Interaction = app.world.interaction
	inter.set_process(false)
	app.world.rig.focus = Vector3(-60, 0, -60)
	inter.select_build("shaft")
	inter.pick(Vector3(0.5, 20, 0.5), Vector3.DOWN)
	check(inter.prompt.contains("Too far"), inter.prompt)
	inter.primary_press()
	eq(app.session.buildings.size(), 0, "nothing is built out of reach")
	inter.cancel_build()
	check(app.world.build.place("crate", Vector2i(0, 0), 0)["ok"], "a crate")
	app.hud.open_crate(Vector2i(0, 0))
	app.hud.close_panels()
	app.hud.toggle_crafting()
	eq(app.hud.inventory_panel().crate, null, "a closed crate does not come back from afar")


func test_player_can_leave_a_machine_placed_on_them() -> void:
	_start(5, GameSession.MODE_CREATIVE)
	var rig: CameraRig = app.world.rig
	rig.first_person = true
	var y: float = app.world.gen.height(0.5, 0.5)
	rig.fp_pos = Vector3(0.5, y, 0.5)
	check(app.world.build.place("shaft", Vector2i(0, 0), 0)["ok"], "machine at the feet")
	check(not rig.is_blocked_at(Vector3(0.6, 0, 0.5)), "can move inside it")
	rig.fp_pos = Vector3(2.5, y, 0.5)
	check(rig.is_blocked_at(Vector3(1.1, 0, 0.5)), "but not walk into it")


func test_gearbox_never_shifts_under_a_turning_input() -> void:
	_start(5, GameSession.MODE_CREATIVE)
	var w: WorldView = app.world
	for i in 3:
		check(w.build.place(["crank", "gearbox", "load"][i], Vector2i(-4 + i, 0), 0)["ok"], "line")
	w.build.configure(Vector2i(-3, 0), "gear", 5)
	w.sim.set_crank_driven(Vector2i(-4, 0), true)
	while absf(float(w.sim.readings(Vector2i(-3, 0))["rpm_in"])) < 10.0:
		w.sim.advance(MechSim.TICK)
	var r: Dictionary = w.sim.readings(Vector2i(-3, 0))
	check(absf(r["rpm"]) < 5.7 and absf(r["rpm_in"]) >= 10.0, "slow out, fast in: %s" % r)
	w.interaction.use.operate(Vector2i(-3, 0), "gearbox")
	eq(int(app.session.buildings[Vector2i(-3, 0)]["gear"]), 5, "refused")


func test_worlds_never_share_a_file() -> void:
	_start(5, GameSession.MODE_SURVIVAL) # the single save of older versions
	check(app.save_game(), "old world saved")
	var old: String = FileAccess.get_sha256(SAVE)
	app.quit_to_menu()
	for i in 2:
		app.new_game(6 + i, GameSession.MODE_CREATIVE, "Con: my/../Mill")
		app.finish_loading_blocking()
		check(app.save_game(), "new world saved")
		app.quit_to_menu()
	var all: Array[Dictionary] = SaveManager.worlds(SAVE.get_base_dir())
	eq(all.size(), 3, "three worlds")
	eq(FileAccess.get_sha256(SAVE), old, "the first one was not touched")
	var mine: Array = all.filter(func(w: Dictionary) -> bool: return w["name"] == "Con: my/../Mill")
	eq(mine.size(), 2, "same name, two files")
	for w: Dictionary in mine:
		eq(String(w["path"]).get_base_dir(), SAVE.get_base_dir(), "a name cannot lead out of the folder")
	check(SaveManager.rename_world(mine[0]["path"], "Mill two")["ok"], "renamed")
	eq(SaveManager.load_game(mine[0]["path"])["session"].world_name, "Mill two", "with the new name")
	app.play_world(mine[1]["path"])
	app.finish_loading_blocking()
	eq(app.session.world_seed, mine[1]["seed"], "the chosen world opens")
	app.quit_to_menu()
	app.menu.show_worlds()
	eq(app.menu.worlds._rows.get_child_count(), 3, "all are listed")
	for w: Dictionary in mine:
		SaveManager.delete_all(w["path"])


func test_map_markers_waypoint_and_mouse() -> void:
	_start(5, GameSession.MODE_SURVIVAL)
	var map: WorldMap = app.map
	map.toggle()
	check(map.visible and not app.world.rig.input_enabled and not app.world.interaction.enabled, "the map takes the mouse")
	map.centre = Vector2(500, -300)
	near(map.to_world(map.to_screen(Vector2(20, 30))).distance_to(Vector2(20, 30)), 0.0, 0.01, "screen and world agree")
	check(map.add_marker(Vector2(120, 40)) and map.add_marker(Vector2(-50, 10)) and map.add_marker(Vector2(5, 5)), "three markers")
	map.set_waypoint(2)
	map.remove_marker(0)
	eq(app.session.waypoint, 1, "the waypoint follows its marker")
	eq(map.marker_at(map.to_screen(Vector2(5, 5))), 1, "found under the pointer")
	check(app.save_game(), "saved")
	var t: GameSession = SaveManager.load_game(SAVE)["session"]
	eq([t.markers, t.waypoint], [app.session.markers, 1], "markers are kept")
	map.toggle()
	check(app.world.rig.input_enabled, "closing gives the mouse back")
	var g: WorldGen = app.world.gen
	var img: Image = WorldMap.paint(g, Vector3i(0, 0, 4))
	var river: Vector2 = Vector2.INF
	for x in range(60, 500):
		if g.flow(x, 100.0) != Vector2.ZERO:
			river = Vector2(x, 100.0)
	if river != Vector2.INF:
		var c: Color = img.get_pixel(int(river.x / 8.0), int(river.y / 8.0))
		check(c.b > c.r, "rivers are blue on the map (%s)" % c)


func test_the_map_rests_the_world_and_finds_deposits_on_a_thread() -> void:
	_start(5, GameSession.MODE_SURVIVAL)
	var map: WorldMap = app.map
	map.toggle()
	check(tree.root.disable_3d, "nothing is drawn behind the map")
	var chunk: Vector2i = Vector2i.MAX
	for x in 60: # one with a patch that is no part of a field
		if not WorldMap.deposits_of(app.world.gen, Vector2i(x, 3)).is_empty():
			chunk = Vector2i(x, 3)
			break
	if chunk != Vector2i.MAX:
		eq(WorldMap.deposits_of(app.world.gen.untouched(), chunk), WorldMap.deposits_of(app.world.gen, chunk), "the thread's copy of the land has the same deposits")
	map.toggle()
	check(not tree.root.disable_3d, "and it is drawn again after it")


func test_the_factory_list_stays_and_its_words_change() -> void:
	_start(5, GameSession.MODE_CREATIVE)
	var s: GameSession = app.session
	var cell: Vector2i = Vector2i(3, 3)
	s.buildings[cell] = {"kind": "crusher", "rot": 0}
	app.world.build._spawn(cell)
	s.crusher_entry(cell)["in"] = {}
	app.hud.open_tab("Factory")
	var tab: FactoryTab = app.hud.inventory_panel().pages["Factory"]
	var words: Label = tab._grid.get_child(3)
	var before: String = words.text
	s.crusher_entry(cell)["in"] = {"ore": 50}
	tab.refresh()
	check(tab._grid.get_child(3) == words and words.text != before, "the same label, other words: %s, %s" % [before, words.text])
	app.world.build.remove(cell)
	tab.refresh()
	eq(tab._grid.visible, false, "nothing left to list")


func test_the_stage_is_right_after_every_goal() -> void:
	var s: GameSession = GameSession.create_new(1, GameSession.MODE_SURVIVAL)
	for t in 3:
		eq(Quests.tier(s), t + 1, "stage %d" % (t + 1))
		for g: Array in Quests.TIERS[t]["goals"]:
			eq(Quests.tier(s), t + 1, "still stage %d" % (t + 1))
			s.goals[Quests.goal_key(t + 1, g[0])] = true
	eq(Quests.tier(GameSession.create_new(1, GameSession.MODE_SURVIVAL)), 1, "another world has its own stage")
