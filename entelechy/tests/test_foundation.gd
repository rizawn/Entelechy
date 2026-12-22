extends TestCase
## Input map, settings, logging, inventory, items, crafting, visuals loader, native adapter.

const TMP_SETTINGS: String = "user://test_settings.cfg"


func after_each() -> void:
	Settings.reset_defaults()
	if FileAccess.file_exists(TMP_SETTINGS):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP_SETTINGS))


func test_input_actions_registered() -> void:
	check(InputSetup.is_registered(), "all actions registered")
	for entry: Array in InputSetup.BINDINGS:
		check(InputMap.has_action(entry[0]), "action %s exists" % entry[0])
		check(not InputMap.action_get_events(entry[0]).is_empty(), "action %s has an event" % entry[0])
	check(InputMap.has_action("hotbar_5"), "five hotbar slots")
	check(InputSetup.controls_list().size() > 10, "controls reference is populated")


func test_settings_defaults_and_roundtrip() -> void:
	Settings.reset_defaults()
	eq(Settings.render_distance, 4, "default render distance")
	Settings.render_distance = 6
	Settings.mouse_sensitivity = 1.75
	Settings.fov = 85.0
	Settings.show_fps = true
	check(Settings.save_to(TMP_SETTINGS), "save ok")
	Settings.reset_defaults()
	check(Settings.load_from(TMP_SETTINGS), "load ok")
	eq(Settings.render_distance, 6, "render distance restored")
	near(Settings.mouse_sensitivity, 1.75, 0.0001, "sensitivity restored")
	near(Settings.fov, 85.0, 0.0001, "fov restored")
	eq(Settings.show_fps, true, "show_fps restored")


func test_settings_clamps_and_survives_garbage() -> void:
	var f: FileAccess = FileAccess.open(TMP_SETTINGS, FileAccess.WRITE)
	f.store_string("[game]\nrender_distance=999\n[input]\nmouse_sensitivity=-5.0\n[video]\nfov=\"wide\"\nfullscreen=7\n")
	f.close()
	check(Settings.load_from(TMP_SETTINGS), "partially valid file loads")
	eq(Settings.render_distance, Settings.RENDER_DISTANCE_MAX, "render distance clamped")
	near(Settings.mouse_sensitivity, Settings.SENSITIVITY_MIN, 0.0001, "sensitivity clamped")
	near(Settings.fov, 70.0, 0.0001, "wrong-typed fov falls back to default")
	eq(Settings.fullscreen, false, "wrong-typed fullscreen falls back to default")
	var g: FileAccess = FileAccess.open(TMP_SETTINGS, FileAccess.WRITE)
	g.store_buffer(PackedByteArray([0, 1, 2, 255, 254, 123, 123, 91, 0]))
	g.close()
	Settings.load_from(TMP_SETTINGS)
	eq(Settings.render_distance, 4, "defaults after garbage")
	near(Settings.fov, 70.0, 0.0001, "fov default after garbage")
	check(not Settings.load_from("user://does_not_exist.cfg"), "missing file is fine")


func test_logger_ring_and_counters() -> void:
	AppLog.reset_counters()
	AppLog.info("test", "hello")
	AppLog.warn("test", "careful")
	AppLog.error("test", "broken")
	eq(AppLog.warn_count(), 1, "warn counted")
	eq(AppLog.error_count(), 1, "error counted")
	var recent: Array[String] = AppLog.recent(3)
	eq(recent.size(), 3, "three recent lines")
	check(recent[2].contains("broken"), "newest line last")
	AppLog.reset_counters()
	eq(AppLog.error_count(), 0, "counters reset")


func test_inventory_rules() -> void:
	var inv: Inventory = Inventory.new()
	eq(inv.add("wood", 5), 5, "add stores amount")
	eq(inv.add("nonsense", 1), 0, "unknown item rejected")
	eq(inv.add("wood", -3), 0, "negative add rejected")
	check(not inv.remove("wood", 6), "cannot remove more than owned")
	eq(inv.count("wood"), 5, "failed remove changes nothing")
	check(inv.remove("wood", 5), "remove exact amount")
	check(not inv.counts.has("wood"), "zero entries are erased")
	inv.add("wood", 2)
	check(not inv.spend({"wood": 2, "stone": 1}), "spend is all-or-nothing")
	eq(inv.count("wood"), 2, "nothing was taken")
	eq(inv.add("stone", ItemDB.MAX_STACK + 50), ItemDB.MAX_STACK, "stack cap")
	eq(Inventory.validate({"wood": 3}), "", "valid inventory")
	check(Inventory.validate({"wood": -1}) != "", "negative count invalid")
	check(Inventory.validate({"bogus": 1}) != "", "unknown id invalid")
	check(Inventory.validate({"wood": 1.5}) != "", "fractional count invalid")
	check(Inventory.validate([1, 2]) != "", "non-object invalid")


func test_item_and_recipe_consistency() -> void:
	for kind: String in BuildingDB.KINDS:
		check(ItemDB.is_item(kind), "%s is an item" % kind)
		check(ItemDB.RECIPES.has(kind), "%s has a recipe" % kind)
	for kind: String in ItemDB.RECIPES:
		for id: String in ItemDB.RECIPES[kind]["cost"]:
			check(ItemDB.is_item(id), "recipe %s uses real item %s" % [kind, id])
	for res: String in ItemDB.RESOURCES:
		var item: String = ItemDB.RESOURCES[res]["item"]
		check(item == "" or ItemDB.is_item(item), "resource %s yields a real item" % res)
	eq(BuildingDB.HOTBAR.size(), 5, "hotbar has five slots")


func test_crafting_survival_and_creative() -> void:
	var s: GameSession = GameSession.create_new(1, GameSession.MODE_SURVIVAL)
	var r: Dictionary = Crafting.craft(s, "crank")
	check(not r["ok"], "cannot craft without materials")
	s.inventory.add("wood", 10)
	s.inventory.add("stone", 3)
	r = Crafting.craft(s, "crank")
	check(r["ok"], "craft crank with materials")
	eq(s.inventory.count("crank"), 1, "crank produced")
	eq(s.inventory.count("wood"), 7, "3 wood spent")
	eq(s.inventory.count("stone"), 2, "1 stone spent")
	check(not Crafting.craft(s, "crusher")["ok"], "crusher needs ore")
	check(not Crafting.craft(s, "teapot")["ok"], "unknown recipe rejected")
	var c: GameSession = GameSession.create_new(1, GameSession.MODE_CREATIVE)
	check(not Crafting.craft(c, "crank")["ok"], "creative needs no crafting")
	eq(c.inventory.total_items(), 0, "creative inventory untouched")


func test_machine_loader_falls_back_to_placeholder() -> void:
	MachineLoader.reset()
	for kind: String in BuildingDB.KINDS:
		var m: Node3D = MachineLoader.make(kind)
		check(m != null and m is Node3D, "%s model created" % kind)
		check(m.get_child_count() > 0, "%s model has geometry" % kind)
		MachineLoader.animate(m, 1.0)
		m.free()
	var unknown: Node3D = MachineLoader.make("not_a_machine")
	check(unknown != null, "unknown kind still yields a node")
	unknown.free()
	MachineLoader.animate(null, 1.0)
	check(MachineLoader.source_name() != "", "provider is named")


func test_machine_animation_follows_angle() -> void:
	MachineLoader.reset(true)
	var m: Node3D = MachineLoader.make("gears")
	MachineLoader.animate(m, 0.5)
	var rotor: Node3D = m.find_child("Rotor", true, false)
	var input: Node3D = m.find_child("Input", true, false)
	check(rotor != null and input != null, "gears expose rotor and input")
	near(rotor.rotation.x, 0.5, 0.0001, "output follows angle")
	near(input.rotation.x, -1.0, 0.0001, "input turns -2x")
	m.free()
	MachineLoader.reset()


func test_sim_bridge_absent_means_no_simulation() -> void:
	SimBridge.provider = null
	if SimBridge.available():
		return # a real native bridge is loaded: nothing to assert about absence
	eq(SimBridge.sample(2, 0, 1.0, true).size(), 0, "no data without the native bridge")
	eq(SimBridge.crusher_step(PackedInt64Array([0, 0, 0, 0]), 60.0, 1).size(), 0, "no crusher without native")
	eq(SimBridge.crush_full(), 0, "no crush_full without native")
	eq(SimBridge.source_name(), "unavailable", "source name says unavailable")


func test_sim_bridge_validates_provider_output() -> void:
	var bad: BadProvider = BadProvider.new()
	SimBridge.provider = bad
	eq(SimBridge.sample(1, 0, 0.0, true).size(), 0, "wrong-size sample is dropped")
	eq(SimBridge.crusher_step(PackedInt64Array([0, 0, 0, 0]), 1.0, 1).size(), 0, "wrong-size state is dropped")
	eq(SimBridge.crush_full(), 0, "non-positive crush_full is dropped")
	SimBridge.provider = MockBridge.new()
	eq(SimBridge.sample(1, 0, 0.0, true).size(), 3, "valid provider passes through")


func test_ui_controls_construct() -> void:
	var nodes: Array[Control] = [MainMenu.new(), PauseMenu.new(), LoadingScreen.new(), SettingsMenu.new(), Hud.new()]
	for n: Control in nodes:
		check(n.get_child_count() > 0, "%s builds children" % n.get_class())
		n.free()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	eq(MainMenu.parse_seed("12345", rng), 12345, "numeric seed")
	eq(MainMenu.parse_seed("hello", rng), MainMenu.parse_seed("hello", rng), "text seed is stable")
	var r: int = MainMenu.parse_seed("", rng)
	check(r >= 0 and r <= GameSession.SEED_MAX, "random seed in range")
	check(MainMenu.parse_seed("-7", rng) >= 0, "negative seed made positive")


class BadProvider:
	extends RefCounted

	func sample(_a: int, _b: int, _c: float, _d: bool) -> PackedFloat64Array:
		return PackedFloat64Array([1.0, 2.0])

	func crusher_step(_s: PackedInt64Array, _r: float, _t: int) -> PackedInt64Array:
		return PackedInt64Array([1])

	func crush_full() -> int:
		return -4
