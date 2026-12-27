extends TestCase
## The presentation layer added in 0.2: graphics presets, hands, sound events, scenery, and the
## promise that worlds saved by older versions keep their terrain.

const SAVE: String = "user://test_view/world.json"

var app: Main = null


func after_each() -> void:
	Settings.reset_defaults()
	if app != null:
		app.quit_to_menu()
		app.free()
		app = null
		SaveManager.delete_all(SAVE)


func _start_first_person() -> WorldView:
	app = Main.new()
	app.save_path = SAVE
	tree.root.add_child(app)
	app.new_game(42, GameSession.MODE_CREATIVE)
	app.finish_loading_blocking()
	app.world.rig.toggle_mode()
	for _i in 40:
		app.world.rig.update_rig(0.05, Vector2.ZERO)
	app.world.interaction.set_process(false) # tests set the hover themselves
	app.world.rig.set_process(false)
	return app.world


func test_presets_fill_every_value_and_custom_keeps_them() -> void:
	for i: int in [0, 1, 2, 3, Settings.LAPTOP]:
		Settings.apply_preset(i)
		for key: String in Settings.PRESETS:
			check(is_equal_approx(float(Settings.value(key)), float(Settings.PRESETS[key][mini(i, 4)])), "%s in preset %d" % [key, i])
	eq(Settings.fps_limit, Settings.LAPTOP_FPS, "a laptop does not draw more frames than it needs")
	Settings.reset_defaults()
	Settings.fit_card(RenderingDevice.DEVICE_TYPE_DISCRETE_GPU)
	eq(Settings.preset, 2, "a graphics card begins with High")
	Settings.fit_card(RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU)
	eq(Settings.preset, Settings.LAPTOP, "graphics inside the processor begin with Laptop")
	Settings.fps_limit = 0
	Settings.shadow_distance = 77.0
	Settings.apply_preset(Settings.CUSTOM)
	near(Settings.shadow_distance, 77.0, 0.001, "custom leaves values alone")


func test_old_saves_keep_the_old_terrain() -> void:
	var p: Dictionary = GameSession.create_new(7, GameSession.MODE_SURVIVAL).to_payload()
	eq(int(p["world_version"]), WorldGen.VERSION, "new worlds record the current recipe")
	p.erase("world_version")
	var old: GameSession = GameSession.from_payload(p)["session"]
	eq(old.world_version, 1, "a save without the field is a version 1 world")
	eq(int(old.to_payload()["world_version"]), 1, "saving again does not upgrade it")
	var g1: WorldGen = WorldGen.new(7, 1)
	var g2: WorldGen = WorldGen.new(7, 2)
	var highest_old: float = 0.0
	var differs: bool = false
	for i in 400:
		var x: float = (i % 20) * 90.0 - 900.0
		var z: float = (i / 20) * 90.0 - 900.0
		highest_old = maxf(highest_old, g1.height(x, z))
		differs = differs or absf(g1.height(x, z) - g2.height(x, z)) > 5.0
	check(highest_old < 30.0 and differs, "version 1 has no mountains (max %.1f)" % highest_old)


func test_hands_play_accepted_actions_only() -> void:
	var w: WorldView = _start_first_person()
	var heard: Array[String] = []
	w.hands.impact.connect(func(a: String, _p: Vector3) -> void: heard.append(a))
	app.session.hotbar[0] = "stone_axe"
	w.interaction.select_slot(0)
	w.interaction.hover = {"type": "resource", "id": "0:0:99999", "kind": "tree"}
	w.interaction.primary_press()
	eq(w.hands.action, "", "a rejected click does not swing")
	var id: String = ""
	for c: Vector2i in w.chunks.chunks:
		for r: String in w.chunks.get_chunk(c).resources:
			if w.chunks.get_resource(r)["kind"] == "tree":
				id = r
	w.interaction.hover = {"type": "resource", "id": id, "kind": "tree"}
	w.interaction.primary_press()
	eq(w.hands.action, "tree", "a gathered tree swings the axe")
	eq(w.hands.tool, "stone_axe", "with the selected axe in hand")
	w.interaction.hover = {"type": "resource", "id": id, "kind": "tree"}
	w.interaction.primary_press() # still cooling down
	for _i in 30:
		w.hands._process(0.03)
	eq(heard, ["tree"] as Array[String], "one accepted click, one contact")
	eq(w.hands.action, "", "the swing ends")


func test_hand_rides_on_the_crank_grip() -> void:
	var w: WorldView = _start_first_person()
	var cell: Vector2i = Vector2i.ZERO
	for x in range(-12, 12):
		if w.build.check_place("crank", Vector2i(x, -4), 0)["ok"]:
			cell = Vector2i(x, -4)
			break
	check(w.build.place("crank", cell, 0)["ok"], "crank placed")
	w.rig.fp_pos = w.build.model_position(cell) + Vector3(0.0, 0.0, 2.4)
	w.interaction.hover = {"type": "building", "cell": cell, "kind": "crank"}
	w.interaction.primary_press()
	check(w.rig.work_spot != null, "the player steps up to the crank")
	for i in 60:
		w.rig.update_rig(0.03, Vector2.ZERO)
		w.sim.advance(MechSim.TICK)
		w.hands._process(0.03)
	var pivot: Node3D = w.build.nodes[cell].find_child("Pivot_Main", true, false)
	var grip: Vector3 = pivot.global_transform * BuildingDB.CRANK_GRIP
	var hand: Vector3 = (w.hands._hands[0]["root"] as Node3D).global_transform * Viewmodel.GRIP
	check(hand.distance_to(grip) < 0.01, "fist is on the grip (%.3f m off)" % hand.distance_to(grip))
	w.interaction.release_primary()
	eq(w.rig.work_spot, null, "letting go frees the player")


func test_machines_are_heard_only_while_they_turn() -> void:
	var w: WorldView = _start_first_person()
	w.sound._machines()
	eq(w.sound._voices.size(), 0, "silence without machines")
	var at: Vector3 = w.rig.camera.global_position
	var rail: Vector2i = Vector2i(floori(at.x) + 3, floori(at.z))
	w.session.buildings[rail] = {"kind": "rail", "rot": 0}
	w.sim.plant.trains.refresh()
	var t: Dictionary = w.sim.plant.trains.put("ore_wagon", rail)
	w.sound._machines()
	eq(w.sound._voices.size(), 0, "a wagon that stands is silent")
	t["v"] = 1.0
	w.sound._machines()
	eq(w.sound._voices.keys(), [t["cars"][0]["id"]], "and heard while it rolls")
	var before: int = w.sound.get_child_count()
	w.sim.switched.emit(rail)
	eq(w.sound.get_child_count(), before + 1, "a contactor clacks")


func test_grass_keeps_out_of_machines() -> void:
	check(GroundCover._blocked({Vector2i(3, 4): true}, 3.5, 4.5), "inside a machine cell")
	check(not GroundCover._blocked({Vector2i(3, 4): true}, 6.5, 4.5), "two cells away")


func test_far_view_grows_with_altitude_and_stays_bounded() -> void:
	var last: int = 0
	for alt: float in [1.7, 500.0, 5000.0, CameraRig.DIST_MAX, 1.0e9]:
		var n: int = FarTerrain.level_count(alt)
		check(n >= last and n <= FarTerrain.MAX_LEVELS, "levels at %.0f m: %d" % [alt, n])
		last = n


func test_trees_stop_the_walker_until_they_are_felled() -> void:
	var w: WorldView = _start_first_person()
	var id: String = ""
	for c: Vector2i in w.chunks.chunks:
		for r: String in w.chunks.get_chunk(c).resources:
			if id == "" and w.chunks.get_resource(r)["kind"] == "tree":
				id = r
	var at: Vector3 = w.chunks.get_resource(id)["pos"]
	w.rig.fp_pos = at + Vector3(2, 0, 0)
	w.rig.fp_pos.y = w.gen.height(at.x + 2.0, at.z)
	check(w.rig.is_blocked_at(at + Vector3(0.1, 0, 0)), "the trunk is solid")
	for _i in 40:
		if not w.chunks.get_resource(id).is_empty():
			w.chunks.gather(id)
	check(not w.rig.is_blocked_at(at + Vector3(0.1, 0, 0)), "nothing is left in the way")


func test_a_swimmer_swims_on_after_loading() -> void:
	var w: WorldView = _start_first_person()
	var deep: Vector3 = Vector3.INF
	for z in range(-300, 300, 4):
		for x in range(-300, 300, 4):
			if w.gen.height(x, z) < w.gen.water_level() - 2.0 and Vector3(x, 0, z).length() < deep.length():
				deep = Vector3(x, w.gen.height(x, z), z)
	w.rig.fp_pos = deep
	w.rig.focus = deep
	for _i in 300: # still water lifts slowly
		w.rig.update_rig(0.05, Vector2.ZERO)
	check(w.rig.swimming and not w.rig.is_under_water(), "it floats")
	check(app.save_game(), "saved in the water")
	app.show_menu()
	check(app.continue_game(), "loaded")
	app.finish_loading_blocking()
	app.world.rig.update_rig(0.05, Vector2.ZERO)
	check(app.world.rig.swimming and not app.world.rig.is_under_water(), "and still floats, eyes over the water")


func test_a_lip_shows_only_where_a_belt_docks() -> void:
	var w: WorldView = _start_first_person()
	for c: Vector2i in w.chunks.chunks:
		w.chunks.get_chunk(c).resources.clear()
	var lips: Callable = func() -> int: return w.plant_views.get_children().filter(func(n: Node) -> bool:
		return n is MeshInstance3D and not n.is_queued_for_deletion() and (n as MeshInstance3D).mesh == BuildManager.models.fitting("fit_lip")).size()
	check(w.build.place("crusher", Vector2i(0, 4), 0)["ok"], "a crusher alone")
	eq(lips.call(), 0, "has nothing sticking out")
	check(w.build.place("conveyor", Vector2i(1, 4), 0)["ok"], "a belt at its output")
	eq(lips.call(), 1, "is met by a lip")
	w.build.remove(Vector2i(1, 4))
	eq(lips.call(), 0, "which goes with the belt")
