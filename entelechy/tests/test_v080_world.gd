extends "res://tests/era5_case.gd"
## 0.8.0 in the world: a controller with its row, an axis, a table, robots that carry and build, and all of it saved.


func _feed(c: Vector2i) -> void: # as if its cable brought what it needs
	s.buildings[c]["heat"] = 300.0


func _live(cells: Array, seconds: float) -> void:
	for _i in roundi(seconds * 10.0):
		for c: Vector2i in cells:
			_feed(c)
		_go(0.1)


func test_a_row_becomes_one_controller() -> void:
	_pad(-6, -6, 6, 6)
	var sup: Vector2i = _put("plc_supply", 0, -1)
	var cpu: Vector2i = _put("plc_cpu", 0, 0)
	var ins: Vector2i = _put("plc_inputs", 0, 1)
	var outs: Vector2i = _put("plc_outputs", 0, 2)
	var rel: Vector2i = _put("plc_relays", 0, 3)
	var pan: Vector2i = _put("hmi_panel", 0, 4)
	sim.refresh()
	eq(PlcRack.row(s, cpu)["slots"], [ins, outs, rel], "three modules with channels")
	var u: PlcUnit = sim.plant.boards.runs[cpu]
	eq(u.deploy("key GO \"Go\"\nswitch AUTO \"Auto\"\nout A 2.1\nout K 3.2\nkeep num N\nA = AUTO\nK = AUTO\nN = N + 1 if rise(AUTO)\nshow N \"Times\""), "", "it takes a program")
	_live([sup], 2.0)
	check(u.runs(), u.state())
	(sim.plant.boards.runs[pan] as PanelUnit).say("AUTO", 1)
	_live([sup], 1.0)
	eq(u.core.get_("A"), 1, "the screen in its row reaches it")
	near(ElGadgets.at(sim.plant.current.by_cell[outs], 2), 10.0, 0.6, "10 V stand at its first output")
	eq(int(s.buildings[rel].get("rel", 0)), 2, "the second contact is closed")
	check(u.deploy("out A 2.1\nA = !A") != "", "nothing is changed while it runs")
	s.buildings[cpu]["paused"] = true
	_live([sup], 0.5)
	eq(int(s.buildings[rel].get("rel", 0)), 0, "stopped, everything is off")
	check(u.deploy("in S 1.2\nout A 2.1\nA = S") == "", "one with an input")
	s.buildings[cpu].erase("paused")
	_live([sup], 0.5)
	check(u.state().begins_with("SENSOR MISSING") and u.state().contains("module 1 channel 2, S"), u.state())
	s.buildings[ins]["links"] = [{"to": outs, "item": "insulated_cable", "a": 3, "b": 2, "n": 1, "fill": 0.0}]
	bm.buildings_changed.emit()
	sim.refresh()
	_live([sup], 0.5)
	check(u.state().begins_with("RUNS"), "wired: " + u.state())
	s.buildings[cpu]["paused"] = true
	_live([sup], 0.5)
	check(u.deploy("out A 1.1\nA = !A") == "", "stopped it takes a new one")
	s.buildings[cpu].erase("paused")
	_live([sup], 0.5)
	check(u.state().begins_with("WRONG MODULE"), u.state())
	s.buildings[sup]["heat"] = 0.0
	_go(1.0)
	check(not u.runs(), "without current it stands")


## Nobody lets a key go but the controller: START, STOP, START has to work, and a seen alarm must not hide the next one.
func test_a_key_on_the_glass_comes_up_again() -> void:
	_pad(-6, -6, 6, 6)
	var sup: Vector2i = _put("plc_supply", 0, -1)
	var cpu: Vector2i = _put("plc_cpu", 0, 0)
	var pan: Vector2i = _put("hmi_panel", 0, 1)
	sim.refresh()
	var u: PlcUnit = sim.plant.boards.runs[cpu]
	eq(u.deploy("key START \"Start\"\nkey STOP \"Stop\"\nswitch HOT \"Hot\"\nbit RUN\nnum TIMES\nRUN = (START | RUN) & !STOP\nTIMES = TIMES + 1 if rise(RUN)\nalarm WARM if HOT \"Warm\""), "", "it takes a program")
	_live([sup], 2.0)
	var glass: PanelUnit = sim.plant.boards.runs[pan]
	for k: String in ["START", "STOP", "START", "STOP", "START"]:
		glass.say(k, 1)
		_live([sup], 1.0)
		eq(u.core.get_("RUN"), int(k == "START"), k)
	eq(u.core.get_("TIMES"), 3, "three times on")
	for turn in 2:
		glass.say("HOT", 1)
		_live([sup], 1.0)
		eq(u.core.get_("WARM.new"), 1, "alarm %d asks to be seen" % (turn + 1))
		glass.say("ACK", 1)
		_live([sup], 1.0)
		eq(u.core.get_("WARM.new"), 0, "and is seen")
		glass.say("HOT", 0)
		_live([sup], 1.0)


func test_controllers_speak_over_a_cable() -> void:
	_pad(-6, -6, 6, 6)
	var cells: Array = []
	var units: Array = []
	for x: int in [-3, 3]:
		cells.append(_put("plc_supply", x, -1))
		_put("plc_cpu", x, 0)
	sim.refresh()
	var a: Vector2i = Vector2i(-3, 0)
	var b: Vector2i = Vector2i(3, 0)
	s.buildings[a]["links"] = [{"to": b, "item": "data_cable", "n": 6, "fill": 0.0}]
	bm.buildings_changed.emit()
	sim.refresh()
	for c: Vector2i in [a, b]:
		units.append(sim.plant.boards.runs[c])
	eq(units[0].deploy("node OTHER %d\nnum GOT\nbit THERE\nGOT = OTHER.N_LEVEL\nTHERE = valid(OTHER)" % int(s.buildings[b]["node"])), "", "one asks")
	eq(units[1].deploy("set N_LEVEL 0..100 = 42 \"Level\"\nbit X\nX = N_LEVEL > 1"), "", "one has it")
	_live(cells, 4.0)
	eq(units[0].core.get_("GOT"), 42, "and gets it: %s" % units[0].state())
	eq(units[0].core.get_("THERE"), 1, "it knows that the other is there")
	s.buildings[b]["paused"] = true
	_live(cells, 4.0)
	eq(units[0].core.get_("THERE"), 0, "and when it is not")


func test_a_robot_carries_and_is_saved() -> void:
	_pad(-6, -6, 6, 6)
	var r: Vector2i = _put("cartesian_robot", 0, 0)
	var from: Vector2i = _put("crate", 2, -1)
	var to: Vector2i = _put("fixture_table", 2, 1)
	s.buildings[from]["items"] = {"copper_plate": 6}
	s.buildings[r]["links"] = [{"to": _put("wall_terminal", -2, 0), "item": "insulated_cable", "n": 2, "fill": 0.0}]
	bm.buildings_changed.emit()
	sim.refresh()
	var u: RobotUnit = sim.plant.boards.runs[r]
	eq(u.deploy("arm cartesian\nuse electric_gripper\nplace A crate 2 -1\nplace B any 2 1\nhome\nN:\npick A any\nput B\ngo N"), "", "it takes a program")
	check(u.deploy("arm scara\nhome").contains("scara"), "but not one for another arm")
	u.deploy("arm cartesian\nuse electric_gripper\nplace A crate 2 -1\nplace B any 2 1\nhome\nN:\npick A any\nput B\ngo N")
	u.core.s["tool"] = "electric_gripper"
	_live([r], 14.0)
	var n: int = int(s.buildings[to].get("items", {}).get("copper_plate", 0))
	check(n >= 1, "it carries: %s" % u.state())
	var sum: Callable = func(x: GameSession) -> int: return int(x.buildings[from]["items"].get("copper_plate", 0)) + int(x.buildings[to].get("items", {}).get("copper_plate", 0)) + (int(x.buildings[r]["robot"]["many"]) if x.buildings[r]["robot"]["held"] != "" else 0)
	eq(sum.call(s), 6, "nothing is lost or made")
	while u.core.s["held"] == "":
		_live([r], 0.1)
	var again: GameSession = _again()
	check(again != null, "it can be saved while it holds something")
	if again != null:
		eq(sum.call(again), 6, "and all is there after loading")
		eq(again.buildings[r]["robot"]["held"], "copper_plate", "in its hand too")
	_live([r], 60.0)
	eq(int(s.buildings[to]["items"]["copper_plate"]), 4, "the table holds four")
	check(int(Logistics.contents(s, r).get("electric_gripper", 0)) == 1 and int(Logistics.contents(s, r).get("copper_plate", 0)) == 1, "taken down it gives back tool and piece")


## LEFT, RIGHT and FRONT are the robot's own: turned, it takes them along.
func test_the_first_programs_in_every_direction() -> void:
	_pad(-6, -6, 6, 6)
	for rot in 4:
		var r: Vector2i = _put("cartesian_robot", 0, 0, rot)
		var at: Callable = func(ahead: int, right: int) -> Vector2i: return BuildingDB.turned(Vector2i(ahead, right), rot)
		var box: Dictionary = {}
		for x: Array in [["RIGHT", 1, 1], ["LEFT", 1, -1], ["FRONT", 2, 0]]:
			box[x[0]] = _put("crate", at.call(x[1], x[2]).x, at.call(x[1], x[2]).y)
			s.buildings[box[x[0]]]["items"] = {}
		s.buildings[r]["links"] = [{"to": _put("wall_terminal", at.call(-3, 0).x, at.call(-3, 0).y), "item": "insulated_cable", "n": 3, "fill": 0.0}]
		bm.buildings_changed.emit()
		sim.refresh()
		var u: RobotUnit = sim.plant.boards.runs[r]
		u.core.s["tool"] = "electric_gripper"
		for id: String in ["ST-R1", "ST-R2"]:
			var from: String = "RIGHT" if id == "ST-R1" else "LEFT"
			s.buildings[box["RIGHT"]]["items"] = {"copper_plate": 2}
			s.buildings[box["LEFT"]]["items"] = {"copper_plate": 2}
			s.buildings[box["FRONT"]]["items"] = {}
			s.buildings[r]["paused"] = true
			_live([r], 4.0)
			eq(u.deploy(Starters.text(id, "cartesian_robot", Starters.values(id, "cartesian_robot", null))), "", "%s is taken" % id)
			eq(StarterCheck.lacks(sim.plant, r, "robot", s.buildings[r]["text"]), PackedStringArray(), "nothing is missing for it")
			s.buildings[r].erase("paused")
			_live([r], 60.0)
			eq(int(s.buildings[box["FRONT"]]["items"].get("copper_plate", 0)), 2, "%s turned %d: %s" % [id, rot, u.state()])
			eq(int(s.buildings[box[from]]["items"].get("copper_plate", 0)), 0, "%s takes from %s" % [id, from])
			eq(int(s.buildings[box["LEFT" if from == "RIGHT" else "RIGHT"]]["items"].get("copper_plate", 0)), 2, "and from nowhere else")
		for c: Vector2i in box.values() + [r, at.call(-3, 0)]:
			bm.remove(c)


func test_twenty_stay_twenty_and_it_knows_whose_turn_it_is() -> void:
	_pad(-6, -6, 6, 6)
	var r: Vector2i = _put("cartesian_robot", 0, 0)
	var box: Array = [_put("crate", 1, -1), _put("crate", 1, 1), _put("crate", 2, 0)]
	s.buildings[box[2]]["items"] = {"copper_plate": 20}
	s.buildings[r]["links"] = [{"to": _put("wall_terminal", -3, 0), "item": "insulated_cable", "n": 3, "fill": 0.0}]
	bm.buildings_changed.emit()
	sim.refresh()
	var u: RobotUnit = sim.plant.boards.runs[r]
	u.core.s["tool"] = "electric_gripper"
	eq(u.deploy(Starters.text("ST-R3", "cartesian_robot", Starters.values("ST-R3", "cartesian_robot", null))), "", "it is taken")
	var n: Callable = func(k: int) -> int: return int((s.buildings[box[k]]["items"] as Dictionary).get("copper_plate", 0))
	for round_ in 40:
		_live([r], 10.0)
		eq(n.call(0) + n.call(1) + n.call(2) + (int(u.core.s["many"]) if u.core.s["held"] != "" else 0), 20, "twenty are twenty")
		check(absi(n.call(0) - n.call(1)) <= 1, "in turn: %d and %d" % [n.call(0), n.call(1)])
		if round_ == 7:
			var side: int = u.core.core.get_("SIDE")
			_reload()
			sim.refresh()
			u = sim.plant.boards.runs[r]
			eq(u.core.core.get_("SIDE"), side, "after loading it knows whose turn it is")
	eq([n.call(0), n.call(1), n.call(2)], [10, 10, 0], "ten on each side: %s" % u.state())


func _again() -> GameSession:
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	check(r.get("ok", false), str(r.get("reason", "")))
	return r.get("session")


func test_an_axis_and_a_table() -> void:
	_pad(-6, -6, 10, 6)
	var a: Vector2i = _put("linear_axis", 0, 0)
	var to: Vector2i = _put("crate", 4, 0)
	sim.refresh()
	var m: MotionUnit = sim.plant.boards.runs[a]
	check(sim.logistics.give(a, "copper_plate", a), "a piece is put on")
	check(not sim.logistics.give(a + Vector2i(2, 0), "copper_plate", a), "but only at its near end")
	var p: CircuitNet.Part = CircuitNet.Part.new()
	for _i in 7:
		p.posts.append(ElPost.new())
	p.posts[0].volts = 9.0
	p.posts[1].volts = 10.0
	for _i in 200:
		_feed(a)
		m._axis(p)
	eq(int(s.buildings[to].get("items", {}).get("copper_plate", 0)), 1, "it is handed on at the far end: %s" % m.state())
	var t: Vector2i = _put("indexing_table", 0, 3)
	var out: Vector2i = _put("crate", 2, 3)
	sim.refresh()
	var tm: MotionUnit = sim.plant.boards.runs[t]
	check(sim.logistics.give(t, "steel_plate", t), "the table takes one from behind")
	check(not sim.logistics.give(t, "steel_plate", t), "and has no second place there")
	for k in 120:
		p.posts[0].volts = 10.0
		p.posts[1].volts = 0.0 if float(s.buildings[t].get("x", 0.0)) < 2.0 else 10.0
		if float(s.buildings[t].get("x", 0.0)) >= 2.0:
			p.posts[0].volts = 0.0
		_feed(t)
		tm._table(p)
	eq(int(s.buildings[out].get("items", {}).get("steel_plate", 0)), 1, "two quarters on it is in front: %s" % tm.state())


func test_the_lists_hold_together() -> void:
	for id: String in EraSixRecipes.all():
		var r: Dictionary = RecipeDB.RECIPES[id]
		check(BuildingDB.INFO.has(r["at"]), "%s is made somewhere" % id)
		for side: String in ["in", "out"]:
			for item: String in r[side]:
				check(ItemDB.is_item(item), "%s: there is %s" % [id, item])
	for kind: String in EraSix.MACHINES:
		check(RecipeDB.RECIPES.has(kind), "%s can be made" % kind)
	for id: String in EraSixItems.ITEMS:
		check(RecipeDB.RECIPES.has(id), "%s can be made" % id)
	var free: Dictionary = {}
	for t: Dictionary in EraSix.STAGES:
		for id: String in t["unlocks"]:
			check(ItemDB.is_item(id), "%s is unlocked and exists" % id)
			check(not free.has(id), "%s once" % id)
			free[id] = true
	for id: String in EraSix.MACHINES.keys() + EraSixItems.ITEMS.keys():
		check(free.has(id), "%s belongs to a phase" % id)
	check(RecipeDB.at("assembly_station").size() > 100, "a robot can put together what the assemblers do")
	eq(Quests.TIERS[EraSix.FIRST]["name"], "Modular controllers", "the first phase of the era")
	for id: String in PlanBook.all():
		for item: String in PlanBook.of(id)["with"]:
			check(ItemDB.is_item(item), "%s names %s" % [id, item])
		check(BlueprintBook.FAMILIES.has(PlanBook.of(id)["family"]), "%s has a family" % id)


## The current goes while a robot carries: with it back and RESET, no official program stands there with full hands.
func test_official_robots_go_on_after_the_current_was_gone() -> void:
	for id: String in PlanBook.all():
		var sort: String = PlanBook.of(id)["sort"]
		var v: Dictionary = PlanBook.values(id, {})
		if not sort in ["cell", "robot"] or CellBench.new(sort, PlanBook.text(id, v)).robots.is_empty():
			continue
		for nth in [1, 3]:
			var b: CellBench = CellBench.new(sort, PlanBook.text(id, v))
			b.step()
			for word: String in String(PlanBook.tests(id, v)[0]["x"]).split(" ", false):
				if word.begins_with("wait=") or word.contains("?"):
					break
				b.token(word)
			for name: String in b.robots:
				var r: RobotCore = b.robots[name]
				var seen: int = 0
				var was: String = r.s["held"]
				for _i in 900:
					b.step()
					seen += int(r.s["held"] != "" and was == "")
					was = r.s["held"]
					if seen == nth:
						break
				if seen < nth:
					continue
				b.token("power=0")
				b.token("wait=2")
				b.token("power=1")
				b.token("%s.reset^" % name)
				b.token("wait=100")
				check(not r.s["fault"].contains("holds something"), "%s %s, piece %d: %s" % [id, name, nth, r.state()])
