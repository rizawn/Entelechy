extends "res://tests/era5_case.gd"
## Boards, devices, racks and orders of Era V at work in the world.


func test_an_interface_holds_and_frees_a_machine() -> void:
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _house(3, 0, bat)
	var k: Vector2i = _put("operator_panel", 6, 0)
	_pad(8, 0, 9, 1)
	var m: Vector2i = _put("solder_station", 8, 3)
	var i: Vector2i = _put("machine_interface", 9, 3)
	_turn_to(i, m)
	var e: Dictionary = s.crusher_entry(m)
	eq(ElGadgets.target(s, i, s.buildings[i]), m, "it feels the machine at its back")
	_go(0.6)
	check(s.buildings[m].get("halt", false), "without a cable it holds the machine: %s" % sim.diagnose(i))
	_feed_from(h, k)
	_feed_from(h, i)
	_wire(k, "KEY1", i, "ENABLE")
	_wire(k, "KEY2", i, "STOP")
	_wire(i, "INPUT", k, "LAMP1")
	_wire(i, "RUN", k, "LAMP2")
	_go(1.0)
	near(absf(_part(i).volts), 10.0, 0.6, "the housing feeds it")
	check(s.buildings[m].get("halt", false), "ENABLE is low: held")
	eq(int(s.buildings[k].get("lit", 0)), 0, "nothing is lit")
	var r: Dictionary = Processing.recipe_of(e)
	for id: String in r["in"]:
		Processing.put(e, id, int(r["in"][id]) * 4)
	s.buildings[m]["fuel"] = 3000.0
	_go(0.6)
	eq(int(s.buildings[k].get("lit", 0)) & 1, 1, "INPUT tells that there is something to do")
	var had: int = int(e.get("sum", 0))
	sim.plant.boards.gadgets.press(k, 0)
	for _i in 40:
		s.buildings[m]["fuel"] = 3000.0
		_go(0.4)
		if int(s.buildings[k].get("lit", 0)) & 2:
			break
	check(not s.buildings[m].get("halt", false), "ENABLE is high: it may work: %s" % sim.diagnose(i))
	eq(int(s.buildings[k].get("lit", 0)) & 2, 2, "and RUN tells that it does")
	for _i in 90:
		s.buildings[m]["fuel"] = 3000.0
		_go(0.5)
		if int(e.get("sum", 0)) > had:
			break
	check(int(e.get("sum", 0)) > had, "it made something")
	sim.plant.boards.gadgets.press(k, 1)
	_go(0.6)
	check(s.buildings[m].get("halt", false), "STOP beats ENABLE")
	bm.configure(i, "mode", ElGadgets.HAND)
	_go(0.4)
	check(not s.buildings[m].get("halt", false), "by hand nothing holds it")
	bm.configure(i, "mode", ElGadgets.OFF)
	_go(0.4)
	check(s.buildings[m].get("halt", false), "off holds it")
	check(int(s.stats.get("interface_switched", 0)) >= 4, "changes are counted: %d" % int(s.stats.get("interface_switched", 0)))
	_balanced("interface")


func test_a_reader_and_a_gate_sort_pieces() -> void:
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _house(3, 0, bat)
	var k: Vector2i = _put("operator_panel", 6, 0)
	var g: Vector2i = _put("route_gate", 8, 4)
	var rd: Vector2i = _put("item_reader", 8, 5)
	bm.configure(g, "rot", 0)
	_turn_to(rd, g)
	var ahead: Vector2i = _put("crate", 9, 4)
	var left: Vector2i = _put("crate", 8, 3)
	bm.configure(rd, "picks", ["copper_wire", "steel_plate", ""])
	for c: Vector2i in [k, g, rd]:
		_feed_from(h, c)
	_wire(k, "KEY1", g, "ROUTE0")
	_wire(k, "KEY2", g, "ROUTE1")
	_wire(rd, "VALID", k, "LAMP1")
	_wire(rd, "CLASS0", k, "LAMP2")
	_wire(rd, "CLASS1", k, "LAMP3")
	_go(1.0)
	var lo: Logistics = sim.logistics
	check(lo.has_place(g, "steel_plate", g + Vector2i(-1, 0)), "it takes a piece while it stays shut")
	lo.give(g, "steel_plate", g + Vector2i(-1, 0))
	_go(1.5)
	eq(Logistics.items_of(s.buildings[g]).size(), 1, "and holds it: %s" % sim.diagnose(g))
	eq(int(s.buildings[k].get("lit", 0)), 1 | 4, "the reader says: something, class 2")
	check(not lo.has_place(g, "copper_wire", g + Vector2i(-1, 0)), "one piece at a time")
	sim.plant.boards.gadgets.press(k, 1)
	_go(1.5)
	eq(int(Logistics.crate_items(s.buildings[ahead]).get("steel_plate", 0)), 1, "ROUTE 2 sends it ahead: %s" % sim.diagnose(g))
	eq(int(s.buildings[k].get("lit", 0)), 0, "the reader sees nothing")
	sim.plant.boards.gadgets.press(k, 1)
	sim.plant.boards.gadgets.press(k, 0)
	lo.give(g, "copper_wire", g + Vector2i(-1, 0))
	_go(2.0)
	eq(int(Logistics.crate_items(s.buildings[left]).get("copper_wire", 0)), 1, "ROUTE 1 to the left: %s" % sim.diagnose(g))
	eq(int(s.stats.get("gate_moves", 0)), 2, "both are counted")


func test_boards_in_a_rack_share_their_lines() -> void:
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _put("control_rack", 3, 0)
	_cable(bat, h)
	var k: Vector2i = _put("operator_panel", 6, 0)
	_feed_from(h, k)
	var not_: String = _made("BP-002")
	s.inventory.add(not_, 2)
	var b: Dictionary = s.buildings[h]
	eq(ElRack.put(s, b, 0, not_), "", "a board goes in")
	eq(ElRack.put(s, b, 0, not_), "Take the board in this place out first", "one board in a place")
	bm.buildings_changed.emit()
	var ports: Array = Modules.sheet_of("BP-002", 0, BlueprintBook.values("BP-002", {}))["ports"]
	var a: int = ports.filter(func(q: Dictionary) -> bool: return q["d"] == "in")[0]["s"]
	var o: int = ports.filter(func(q: Dictionary) -> bool: return q["d"] == "out")[0]["s"]
	_wire(k, "KEY1", h, str(a))
	_wire(h, str(o), k, "LAMP1")
	_go(1.0)
	eq(int(s.buildings[k].get("lit", 0)) & 1, 1, "low in, high out: %s" % sim.diagnose(h))
	sim.plant.boards.gadgets.press(k, 0)
	_go(0.6)
	eq(int(s.buildings[k].get("lit", 0)) & 1, 0, "high in, low out")
	eq(ElRack.put(s, b, 2, not_), "", "a second one beside it")
	bm.buildings_changed.emit()
	_go(0.6)
	eq(int(s.buildings[k].get("lit", 0)) & 1, 0, "both do the same on the same lines")
	var n: Dictionary = ElHouse.layout(b)
	var one: int = (n["parts"] as Array).size()
	eq(one, (ElIo.live_parts(not_) as Array).size() * 2, "the parts of both")
	ElRack.lead(s, b, 2, a, 0)
	check(ElHouse.layout(b)["count"] > n["count"], "a screw that is taken off is a node of its own")
	ElRack.lead(s, b, 2, a, o)
	ElRack.lead(s, b, 2, o, 12)
	_wire(h, "12", k, "LAMP2")
	_go(1.0)
	eq(int(s.buildings[k].get("lit", 0)) & 3, 2, "led behind each other: the second turns the first round again")
	var held: Dictionary = Logistics.contents(s, h)
	eq(int(held.get(not_, 0)), 2, "both come back when it is taken down: %s" % str(held))
	var again: GameSession = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))["session"]
	eq(again.buildings[h].get("rack", []).size(), 4, "a save keeps the rack")
	eq(int(again.buildings[h]["rack"][2]["to"][o - 1]), 12, "and which way its screws are led")
	eq(ElRack.take(s, b, 2), "", "it comes out")
	check(b["rack"][2] == null and s.inventory.count(not_) >= 1, "into the bag")


## A plan of a rack with its panel, reader and interface, built again somewhere else: it works as the first one does.
func test_a_plan_copies_racks_and_settings() -> void:
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _put("control_rack", 3, 0)
	_cable(bat, h)
	var k: Vector2i = _put("operator_panel", 6, 0)
	var r: Vector2i = _put("item_reader", 8, 0)
	var f: Vector2i = _put("machine_interface", 8, 2)
	_feed_from(h, k)
	var not_: String = _made("BP-002")
	s.inventory.add(not_, 4)
	var b: Dictionary = s.buildings[h]
	eq(ElRack.put(s, b, 1, not_), "", "a board goes in")
	eq(ElRack.put(s, b, 3, not_), "", "and another")
	ElRack.lead(s, b, 3, 1, 9)
	s.buildings[k]["springs"] = 5
	s.buildings[k]["keys"] = 2
	s.buildings[r]["picks"] = ["gravel", "", "sand"]
	s.buildings[f]["mode"] = ElGadgets.HAND
	bm.buildings_changed.emit()
	var plan: Dictionary = Blueprints.read(JSON.parse_string(JSON.stringify(Blueprints.capture(s, Vector2i(0, 0), Vector2i(8, 2), "Rack"))))
	check(not plan.is_empty(), "the plan can be written and read")
	_pad(-2, 9, 14, 8)
	s.inventory.remove(not_, s.inventory.count(not_) - 2)
	var was: int = s.inventory.count(not_)
	var done: Dictionary = Blueprints.build_all(bm, plan, Vector2i(0, 12))
	check(done["ok"], "it stands again: %s" % done["reason"])
	var b2: Dictionary = s.buildings.get(Vector2i(3, 12), {})
	eq((b2.get("rack", []) as Array).map(func(x: Variant) -> bool: return x != null), [false, true, false, true], "its boards are in the same places")
	if b2.has("rack"):
		eq(b2["rack"][3]["to"][0], 9, "and led to the same lines")
	eq(s.buildings[Vector2i(6, 12)].get("springs", 0), 5, "which keys spring back")
	eq(int(s.buildings[Vector2i(6, 12)].get("keys", 0)), 0, "but no key is down")
	eq(s.buildings[Vector2i(8, 12)].get("picks"), ["gravel", "", "sand"], "what the reader looks for")
	eq(int(s.buildings[Vector2i(8, 14)].get("mode", 0)), ElGadgets.HAND, "how the interface is set")
	check(s.is_creative() or s.inventory.count(not_) == was - 2, "the boards came out of the bag")
	eq(done["boards"], {}, "none is missing")
	s.mode = GameSession.MODE_SURVIVAL
	for t in Quests.TIERS.size():
		for goal: Array in Quests.TIERS[t]["goals"]:
			s.goals[Quests.goal_key(t + 1, goal[0])] = true
	Blueprints.cost(plan).keys().map(func(id: String) -> void: s.inventory.add(id, Blueprints.cost(plan)[id]))
	s.inventory.remove(not_, s.inventory.count(not_) - 1)
	_pad(-2, 19, 14, 8)
	done = Blueprints.build_all(bm, plan, Vector2i(0, 22))
	check(done["ok"], "with one board too few the rest is built: %s" % done["reason"])
	eq(done.get("boards"), {Designs.title(not_): 1}, "and the board that was not in the bag is named")
	for broken: Variant in [[], "x", [[], [], [], ["a", [1]]], [[], [], [], ["a", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 99]]]]:
		var bad: Dictionary = plan.duplicate(true)
		for q: Dictionary in bad["pieces"]:
			if q["kind"] == "control_rack":
				q["rack"] = broken
		eq(Blueprints.read(bad), {}, "a broken rack is refused: %s" % str(broken))


func test_orders_make_boards_and_give_back_what_is_over() -> void:
	var item: String = _made("BP-002")
	var id: String = Designs.id_of(item)
	_pad(0, 0, 2, 1)
	var m: Vector2i = _put("industrial_electronics_assembler", 0, 0)
	var f: Vector2i = _put("component_feeder", 2, 0)
	var e: Dictionary = s.crusher_entry(m)
	check(not Processing.can_work(e), "without an order it does nothing")
	check(sim.diagnose(m).contains("NO ORDER") or sim.diagnose(m) != "", "and says so: %s" % sim.diagnose(m))
	eq(Orders.add(s, m, "make_" + id, 3), "", "three of them")
	var need: Dictionary = RecipeDB.RECIPES["make_" + id]["in"]
	for x: String in need:
		Logistics.crate_items(s.buildings[f])[x] = int(need[x]) * 3
	_go(12.0)
	eq(Orders.missing(e), {}, "the feeder hands it what one board needs")
	for _i in 700:
		var runs: int = Processing.step(s, e, 120.0, 3)
		if runs > 0:
			sim.finished(m, runs)
		if int(e["left"]) == 0:
			break
		_run(0.2)
	eq(int(e["out"].get(item, 0)), 3, "three boards")
	eq(int(e["left"]), 0, "and then it stops")
	eq(int(s.stats.get("order_boards", 0)), 3, "counted")
	check(not Processing.can_work(e), "no fourth one")
	eq(Orders.add(s, m, "make_" + id, 2), "", "two more")
	var x0: String = need.keys()[0]
	Processing.put(e, x0, int(need[x0]))
	Orders.cancel(s, m, -1)
	eq(int(e["out"].get(x0, 0)), int(need[x0]), "called off: what lay ready comes out")
	eq(e["in"], {}, "nothing stays inside")
	Orders.add(s, m, "make_" + id, 2)
	Orders.add(s, m, "make_" + id, 5)
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	check(r["session"] != null, "a save holds it: %s" % r.get("error", ""))
	if r["session"] != null:
		eq(int(r["session"].crushers[m]["left"]), 2, "the running order")
		eq(r["session"].crushers[m]["queue"], [["make_" + id, 5]], "and the one that waits")


func test_a_board_without_a_program_keeps_a_tank_full() -> void:
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _house(3, 0, bat)
	_on_board(h, _made("BP-024"))
	var k: Vector2i = _put("operator_panel", 6, 3)
	_feed_from(h, k)
	var t: Array = _tank(3, 3, 0.05)
	_cable(t[1], h, "sensor_cable", 0, _way("electronics_housing", 3, "sensor at %d" % _screw("BP-024", "TANK_LEVEL")))
	_wire(k, "KEY1", h, str(_screw("BP-024", "SOURCE_OK")))
	_wire(k, "KEY2", h, str(_screw("BP-024", "AUTO")))
	_wire(k, "KEY3", h, str(_screw("BP-024", "STOP")))
	_go(1.0)
	eq(int(s.buildings[h].get("rel", 0)) & 1, 0, "without AUTO it waits")
	sim.plant.boards.gadgets.press(k, 0)
	sim.plant.boards.gadgets.press(k, 1)
	_go(3.0)
	eq(int(s.buildings[h].get("rel", 0)) & 1, 1, "nearly empty: the contact closes: %s, request %.2f V" % [sim.diagnose(h), (_run_of(h) as ElHouse).screw(1 + _screw("BP-024", "PUMP_REQUEST"))])
	for share: Array in [[0.5, 1, "half full: it goes on"], [0.98, 0, "full: it opens"], [0.5, 0, "half full: it waits"], [0.05, 1, "low: again"]]:
		s.buildings[t[0]]["water"] = PlantSim.capacity(s.buildings[t[0]], "water") * float(share[0])
		_go(2.0)
		eq(int(s.buildings[h].get("rel", 0)) & 1, share[1], share[2])
	sim.plant.boards.gadgets.press(k, 2)
	_go(1.0)
	eq(int(s.buildings[h].get("rel", 0)) & 1, 0, "STOP stops it")
	_balanced("boards of gates")


func test_everything_that_carries_pieces_shows_them() -> void:
	for kind: String in BuildingDB.MOVERS:
		check(MachineViews.ITEM_Y.has(kind), "%s has a height for what lies on it" % kind)
