extends "res://tests/era3_case.gd"
## The work at the electronics bench in survival: what it takes, what it gives back, and that nothing is lost.

const DESK: Vector2i = Vector2i(0, 0)


func _desk() -> Dictionary:
	_world(GameSession.create_new(42, GameSession.MODE_SURVIVAL))
	_own("electronics_workbench", DESK.x, DESK.y)
	return s.buildings[DESK]


## Placed out of the bag, as in survival.
func _own(kind: String, x: int, z: int) -> void:
	s.inventory.add(kind, 1)
	_put(kind, x, z)


func _bag(items: Dictionary) -> void:
	for id: String in items:
		s.inventory.add(id, int(items[id]))


## Everything in the bag and on the bench together.
func _all() -> Dictionary:
	var out: Dictionary = {}
	for i in Inventory.SIZE:
		if s.inventory.id_at(i) != "":
			ElWork._add(out, s.inventory.id_at(i), s.inventory.count_at(i))
	ElWork.contents(s.buildings[DESK], out)
	return out


func test_every_part_is_paid_and_comes_back() -> void:
	var b: Dictionary = _desk()
	check(ElWork.lay_board(s, b, "breadboard") != "", "no board without having one")
	_bag({"breadboard": 1, "carbon_resistor": 2, "led": 1, "jumper_wire": 3, "lab_supply": 1})
	var had: Dictionary = _all()
	eq(ElWork.lay_board(s, b, "breadboard"), "", "board laid")
	check(ElWork.lay_board(s, b, "breadboard") != "", "one at a time")
	eq(ElWork.add_tool(s, b, "lab_supply"), "", "supply put up")
	check(ElWork.add_tool(s, b, "lab_supply") != "", "only one of each")
	eq(ElWork.mount(s, b, {"k": "carbon_resistor", "h": Bread.hole(2, 5), "h2": Bread.hole(2, 9), "r": 0, "set": 7}), "", "resistor")
	check(ElWork.mount(s, b, {"k": "led", "h": Bread.hole(2, 5), "h2": Bread.hole(2, 12), "r": 0, "set": 0}) != "", "a hole takes one leg")
	eq(s.inventory.count("led"), 1, "and nothing was paid for that")
	eq(ElWork.mount(s, b, {"k": "led", "h": Bread.hole(3, 9), "h2": Bread.hole(3, 12), "r": 0, "set": 0}), "", "diode")
	eq(ElWork.wire(s, b, Bread.hole(14, 0), Bread.hole(4, 5)), "", "from plus")
	eq(ElWork.wire(s, b, Bread.hole(4, 12), Bread.hole(14, 1)), "", "to minus")
	eq(ElWork.join(s, b, Bread.hole(2, 5), Bread.hole(14, 0)), "They are joined already", "no wire is wasted")
	eq(_all(), had, "nothing was lost or made")
	eq(ElWork.prove(s, b, "lamp"), "", "it is a lamp")
	eq(s.stats.get("bench:lamp", 0), 1, "and that is counted")
	check(ElWork.prove(s, b, "clock") != "", "but no clock")
	eq(ElWork.take(s, b, 0), "", "one part off")
	eq(ElWork.unwire(s, b, 0), "", "one wire off")
	eq(ElWork.take_board(s, b), "", "the board with the rest")
	eq(ElWork.take_tool(s, b, "lab_supply"), "", "and the supply")
	check(not b.has("bread") and not b.has("core"), "the bench is empty")
	eq(_all(), had, "all of it is back")


func test_a_circuit_is_built_from_the_bag_or_not_at_all() -> void:
	var b: Dictionary = _desk()
	var d: Dictionary = ElExamples.lay("blinker")
	_bag({"breadboard_small": 1})
	eq(ElWork.lay_board(s, b, "breadboard_small"), "", "a small board")
	check(ElWork.build(s, b, d).contains("needs"), "too small: %s" % ElWork.build(s, b, d))
	ElWork.take_board(s, b)
	_bag({"breadboard": 1})
	eq(ElWork.lay_board(s, b, "breadboard"), "", "the right one")
	check(ElWork.build(s, b, d) != "" and (b["bread"]["parts"] as Array).is_empty(), "without components nothing happens")
	_bag(ElWork.missing(s, d))
	eq(ElWork.missing(s, d), {}, "now all is there")
	eq(ElWork.build(s, b, d), "", "built")
	eq(ElWork.missing(s, d), ElWork.on_board(ElWork.plan(d)), "and the bag is empty again")
	check(ElWork.build(s, b, d).contains("clear"), "not over what lies there")
	eq(ElWork.clear(s, b), "", "cleared")
	eq(ElWork.missing(s, d), {}, "the components are back")


func test_a_computer_takes_its_chips() -> void:
	_desk()
	_own("computer", 3, 0)
	var b: Dictionary = s.buildings[Vector2i(3, 0)]
	check(ElWork.fit(s, b, "processor_chip") != "", "none in the bag")
	_bag({"processor_chip": 2, "ram_chip": 5})
	eq(ElWork.fit(s, b, "processor_chip"), "", "one in its socket")
	check(ElWork.fit(s, b, "processor_chip") != "", "there is one socket")
	for _i in 4:
		eq(ElWork.fit(s, b, "ram_chip"), "", "memory")
	check(ElWork.fit(s, b, "ram_chip") != "" and ElWork.fit(s, b, "led") != "", "what does not fit")
	eq(Logistics.contents(s, Vector2i(3, 0)), {"processor_chip": 1, "ram_chip": 4}, "they come back when it is torn down")
	eq(ElWork.pull(s, b, "ram_chip"), "", "out again")
	eq(s.inventory.count("ram_chip"), 2, "in the bag")


func test_a_finished_board_comes_apart() -> void:
	var b: Dictionary = _desk()
	var bread: Dictionary = ElExamples.lay("led")
	var d: Dictionary = Pcb.from_bread(bread)
	Pcb.make_all(d)
	var id: String = Designs.add(s, {"kind": "board", "name": "Lamp", "pcb": d})
	check(Designs.release(s, id), "released")
	_bag({"board_" + id: 2, "desoldering_pump": 1})
	eq(ElWork.lay_board(s, b, "board_" + id), "", "on the bench")
	eq(Logistics.contents(s, DESK), {"board_" + id: 1}, "it holds the board")
	b["live"][1]["burnt"] = true
	eq(ElText.desolder(s, b), "", "taken apart")
	check(not b.has("made"), "the bench is free")
	eq(s.inventory.count("led"), 0, "the burnt diode is gone")
	eq(s.inventory.count("carbon_resistor"), 1, "the resistor is not")
	eq(s.inventory.count("bare_" + id), 1, "nor the bare board")
	eq(ElWork.desolder(s, "board_" + id), "", "the other from the bag")
	eq(s.inventory.count("led"), 1, "with a good diode")


## A plan carries circuits, programs and names; what it needs is paid, and boards of the player's own are found again.
func test_a_blueprint_builds_electronics_again() -> void:
	var b: Dictionary = _desk()
	_bag({"breadboard": 1})
	ElWork.lay_board(s, b, "breadboard")
	var d: Dictionary = ElExamples.lay("led")
	_bag(ElWork.missing(s, d))
	ElWork.build(s, b, d)
	b["bread"]["parts"][0]["hot"] = 3.0
	_own("sensor_controller", 3, 0)
	s.buildings[Vector2i(3, 0)]["text"] = "again: JMP again"
	s.buildings[Vector2i(3, 0)]["tag"] = "Tank"
	_own("electronics_housing", 4, 0)
	var pcb: Dictionary = Pcb.from_bread(d)
	Pcb.make_all(pcb)
	var id: String = Designs.add(s, {"kind": "board", "name": "Lamp", "pcb": pcb})
	Designs.release(s, id)
	_bag({"board_" + id: 1})
	ElWork.lay_board(s, s.buildings[Vector2i(4, 0)], "board_" + id)
	var plan: Dictionary = Blueprints.capture(s, Vector2i(0, 0), Vector2i(4, 0), "Corner")
	var again: Dictionary = Blueprints.read(JSON.parse_string(JSON.stringify(plan)))
	check(not again.is_empty(), "the plan can be read again")
	var need: Dictionary = Blueprints.cost(again)
	eq(need, {"electronics_workbench": 1, "breadboard": 1, "sensor_controller": 1, "electronics_housing": 1}.merged(ElWork.on_board(ElWork.plan(d))), "what it takes")
	check(not Blueprints.build_all(bm, again, Vector2i(0, 4))["ok"], "not without the components")
	_bag(need)
	_bag({"board_" + id: 1})
	eq(Blueprints.build_all(bm, again, Vector2i(0, 4))["reason"], "Electronics workbench comes later", "nor before its time")
	for t in Quests.TIERS.size():
		for goal: Array in Quests.TIERS[t]["goals"]:
			s.goals[Quests.goal_key(t + 1, goal[0])] = true
	var r: Dictionary = Blueprints.build_all(bm, again, Vector2i(0, 4))
	check(r["ok"], "built: %s" % r["reason"])
	if not r["ok"]:
		return
	eq((s.buildings[Vector2i(0, 4)]["bread"]["parts"] as Array).size(), (d["parts"] as Array).size(), "the circuit stands there")
	check(not s.buildings[Vector2i(0, 4)]["bread"]["parts"][0].has("hot"), "with cool parts")
	eq(s.buildings[Vector2i(3, 4)].get("text"), "again: JMP again", "the program")
	eq(s.buildings[Vector2i(3, 4)].get("tag"), "Tank", "the name")
	eq(s.buildings[Vector2i(4, 4)].get("made"), "board_" + id, "the board")
	for item: String in need:
		eq(s.inventory.count(item), 0, "%s is paid" % item)
	eq(s.inventory.count("board_" + id), 0, "the board too")
	again["pieces"][0]["bread"] = {"board": "breadboard", "parts": [{"k": "gold", "h": 1}], "wires": []}
	eq(Blueprints.read(JSON.parse_string(JSON.stringify(again)))["pieces"][0]["bread"]["parts"], [], "a part that does not exist is left out")
	again["pieces"][0]["bread"]["board"] = "golden_board"
	eq(Blueprints.read(JSON.parse_string(JSON.stringify(again))), {}, "a board that does not exist spoils the plan")


## All screens in one frame, without a window: every page opens on every machine that has it.
func test_every_machine_says_something() -> void:
	_desk()
	var many: int = 0 # rows of fifteen on the level ground where a world begins
	for kind: String in BuildingDB.INFO:
		if BuildingDB.group(kind) != "Electronics" or kind == "electronics_workbench" or EraSix.MACHINES.has(kind) or EraSeven.MACHINES.has(kind) or EraEight.MACHINES.has(kind): # later ones have worlds of their own to be tried in
			continue
		_own(kind, -21 + 3 * (many % 15), 5 + 4 * (many / 15))
		many += 1
	_run(0.3)
	for c: Vector2i in s.buildings:
		var kind: String = s.buildings[c]["kind"]
		var text: String = sim.diagnose(c)
		check(text != "", "%s says what is the matter" % kind)
		var lines: Array[String] = []
		ElText.lines(sim.plant, c, lines)
		eq(ElText.opens(kind), kind in ["electronics_workbench", "electronics_housing", "sensor_controller", "motor_controller", "industrial_controller", "computer", "monitoring_station",
			"design_desk", "control_rack", "machine_interface", "item_reader", "operator_panel"], "%s opens" % kind)
		check(ElText.hook(kind, 0).is_finite() and ElText.hook(kind, 99).is_finite(), "%s has a place for cables" % kind)
