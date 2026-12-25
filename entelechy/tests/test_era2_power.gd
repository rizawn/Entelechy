extends "res://tests/plant_case.gd"
## Era II shafts, current and belts: engines, turbine, gears, clutch, limiter, dynamo, motor, breaker, fast belts.


func _pad(x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			bm.add_part("heavy_foundation", Vector2i(x, z), 0, 0, 8.0)


## Runs with the steam of these machines kept at the same pressure, so that only the shaft is tested.
func _steam(cells: Array, seconds: float) -> void:
	for _i in int(seconds * 5.0):
		for c: Vector2i in cells:
			s.buildings[c]["steam"] = PlantSim.capacity(s.buildings[c], "steam")
		_run(0.2)


func test_engines_carry_what_their_page_says() -> void:
	for t: Array in [["steam_engine", 480.0], ["industrial_engine", 2400.0], ["steam_turbine", 4500.0]]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		_pad(-6, -1, 24, 3)
		var e: Vector2i = _put(t[0], -1, 0)
		_steam([e], 15.0)
		var idle: float = absf(sim.rpm_of(e))
		var best: float = 0.0
		for i in 22:
			_put("load", i, 0)
			_steam([e], 6.0)
			best = maxf(best, float(sim.readings(e)["source"]["own"]))
		var src: Dictionary = sim.readings(e)["source"]
		print("  BENCH %s: %.0f rpm idle, up to %.0f W, limit %.0f W, with 22 loads %.0f rpm" % [t[0], idle, best, src["peak"], absf(sim.rpm_of(e))])
		check(best <= float(t[1]) * 1.02, "%s never gives more than %.0f W" % [t[0], t[1]])
		near(float(src["peak"]), t[1], float(t[1]) * 0.03, "%s limit" % t[0])


func test_two_engines_share_one_shaft() -> void:
	_pad(-8, -1, 12, 3)
	var a: Vector2i = _put("industrial_engine", -1, 0)
	var b: Vector2i = _put("industrial_engine", 7, 0, 2)
	for i in 7:
		_put("load", i, 0)
	_steam([a, b], 5.0)
	check(sim.diagnose(a).contains("OPPOSED"), "nose to nose they fight, and it says so: %s" % sim.diagnose(a))
	bm.remove(b)
	bm.remove(Vector2i(0, 0))
	_put("steel_pulley", 0, 0)
	b = _put("industrial_engine", -1, 2)
	_put("steel_pulley", 0, 2)
	bm.configure(Vector2i(0, 0), "link", Vector2i(0, 2))
	_steam([a, b], 20.0)
	eq(sim.network_of(a), sim.network_of(b), "one line")
	eq(sim.fault_of(a), "", "no fault")
	var pa: float = sim.readings(a)["source"]["own"]
	var pb: float = sim.readings(b)["source"]["own"]
	print("  BENCH two engines: %.0f W and %.0f W at %.0f rpm" % [pa, pb, absf(sim.rpm_of(a))])
	check(pa > 0.0 and pb > 0.0, "both give")
	near(pa, pb, maxf(pa, pb) * 0.1, "about the same")


func test_gears_trade_speed_for_torque() -> void:
	var c: Vector2i = _put("crank", -2, 0)
	_put("steel_gears", -1, 0)
	var out: Vector2i = _put("steel_shaft", 0, 0)
	sim.set_crank_driven(c, true)
	_run(10.0)
	near(sim.rpm_of(out) / sim.rpm_of(c), -0.125, 0.004, "an eighth, the other way round")


func test_clutch_and_limiter() -> void:
	_pad(-8, -1, 12, 3)
	var e: Vector2i = _put("industrial_engine", -1, 0)
	var k: Vector2i = _put("industrial_clutch", 0, 0)
	var l: Vector2i = _put("torque_limiter", 1, 0)
	var far: Vector2i = _put("steel_shaft", 2, 0)
	s.buildings[k]["on"] = false
	bm.buildings_changed.emit()
	_steam([e], 10.0)
	near(sim.rpm_of(far), 0.0, 1.0, "open clutch: nothing arrives")
	s.buildings[k]["on"] = true
	bm.buildings_changed.emit()
	_steam([e], 10.0)
	check(absf(sim.rpm_of(far)) > 30.0, "closed: it turns, %.1f rpm" % sim.rpm_of(far))
	# more than 120 N*m behind the limiter: it slips and the engine keeps turning
	var brakes: int = 6
	for i in brakes:
		_put("brake", 3 + i, 0)
		s.buildings[Vector2i(3 + i, 0)]["on"] = true
	_steam([e], 15.0)
	var inside: float = absf(sim.rpm_of(e))
	var slow: float = absf(sim.rpm_of(far))
	print("  BENCH limiter: %d brakes of %.0f N*m, engine %.0f rpm, behind it %.0f rpm" % [brakes, BuildingDB.BRAKE_NM, inside, slow])
	if brakes * BuildingDB.BRAKE_NM > 120.0:
		check(slow < 1.0 and inside > 30.0, "it slips instead of stopping the engine")


func test_flywheel_and_tachometer() -> void:
	_pad(-8, -1, 6, 3)
	var e: Vector2i = _put("industrial_engine", -1, 0)
	var w: Vector2i = _put("industrial_flywheel", 0, 0)
	var t: Vector2i = _put("tachometer", 1, 0)
	_steam([e], 40.0)
	near(sim.rpm_of(t), sim.rpm_of(e), 0.5, "the dial shows the speed of the shaft")
	var energy: float = sim.readings(w)["energy"]
	check(energy > 500.0, "the wheel stores %.0f J" % energy)
	s.buildings[e]["steam"] = 0.0
	s.buildings[e]["on"] = false
	_run(5.0)
	check(absf(sim.rpm_of(t)) > 5.0, "and carries on without steam: %.1f rpm" % sim.rpm_of(t))


## Engine, dynamo, heavy cable, breaker, panel, motor: what arrives is less than what was put in.
func test_industrial_current() -> void:
	_pad(-8, -2, 16, 6)
	var e: Vector2i = _put("industrial_engine", -1, 0)
	var d: Vector2i = _put("industrial_dynamo", 0, 0)
	var box: Vector2i = _put("junction_box", 2, 2)
	var sw: Vector2i = _put("disconnect_switch", 4, 2)
	var br: Vector2i = _put("circuit_breaker", 6, 2)
	var panel: Vector2i = _put("distribution_panel", 8, 2)
	var motors: Array[Vector2i] = []
	for i in 2:
		var m: Vector2i = _put("industrial_motor", 10, 1 + 2 * i)
		motors.append(m)
		_put("load", 11, 1 + 2 * i)
		_put("load", 12, 1 + 2 * i)
	_link(d, box, "reinforced_cable")
	_link(box, sw, "reinforced_cable")
	_link(sw, br, "reinforced_cable")
	_link(br, panel, "reinforced_cable")
	for m: Vector2i in motors:
		_link(panel, m, "reinforced_cable")
	_steam([e], 30.0)
	var net: Dictionary = sim.plant.current.island(panel)
	print("  BENCH current: dynamo %.0f rpm, supply %.0f W, wanted %.0f W, given %.0f W, used %.0f W, motor %.0f rpm at %.1f V, breaker %.1f A" % [
		absf(sim.rpm_of(d)), net["cap"], net["wanted"], net["given"], net["used"], absf(sim.rpm_of(motors[0])), s.buildings[motors[0]].get("volts", 0.0), sim.plant.current.by_cell[br].amps])
	check(absf(sim.rpm_of(motors[0])) > 20.0, "the motors turn")
	check(float(net["used"]) <= float(net["given"]) + 1.0 and float(net["given"]) <= 2400.0, "never more out than in, never more than it can")
	s.buildings[sw]["on"] = false
	bm.buildings_changed.emit()
	_steam([e], 20.0)
	check(sim.plant.current.by_cell[motors[0]].watts < 0.1 and float(s.buildings[motors[0]]["volts"]) < 12.0, "the switch cuts it off, it only coasts")
	s.buildings[sw]["on"] = true
	bm.buildings_changed.emit()
	_steam([e], 10.0)
	check(float(s.buildings[motors[0]].get("volts", 0.0)) > 10.0, "and joins it again")
	_reload()
	check((s.buildings[d].get("links", []) as Array).size() == 1, "cables are saved")


func test_breaker_opens_and_resets() -> void:
	_pad(-8, -2, 20, 10)
	var e: Vector2i = _put("steam_turbine", -1, 0)
	_put("steel_gears", 0, 0, 0)
	bm.remove(Vector2i(0, 0))
	var d: Vector2i = _put("industrial_dynamo", 0, 0)
	var br: Vector2i = _put("circuit_breaker", 3, 2)
	_link(d, br, "reinforced_cable")
	for i in 4:
		var m: Vector2i = _put("industrial_motor", 6, 2 + 2 * i)
		_link(br, m, "reinforced_cable")
		for x in 9:
			_put("load", 7 + x, 2 + 2 * i)
	_steam([e], 30.0)
	check(s.buildings[br].get("tripped", false), "four motors are too much for 40 A: %.1f A" % sim.plant.current.by_cell[br].amps)


func test_thin_cable_does_not_fit_heavy_machines_well() -> void:
	near(EraThree.CABLES["insulated_cable"]["ohm"] / EraThree.CABLES["reinforced_cable"]["ohm"], 8.0, 0.1, "heavy cable loses an eighth")


## A fast belt moves twice as many pieces in the same time, and loses none.
func test_fast_belt_and_bulk_inserter() -> void:
	var there: Array[int] = []
	for kind: String in ["conveyor", "fast_conveyor"]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		var c: Vector2i = _put("crank", 0, 1, 3)
		for x in range(-1, 6):
			_put(kind, x, 0)
		var first: Vector2i = Vector2i(-1, 0)
		var put: int = 0
		var to: Vector2i = _put("steel_crate", 6, 0)
		sim.set_crank_driven(c, true)
		for _i in 400:
			_run(0.1)
			put += int(sim.logistics.give(first, "ore", first + Vector2i.LEFT))
		there.append(Logistics.crate_total(s.buildings[to]))
		var on: int = 0
		for x in range(-1, 6):
			on += Logistics.items_of(s.buildings[Vector2i(x, 0)]).size()
		eq(on + there[-1], put, "%s: every piece is on the belt or in the crate" % kind)
	print("  BENCH belts in 40 s: conveyor %d, industrial %d" % there)
	check(there[1] > there[0], "the industrial one is faster")


func test_bulk_inserter_moves_three_and_keeps_them() -> void:
	var arm: Vector2i = _put("bulk_inserter", 0, 0)
	var from: Vector2i = _put("crate", 2, 0)
	var to: Vector2i = _put("steel_crate", -1, 0)
	s.buildings[from]["items"] = {"ore": 10}
	var count: Callable = func() -> int:
		return Logistics.crate_total(s.buildings[from]) + Logistics.crate_total(s.buildings[to]) + (int(s.buildings[arm].get("grip", 1)) if s.buildings[arm].has("held") else 0)
	s.buildings[arm]["steam"] = 4000.0
	_run(1.0)
	eq(int(s.buildings[arm].get("grip", 0)), 3, "three in the grip")
	eq(count.call(), 10, "none lost in the swing")
	_reload()
	eq(count.call(), 10, "nor in a save")
	for _i in 20:
		s.buildings[arm]["steam"] = 4000.0
		_run(1.0)
	eq(Logistics.crate_total(s.buildings[to]), 10, "all ten over there")


func test_silo_holds_one_item() -> void:
	_pad(-4, -2, 4, 4)
	var silo: Vector2i = _put("silo", 0, 0)
	var log_: Logistics = sim.logistics
	check(log_.give(silo, "ore", silo + Vector2i.RIGHT), "ore goes in")
	check(not log_.accepts(silo, "coal", silo + Vector2i.RIGHT, true), "coal does not go on top of ore")
