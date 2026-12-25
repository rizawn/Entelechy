extends "res://tests/plant_case.gd"
## The fifteen drills: each gives the rate it promises from the energy it says, all share one finite field, none works
## without energy, room or ore, and a better one can take the place of an older one.

var field_: Dictionary = {}


## The first iron field near the start, and the ground around its middle made ready.
func _on_field() -> Vector2i:
	field_ = {}
	for z in range(-6, 7):
		for x in range(-6, 7):
			for f: Dictionary in cm.gen.fields_in(Vector2i(x, z)):
				if f["kind"] == "iron_ore" and (field_.is_empty() or f["r"] > field_["r"]):
					field_ = f
	var mid: Vector2i = Vector2i(floori(field_["pos"].x), floori(field_["pos"].y))
	cm.load_all_around(Vector3(mid.x, 0, mid.y))
	for c: Vector2i in cm.chunks:
		cm.get_chunk(c).resources.clear()
	return mid


## A strong floor for the heavy ones.
func _floor(mid: Vector2i) -> void:
	var y: float = bm.base_y(mid) + 0.3
	for z in range(-2, 3):
		for x in range(-3, 4):
			bm.add_part("reinforced_foundation", mid + Vector2i(x, z), 0, 0, y)


## Gives a machine what it runs on, as much as it can hold.
func _feed(c: Vector2i) -> void:
	var b: Dictionary = s.buildings[c]
	if BuildingDB.INFO[b["kind"]].has("joules"):
		b["steam"] = BuildingDB.INFO[b["kind"]]["joules"]
	if EraThree.el_of(b["kind"]).get("type", "") == "housing":
		b["heat"] = 9000.0


func _up(c: Vector2i, seconds: float, fed: bool = true) -> int:
	var before: int = int(s.crusher_entry(c).get("sum", 0))
	for _i in ceili(seconds * 4.0):
		if fed:
			_feed(c)
		(s.crusher_entry(c)["out"] as Dictionary).clear()
		_run(0.25)
	return int(s.crusher_entry(c).get("sum", 0)) - before


## Rates as promised: the machines with a shaft at the speed their table names, the rest from what they are fed.
func test_every_tier_gives_its_rate() -> void:
	eq(Drills.TIERS.size(), 15, "fifteen drills")
	var last: float = 0.0
	for kind: String in Drills.TIERS:
		check(Drills.rate(kind) > last, "%s: %.0f a minute, more than the one before" % [kind, Drills.rate(kind)])
		last = Drills.rate(kind)
		check(BuildingDB.INFO.has(kind) and BuildingDB.digs(kind), "%s is a machine that digs" % kind)
		var ways: Array = RecipeDB.at(kind).filter(func(id: String) -> bool: return Deposits.is_patch(RecipeDB.RECIPES[id]["vein"]))
		eq(ways.size(), Deposits.PATCHES.size(), "%s works every mineral" % kind)
		near(RecipeDB.rate(ways[0], Drills.TIERS[kind][4]) * float((RecipeDB.RECIPES[ways[0]]["out"] as Dictionary).values()[0]), Drills.rate(kind), 0.01, "%s: its recipes say the same" % kind)
	eq(Drills.TIERS.keys().map(Drills.rate), [8.0, 12.0, 20.0, 30.0, 45.0, 60.0, 90.0, 120.0, 150.0, 180.0, 240.0, 300.0, 360.0, 480.0, 600.0], "the rates of the plan")


func test_steam_and_housed_drills_bring_it_up() -> void:
	var mid: Vector2i = _on_field()
	_floor(mid)
	for kind: String in Drills.TIERS:
		if BuildingDB.turns(kind):
			continue
		var r: Dictionary = bm.place(kind, mid, 0)
		if not check(r["ok"], "%s stands: %s" % [kind, r["reason"]]):
			continue
		if kind == "cnc_rig":
			_run(0.5)
			_feed(mid)
			_run(0.5)
			check(sim.diagnose(mid).begins_with("FAULT"), "no crown, no work: %s" % sim.diagnose(mid))
			eq(sim.plant.boards.runs[mid].serve(DrillUnit.CROWN), "", "a crown fits")
		_up(mid, 2.0)
		var up: float = _up(mid, 60.0)
		print("MEASURED %s %s %.1f %.1f %.0f %.0f" % [kind, "steam" if BuildingDB.INFO[kind].has("joules") else "400 V", up / float(field_["quality"]), Drills.TIERS[kind][4], Drills.rate(kind), Drills.TIERS[kind][4]])
		near(up, Drills.rate(kind) * float(field_["quality"]), maxf(Drills.TIERS[kind][1], Drills.rate(kind) * 0.05), "%s, a minute, to the run" % kind)
		if kind == "cnc_rig":
			check(float(s.buildings[mid]["bits"][DrillUnit.CROWN]) > 0.0, "the crown wears")
		s.buildings[mid]["steam"] = 0.0
		s.buildings[mid]["heat"] = 0.0
		_run(0.5) # the run that was nearly done
		eq(_up(mid, 3.0, false), 0, "%s: no energy, no ore" % kind)
		bm.remove(mid)


func test_a_full_drill_waits_and_goes_on() -> void:
	var mid: Vector2i = _on_field()
	eq(bm.place("plc_drill", mid, 0)["reason"], "", "it stands")
	var u: DrillUnit = null
	for _i in 360:
		_feed(mid)
		_run(0.25)
	u = sim.plant.boards.runs[mid]
	var held: int = s.crusher_entry(mid)["out"]["iron_ore"]
	check(held <= 300 and held > 280, "it holds %d" % held)
	var left: int = u.tag("N_LEFT")
	_run(2.0)
	eq(u.tag("N_LEFT"), left, "nothing is lost while it waits")
	check(u.state().begins_with("OUTPUT BLOCKED"), u.state())
	s.crusher_entry(mid)["out"]["iron_ore"] = 1
	_feed(mid)
	_run(1.0)
	eq(u.tag("RUN"), 1, "it goes on by itself")
	eq(u.put_tag("N_WANT", 40), true, "it takes an order")
	var before: int = u.tag("N_MADE")
	_up(mid, 20.0)
	check(int(u.tag("N_MADE")) - before in range(40, 57), "forty were asked for, %d came" % (int(u.tag("N_MADE")) - before))
	check(u.state().begins_with("DONE"), u.state())
	u.put_tag("N_WANT", -1)
	u.put_tag("ENABLE", 0)
	eq(_up(mid, 3.0), 0, "told to stand")
	check(u.state().begins_with("HELD"), u.state())


## The smart drill looks along its belt, rests at 50 pieces and goes on at 25.
func test_a_smart_drill_watches_the_store() -> void:
	var mid: Vector2i = _on_field()
	_floor(mid)
	eq(bm.place("smart_drill", mid, 0)["reason"], "", "it stands")
	for k in 2:
		_put("conveyor", mid.x + 1 + k, mid.y)
	var crate: Vector2i = _put("crate", mid.x + 3, mid.y)
	bm.configure(mid, "set", 1)
	s.buildings[crate]["items"] = {"iron_ore": 49, "coal": 90}
	_feed(mid)
	_run(2.0)
	eq(sim.plant.boards.runs[mid].tag("N_STOCK"), 49, "it counts its own ore at the end of the belt")
	check(sim.diagnose(mid).begins_with("PROCESSING"), sim.diagnose(mid))
	s.buildings[crate]["items"]["iron_ore"] = 50
	_run(2.0)
	check(sim.diagnose(mid).begins_with("STORE FULL"), sim.diagnose(mid))
	s.buildings[crate]["items"]["iron_ore"] = 30
	_run(2.0)
	check(sim.diagnose(mid).begins_with("STORE FULL"), "thirty are still enough")
	s.buildings[crate]["items"]["iron_ore"] = 20
	_run(2.0)
	check(not sim.diagnose(mid).begins_with("STORE FULL"), "twenty are not: %s" % sim.diagnose(mid))


## Heads that stand beside the ore bring up nothing.
func test_heads_count() -> void:
	var mid: Vector2i = _on_field()
	var x: int = mid.x
	while Fields.inside(cm.gen, field_, x + 1.5, mid.y + 0.5) > 0.0:
		x += 1
	_floor(Vector2i(x, mid.y))
	eq(bm.place("multi_drill", Vector2i(x, mid.y), 0)["reason"], "", "at the edge")
	_run(0.3)
	var u: DrillUnit = sim.plant.boards.runs[Vector2i(x, mid.y)]
	var want: int = 0
	for z in [-1, 0, 1]:
		want += int(Fields.inside(cm.gen, field_, x + 0.5, mid.y + z + 0.5) > 0.0)
	_feed(Vector2i(x, mid.y))
	_run(1.2)
	eq([u.heads, u.working], [want, want], "heads on the ore")
	near(u.turns, 150.0 * want / 3.0, 0.1, "and the rate goes with them")


## A better drill takes over the field, the ore in the old one and its count.
func test_upgrading_in_place() -> void:
	var mid: Vector2i = _on_field()
	_put("steam_piston_drill", mid.x, mid.y)
	_up(mid, 12.0)
	_feed(mid)
	_run(12.0)
	var held: int = s.crusher_entry(mid)["out"].get("iron_ore", 0)
	check(held > 0, "something lies in it")
	var c: Dictionary = bm.check_place("reinforced_drill", mid, 0)
	check(c["ok"], "a better one may take its place: %s" % c["reason"])
	bm.place("reinforced_drill", mid, 0)
	eq([s.buildings[mid]["kind"], s.buildings[mid]["vein"]], ["reinforced_drill", field_["id"]], "on the same field")
	eq(s.crusher_entry(mid)["out"].get("iron_ore", 0), held, "with what lay in the old one")
	eq(RecipeDB.RECIPES[s.crusher_entry(mid)["recipe"]]["at"], "reinforced_drill", "and its own way to work")
	check(not bm.check_place("steam_piston_drill", mid, 0)["ok"], "not backwards")
	check(bm.check_place("dc_drill", mid, 0)["reason"].contains("on 2 cells"), bm.check_place("dc_drill", mid, 0)["reason"])
	check(_up(mid, 10.0) > 0, "it works")


## Loading keeps orders, crown, rest and settings; nonsense is refused.
func test_saving() -> void:
	var mid: Vector2i = _on_field()
	_floor(mid)
	eq(bm.place("cnc_rig", mid, 0)["reason"], "", "it stands")
	_run(0.2)
	var u: DrillUnit = sim.plant.boards.runs[mid]
	u.serve(DrillUnit.CROWN)
	u.put_tag("N_WANT", 500)
	u.put_tag("SLOW", 1)
	s.buildings[mid]["set"] = 2
	_up(mid, 5.0)
	var text: String = JSON.stringify(s.to_payload())
	var back: Dictionary = GameSession.from_payload(JSON.parse_string(text))
	if check(back["ok"], str(back.get("error", back.get("reason", "")))):
		var b: Dictionary = back["session"].buildings[mid]
		for k: String in ["want", "slow_on", "set", "vein"]:
			eq(b.get(k), s.buildings[mid].get(k), k)
		near(b["bits"][DrillUnit.CROWN], s.buildings[mid]["bits"][DrillUnit.CROWN], 0.0001, "crown")
	check(not GameSession.from_payload(JSON.parse_string(text.replace("\"want\":", "\"want\":-7,\"x\":")))["ok"], "an order of -7 is nonsense")


## Everything a drill is made of can be made, without needing a drill of its own tier or later.
func test_recipes_have_a_beginning() -> void:
	var have: Dictionary = {}
	for i in Quests.TIERS.size():
		for id: String in Quests.TIERS[i]["unlocks"]:
			have[id] = i
	for kind: String in Drills.RECIPES:
		check(have.has(kind), "%s is unlocked somewhere" % kind)
		for id: String in Drills.RECIPES[kind]["in"]:
			check(ItemDB.is_item(id) or BuildingDB.INFO.has(id), "%s: %s exists" % [kind, id])
			if have.has(id):
				check(have[id] <= have[kind], "%s needs %s, unlocked in time" % [kind, id])
			check(RecipeDB.RECIPES.values().any(func(r: Dictionary) -> bool: return (r["out"] as Dictionary).has(id)), "%s: %s can be made" % [kind, id])


## A template on a real controller leads a real drill over a real cable.
func test_a_controller_leads_a_drill_by_a_template() -> void:
	var d: Vector2i = _on_field()
	eq(bm.place("plc_drill", d, 0)["reason"], "", "it stands")
	var cpu: Vector2i = _put("plc_cpu", d.x + 3, d.y)
	var sup: Vector2i = _put("plc_supply", d.x + 3, d.y - 1)
	s.buildings[cpu]["links"] = [{"to": d, "item": "data_cable", "n": 3, "fill": 0.0}]
	bm.buildings_changed.emit()
	sim.refresh()
	var u: PlcUnit = sim.plant.boards.runs[cpu]
	var text: String = Starters.text("ST-D1", "plc_cpu", Starters.values("ST-D1", "plc_cpu", {"at": 77}))
	check(not StarterCheck.lacks(sim.plant, cpu, "plc", text).is_empty(), "a wrong address is told: %s" % "; ".join(StarterCheck.lacks(sim.plant, cpu, "plc", text)))
	text = Starters.text("ST-D1", "plc_cpu", Starters.values("ST-D1", "plc_cpu", {"at": int(s.buildings[d]["node"])}))
	eq(StarterCheck.lacks(sim.plant, cpu, "plc", text), PackedStringArray(), "with the right one nothing is missing")
	eq(u.deploy(text), "", "it is taken")
	_led([sup, d], 3.0)
	var core: Object = (sim.plant.boards.runs[d] as DrillUnit)
	eq(int(core.tag("ENABLE")), 0, "nothing starts by itself")
	u.core.put("DIG", 1)
	_led([sup, d], 3.0)
	eq(int(core.tag("ENABLE")), 1, "the switch reaches the drill: %s" % u.state())
	s.buildings[cpu]["links"] = []
	bm.buildings_changed.emit()
	sim.refresh()
	_led([sup, d], 5.0)
	eq(u.core.get_("SILENT"), 1, "a cut cable is an alarm")


func _led(cells: Array, seconds: float) -> void:
	for _i in roundi(seconds * 10.0):
		for c: Vector2i in cells:
			s.buildings[c]["heat"] = 300.0
		_run(0.1)
