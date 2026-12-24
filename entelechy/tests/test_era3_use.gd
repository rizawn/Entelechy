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
