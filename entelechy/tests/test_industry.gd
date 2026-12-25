extends TestCase
## Rivers, item transport, the workshop kit, the roadmap and the automatic line, all through
## the real game classes and the native core.

const SAVE: String = "user://test_industry/world.json"

var cm: ChunkManager = null
var bm: BuildManager = null
var sim: MechSim = null
var session: GameSession = null
var app: Main = null


func before_each() -> void:
	SaveManager.delete_all(SAVE)
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE), Vector3.ZERO)


func after_each() -> void:
	_drop()
	if app != null:
		app.quit_to_menu()
		app.free()
		app = null
	SaveManager.delete_all(SAVE)


func _drop() -> void:
	for n: Variant in [sim, bm, cm]:
		if n != null:
			n.free()
	sim = null
	bm = null
	cm = null


func _world(s: GameSession, at: Vector3) -> void:
	_drop()
	session = s
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(WorldGen.new(s.world_seed, s.world_version), s.depleted, 2)
	cm.load_all_around(at)
	_clear_forest()
	bm = BuildManager.new()
	tree.root.add_child(bm)
	bm.setup(s, cm)
	sim = MechSim.new()
	tree.root.add_child(sim)
	sim.setup(s, bm)

## Forest out of the way, so that tests can build anywhere on the start plateau.
func _clear_forest() -> void:
	for c: Vector2i in cm.chunks:
		cm.get_chunk(c).resources.clear()


func _run(seconds: float) -> void:
	for _i in int(round(seconds * 60.0)):
		sim.advance(MechSim.TICK)


func _put(kind: String, cell: Vector2i, rot: int = 0) -> void:
	var r: Dictionary = bm.place(kind, cell, rot)
	check(r["ok"], "place %s at %s: %s" % [kind, cell, r["reason"]])


## All pieces in the world as wood/ore equivalents: 2 planks are one wood.
func _pieces() -> Dictionary:
	var out: Dictionary = {}
	for c: Vector2i in session.buildings:
		var inside: Dictionary = Logistics.contents(session, c)
		for id: String in inside:
			out[id] = int(out.get(id, 0)) + int(inside[id])
	return out


# ------------------------------------------------------------------ world recipe 3

func test_old_world_recipes_keep_their_terrain() -> void:
	# Heights printed by the released v0.2.0 generator.
	var gold: Dictionary = {[1, 1]: [-2.579133016, 0.656246340, 0.476840812], [1, 42]: [-1.947077118, 11.141762196, -0.484264114],
		[2, 1]: [8.296131370, 0.044242526, -1.647148909], [2, 42]: [-5.998853602, 11.127674789, -0.484264114]}
	var at: Array[Vector2] = [Vector2(150, 40), Vector2(-733.5, 912.25), Vector2(2010, -1500)]
	for key: Array in gold:
		var g: WorldGen = WorldGen.new(key[1], key[0])
		for i in 3:
			near(g.height(at[i].x, at[i].y), gold[key][i], 1.0e-6, "recipe %d seed %d point %d" % [key[0], key[1], i])
		eq(g.flow(150.0, 0.0), Vector2.ZERO, "no river in recipe %d" % key[0])


func _river_x(g: WorldGen, z: float) -> float:
	var x: float = -400.0
	while g.river_distance(x, z) > 0.0 and x < 700.0:
		x += 0.25
	return x


func test_rivers_flow_everywhere_along_their_bed() -> void:
	for s: int in [1, 42, 999]:
		var g: WorldGen = WorldGen.new(s)
		for z in range(-600, 601, 75):
			var x: float = _river_x(g, z)
			check(x < 699.0, "seed %d: river east of the start at z=%d (x %.0f)" % [s, z, x])
			var mid: float = x + WorldGen.RIVER_HALF
			check(g.height(mid, z) < WorldGen.WATER_Y - 0.5, "bed is under water")
			check(g.flow(mid, z).length() > 1.2, "it flows (%.2f m/s)" % g.flow(mid, z).length())
		eq(g.flow(0.0, 0.0), Vector2.ZERO, "still elsewhere")


## Cell and rotation of the wheel that gets most water near z.
func _bank(z0: int) -> Array:
	var best: Array = []
	for z in range(z0, z0 + 60):
		var x0: int = int(_river_x(cm.gen, z)) - 8
		for x in range(x0, x0 + 16):
			for rot: int in [0, 2]:
				if bm.check_place("waterwheel", Vector2i(x, z), rot)["ok"]:
					var v: float = absf(MechSim.wheel_flow(cm.gen, Vector2i(x, z), rot))
					if best.is_empty() or v > best[2]:
						best = [Vector2i(x, z), rot, v]
	return best


func test_waterwheel_needs_running_water() -> void:
	check(not bm.check_place("waterwheel", Vector2i(0, 0), 0)["ok"], "not on dry ground")
	var rx: float = _river_x(cm.gen, 0.0)
	cm.load_all_around(Vector3(rx, 0, 0))
	_clear_forest()
	var spot: Array = _bank(-20)
	check(not spot.is_empty(), "there is a place on the bank")
	if spot.is_empty():
		return
	_put("waterwheel", spot[0], spot[1])
	_run(20.0)
	var rpm: float = absf(sim.rpm_of(spot[0]))
	check(rpm > 4.0 and rpm < 20.0, "the river turns it (%.1f rpm)" % rpm)
	eq(sim.source_kinds(spot[0]), ["waterwheel"], "it is the source")
	var again: Dictionary = bm.check_place("waterwheel", spot[0] + BuildingDB.dir_of(spot[1] + 1), spot[1])
	check(not again["ok"], "a second wheel does not fit into the first")


## River -> wheel -> shaft -> gearbox -> clutch -> junction -> crusher and sawmill, each with
## crate -> hopper -> machine -> conveyor or chute -> crate.
func test_automatic_line_runs_stops_and_conserves_items() -> void:
	var rx: float = _river_x(cm.gen, 0.0)
	cm.load_all_around(Vector3(rx, 0, 0))
	_clear_forest()
	var spot: Array = _bank(-20)
	if not check(not spot.is_empty(), "a bank"):
		return
	var o: Vector2i = spot[0]
	var r: int = spot[1]
	var fwd: Vector2i = BuildingDB.dir_of(r)
	var side: Vector2i = BuildingDB.dir_of(r + 1)
	var line: Array = ["waterwheel", "shaft", "gearbox", "clutch", "junction", "shaft", "sawmill"]
	for i in line.size():
		_put(line[i], o + fwd * i, r)
	var j: Vector2i = o + fwd * 4
	_put("shaft", j + side, r + 1 & 3)
	_put("crusher", j + side * 2, r + 1 & 3)
	# crusher: fed from its left, output ahead through a chute
	_put("hopper", j + side * 2 - fwd, r)
	_put("crate", j + side * 2 - fwd * 2, r)
	_put("chute", j + side * 3, r + 1 & 3)
	_put("crate", j + side * 4, r + 1 & 3)
	# sawmill: fed from the side, output over a conveyor that a second junction branch would drive
	var saw: Vector2i = o + fwd * 6
	_put("hopper", saw - side, r + 1 & 3)
	_put("crate", saw - side * 2, r + 1 & 3)
	_put("chute", saw + fwd, r)
	_put("crate", saw + fwd * 2, r)
	var ore_in: Dictionary = session.buildings[j + side * 2 - fwd * 2]
	var wood_in: Dictionary = session.buildings[saw - side * 2]
	Logistics.crate_items(ore_in)["ore"] = 30
	Logistics.crate_items(wood_in)["wood"] = 30
	bm.configure(o + fwd * 2, "gear", 3)
	_run(60.0)
	var got: Dictionary = _pieces()
	eq(int(got.get("ore", 0)) + int(got.get("crushed_ore", 0)), 30, "ore is conserved")
	eq(int(got.get("wood", 0)) * 2 + int(got.get("planks", 0)), 60, "wood is conserved")
	check(Logistics.crate_total(session.buildings[j + side * 4]) >= 3, "crushed ore reaches its crate (%d)" % Logistics.crate_total(session.buildings[j + side * 4]))
	check(Logistics.crate_total(session.buildings[saw + fwd * 2]) >= 6, "planks reach their crate (%d)" % Logistics.crate_total(session.buildings[saw + fwd * 2]))
	check(int(session.stats.get("made_by_water", 0)) > 5, "counted as water power")
	var watts: Dictionary = sim.readings(o)["source"]
	check(watts["power"] > 70.0 and watts["power"] <= watts["peak"] + 0.5, "%.0f of %.0f W" % [watts["power"], watts["peak"]])
	eq(sim.diagnose(j + side * 2), "PROCESSING", "crusher runs")
	# An open clutch stops both machines, not the wheel.
	bm.configure(o + fwd * 3, "on", false)
	_run(20.0)
	eq(sim.rpm_of(saw), 0.0, "saw stands")
	check(absf(sim.rpm_of(o)) > 4.0, "wheel turns on")
	check(sim.diagnose(saw).begins_with("WAITING FOR POWER"), sim.diagnose(saw))
	# Closed again it goes on by itself, until the input is used up.
	bm.configure(o + fwd * 3, "on", true)
	_run(320.0)
	eq(int(_pieces().get("crushed_ore", 0)), 30, "all ore was crushed")
	eq(int(_pieces().get("planks", 0)), 60, "all wood was sawn")
	check(sim.diagnose(saw).begins_with("WAITING"), sim.diagnose(saw))
	eq(Quests._live("both", session, sim), 1, "seen as one automatic workshop")
	# Save and load while running: same pieces, same speed.
	sim.store_spin()
	var rpm: float = sim.rpm_of(o)
	check(SaveManager.save_game(session, SAVE)["ok"], "saved")
	var l: Dictionary = SaveManager.load_game(SAVE)
	if check(l["ok"], "loaded: %s" % l.get("error", "")):
		var before: Dictionary = _pieces()
		_world(l["session"], Vector3(rx, 0, 0))
		sim.advance(MechSim.TICK)
		near(sim.rpm_of(o), rpm, 0.05, "the wheel still turns after loading")
		eq(_pieces(), before, "nothing gained or lost")


# ------------------------------------------------------------------ transport

func test_conveyor_moves_only_while_driven_and_blocks_when_full() -> void:
	_put("crank", Vector2i(0, -1), 1)
	for x in 3:
		_put("conveyor", Vector2i(x, 0), 0)
	_put("crate", Vector2i(3, 0), 0)
	_put("hopper", Vector2i(-1, 0), 0)
	_put("crate", Vector2i(-2, 0), 0)
	Logistics.crate_items(session.buildings[Vector2i(-2, 0)])["stone"] = 20
	_run(5.0)
	eq(Logistics.crate_total(session.buildings[Vector2i(3, 0)]), 0, "a still belt delivers nothing")
	sim.set_crank_driven(Vector2i(0, -1), true)
	_run(12.0)
	var got: int = Logistics.crate_total(session.buildings[Vector2i(3, 0)])
	check(got > 3, "a turning belt delivers (%d)" % got)
	Logistics.crate_items(session.buildings[Vector2i(3, 0)])["wood"] = int(BuildingDB.CRATES["crate"]) - got
	_run(10.0)
	check(sim.diagnose(Vector2i(2, 0)) != "" and Logistics.items_of(session.buildings[Vector2i(2, 0)]).size() > 0, "it backs up")
	eq(int(_pieces()["stone"]), 20, "no stone lost")


func test_chutes_run_out_of_slope_and_never_feed_the_wrong_thing() -> void:
	for x in 4:
		_put("chute", Vector2i(x, 0), 0)
	check(sim.logistics.give(Vector2i(0, 0), "wood", Vector2i(-1, 0)), "takes a log")
	_run(12.0)
	eq(Logistics.items_of(session.buildings[Vector2i(3, 0)]).size(), 1, "the fourth chute holds it")
	check(sim.logistics.diagnose(Vector2i(3, 0)).contains("slope ran out"), "and says why")
	_put("chute", Vector2i(0, 4), 0)
	_put("crusher", Vector2i(1, 4), 0)
	check(not sim.logistics.give(Vector2i(0, 4), "wood", Vector2i(-1, 4)), "a chute into a crusher refuses wood")


func test_removing_a_full_machine_returns_its_content() -> void:
	session.mode = GameSession.MODE_SURVIVAL
	session.inventory.add("crate", 1)
	_put("crate", Vector2i(0, 0))
	Logistics.crate_items(session.buildings[Vector2i(0, 0)])["ore"] = 12
	check(bm.remove(Vector2i(0, 0))["ok"], "removed")
	eq(session.inventory.count("ore"), 12, "content comes back")
	eq(session.inventory.count("crate"), 1, "and the crate")


# ------------------------------------------------------------------ workshop

func test_workshop_kit_rules_refunds_and_save() -> void:
	session.mode = GameSession.MODE_SURVIVAL
	for k: String in ["foundation", "wall", "roof", "post", "beam"]:
		session.inventory.add(k, 4)
	check(not bm.check_place("roof", Vector2i(1, 1), 0)["ok"], "a roof needs support")
	check(not bm.check_place("beam", Vector2i(1, 1), 0)["ok"], "a beam needs support")
	_put("foundation", Vector2i(1, 1))
	_put("wall", Vector2i(1, 1), 0)
	check(not bm.check_place("wall", Vector2i(1, 1), 0)["ok"], "one wall per side")
	_put("wall", Vector2i(1, 1), 1)
	_put("roof", Vector2i(1, 1))
	_put("post", Vector2i(2, 1))
	_put("beam", Vector2i(2, 1))
	eq(session.structures.size(), 6, "six parts")
	eq(session.inventory.count("wall"), 2, "walls consumed")
	check(bm.rules.wall_at(1.95, 1.5, bm.rules.walk_y(1.5, 1.5)), "you cannot walk through the wall")
	check(not bm.rules.wall_at(1.05, 1.5, bm.rules.walk_y(1.5, 1.5)), "the open side is open")
	check(bm.rules.walk_y(1.5, 1.5) > cm.gen.height(1.5, 1.5) - 0.001, "you stand on the foundation")
	session.inventory.add("crank", 1)
	_put("crank", Vector2i(1, 1))
	check(SaveManager.save_game(session, SAVE)["ok"], "saved")
	eq(SaveManager.load_game(SAVE)["session"].structures, session.structures, "parts survive saving")
	check(not bm.remove_part(Vector3i(1, 1, 0))["ok"], "the floor stays while a machine stands on it")
	check(bm.remove_part(Vector3i(1, 1, 11))["ok"], "roof off")
	eq(session.inventory.count("roof"), 4, "refunded")


# ------------------------------------------------------------------ saves

func test_version_1_save_is_migrated_and_kept() -> void:
	var s: GameSession = GameSession.create_new(77, GameSession.MODE_SURVIVAL)
	s.world_version = 2
	s.inventory.add("wood", 9)
	s.buildings[Vector2i(0, 0)] = {"kind": "crank", "rot": 0}
	var p: Dictionary = s.to_payload()
	for k: String in ["structures", "spin", "stats", "goals", "hotbar"]:
		p.erase(k)
	var text: String = JSON.stringify(p, "", true, true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://test_industry"))
	var f: FileAccess = FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"format": SaveManager.FORMAT, "version": 1, "checksum": text.sha256_text(), "payload": text}))
	f = null
	var before: String = FileAccess.get_sha256(SAVE)
	var l: Dictionary = SaveManager.load_game(SAVE)
	if not check(l["ok"], "a v0.2 save loads: %s" % l.get("error", "")):
		return
	var t: GameSession = l["session"]
	eq(t.world_version, 2, "its terrain recipe stays")
	eq(t.inventory.count("wood"), 9, "inventory kept")
	check(Quests.unlocked(t, "gears"), "what it could build stays buildable")
	eq(Quests.tier(t), 3, "it starts at stage 3")
	check(SaveManager.save_game(t, SAVE)["ok"], "saves in the new format")
	eq(FileAccess.get_sha256(SAVE + ".v1-original"), before, "the original file is kept unchanged")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + ".v1-original"))


func test_hostile_save_values_are_refused() -> void:
	_put("crate", Vector2i(0, 0))
	Logistics.crate_items(session.buildings[Vector2i(0, 0)])["ore"] = 3
	_put("wall", Vector2i(2, 2), 0)
	var good: String = JSON.stringify(session.to_payload(), "", true, true)
	check(GameSession.from_payload(JSON.parse_string(good))["ok"], "baseline loads")
	for swap: Array in [['"ore":3', '"ore":-3'], ['"ore":3', '"ore":99999'], ['"ore":3', '"evil":3'], ['"wall"', '"os_execute"']]:
		check(good.contains(swap[0]), "payload has %s" % swap[0])
		check(not GameSession.from_payload(JSON.parse_string(good.replace(swap[0], swap[1])))["ok"], "refuses %s" % swap[1])


# ------------------------------------------------------------------ roadmap and panel

func test_stages_unlock_in_order_and_persist() -> void:
	var s: GameSession = GameSession.create_new(1, GameSession.MODE_SURVIVAL)
	eq(Quests.tier(s), 1, "start at stage 1")
	check(Quests.unlocked(s, "crank") and not Quests.unlocked(s, "waterwheel"), "locks")
	for id: String in ["wood", "stone", "ore"]:
		s.inventory.add(id, 60)
	var refused: Dictionary = Crafting.craft(s, "gears")
	check(not refused["ok"] and String(refused["reason"]).to_lower().contains("stage"), "locked recipe names the stage: %s" % refused["reason"])
	for goal: Array in [["wood", 12], ["stone", 8], ["ore", 5]]:
		s.count_stat("gathered:" + goal[0], goal[1])
	check(Crafting.craft(s, "crank")["ok"] and Crafting.craft(s, "crusher")["ok"] and Crafting.craft(s, "workbench")["ok"], "first machines")
	var news: PackedStringArray = Quests.update(s, sim)
	check(news[-1].begins_with("Stage 1 complete"), str(news))
	eq(Quests.tier(s), 2, "stage 2")
	check(Quests.unlocked(s, "gears"), "gears open up")
	eq(Quests.tier(GameSession.from_payload(s.to_payload())["session"]), 2, "progress is saved")
	check(Quests.unlocked(GameSession.create_new(1, GameSession.MODE_CREATIVE), "waterwheel"), "creative has everything")
	for t in range(1, Quests.TIERS.size() + 1):
		for k: String in Quests.TIERS[t - 1]["unlocks"]:
			check(BuildingDB.is_placeable(k) or ItemDB.is_item(k), "%s exists" % k)
	for k: String in ItemDB.placeables():
		var listed: int = 0
		for tier: Dictionary in Quests.TIERS:
			listed += (tier["unlocks"] as Array).count(k)
		eq(listed, 1, "%s belongs to exactly one stage" % k)


func test_inventory_frees_the_cursor_and_gives_it_back() -> void:
	_drop()
	app = Main.new()
	app.save_path = SAVE
	tree.root.add_child(app)
	app.new_game(3, GameSession.MODE_CREATIVE)
	app.finish_loading_blocking()
	var w: WorldView = app.world
	w.rig.toggle_mode()
	check(w.rig.first_person and w.rig.input_enabled, "first person holds the mouse")
	app.hud.toggle_crafting()
	check(not w.rig.input_enabled, "an open panel releases it")
	check(not w.interaction.enabled, "clicks stay in the panel")
	var ticks: int = w.sim.ticks_run
	w.sim.advance(0.05)
	check(w.sim.ticks_run > ticks, "machines keep running")
	app.hud.inventory_panel().transfer(["new", "clutch"], ["inv", 8], 1)
	eq(app.session.hotbar[8], "clutch", "slot 9 holds the clutch")
	for t: String in InventoryPanel.TABS:
		app.hud.inventory_panel().show_tab(t)
	check(HudText.quest_text(app.session, app.world.sim).contains("stage 1"), "goals are shown")
	app.hud.close_panels()
	check(w.rig.input_enabled and w.interaction.enabled, "closing takes the mouse back")
	check(w.build.place("crate", Vector2i(0, 0), 0)["ok"], "a crate")
	app.session.inventory.add("ore", 5)
	w.interaction.use.operate(Vector2i(0, 0), "crate")
	eq(app.hud.inventory_panel().tab, "Storage", "clicking a crate opens it")
	app.hud.inventory_panel().move_items("ore", 10)
	eq(Logistics.crate_total(app.session.buildings[Vector2i(0, 0)]), 5, "moved in")
	app.hud.inventory_panel().move_items("ore", -10)
	eq(app.session.inventory.count("ore"), 5, "and out again")
