extends "res://tests/era5_case.gd"
## 0.8.5 in the world: a crane in its aisle, vehicles on their lanes, a node and a control station on one cable, a
## platform that holds a train back, and all of it saved.


func _live(cells: Array, seconds: float) -> void:
	for _i in roundi(seconds * 10.0):
		for c: Vector2i in cells:
			s.buildings[c]["heat"] = 400.0
		_go(0.1)


func _lead(from: Vector2i, to: Vector2i) -> void:
	(s.buildings[from].get_or_add("links", []) as Array).append({"to": to, "item": "data_cable", "n": 6, "fill": 0.0})
	bm.buildings_changed.emit()
	sim.refresh()


func _again() -> GameSession:
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	check(r["ok"], str(r.get("error", r.get("reason", ""))))
	return r.get("session")


func test_a_crane_carries_what_there_is() -> void:
	_pad(-6, -6, 8, 6)
	var crane: Vector2i = _put("stacker_crane", 0, 0)
	for x in range(1, 5):
		_put("crane_rail", x, 0)
		_put("storage_rack", x, -1)
	var crate: Vector2i = _put("crate", 2, 1)
	sim.refresh()
	var u: WarehouseUnit = sim.plant.boards.runs[crane]
	eq(u.places(), 24, "four metres have 24 places")
	s.buildings[crate]["items"] = {"iron_plate": 50}
	var from: int = range(1, 25).filter(func(p: int) -> bool: return not u.at(p).is_empty() and u.at(p)[0] == crate)[0]
	var racks: Array = range(1, 25).filter(func(p: int) -> bool: return u.is_rack(p))
	eq(racks.size(), 12, "each rack has three")
	for o: Array in [["N_FROM", from], ["N_TO", racks[-1]], ["N_MANY", 40], ["N_JOB", 1]]:
		u.say(o[0], o[1])
	_live([crane], 4.0)
	var half: GameSession = _again()
	check(half != null, "it can be saved while it carries")
	_live([crane], 26.0)
	eq(u.look(racks[-1]).slice(0, 2), ["iron_plate", 40], "forty lie on the shelf: %s" % u.state())
	eq(int(s.buildings[crate]["items"]["iron_plate"]), 10, "and ten are left")
	eq(int(u.core.tag("N_DONE")), 1, "the job is over")
	eq(int(Logistics.contents(s, u.at(racks[-1])[0]).get("iron_plate", 0)), 40, "who takes the rack away gets them")


func test_vehicles_bring_things() -> void:
	_pad(-6, -6, 12, 6)
	for x in range(0, 9):
		_put("agv_stop" if x in [0, 8] else "agv_lane", x, 0)
	var a: Vector2i = _put("crate", 0, 1)
	var z: Vector2i = _put("crate", 8, 1)
	var charger: Vector2i = _put("agv_charger", 0, -1)
	var office: Vector2i = _put("agv_control", 4, 1)
	s.buildings[a]["items"] = {"iron_plate": 12}
	FleetUnit.put(s, Vector2i(0, 0))
	sim.mark_dirty()
	sim.refresh()
	var u: FleetUnit = sim.plant.boards.runs[office]
	eq(u.stops.size(), 2, "both stops have a number")
	for _i in 60:
		s.buildings[charger]["heat"] = 6000.0
		_live([office], 0.1)
	check(float(s.vehicles[0]["kj"]) > 5.0, "it charges: %.1f kJ" % s.vehicles[0]["kj"])
	for o: Array in [["N_GO1", 1], ["N_DO1", 1], ["N_CMD1", 1]]:
		u.say(o[0], o[1])
	_live([office], 12.0)
	eq(FleetCore.load_of(s.vehicles[0]), 12, "it took all there was: %s" % u.core.state(s.vehicles[0]))
	for o: Array in [["N_GO1", 2], ["N_DO1", 2], ["N_CMD1", 2]]:
		u.say(o[0], o[1])
	_live([office], 4.0)
	var half: GameSession = _again()
	check(half != null and half.vehicles.size() == 1 and FleetCore.load_of(half.vehicles[0]) == 12, "it is saved on its way")
	check(not bm.remove(s.vehicles[0]["cell"])["ok"], "nobody takes the lane from under it")
	_live([office], 12.0)
	eq(int(s.buildings[z].get("items", {}).get("iron_plate", 0)), 12, "all of it arrived: %s" % u.core.state(s.vehicles[0]))


func test_a_station_rules_a_node() -> void:
	_pad(-6, -6, 8, 6)
	var desk: Vector2i = _put("control_station", 0, 0)
	var wall: Vector2i = _put("wall_display", 4, 0)
	var node: Vector2i = _put("bus_node", -3, 0)
	var sup: Vector2i = _put("plc_supply", -3, 2)
	_lead(desk, node)
	_lead(desk, wall)
	(s.buildings[sup].get_or_add("links", []) as Array).append({"to": node, "item": "sensor_cable", "n": 3, "fill": 0.0})
	bm.buildings_changed.emit()
	sim.refresh()
	var u: StationUnit = sim.plant.boards.runs[desk]
	eq(u.deploy("node FAR %d\nswitch LIGHT \"Light\"\nkeep num N\nFAR.OUT2 = LIGHT\nN = N + 1 if rise(LIGHT)\npage \"One\"\nshow N \"Times\" in \"x\"\nbar N 0..10 \"How far\"" % s.buildings[node]["node"]), "", "it takes a program")
	_live([desk, wall, sup], 2.0)
	check(u.runs(), u.state())
	u.panel.say("LIGHT", 1)
	_live([desk, wall, sup], 2.0)
	eq((sim.plant.boards.runs[node] as BusUnit).core.outs, [0, 1, 0, 0], "the node does it: %s" % sim.plant.boards.runs[node].state())
	var p: PanelUnit = sim.plant.boards.runs[wall]
	eq(p.value(p.unit(), "N"), 1, "the wall shows it: %s" % p.state())
	check(ScreenDisplay.lines(p, u, PanelUnit.pages(u.core.prog)[-1], 9).size() >= 3, "in lines")
	s.buildings[desk]["heat"] = 0.0
	_live([wall, sup], 4.0)
	eq((sim.plant.boards.runs[node] as BusUnit).core.outs, [0, 0, 0, 0], "nobody speaks: it lets go")
	eq(EraThree.ways_of("plc_supply", 3).size(), 1, "a cable with a core too many still finds a place")


func test_a_platform_that_talks() -> void:
	_pad(-8, -4, 20, 5)
	_put("rail_buffer", 0, 0, 2)
	for x in range(1, 16):
		_put("rail", x, 0)
	_put("rail_buffer", 16, 0, 0)
	var platform: Vector2i = _put("rail_station", 4, 1, 3)
	var port: Vector2i = _put("freight_port", 5, 1)
	var sup: Vector2i = _put("plc_supply", 5, 3)
	s.buildings[sup]["links"] = [{"to": port, "item": "sensor_cable", "n": 2, "fill": 0.0}]
	s.buildings[platform]["items"] = {"ore": 230}
	bm.buildings_changed.emit()
	sim.refresh()
	var t: Dictionary = sim.plant.trains.put("ore_wagon", Vector2i(4, 0))
	var u: PortUnit = sim.plant.boards.runs[port]
	_live([sup], 1.0)
	check(u.on(), u.state())
	eq(u.station, platform, "it found its platform")
	u.say("HOLD", 1)
	_live([sup], 12.0)
	var n: Dictionary = u.now()
	eq(n["train"], 1, "a wagon is there: %s" % u.state())
	check(n["cargo"] > 50, "it is filled while it waits: %d" % n["cargo"])
	eq(int(n["cargo"]) + int(n["stock"]), 230, "nothing comes or goes otherwise")
	check(sim.plant.trains._held(t), "and may not leave")
	u.say("HOLD", 0)
	check(not sim.plant.trains._held(t), "now it may")
	u.say("N_MODE", 1)
	eq(int(s.buildings[platform]["set"]), 1, "the platform empties wagons now")
	eq(_again().buildings[port]["told"], [0, 0, 1], "it is saved")


func test_the_lists_hold_together() -> void:
	for id: String in EraSevenRecipes.RECIPES:
		var r: Dictionary = RecipeDB.RECIPES[id]
		check(BuildingDB.INFO.has(r["at"]), "%s is made somewhere" % id)
		for side: String in ["in", "out"]:
			for item: String in r[side]:
				check(ItemDB.is_item(item), "%s: there is %s" % [id, item])
	var free: Dictionary = {}
	for t: Dictionary in EraSeven.STAGES:
		for id: String in t["unlocks"]:
			check(ItemDB.is_item(id) and not free.has(id), "%s is unlocked once" % id)
			free[id] = true
	for id: String in EraSeven.MACHINES.keys() + EraSevenItems.ITEMS.keys():
		check(free.has(id), "%s belongs to a phase" % id)
		check(RecipeDB.RECIPES.has(id), "%s can be made" % id)
		check(ResourceLoader.exists("res://visuals/icons/%s.png" % id), "%s has a picture" % id)
	for tier: int in EraSeven.STAGE_OF:
		check(Quests.TIERS[EraSeven.STAGE_OF[tier] - 1]["name"] in ["One cable for all", "The warehouse"], "plans of part %d come with their phase" % tier)
	for t in range(1, Quests.TIERS.size() + 2):
		check(Quests.place_name(t) != "", "phase %d has a name" % t)
	for id: String in PlanBook.all():
		for item: String in PlanBook.of(id)["with"]:
			check(ItemDB.is_item(item), "%s names %s" % [id, item])
