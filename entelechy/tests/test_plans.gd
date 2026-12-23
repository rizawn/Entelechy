extends "res://tests/plant_case.gd"
## Blueprints: layout and settings only, all or nothing, turned, saved, untrusted files.

const BOOK: String = "user://test_plans.json"


## A two-storey corner with machines, a full crate, a cable and a belt.
func _yard() -> void:
	_put("crank", 0, 0)
	_put("shaft", 1, 0)
	var crate: Vector2i = _put("crate", 3, 1)
	s.buildings[crate]["items"] = {"ore": 50}
	var sorter: Vector2i = _put("sorter", 0, 3, 1)
	bm.configure(sorter, "filter", "stone")
	var meter: Vector2i = _put("electric_meter", 2, 3)
	var lamp: Vector2i = _put("electric_lamp", 2, 5)
	_link(meter, lamp, "insulated_cable")
	for rot in 4:
		_put("post", 4, 3, rot)
	_put("floor", 4, 3, 0, 1)
	_put("conveyor", 4, 3, 2, 1)
	bm.level = 0


func _survival(items: Dictionary) -> void:
	s.mode = GameSession.MODE_SURVIVAL
	Quests.grant_legacy(s)
	for t in Quests.TIERS.size() - 1:
		for g: Array in Quests.TIERS[t]["goals"]:
			s.goals[Quests.goal_key(t + 1, g[0])] = true
	for id: String in items:
		eq(s.inventory.add(id, items[id]), items[id], "room for %s" % id)


func test_plan_copies_layout_never_contents() -> void:
	_yard()
	var plan: Dictionary = Blueprints.capture(s, Vector2i(5, 6), Vector2i(0, 0), "Corner")
	eq((plan["pieces"] as Array).size(), 12, "all pieces")
	check(not JSON.stringify(plan).contains("ore"), "no stock in the plan")
	var need: Dictionary = Blueprints.cost(plan)
	eq(int(need["insulated_cable"]), 2, "the cable is paid for")
	_survival(need)
	var before: int = s.buildings.size()
	var at: Vector2i = Vector2i(8, 0)
	check(not Blueprints.build_all(bm, plan, Vector2i(2, 0))["ok"], "not over other machines")
	eq(s.buildings.size(), before, "nothing was built")
	eq(Blueprints.missing(s, plan), {}, "nothing was paid")
	var r: Dictionary = Blueprints.build_all(bm, plan, at)
	check(r["ok"], "built: %s" % r["reason"])
	eq((r["built"] as Array).size(), 12, "every piece")
	for id: String in need:
		eq(s.inventory.count(id), 0, "%s paid once" % id)
	check(Logistics.crate_items(s.buildings[at + Vector2i(3, 1)]).is_empty(), "the new crate is empty")
	eq(s.buildings[at + Vector2i(0, 3)].get("filter"), "stone", "the sorter is set")
	eq(s.buildings[at + Vector2i(2, 3)]["links"][0]["to"], at + Vector2i(2, 5), "cable to the new lamp")
	check(s.buildings.has(BuildingDB.on_storey(at + Vector2i(4, 3), 1)), "conveyor upstairs")
	check(not Blueprints.build_all(bm, plan, Vector2i(-8, 0))["ok"], "a second one costs again")


func test_plan_turns() -> void:
	_yard()
	var plan: Dictionary = Blueprints.capture(s, Vector2i.ZERO, Vector2i(5, 6), "Corner")
	var t: Dictionary = plan
	for n in 4:
		t = Blueprints.turned(t)
		var at: Vector2i = [Vector2i(8, 0), Vector2i(-9, 0), Vector2i(8, 9), Vector2i(-9, 9)][n]
		var r: Dictionary = Blueprints.build_all(bm, t, at)
		check(r["ok"], "turned %d: %s" % [n + 1, r["reason"]])
	eq(t, plan, "four quarters are a whole turn")
	sim.refresh()
	for n: Array in [[Vector2i(8, 0), 1], [Vector2i(-9, 0), 2]]:
		var kinds: Array = s.buildings.keys().filter(func(c: Vector2i) -> bool: return Rect2i(n[0], Vector2i(7, 7)).has_point(c) and s.buildings[c]["kind"] == "shaft")
		eq((sim.net.joined[kinds[0]] as Array).size(), 1, "crank and shaft still meet")


func test_book_is_checked() -> void:
	_yard()
	var plan: Dictionary = Blueprints.capture(s, Vector2i.ZERO, Vector2i(5, 6), "Corner")
	check(Blueprints.save_all([plan], BOOK), "saved")
	eq(Blueprints.load_all(BOOK), [plan], "same plan")
	for bad: Array in [["kind", "evil"], ["x", 99], ["rot", 7], ["level", -1], ["recipe", "sort"], ["gears", ["x"]], ["links", [[500, "insulated_cable"]]]]:
		var p: Dictionary = plan.duplicate(true)
		p["pieces"][-1][bad[0]] = bad[1]
		eq(Blueprints.read(p), {}, "refused %s" % [bad])
	eq(Blueprints.read({"name": "x", "w": 1000, "d": 1, "pieces": plan["pieces"]}), {}, "too large")
	check(Blueprints.capture(s, Vector2i.ZERO, Vector2i(40, 2), "x").has("why"), "too wide to draw")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(BOOK))
