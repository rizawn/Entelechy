extends "res://tests/era5_check.gd"
## The last phases of era5_check.gd: boards at pumps, tanks, a boiler, a crystal grower, belts and a machine; a works
## that builds its own controllers; current and water taken away; the world again in a new process. Run this script for
## phases 6 to 9; it knows the earlier ones as well.

const WATER: String = "BP-024"
const MOVE: String = "BP-025"
const BOILER: String = "BP-026"
const COOL: String = "BP-027"
const JAM: String = "BP-028"
const SPEED: String = "BP-022"
const SORT: String = "BP-029"
const BATCH: String = "BP-030"


## The board item of a control circuit: the design is made once, the boards by order.
func ordered(official: String, n: int = 1) -> String:
	var name_: String = BlueprintBook.all()[official]["name"]
	for id: String in s.designs:
		var d: Dictionary = s.designs[id]
		if d["kind"] == "board" and d.has("from") and d["ok"] and String(d["name"]).begins_with(name_):
			await make("board_" + id, n)
			return "board_" + id
	var item: String = await control(official, SETTINGS[official])
	await order(item, n)
	return item


# ------------------------------------------------------------------ 6: control of real machines

func _phase_6() -> void:
	note("what draws current: %s" % eaters())
	site = _mark(HALL)
	if not s.buildings.has(ch(3, 3)):
		await low(ch(5, 2), 3, 3)
		await low(ch(16, 2), 12, 3)
		await low(ch(16, 2), 18, 3)
	await _water_rig()
	await _reservoir_rig()
	await _motor_rig()
	await _jam_rig()
	await _boiler_hall()
	await stage_done(41)


## A tank kept between three and eight tenths by a pump over a relay.
func _water_rig() -> void:
	if s.buildings.has(ch(1, 5)):
		return
	var driver: String = await copy_of("BP-020", {"kind": 1})
	await close(driver)
	var feels: String = await copy_of("BP-018")
	await close(feels)
	await rise()
	var item: String = await ordered(WATER)
	site = _mark(HALL)
	var h: Vector2i = await housing(ch(3, 3), 3, 5, item)
	var from: Vector2i = await build("water_tank", 1, 8)
	var pump: Vector2i = await build("electric_pump", 2, 8)
	var to: Vector2i = await build("water_tank", 3, 8)
	await sense("level_sensor", ch(4, 8), to, h, WATER, "TANK_LEVEL")
	await over(ch(5, 2), h, 1, pump)
	var k: Vector2i = await panel(h, 1, 5, WATER, ["AUTO", "STOP"], ["LOW_WARNING", "FAULT", "PUMP_REQUEST"])
	await pour(from, 20)
	await machines(3.0)
	check("supply.of_the_boards", brain_of(h) != null and screw(brain_of(h), 0) > 9.0, "24 V alternating become %.2f V; %s" % [screw(brain_of(h), 0), why(h)])
	check("water.waits", not closed(h, 1) and litres(to) < 1.0, "without AUTO the pump stands")
	await press_key(k, 1)
	await machines(3.0)
	check("water.starts", closed(h, 1) and watts(pump) > 2.0 and lit(k, 1), "%.0f W, the lamp for low water is lit; %s" % [watts(pump), screws(h)])
	var turns: Array = []
	for turn in 2:
		await until(400.0, func() -> bool: return not closed(h, 1))
		turns.append(litres(to))
		await bail(to, from, 0.25 * PlantSim.capacity(s.buildings[to], "water"))
		await machines(2.0)
		turns.append(closed(h, 1))
	check("water.by_a_board", absf(turns[0] - 160.0) < 12.0 and turns[1] and absf(turns[2] - 160.0) < 12.0 and turns[3], "it stopped at %.0f l, ran again when I had emptied the tank, stopped at %.0f l; %d switchings counted" % [turns[0], turns[2], int(s.stats.get("board_water", 0))])
	save_ready()


## Water from one tank to another, with a meter for the flow.
func _reservoir_rig() -> void:
	if s.buildings.has(ch(6, 5)):
		return
	var item: String = await ordered(MOVE)
	site = _mark(HALL)
	var h: Vector2i = await housing(ch(3, 3), 8, 5, item)
	var from: Vector2i = await build("water_tank", 7, 8)
	var pump: Vector2i = await build("electric_pump", 8, 8)
	await build("water_valve", 9, 8)
	var to: Vector2i = await build("water_tank", 10, 8)
	await sense("level_sensor", ch(6, 8), from, h, MOVE, "SOURCE_LEVEL")
	await sense("level_sensor", ch(11, 8), to, h, MOVE, "DESTINATION_LEVEL")
	await sense("flow_sensor", ch(8, 7), pump, h, MOVE, "FLOW")
	await over(ch(5, 2), h, 1, pump)
	var k: Vector2i = await panel(h, 6, 5, MOVE, ["ENABLE"], ["SOURCE_LOW", "DESTINATION_FULL", "FAULT"])
	await pour(from, 20)
	var had: float = litres(from) + litres(to)
	await press_key(k, 1)
	await machines(5.0)
	check("move.runs", closed(h, 1) and litres(to) > 1.0, "%.0f l there already, %s" % [litres(to), why(pump)])
	await until(400.0, func() -> bool: return not closed(h, 1))
	await machines(2.0)
	check("move.done", litres(to) > 100.0 and (lit(k, 1) or lit(k, 2)) and absf(litres(from) + litres(to) - had) < 8.0, "%.0f l moved, %.0f l left, of %.0f l; lamps low %s, full %s, fault %s" % [litres(to), litres(from), had, lit(k, 1), lit(k, 2), lit(k, 3)])
	save_ready()


## The level of the first tank sets the speed of a motor.
func _motor_rig() -> void:
	if s.buildings.has(ch(20, 5)):
		return
	var item: String = await ordered(SPEED)
	site = _mark(HALL)
	var h: Vector2i = await housing(ch(18, 3), 18, 5, item)
	var drive: Vector2i = await build("motor_drive", 20, 3)
	var motor: Vector2i = await build("industrial_motor", 21, 1)
	await wire(ch(16, 2), drive, "insulated_cable")
	await wire(drive, motor, "insulated_cable", 1, 0)
	await sense("level_sensor", ch(3, 7), ch(3, 8), h, SPEED, "SPEED")
	await lead(h, screw_of(SPEED, "SMOOTH"), drive, "S")
	await lead(h, "-", drive, "0")
	var k: Vector2i = await panel(h, 20, 5, SPEED, ["ENABLE"])
	await machines(2.0)
	var still: float = absf(w.sim.rpm_of(motor))
	await press_key(k, 1)
	await machines(15.0)
	var fast: float = absf(w.sim.rpm_of(motor))
	check("motor.by_a_board", still < 1.0 and fast > 5.0, "%.0f rpm with the tank at %.0f l, the drive gives %.0f %%; %s" % [fast, litres(ch(3, 8)), 100.0 * float(s.buildings[drive].get("duty", 0.0)), screws(h)])
	save_ready()


## A line of belts that stops by itself when a piece lies still on it.
func _jam_rig() -> void:
	if s.buildings.has(ch(8, 12)):
		return
	var item: String = await ordered(JAM)
	site = _mark(HALL)
	var bar: Vector2i = ch(6, 13)
	var from: Vector2i = await build("crate", 1, 11)
	var arm: Vector2i = await build("electric_inserter", 2, 11, 2)
	await short_arm(arm)
	var belts: Array[Vector2i] = []
	for x in 4:
		belts.append(await build("electric_conveyor", 3 + x, 11))
	var to: Vector2i = await build("crate", 7, 11)
	await wire(bar, arm, "reinforced_cable")
	await wire(bar, belts[0], "reinforced_cable")
	var h: Vector2i = await housing(await low(bar, 9, 13), 9, 11, item)
	var eye: Vector2i = await against("item_reader", ch(5, 12), belts[2])
	var stop: Vector2i = await against("machine_interface", ch(3, 10), belts[0])
	var hold_: Vector2i = await against("machine_interface", ch(5, 10), belts[2])
	for c: Vector2i in [eye, stop]:
		await feed_from(h, c)
	for x: Array in [["VALID", "ITEM_PRESENT"], ["MOVE", "ITEM_MOVE"], ["SPACE", "DESTINATION_READY"]]:
		await lead(eye, x[0], h, screw_of(JAM, x[1]))
	await lead(h, screw_of(JAM, "READY"), stop, "ENABLE")
	await lead(h, screw_of(JAM, "UPSTREAM_STOP"), stop, "STOP")
	var k: Vector2i = await panel(h, 8, 12, JAM, ["CONVEYOR_ENABLE"], ["JAM_WARNING", "READY"])
	await mode(hold_, ElGadgets.HAND)
	await machines(2.0)
	check("belt.held", s.buildings[belts[0]].get("halt", false), "nobody has released the line: %s" % why(stop))
	await gather("gravel", 24)
	await go(w.build.model_position(from))
	stock(from, "gravel", 24)
	await press_key(k, 1)
	await until(120.0, func() -> bool: return Logistics.crate_total(s.buildings[to]) >= 4)
	check("belt.runs", Logistics.crate_total(s.buildings[to]) >= 4 and not lit(k, 1), "%d pieces through" % Logistics.crate_total(s.buildings[to]))
	for turn in 2: # somebody holds one belt with a piece on it
		await catch_it(60.0, func() -> bool: return ElGadgets.seen(s, belts[2]) != "")
		await mode(hold_, ElGadgets.OFF)
		await until(60.0, func() -> bool: return lit(k, 1))
		check("belt.jam_%d" % (turn + 1), lit(k, 1) and s.buildings[belts[0]].get("halt", false), "a piece lies still: the lamp is lit and the first belt stands; %s" % why(eye))
		await mode(hold_, ElGadgets.HAND)
		await until(30.0, func() -> bool: return not s.buildings[belts[0]].get("halt", false))
	var n: int = Logistics.crate_total(s.buildings[to])
	await until(240.0, func() -> bool: return Logistics.crate_total(s.buildings[to]) >= 24)
	check("belt.goes_on", Logistics.crate_total(s.buildings[to]) == 24, "%d, then all %d pieces arrived; %d switchings of machines counted" % [n, Logistics.crate_total(s.buildings[to]), int(s.stats.get("interface_switched", 0))])
	save_ready()


func mode(c: Vector2i, m: int) -> void:
	var v: LabView = await sit(c)
	v.device.set_value("mode", m)
	await rise()


# ------------------------------------------------------------------ 6b: a boiler and a crystal under supervision

func _boiler_hall() -> void:
	if _mark(BOILERS) == Vector2i.ZERO:
		await site_near(_mark(HALL) + Vector2i(11, 7), 16, 13, BOILERS)
	site = _mark(BOILERS)
	await hall(ch(1, 2), [Vector2i(1, 3), Vector2i(5, 2), Vector2i(12, 4)], Vector2i(3, 1))
	await _cooling_rig()
	await _boiler_rig()


## A second crystal grower, with a pump and a fan that a board runs when it gets warm.
func _cooling_rig() -> void:
	if s.buildings.has(bh(1, 5)):
		return
	var item: String = await ordered(COOL)
	site = _mark(BOILERS)
	var h: Vector2i = await housing(await low(bh(5, 2), 3, 3), 3, 5, item)
	await cast("concrete_foundation", 4, 9, 4, 9)
	var pot: Vector2i = await build("crystal_grower", 4, 9)
	var pump: Vector2i = await build("electric_pump", 4, 8, 1)
	var tank: Vector2i = await build("water_tank", 4, 7)
	var fan: Vector2i = await build("ventilation_fan", 3, 9)
	await wire(bh(1, 3), pot, "reinforced_cable")
	var hot: Vector2i = await sense("temperature_sensor", bh(5, 9), pot, h, COOL, "TEMPERATURE")
	await setting(hot, "set", 2) # up to 100 degrees
	await sense("level_sensor", bh(5, 7), tank, h, COOL, "COOLANT_LEVEL")
	await over(bh(5, 2), h, 1, pump)
	await over(bh(5, 2), h, 2, fan)
	var k: Vector2i = await panel(h, 1, 5, COOL, ["ENABLE"], ["WARNING"])
	await pour(tank, 18)
	await pour(pot, 2)
	await press_key(k, 1)
	var was: Variant = yard.get("crystal_grower")
	await make("electronic_silicon", 4)
	await make("quartz_crucible", 1)
	await go(w.build.model_position(pot))
	hand("")
	recipe(pot, "silicon_crystal")
	use(pot)
	var seen: Dictionary = {"top": 0.0, "pump": false, "fan": false}
	watch = func() -> void:
		seen["top"] = maxf(seen["top"], PlantText.degrees(s.buildings[pot]))
		seen["pump"] = seen["pump"] or closed(h, 1) and watts(pump) > 2.0
		seen["fan"] = seen["fan"] or closed(h, 2) and watts(fan) > 80.0
	await until(600.0, func() -> bool: return int((s.crusher_entry(pot)["out"] as Dictionary).get("silicon_crystal", 0)) > 0)
	await until(120.0, func() -> bool: return not closed(h, 1))
	watch = Callable()
	check("cooling.by_a_board", seen["pump"] and seen["top"] > 45.0 and PlantText.degrees(s.buildings[pot]) < seen["top"], "it got %.0f degrees warm, the pump ran, the fan %s, now %d degrees and %.0f l; a crystal: %s; %s" % [seen["top"], "too" if seen["fan"] else "did not have to", PlantText.degrees(s.buildings[pot]), litres(pot), s.crusher_entry(pot)["out"], screws(h)])
	use(pot)
	if was != null:
		yard["crystal_grower"] = was
	save_ready()


## A steam boiler whose water and coal a board looks after.
func _boiler_rig() -> void:
	if s.buildings.has(bh(9, 5)):
		return
	var item: String = await ordered(BOILER)
	site = _mark(BOILERS)
	var h: Vector2i = await housing(await low(bh(5, 2), 8, 3), 8, 5, item)
	await cast("heavy_foundation", 10, 8, 11, 9)
	var pot: Vector2i = await build("industrial_boiler", 11, 8)
	var pump: Vector2i = await build("electric_pump", 11, 7, 1)
	var tank: Vector2i = await build("water_tank", 11, 6)
	await sense("level_sensor", bh(9, 8), bh(10, 8), h, BOILER, "WATER_LEVEL")
	var hot: Vector2i = await sense("temperature_sensor", bh(9, 9), bh(10, 9), h, BOILER, "TEMPERATURE")
	await setting(hot, "set", 1) # up to 400 degrees
	await sense("pressure_sensor", bh(10, 10), bh(10, 9), h, BOILER, "PRESSURE")
	var arm: Vector2i = await build("electric_inserter", 12, 9, 0)
	await short_arm(arm)
	var coal: Vector2i = await build("crate", 13, 9)
	await over(bh(12, 4), h, 1, pump)
	await over(bh(12, 4), h, 2, arm)
	var k: Vector2i = await panel(h, 9, 5, BOILER, ["ENABLE"], ["WARNING", "SHUTDOWN"])
	await pour(tank, 20)
	await gather("coal", 30)
	await go(w.build.model_position(coal))
	stock(coal, "coal", 30)
	await machines(3.0)
	check("boiler.left_alone", litres(pot) < 1.0 and int(Logistics.crate_items(s.buildings[coal]).get("coal", 0)) == 30, "without ENABLE neither water nor coal")
	await press_key(k, 1)
	await until(300.0, func() -> bool: return not closed(h, 1) and litres(pot) > 60.0)
	var full: float = litres(pot)
	check("boiler.gets_water", full > 80.0 and full < 110.0 and not closed(h, 1), "%.0f of 120 l, then the pump stands; %s" % [full, screws(h)])
	check("boiler.not_lit_dry", lit(k, 2) and int(Logistics.crate_items(s.buildings[coal]).get("coal", 0)) == 30, "it was empty when it was switched on: no coal before somebody has looked at it and gives ENABLE again")
	await press_key(k, 1)
	await machines(1.0)
	await press_key(k, 1)
	await until(900.0, func() -> bool: return PlantSim.pressure(s.buildings[pot]) > 0.3 and not closed(h, 2))
	var left: int = int(Logistics.crate_items(s.buildings[coal]).get("coal", 0))
	var p: float = PlantSim.pressure(s.buildings[pot])
	check("boiler.by_a_board", left < 30 and p > 0.3 and not closed(h, 2), "%d coal brought, steam at %.0f %%, then the arm stands; %s" % [30 - left, 100.0 * p, screws(h)])
	await setting(hot, "set", 2) # the same warmth is now more than the whole scale
	await machines(4.0)
	check("boiler.warns", lit(k, 1) and lit(k, 2) and not closed(h, 1) and not closed(h, 2), "too hot for it: it warns and has shut down")
	await setting(hot, "set", 1)
	await machines(2.0)
	var waits: bool = lit(k, 2)
	await press_key(k, 1)
	await machines(1.0)
	await press_key(k, 1)
	await machines(2.0)
	check("boiler.waits_for_a_hand", waits and not lit(k, 2), "it goes on when ENABLE was off and on again")
	save_ready()


## What the key [T] sets on a device.
func setting(c: Vector2i, key: String, to: int) -> void:
	hand("")
	await go(w.build.model_position(c))
	for _i in 8:
		if int(s.buildings[c].get(key, 0)) == to:
			return
		w.interaction.plant.configure(c)
	check("setting.%s" % kind_at(c), int(s.buildings[c].get(key, 0)) == to, said())


# ------------------------------------------------------------------ 7: boards that build boards

func _phase_7() -> void:
	await _sorter_rig()
	await _batch_rig()
	await _supply_line()
	await _second_station()
	var live: int = EraFiveGoals.have("five_boards", s, w.sim)
	check("boards.at_work", live >= 5, "%d boards from drawings work at this moment" % live)
	await stage_done(42)


## Coal one way, stone another: a gate that a board turns.
func _sorter_rig() -> void:
	if int(s.stats.get("gate_moves", 0)) >= 36:
		return
	site = _mark(HALL)
	if not s.buildings.has(ch(15, 5)):
		await _sorter_built()
	var k: Vector2i = ch(15, 5)
	var from: Vector2i = ch(13, 8)
	var out_: Array[Vector2i] = [ch(17, 7), ch(18, 8)]
	if int(s.buildings[k].get("keys", 0)) & 1 == 1: # as an attempt before this one left it
		await press_key(k, 1)
	for c: Vector2i in [from] + out_:
		await go(w.build.model_position(c))
		for id: String in Logistics.crate_items(s.buildings[c]).keys():
			stock(c, id, -int(Logistics.crate_items(s.buildings[c])[id]))
	for id: String in ["coal", "gravel"]: # only now: making the devices burns coal and puts gravel away
		await gather(id, 18)
	await go(w.build.model_position(from))
	check("sorter.has_goods", stock(from, "coal", 18) == 18 and stock(from, "gravel", 18) == 18, "18 coal, 18 gravel")
	await machines(10.0)
	check("sorter.waits", Logistics.crate_total(s.buildings[out_[0]]) + Logistics.crate_total(s.buildings[out_[1]]) == 0, "not enabled, nothing passes")
	await press_key(k, 1)
	await until(400.0, func() -> bool: return Logistics.crate_total(s.buildings[out_[0]]) + Logistics.crate_total(s.buildings[out_[1]]) >= 36)
	var left: Dictionary = Logistics.crate_items(s.buildings[out_[0]])
	var ahead: Dictionary = Logistics.crate_items(s.buildings[out_[1]])
	check("sorter.by_a_board", int(left.get("coal", 0)) == 18 and left.size() == 1 and int(ahead.get("gravel", 0)) == 18 and ahead.size() == 1, "to the left %s, ahead %s; %d pieces told where to go" % [left, ahead, int(s.stats.get("gate_moves", 0))])
	save_ready()


func _sorter_built() -> void:
	var item: String = await ordered(SORT)
	site = _mark(HALL)
	var bar: Vector2i = ch(16, 2)
	var h: Vector2i = await housing(ch(12, 3), 13, 5, item)
	await build("crate", 13, 8)
	var arm: Vector2i = await build("electric_inserter", 14, 8, 2)
	await short_arm(arm)
	await build("electric_conveyor", 15, 8)
	await build("electric_conveyor", 16, 8)
	var gate: Vector2i = await build("route_gate", 17, 8)
	await build("crate", 17, 7)
	await build("crate", 18, 8)
	await wire(bar, arm, "reinforced_cable")
	await wire(bar, ch(15, 8), "reinforced_cable")
	var eye: Vector2i = await against("item_reader", ch(17, 9), gate)
	var v: LabView = await sit(eye)
	await gather("coal", 1)
	await gather("gravel", 1)
	v.device._pick = 0
	for id: String in ["coal", "gravel"]:
		v.device.pick(id)
	await rise()
	for c: Vector2i in [gate, eye]:
		await feed_from(h, c)
	for x: Array in [["VALID", "ITEM_VALID"], ["CLASS0", "CLASS0"], ["CLASS1", "CLASS1"]]:
		await lead(eye, x[0], h, screw_of(SORT, x[1]))
	for n in 2:
		await lead(gate, "READY%d" % (n + 1), h, screw_of(SORT, "READY%d" % (n + 1)))
		await lead(h, screw_of(SORT, "ROUTE%d" % n), gate, "ROUTE%d" % n)
	await panel(h, 15, 5, SORT, ["ENABLE"], ["BLOCKED"])


## The line of resistors that the last era built stops after a batch, though it has material left.
func _batch_rig() -> void:
	var tool: Vector2i = e4(PLACES["electronics_assembler"])
	if s.buildings.keys().any(func(c: Vector2i) -> bool: return kind_at(c) == "machine_interface" and (c - tool).length() < 4):
		return
	var item: String = await ordered(BATCH)
	site = lab_site()
	var spot: Array = []
	for c: Vector2i in BuildingDB.cells_of(tool, s.buildings[tool]):
		for d: Vector2i in BuildingDB.DIRS:
			if spot.is_empty() and w.build.where.machine("machine_interface", c + d, 0, true)["ok"]:
				spot = [c + d, c]
	if not check("batch.place", not spot.is_empty(), "beside the assembler"):
		return
	var feel: Vector2i = await against("machine_interface", spot[0], spot[1])
	await mode(feel, ElGadgets.HAND) # it would hold the assembler, which still has parts of the housing to make
	var h: Vector2i = _free_near("electronics_housing", tool + Vector2i(-4, 3))
	h = await housing(e4(Vector2i(7, 8)), h.x - site.x, h.y - site.y, item)
	await feed_from(h, feel)
	await lead(feel, "DONE", h, screw_of(BATCH, "EVENT"))
	await lead(h, screw_of(BATCH, "PRODUCTION_ENABLE"), feel, "ENABLE")
	var k: Vector2i = _free_near("operator_panel", h + Vector2i(-2, 0))
	k = await panel(h, k.x - site.x, k.y - site.y, BATCH, ["START", "STOP", "RESET"], ["BATCH_COMPLETE"])
	var v: LabView = await sit(k)
	v.device.set_value("springs", 7)
	await rise()
	var source: Vector2i = e4(Vector2i(8, 12))
	var goods: Vector2i = e4(Vector2i(13, 12))
	var need: Dictionary = {"resistor_paste": 6, "ceramic_substrate": 6, "component_lead": 48}
	_asked = 1 # no saving half way: the next run would take this rig for finished
	await have_ready(need)
	let_go(need)
	await mode(feel, ElGadgets.AUTO)
	await go(w.build.model_position(tool))
	hand("")
	recipe(tool, "assemble_carbon_resistor")
	await go(w.build.model_position(source))
	for x: String in need:
		stock(source, x, need[x])
	await machines(5.0)
	var n: Callable = func() -> int: return int(Logistics.crate_items(s.buildings[goods]).get("carbon_resistor", 0))
	var had: int = n.call()
	check("batch.waits", s.buildings[tool].get("halt", false), "nobody has pressed START: %s" % why(feel))
	await press_key(k, 3) # it has counted what the assembler made by hand since it was wired
	await machines(1.0)
	for turn in 2:
		await press_key(k, 1)
		await until(300.0, func() -> bool: return lit(k, 1))
		await machines(20.0)
		var made: int = int(n.call()) - had
		check("batch.%d" % (turn + 1), lit(k, 1) and s.buildings[tool].get("halt", false) and made >= 15 and made <= 36, "%d resistors, then the board held the assembler, with material for more beside it; batches counted: %d; lamp %s, held %s, %s; %s" % [made, int(s.stats.get("batches", 0)), lit(k, 1), s.buildings[tool].get("halt", false), why(h), screws(h)])
		had = n.call()
		await press_key(k, 3)
		await machines(1.0)
	await go(w.build.model_position(goods))
	stock(goods, "carbon_resistor", -had)
	# from now on it works for the boards as before: by hand
	await mode(feel, ElGadgets.HAND)
	save_ready()


## Resistors and blanks reach the feeder of the board assembler over an arm, and more controllers come out of it.
func _supply_line() -> void:
	if s.buildings.has(e5(Vector2i(16, 10))):
		return
	site = _mark(MATERIALS)
	var arm: Vector2i = await build("electric_inserter", 15, 10, 0)
	await short_arm(arm)
	var from: Vector2i = await build("crate", 16, 10)
	await wire(e5(TURN), arm, "reinforced_cable")
	var item: String = await ordered(WATER, 0)
	var tool: Vector2i = e5(PLACES_5["industrial_electronics_assembler"])
	var need: Dictionary = parts_for(item, 5)
	await have_ready(need)
	let_go(need)
	await go(w.build.model_position(from))
	for id: String in need:
		stock(from, id, need[id])
	put_order(tool, item, 5)
	await until(1500.0, func() -> bool: return int(Logistics.crate_items(s.buildings[e5(SHELF)]).get(item, 0)) >= 5)
	var n: int = int(Logistics.crate_items(s.buildings[e5(SHELF)]).get(item, 0))
	check("factory.makes_controllers", n >= 5, "%d water controls, from the crate over arm, feeder and assembler onto the shelf; %d boards by order so far; %s" % [n, int(s.stats.get("order_boards", 0)), why(tool)])
	await go(w.build.model_position(e5(SHELF)))
	stock(e5(SHELF), item, -n)
	save_ready()


## The pumping station once more, from a drawing: tanks, pump, sensor, housing, panel and all the wires between them.
func _second_station() -> void:
	if int(s.stats.get("plan_built", 0)) > 0 and _twin() != Vector2i.MAX:
		return
	await make("charcoal_mark", 1)
	await make("blueprint_sheet", 1)
	await go(w.build.model_position(ch(3, 6)))
	hand("blueprint_sheet")
	for corner: Vector2i in [ch(1, 3), ch(4, 8)]:
		w.interaction.pick(w.build.model_position(corner) + Vector3(0, 6, 0), Vector3.DOWN)
		w.interaction.primary_press()
	hand("")
	var plans: PlanUse = w.interaction.plans
	if not check("station.drawn", not plans.plans.is_empty(), said()):
		return
	var plan: Dictionary = plans.plans[-1]
	var cost: Dictionary = Blueprints.cost(plan)
	note("the plan of the pumping station costs %s" % cost)
	await have_ready(cost)
	var spot: Variant = null
	for ring in range(3, 16):
		for x in range(-ring, ring + 1):
			for z in range(-ring, ring + 1):
				var c: Vector2i = ch(5, 8) + Vector2i(x, z)
				if spot == null and maxi(absi(x), absi(z)) == ring and Blueprints.trial(w.build, plan, c - Vector2i(plan["w"], plan["d"]) / 2)["ok"]:
					spot = c
	if not check("station.place", spot != null, "%s" % [spot]):
		return
	var item: String = await ordered(WATER) # the plan puts the board in when the bag has one
	var before: int = s.buildings.size()
	await go(w.build.model_position(spot))
	plans.start(plan)
	w.interaction.pick(w.build.model_position(spot) + Vector3(0, 9, 0), Vector3.DOWN)
	w.interaction.primary_press()
	plans.cancel()
	let_go(cost)
	var new_: Array = s.buildings.keys().slice(before)
	var find: Callable = func(kind: String) -> Array: return new_.filter(func(c: Vector2i) -> bool: return kind_at(c) == kind)
	if not check("station.built", find.call("electronics_housing").size() == 1 and find.call("electric_pump").size() == 1, "%d machines, %s" % [new_.size(), said()]):
		return
	var h: Vector2i = find.call("electronics_housing")[0]
	var pump: Vector2i = find.call("electric_pump")[0]
	check("station.has_its_board", s.buildings[h].get("made", "") == item, "the plan asked for the board as well: %s" % Designs.title(String(s.buildings[h].get("made", "nothing"))))
	# only the current from outside is still to be led there
	var bars: Array = [ch(5, 2), ch(6, 13), ch(16, 2)]
	bars.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(h) < b.distance_squared_to(h))
	site = _mark(HALL)
	await wire(bars[0], find.call("control_transformer")[0], "insulated_cable")
	await wire(bars[0], h, "control_wire", 0, way_named(kind_at(h), 1, "K1"))
	await wire(bars[0], pump, "control_wire", 1, 1)
	var from: Vector2i = pump - BuildingDB.dir_of(int(s.buildings[pump]["rot"]))
	var to: Vector2i = pump + BuildingDB.dir_of(int(s.buildings[pump]["rot"]))
	if s.buildings.get(from, {}).get("kind", "") != "water_tank":
		var x: Vector2i = from
		from = to
		to = x
	await pour(from, 20)
	var k: Vector2i = find.call("operator_panel")[0]
	if int(s.buildings[k].get("keys", 0)) & 1 == 0:
		await press_key(k, 1)
	await until(400.0, func() -> bool: return litres(to) > 100.0 and not closed(h, 1))
	check("station.works", litres(to) > 150.0 and not closed(h, 1), "%.0f l pumped, then it stopped by itself; %s" % [litres(to), screws(h)])
	save_ready()


## The housing of the second pumping station, MAX when there is none.
func _twin() -> Vector2i:
	for c: Vector2i in s.buildings:
		if kind_at(c) == "electronics_housing" and c != ch(3, 5) and String(s.buildings[c].get("made", "")) == String(s.buildings[ch(3, 5)].get("made", "-")):
			return c
	return Vector2i.MAX


# ------------------------------------------------------------------ 8: without current, without water

## Every housing with a board on it.
func _housings() -> Array:
	return s.buildings.keys().filter(func(c: Vector2i) -> bool: return kind_at(c) in ["electronics_housing", "control_rack"] and not ElRack.all_in(s.buildings[c]).is_empty())


func _in_the_halls() -> Array:
	return _housings().filter(func(c: Vector2i) -> bool: return Rect2i(_mark(HALL), Vector2i(22, 14)).has_point(c) or Rect2i(_mark(BOILERS), Vector2i(16, 13)).has_point(c))


func _phase_8() -> void:
	site = _mark(HALL)
	var h: Vector2i = ch(3, 5)
	var pump: Vector2i = ch(2, 8)
	# the pump is at work when the line is taken off
	await bail(ch(3, 8), ch(1, 8), 20.0)
	await until(30.0, func() -> bool: return closed(h, 1))
	var ran: float = watts(pump)
	var all: Array = _in_the_halls()
	var pole: Vector2i = s.buildings.keys().filter(func(c: Vector2i) -> bool: return kind_at(c) == "distribution_pole" and (s.buildings[c].get("links", []) as Array).any(func(l: Dictionary) -> bool: return l["to"] == ch(1, 2) and l["item"] == "overhead_line"))[0] # the one that feeds the hall, not the one behind it
	await unwire(pole, ch(1, 2), "overhead_line")
	await machines(15.0)
	check("cut.dark", ran > 2.0 and watts(pump) < 0.1 and all.all(func(c: Vector2i) -> bool: return not brain_of(c).fed() and int(s.buildings[c].get("rel", 0)) == 0), "%d boards without current, every contact open, the pump went from %.0f W to %.0f W" % [all.size(), ran, watts(pump)])
	await wire(pole, ch(1, 2), "overhead_line")
	await machines(10.0)
	check("cut.back", all.all(func(c: Vector2i) -> bool: return brain_of(c).fed()) and closed(h, 1) and watts(pump) > 2.0, "all %d work again, and the pump fills the tank it had left: %.0f l" % [all.size(), litres(ch(3, 8))])
	await until(400.0, func() -> bool: return not closed(h, 1))
	check("cut.pump_ends_as_before", absf(litres(ch(3, 8)) - 165.0) < 15.0, "stopped at %.0f l" % litres(ch(3, 8)))
	# the valve between the two reservoirs is shut while water should flow
	var move: Vector2i = ch(8, 5)
	var k: Vector2i = ch(6, 5)
	var valve: Vector2i = ch(9, 8)
	await turn_valve(valve, false)
	await bail(ch(10, 8), ch(7, 8), 40.0)
	if not lit(k, 3):
		await press_key(k, 1) # off and on: begin again
		await machines(1.0)
		await press_key(k, 1)
	await until(60.0, func() -> bool: return lit(k, 3))
	check("water.fault_found", lit(k, 3) and not closed(move, 1), "nothing flows: FAULT is lit and the pump stands; %s" % screws(move))
	var had: float = litres(ch(10, 8))
	await turn_valve(valve, true)
	await press_key(k, 1)
	await machines(1.0)
	await press_key(k, 1)
	await until(200.0, func() -> bool: return litres(ch(10, 8)) > had + 60.0)
	check("water.back", litres(ch(10, 8)) > had + 60.0 and not lit(k, 3), "with the valve open and ENABLE given again it moves water: %.0f, then %.0f l" % [had, litres(ch(10, 8))])
	check("industry.recovered", EraFiveGoals.have("five_boards", s, w.sim) >= 5, "%d boards at work" % EraFiveGoals.have("five_boards", s, w.sim))
	# an order that waits for its parts goes into the save as well
	var item: String = await ordered(WATER, 0)
	put_order(e5(PLACES_5["industrial_electronics_assembler"]), item, 2)
	await machines(3.0)
	app.save_game()
	var file: FileAccess = FileAccess.open("user://era5_phases/state.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(_state().merged({"minds": _minds()})))
	file.close()


## Clicks a valve until it stands as wanted.
func turn_valve(c: Vector2i, on: bool) -> void:
	await go(w.build.model_position(c))
	hand("")
	if s.buildings[c].get("on", true) != on:
		use(c)
	check("valve.%s" % ("open" if on else "shut"), s.buildings[c].get("on", true) == on, said())


## What has to be the same after loading.
func _state() -> Dictionary:
	var revs: Dictionary = {}
	for id: String in s.designs:
		var d: Dictionary = s.designs[id]
		revs[id] = [d["name"], (d.get("revs", []) as Array).map(func(r: Dictionary) -> Array: return [int(r["n"]), str(r["fp"])]), hash(JSON.stringify(d["pcb"])) if d.has("pcb") else 0]
	var e: Dictionary = s.crusher_entry(e5(PLACES_5["industrial_electronics_assembler"]))
	return {"all": everything(), "digest": digest(), "parts": s.structures.size(), "designs": revs, "order": [e["recipe"], int(e.get("left", 0)), (e.get("queue", []) as Array).size()]}


# ------------------------------------------------------------------ 9: the same world again

func _phase_9() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://era5_phases/state.json"))
	var live: GameSession = s
	s = SaveManager.load_game(_file(8))["session"]
	var now: Dictionary = JSON.parse_string(JSON.stringify(_state()))
	s = live
	Designs.open(s)
	var other: Array = want["all"].keys().filter(func(c: String) -> bool: return now["all"].get(c) != want["all"][c])
	var fields: Callable = func(c: String) -> String:
		var a: Dictionary = JSON.parse_string(now["all"].get(c, "{}"))
		var b: Dictionary = JSON.parse_string(want["all"][c])
		return "%s %s: %s" % [b["kind"], c, ", ".join(b.merged(a).keys().filter(func(k: String) -> bool: return a.get(k) != b.get(k)).map(func(k: String) -> String: return "%s was %s, is %s" % [k, str(b.get(k)).left(120), str(a.get(k)).left(120)]))]
	check("reload.every_machine_as_it_was", other.is_empty() and now["all"].size() == want["all"].size(), "%d machines, different: %d %s" % [now["all"].size(), other.size(), "; ".join(other.slice(0, 6).map(fields))])
	check("reload.same_items_and_goals", now["digest"]["inventory"] == want["digest"]["inventory"] and now["digest"]["stage"] == want["digest"]["stage"] and now["parts"] == want["parts"], "stage %s" % now["digest"]["stage"])
	check("reload.revisions", now["designs"] == want["designs"], "%d designs with all their revisions and copper" % now["designs"].size())
	check("reload.order", now["order"] == want["order"] and int(now["order"][1]) == 2, "an order of 2 waits for its parts")
	await keep_fire()
	await machines(20.0)
	var all: Array = _housings()
	var runs: int = all.filter(func(c: Vector2i) -> bool: return brain_of(c) != null and brain_of(c).fed()).size()
	check("reload.boards", runs == all.size() and all.size() >= 9, "%d of %d housings with a board work" % [runs, all.size()])
	site = _mark(HALL)
	var h: Vector2i = ch(3, 5)
	await bail(ch(3, 8), ch(1, 8), 30.0)
	await until(30.0, func() -> bool: return closed(h, 1))
	var on_: float = watts(ch(2, 8))
	await until(400.0, func() -> bool: return not closed(h, 1))
	check("reload.water", on_ > 2.0 and absf(litres(ch(3, 8)) - 165.0) < 15.0, "pump %.0f W, then off at %.0f l" % [on_, litres(ch(3, 8))])
	# production goes on: the parts for the order that waited
	var tool: Vector2i = e5(PLACES_5["industrial_electronics_assembler"])
	var item: String = RecipeDB.product(String(s.crusher_entry(tool)["recipe"]))
	var need: Dictionary = parts_for(item, 2)
	await have_ready(need)
	let_go(need)
	var from: Vector2i = e5(Vector2i(16, 10))
	await go(w.build.model_position(from))
	for id: String in need:
		stock(from, id, need[id])
	var shelf: Callable = func() -> int: return int(Logistics.crate_items(s.buildings[e5(SHELF)]).get(item, 0))
	await until(900.0, func() -> bool: return shelf.call() >= 2)
	check("reload.production", shelf.call() >= 2 and int(s.crusher_entry(tool).get("left", 0)) == 0, "%d boards more, the order is done" % shelf.call())
	app.save_game() # a world at work, for the test of the exported game (scripts/server/exe_check.ps1)
	DirAccess.copy_absolute(ProjectSettings.globalize_path(app.save_path), ProjectSettings.globalize_path(_file(9)))
	note("book of energy: %s" % s.ledger)
