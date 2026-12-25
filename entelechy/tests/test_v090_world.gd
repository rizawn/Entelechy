extends "res://tests/era5_case.gd"
## 0.9.0 in the world: oil that moves a press, a lathe that makes real parts and wears its tool, a station that sorts
## out what is wrong, and a machine of one's own on its stand; all of it saved and read again.


func _live(heat: Dictionary, seconds: float) -> void:
	for _i in roundi(seconds * 10.0):
		for c: Vector2i in heat:
			s.buildings[c]["heat"] = heat[c]
		_go(0.1)


func _again() -> GameSession:
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	check(r["ok"], str(r.get("error", r.get("reason", ""))))
	return r.get("session")


func _hose(a: Vector2i, pa: String, b: Vector2i, pb: String, item: String = "hydraulic_hose") -> void:
	(s.buildings[a].get_or_add("links", []) as Array).append({"to": b, "item": item, "n": 2, "fill": 0.0, "a": FluidNet.ports(s.buildings[a]["kind"]).find(pa), "b": FluidNet.ports(s.buildings[b]["kind"]).find(pb)})


func _plan(id: String, v: Dictionary = {}) -> String:
	var d: String = Plans.from_official(s, id, v)
	var p: Dictionary = s.designs[d]
	var found: Dictionary = Plans.examine(p["sort"], p["text"], p["tests"])
	check(found["ok"], "%s passes: %s" % [id, str(found).left(200)])
	eq(Plans.freeze(s, d, found), 1, "%s is closed" % id)
	return d


func test_oil_moves_a_clamp() -> void:
	_pad(-6, -6, 8, 6)
	var unit: Vector2i = _put("hydraulic_unit", 0, 0)
	var relief: Vector2i = _put("relief_manifold", 2, 0)
	var motor: Vector2i = _put("hydraulic_motor", 4, 0)
	s.buildings[unit]["oil"] = 60.0
	_hose(unit, "P", relief, "P")
	_hose(unit, "TANK", relief, "T")
	_hose(relief, "P", motor, "A")
	_hose(relief, "T", motor, "B")
	bm.buildings_changed.emit()
	sim.refresh()
	_live({unit: 975.0}, 6.0)
	var net: FluidNet = sim.plant.fluids
	check(net.at.has(motor), "the motor hangs on the oil")
	check(absf(sim.rpm_of(motor)) > 20.0, "and turns: %.1f, %s, %s" % [sim.rpm_of(motor), net.say(unit), net.say(motor)])
	var x: Dictionary = net.at[unit]
	check(absf(float(s.buildings[unit].get("oil", 0.0)) - 60.0) < 60.0, "the oil is somewhere")
	check(float(x["core"].tank) * 1000.0 > 20.0, "most of it lies in the tank")
	check(_again() != null, "it can be saved while it runs")


func test_a_lathe_makes_parts() -> void:
	_pad(-6, -6, 8, 6)
	var lathe: Vector2i = _put("cnc_lathe", 0, 0)
	check(Processing.set_recipe(s, lathe, "cnc_piston_rod")["ok"] or s.crusher_entry(lathe)["recipe"] == "cnc_piston_rod", "it can be told what to make")
	s.crusher_entry(lathe)["recipe"] = "cnc_piston_rod"
	Processing._change(s.crusher_entry(lathe)["in"], "steel_stock", 3)
	sim.refresh()
	_live({lathe: 1100.0}, 2.0)
	var u: ToolUnit = sim.plant.boards.runs[lathe]
	check(u.state().begins_with("NO TOOL") or int(u.core.s["alarm"]) == 3, "without a tool it does nothing: %s" % u.state())
	eq(u.serve("end_mill"), "that tool does not belong into this machine", "not every tool fits")
	if int(u.core.s["alarm"]) > 0:
		eq(u.serve(""), "", "a click clears the alarm")
	eq(u.serve("turning_tool"), "", "the right one goes in")
	eq(u.serve("cutting_fluid"), "", "and what cools it")
	var before: int = int(s.crusher_entry(lathe)["in"].get("steel_stock", 0))
	_live({lathe: 1100.0}, 8.0)
	var other: GameSession = _again()
	check(other != null and other.buildings[lathe].has("cnc"), "it is saved in the cut")
	_live({lathe: 1100.0}, 80.0)
	var made: int = int(s.crusher_entry(lathe)["out"].get("piston_rod", 0))
	eq(made, before, "every piece of stock is a rod: %s" % u.state())
	check(float(s.buildings[lathe]["bits"]["turning_tool"]) > 0.0, "and the tool is a little blunt")
	s.buildings[lathe]["bits"]["turning_tool"] = 0.9
	u.core.tools[1] = 0.9
	Processing._change(s.crusher_entry(lathe)["in"], "steel_stock", 1)
	_live({lathe: 1100.0}, 40.0)
	eq(int(s.crusher_entry(lathe)["out"].get("misfit_part", 0)), 1, "a blunt tool makes a misfit: %s" % u.state())


func test_a_station_sorts_out() -> void:
	_pad(-6, -6, 8, 6)
	var g: Vector2i = _put("measuring_station", 0, 0)
	var ahead: Vector2i = _put("crate", 1, 0)
	var right: Vector2i = _put("crate", 0, 1)
	bm.configure(g, "filter", "piston_rod")
	s.buildings[g]["feed"] = {"piston_rod": 1, "misfit_part": 1}
	sim.refresh()
	_live({g: 70.0}, 6.0)
	eq(int(Logistics.crate_items(s.buildings[ahead]).get("piston_rod", 0)), 1, "what is right goes on")
	eq(int(Logistics.crate_items(s.buildings[right]).get("misfit_part", 0)), 1, "what is wrong goes aside")


func test_a_machine_of_ones_own() -> void:
	_pad(-6, -6, 8, 6)
	var d: String = _plan("BP-208", {"many": 40})
	var id: String = "machine_" + d
	check(ItemDB.is_item(id), "it is a thing now")
	check((RecipeDB.RECIPES[id]["in"] as Dictionary).size() > 4, "and costs what is in it: %s" % str(RecipeDB.RECIPES.get(id, {})))
	for k: String in RecipeDB.RECIPES[id]["in"]:
		check(ItemDB.is_item(k), "%s exists" % k)
	var stand: Vector2i = _put("machine_stand", 0, 0)
	var ahead: Vector2i = _put("crate", 1, 0)
	sim.refresh()
	var u: StandUnit = sim.plant.boards.runs[stand]
	eq(u.serve(id), "", "it stands")
	s.buildings[stand]["feed"] = {"copper_plate": 5}
	check(Designs.in_use(s, d), "the plan is in use")
	_live({stand: 1800.0}, 25.0)
	eq(int(Logistics.crate_items(s.buildings[ahead]).get("copper_plate", 0)), 5, "it carries what it is given: %s" % u.state())
	eq(int(Logistics.contents(s, stand).get(id, 0)), 1, "who takes the stand away gets the machine back")
	_live({stand: 0.0}, 2.0)
	check(u.state().begins_with("NO CURRENT"), "without current it stands: %s" % u.state())
	var other: GameSession = _again()
	check(other != null and other.buildings[stand].get("built", "") == id, "it is saved with its stand")


func test_a_part_of_ones_own() -> void:
	var d: String = _plan("BP-191", {"d": 31, "length": 90})
	var r: Dictionary = RecipeDB.RECIPES.get("part_" + d, {})
	eq(r.get("out", {}), {"part_" + d: 1}, "a part has an item")
	eq(r.get("at", ""), "cnc_lathe", "and a machine that makes it")
	eq(ShopUnit.job_of("part_" + d)["machine"], "lathe", "the machine can read its job")


func test_every_plan_names_things_that_exist() -> void:
	for id: String in PlanBook.all():
		for x: String in PlanBook.of(id).get("with", []):
			check(ItemDB.is_item(x), "%s names %s" % [id, x])
