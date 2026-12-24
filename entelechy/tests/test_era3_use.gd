extends "res://tests/era3_case.gd"
## Era III by hand, with the bag of a normal game: posts and cables, pliers, test meter, switches, mending,
## motor kits, the board at the workstation, the screen of the analyzer, plans with wired boards.

var app: Main = null


func after_each() -> void:
	if app != null:
		app.free()
		app = null
	super()


func _main() -> void:
	app = Main.new()
	app.save_path = SAVE
	tree.root.add_child(app)
	app.new_game(42, GameSession.MODE_SURVIVAL)
	app.finish_loading_blocking()
	app.world.interaction.set_process(false)
	for t in Quests.TIERS.size():
		for goal: Array in Quests.TIERS[t]["goals"]:
			app.session.goals[Quests.goal_key(t + 1, goal[0])] = true
	for c: Vector2i in app.world.chunks.chunks:
		app.world.chunks.get_chunk(c).resources.clear()


func _stand(kind: String, x: int, z: int, rot: int = 0) -> Vector2i:
	var c: Vector2i = Vector2i(x, z)
	var base: int = BuildingDB.INFO[kind].get("base", 0)
	if base > 0:
		for n: Vector2i in BuildingDB.cells_of(c, {"kind": kind, "rot": rot}):
			app.world.build.add_part(["", "concrete_foundation", "reinforced_foundation", "heavy_foundation"][base], n, 0, 0, app.world.build.base_y(c))
	app.session.inventory.add(kind, 1)
	var r: Dictionary = app.world.build.place(kind, c, rot)
	check(r["ok"], "place %s: %s" % [kind, r["reason"]])
	return c


func _hand(items: Dictionary) -> void:
	app.session.inventory.slots.fill(null)
	for id: String in items:
		app.session.inventory.add(id, items[id])
	if not items.is_empty():
		app.world.interaction.take_in_hand(items.keys()[0])


func _click(c: Vector2i) -> void:
	app.world.interaction.plant.operate(c, app.session.buildings[c]["kind"])


func test_cables_go_to_the_posts_one_chooses() -> void:
	_main()
	var g: GameSession = app.session
	var i: Interaction = app.world.interaction
	var bank: Vector2i = _stand("battery_bank", 2, 2)
	var k: Vector2i = _stand("line_breaker", 4, 2)
	var lamp: Vector2i = _stand("electric_lamp", 6, 2)
	g.buildings[bank]["charge"] = 1.0e6
	_hand({"insulated_cable": 10})
	check(i.plant.prompt(k, "line_breaker").contains("line"), "it names the posts: %s" % i.plant.prompt(k, "line_breaker"))
	_click(bank)
	_click(k)
	eq(g.inventory.count("insulated_cable"), 8, "two metres are used")
	_click(k)
	check(i.plant.prompt(lamp, "electric_lamp").contains("Tie"), "cable in the hand")
	_click(lamp)
	var links: Array = g.buildings[k]["links"]
	eq([links[0]["to"], links[0]["a"]], [lamp, 1], "the second cable takes the free posts, behind the breaker")
	for _n in 60:
		app.world.sim.advance(MechSim.TICK)
	check(Circuits.runs(g.buildings[lamp]), "light")
	# [T] goes through the posts
	i.plant.circuit.forget()
	var first: int = i.plant.circuit.way_on(k, "insulated_cable")
	i.plant.configure(k)
	check(i.plant.circuit.way_on(k, "insulated_cable") != first, "[T] chooses other posts")
	# the breaker by hand
	_hand({})
	_click(k)
	for _n in 30:
		app.world.sim.advance(MechSim.TICK)
	check(not Circuits.runs(g.buildings[lamp]), "off")
	_click(k)
	_hand({"multimeter": 1})
	for _n in 30:
		app.world.sim.advance(MechSim.TICK)
	check(i.plant.prompt(lamp, "electric_lamp").contains(" V"), i.plant.prompt(lamp, "electric_lamp"))
	_hand({"pliers": 1})
	_click(lamp)
	eq(g.inventory.count("insulated_cable"), 2, "pliers give the cable back")
	check(not g.buildings[k].has("links"), "and it is gone")


func test_mending_and_motor_kits() -> void:
	_main()
	var g: GameSession = app.session
	var i: Interaction = app.world.interaction
	var m: Vector2i = _stand("dc_motor", 2, 2)
	g.buildings[m]["tripped"] = true
	_hand({"wood": 1})
	_click(m)
	check(g.buildings[m].get("tripped", false), "not without a coil")
	_hand({"coil": 2})
	_click(m)
	check(not g.buildings[m].get("tripped", false) and g.inventory.count("coil") == 1, "one coil winds it again")
	var fuse: Vector2i = _stand("fuse_box", 2, 5)
	g.buildings[fuse]["tripped"] = true
	_hand({"copper_wire": 1})
	_click(fuse)
	check(not g.buildings[fuse].get("tripped", false) and g.inventory.count("copper_wire") == 0, "a wire for the fuse")
	for id: String in EraThree.ELECTRIFIED:
		var old: String = EraThree.ELECTRIFIED[id][0]
		if BuildingDB.digs(old):
			continue
		var c: Vector2i = _stand(old, 8, 8)
		var kit: String = EraThreeItems.kit_for(id)
		_hand({kit: 1})
		_click(c)
		check(g.buildings[c]["kind"] == id and g.inventory.count(kit) == 0, "%s becomes %s" % [old, id])
		check(app.world.build.nodes.has(c), "and stands there")
		app.world.build.remove(c)
		check(g.inventory.count(id) == 1, "it comes back as %s: %s" % [id, g.inventory.to_dict()])
	check(i != null, "")


func test_a_board_by_hand() -> void:
	_main()
	var g: GameSession = app.session
	var i: Interaction = app.world.interaction
	var c: Vector2i = _stand("electrical_workstation", 2, 2)
	_hand({"battery_cell": 2, "indicator_lamp": 1, "toggle_switch": 1, "control_wire": 6})
	_click(c)
	var v: BoardView = app.board
	check(v.visible and v.cell == c, "a click opens it")
	check(v.mount("battery_cell", 0, 0) and v.mount("battery_cell", 4, 0) and v.mount("toggle_switch", 8, 0) and v.mount("indicator_lamp", 10, 0), "mounted")
	check(not v.mount("battery_cell", 20, 0), "no third cell in the bag")
	check(not v.mount("indicator_lamp", 0, 0), "not on top of another")
	for w: Array in [[0, 1, 1, 0], [0, 0, 2, 0], [2, 1, 3, 0], [3, 1, 1, 1]]:
		check(v.wire(w.slice(0, 2), w.slice(2)), "wired")
	eq(g.inventory.count("control_wire"), 2, "four wires used")
	for n in 2:
		g.buildings[c]["board"]["parts"][n]["charge"] = 40000.0
	v.operate(2)
	for _n in 30:
		app.world.sim.advance(MechSim.TICK)
	v._over = [3, -1]
	v._note_time = 0.0
	check(v._describe().contains("24") or v._describe().contains("26"), "it shows the lamp's volts: %s" % v._describe())
	check(v._part(3).watts > 3.0, "the lamp burns")
	v._process(0.1)
	v.take_off(2)
	eq([g.inventory.count("toggle_switch"), g.inventory.count("control_wire")], [1, 4], "part and wires come back")
	eq((g.buildings[c]["board"]["wires"] as Array).size(), 2, "two wires left")
	v.close()
	check(not v.visible and app.world.rig.bench_view == null, "closed")
	# what it holds comes back with the bench
	g.inventory.slots.fill(null)
	var r: Dictionary = app.world.build.remove(c)
	check(r["ok"], "taken away: %s" % r["reason"])
	eq([g.inventory.count("battery_cell"), g.inventory.count("indicator_lamp"), g.inventory.count("control_wire"), g.inventory.count("electrical_workstation")], [2, 1, 2, 1], "nothing is lost")
	check(i != null, "")


func test_the_analyzer_draws_what_flows() -> void:
	near(WaveView.sample(50.0, 0.0, 0.005), 1.0, 0.001, "a quarter turn at 50 Hz takes 5 ms")
	near(WaveView.sample(50.0, -PI / 2.0, 0.005), 0.0, 0.001, "a quarter turn behind")
	eq(WaveView.sample(0.0, 0.0, 0.01), WaveView.sample(0.0, 0.0, 0.02), "direct current is a flat line")
	_main()
	var c: Vector2i = _stand("waveform_analyzer", 2, 2)
	_hand({})
	_click(c)
	check(app.wave.visible, "a click opens it")
	app.wave._process(0.1)
	check(app.wave._text.text != "", app.wave._text.text)
	app.wave.close()


func test_a_plan_carries_boards_and_posts() -> void:
	var c: Vector2i = _put("control_cabinet", 0, 0)
	var k: Vector2i = _put("contactor", 2, 0)
	_board(c, ["relay", "cartridge_fuse"], [[-1, 0, 1, 0], [1, 1, 0, 0], [0, 1, -1, 1]])
	s.buildings[c]["board"]["parts"][1]["tripped"] = true
	_cable(c, k, "control_wire", 1, 6)
	s.buildings[k]["links"] = []
	var plan: Dictionary = Blueprints.read(JSON.parse_string(JSON.stringify(Blueprints.capture(s, Vector2i(0, 0), Vector2i(2, 0), "panel"))))
	check(not plan.is_empty(), "read back from its file")
	eq(int(Blueprints.cost(plan).get("relay", 0)), 1, "its parts are in the price")
	eq(int(Blueprints.cost(plan).get("control_wire", 0)), 3 + 2, "and its wires")
	var r: Dictionary = Blueprints.build_all(bm, plan, Vector2i(6, 6))
	check(r["ok"], "built: %s" % r.get("reason", ""))
	var twin: Dictionary = s.buildings[Vector2i(6, 6)]
	eq((twin["board"]["wires"] as Array).size(), 3, "wired the same")
	check(not twin["board"]["parts"][1].get("tripped", false), "with a whole fuse")
	eq([int(twin["links"][0]["a"]), int(twin["links"][0]["b"])], [1, 6], "the cable ends on the same posts")


func test_a_board_from_a_broken_file_is_refused() -> void:
	var good: Dictionary = {"parts": [{"kind": "relay", "x": 0, "y": 0, "r": 0}], "wires": [[-1, 0, 0, 0]]}
	check(Board.read(good, "control_cabinet") != null, "a good one")
	for bad: Variant in [7, {}, {"parts": 1, "wires": []}, {"parts": [{"kind": "crate", "x": 0, "y": 0, "r": 0}], "wires": []},
			{"parts": [{"kind": "relay", "x": 99, "y": 0, "r": 0}], "wires": []}, {"parts": good["parts"], "wires": [[0, 9, -1, 0]]}, {"parts": good["parts"], "wires": [[0, 0, 0, 0]]},
			{"parts": good["parts"] + good["parts"], "wires": []}, {"parts": [{"kind": "battery_cell", "x": 0, "y": 0, "r": 0, "charge": 1.0e12}], "wires": []},
			{"parts": [{"kind": "relay", "x": 0, "y": 0, "r": 0, "in": "yes"}], "wires": []}]:
		check(Board.read(bad, "control_cabinet") == null, "refused: %s" % [bad])
	check(Board.read(good, "crate") == null, "a crate has no board")


func test_a_railway_by_hand() -> void:
	_main()
	var i: Interaction = app.world.interaction
	var trains: Trains = app.world.sim.plant.trains
	for x in range(0, 12):
		app.world.build.add_part("concrete_foundation", Vector2i(x, 1), 0, 0, app.world.build.base_y(Vector2i(0, 1)))
		_stand("rail", x, 1)
	var side: Vector2i = _stand("rail_station", 5, 2, 3)
	app.world.sim.advance(0.2)
	_hand({"ore_wagon": 1, "ore": 30})
	i.use.operate(Vector2i(4, 1), "rail")
	eq(app.session.trains.size(), 1, "the wagon stands on the rails")
	eq(app.session.inventory.count("ore_wagon"), 0, "and left the bag")
	var id: int = app.session.trains[0]["cars"][0]["id"]
	var at: Vector3 = trains.pose(trains.car_of(id)).origin
	i.rig.first_person = true
	i.rig.fp_pos = at + Vector3(0.0, 0.0, 2.5)
	i.build_kind = ""
	i.pick(at + Vector3(0.0, 1.6, 2.5), Vector3(0.0, -1.0, -2.5))
	eq(i.hover.get("car", 0), id, "the pointer finds it")
	check(i.prompt.contains("uncouple") == false and i.prompt.contains("[X]"), i.prompt)
	i.take_in_hand("ore")
	i.rail.click(id)
	eq(Trains.load_of(trains.car_of(id)), 20, "a handful of ore")
	_hand({})
	i.rail.click(id)
	app.world.sim.advance(0.3)
	check(absf(app.session.trains[0]["v"]) > 0.2, "a push moves it")
	i.rail.take(id)
	eq(app.session.trains.size(), 1, "not while it moves")
	app.session.trains[0]["brake"] = true
	for k in 20:
		app.world.sim.advance(0.1)
	i.rail.take(id)
	eq([app.session.trains.size(), app.session.inventory.count("ore_wagon"), app.session.inventory.count("ore")], [0, 1, 20], "off again, with its load")
	i.plant.configure(side)
	eq(int(app.session.buildings[side]["set"]), 1, "the platform unloads now")
	_hand({"electric_locomotive": 1})
	i.use.operate(Vector2i(4, 1), "rail")
	id = app.session.trains[0]["cars"][0]["id"]
	i.rail.click(id)
	eq(i.rail.riding, id, "in the cab")
	var t: Dictionary = app.session.trains[0]
	var key: InputEventAction = InputEventAction.new()
	key.pressed = true
	for step: Array in [["move_forward", 1], ["move_forward", 2], ["move_back", 1], ["jump", 0]]:
		key.action = step[0]
		check(i.rail.drive(key), step[0])
		eq(t["notch"], step[1], "%s: notch" % step[0])
	key.action = "build_rotate"
	i.rail.drive(key)
	eq(t["rev"], -1, "the other direction")
	i.rail.process()
	check((i.rig.seat as Vector3).distance_to(trains.pose(t["cars"][0]).origin) < 1.0, "the player sits in it")
	i.rail.tell()
	check(i.prompt.begins_with("Backward") and String(i.inspector["lines"][0]) != "", i.prompt)
	key.action = "use"
	i.rail.drive(key)
	eq([i.rail.riding, i.rig.seat], [0, null], "out again")
	i.rail.second(id)
	check(t["auto"], "and it may run by itself")


func test_electrical_help_changes_words_only() -> void:
	_main()
	var i: Interaction = app.world.interaction
	var g: Vector2i = _stand("alternator", 2, 2)
	var m: Vector2i = _stand("induction_motor", 6, 2)
	var c: CircuitUse = i.plant.circuit
	check(CircuitText.plate("three_phase_motor").distance_to(Vector2(400.0, 4.81)) < 0.02, "3 kW at 400 V, 90 %%: %s" % CircuitText.plate("three_phase_motor"))
	var weak: Vector2i = _stand("electric_crusher", 10, 2)
	eq(c.advice(m, "insulated_cable"), "", "it fits")
	check(c.advice(_stand("traction_substation", 10, 8), "insulated_cable") != "", "the thin one does not")
	check(c.way_text(weak, "three_core_cable") != "", "names the posts")
	app.world.build.configure(g, "links", [{"to": m, "item": "insulated_cable", "n": 4, "fill": 0.0, "a": 0, "b": 0}])
	app.world.sim.advance(0.2)
	var heard: Array = []
	for help: bool in [true, false]:
		Settings.electrical_help = help
		var out: Array[String] = []
		CircuitText.lines(app.world.sim.plant.current, g, out)
		heard.append("\n".join(out))
	Settings.reset_defaults()
	check(not heard[0].contains("ohm") and heard[1].contains("ohm a core"), "engineering figures only when asked for: %s" % heard[1])


func test_a_machine_just_placed_can_be_looked_at() -> void:
	var a: Vector2i = _put("distribution_pole", 0, 0)
	_run(0.2)
	var b: Vector2i = _put("distribution_pole", 6, 0)
	_cable(a, b, "overhead_line")
	sim.plant.current.refresh(s.buildings.keys()) # as in the frame before the next step
	check(CircuitText.diagnose(sim.plant.current, b, s.buildings[b]) != "", "it says something")


## Tables of moving parts, sounds and hooks are made while the classes load, in any order.
func test_a_newer_machine_moves_like_its_older_kind() -> void:
	for kind: String in BuildingDB.INFO:
		for table: Dictionary in [MachineMotion.PARTS, MachineMotion.SPIN, MachineMotion.LEVERS]:
			check(not table.has(BuildingDB.like(kind)) or table.has(kind), "%s has the parts of %s" % [kind, BuildingDB.like(kind)])
	var all: Dictionary = BuildingDB.INFO
	BuildingDB.INFO = {} # as when the asking class was loaded first
	check(BuildingDB.shared({"steam_inserter": 1}).has("electric_inserter"), "the tables are there when they are asked for")
	BuildingDB.INFO = all
