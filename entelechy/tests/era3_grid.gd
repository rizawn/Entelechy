extends "res://tests/era3_kit.gd"
## The second half of era3_check.gd: stored energy, the power station by the river, the railway, a plan
## of an electrical installation, and the same world in a new process.


# ------------------------------------------------------------------ 6: batteries

func _phase_6() -> void:
	var need: Dictionary = {"battery_rack": 1, "rotary_converter": 1, "transfer_switch": 1, "line_breaker": 2, "load_shedder": 1, "factory_lamp": 2, "voltmeter": 1}
	await have_ready(need)
	await tidy(20)
	let_go(need)
	await _mine_switch(false)
	var t: Vector2i = at(10, 3)
	var engine: Vector2i = at(5, 0)
	var rack: Vector2i = await build("battery_rack", 12, 5)
	var conv: Vector2i = await build("rotary_converter", 12, 6)
	var cut: Vector2i = await build("line_breaker", 11, 5)
	var fill: Vector2i = await build("line_breaker", 11, 6) # charging takes so much that the lamps on the same line go dim
	var swap: Vector2i = await build("transfer_switch", 11, 7)
	var lamps: Array[Vector2i] = [await build("factory_lamp", 13, 7), await build("factory_lamp", 15, 7)]
	var meter: Vector2i = await build("voltmeter", 15, 5)
	await wire(t, cut, "reinforced_cable", 1, 0)
	await wire(cut, fill, "reinforced_cable", 1, 0)
	await wire(fill, conv, "reinforced_cable", 1, 0)
	await wire(conv, rack, "reinforced_cable", 1, 0)
	await wire(rack, meter, "insulated_cable")
	await wire(cut, swap, "insulated_cable", 1, 0)
	await wire(rack, swap, "insulated_cable", 0, 1)
	await wire(swap, lamps[0], "insulated_cable", 2, 0)
	await wire(lamps[0], lamps[1], "insulated_cable")
	await keep_fire()
	var most: Array = [0.0]
	watch = func() -> void: most[0] = maxf(most[0], watts(rack))
	var took: float = 0.0
	while took < 4000.0 and float(s.buildings[rack].get("charge", 0.0)) < 1.1e6:
		await keep_fire()
		await machines(60.0)
		took += 60.0
	note("while it charges: %.0f V at the alternator, %.0f V at the lamps, transfer switch on source %d, %s" % [volts(at(6, 0)), volts(lamps[0]), 1 if s.buildings[swap].get("in", false) else 2, why(swap)])
	watch = Callable()
	check("battery.charged", float(s.buildings[rack].get("charge", 0.0)) > 1.0e6, "%.0f kJ after %.0f s, up to %.0f W, voltmeter %s, %s" % [float(s.buildings[rack].get("charge", 0.0)) / 1000.0, took, most[0], CircuitText.reading(part(meter)), why(conv)])
	await view(rack, 8.0, 30, 35, "6_battery")
	await go(w.build.model_position(cut))
	hand("")
	use(fill)
	await machines(20.0)
	var mains: float = watts(lamps[0])
	var was: float = s.buildings[rack]["charge"]
	use(cut)
	await machines(60.0)
	check("battery.takes_over", not s.buildings[swap].get("in", true) and watts(lamps[0]) > 5.0 and float(s.buildings[rack]["charge"]) < was, "lamp %.0f W from the mains, %.0f W from the rack, %.1f kJ given in 60 s" % [mains, watts(lamps[0]), (was - float(s.buildings[rack]["charge"])) / 1000.0])
	await shot("6_on_battery")
	was = s.buildings[rack]["charge"]
	use(cut)
	await machines(20.0)
	var again: float = watts(lamps[0])
	use(fill)
	await machines(60.0)
	use(fill)
	check("battery.mains_back", again > 40.0 and float(s.buildings[rack]["charge"]) > was, "lamp %.0f W, %.1f kJ taken up again in 60 s" % [again, (float(s.buildings[rack]["charge"]) - was) / 1000.0])
	# when the engine runs slow the shedder lets the assembler go
	var bar: Vector2i = at(8, 3)
	var tool: Vector2i = at(10, 11)
	var shed: Vector2i = await build("load_shedder", 9, 9)
	for c: Vector2i in s.buildings.keys(): # straight from the busbar, or over a pole half way
		if not Ports.link_between(s.buildings, c, tool, "three_core_cable").is_empty():
			await unwire(c, tool, "three_core_cable")
	await wire(bar, shed, "three_core_cable")
	await wire(shed, tool, "three_core_cable", 1, 0)
	await until(30.0, func() -> bool: return volts(tool) > 330.0)
	var high: float = volts(at(6, 0))
	await settle(engine, 2)
	await go(w.build.model_position(fill)) # and the charger on top of it
	use(fill)
	await until(60.0, func() -> bool: return volts(tool) < 1.0)
	var low: float = volts(at(6, 0))
	check("shedder.drops", volts(tool) < 1.0, "%.0f V, then %.0f V: %s; behind it %.0f V, %.0f W, %s" % [high, low, why(shed), volts(tool), watts(tool), why(tool)])
	await settle(engine, 3)
	await go(w.build.model_position(fill))
	use(fill)
	await until(90.0, func() -> bool: return volts(tool) > 330.0)
	check("shedder.takes_back", volts(tool) > 330.0, "%.0f V again, %d switchings of the shedder" % [volts(at(6, 0)), int(s.stats.get("shed", 0))])
	await stage_done(27)


## A breaker at the head of the line to the mine: with the furnace on it the engine alone cannot keep the volts up.
func _mine_switch(on: bool) -> void:
	var bar: Vector2i = _works(8, 3)
	var pole: Array = s.buildings.keys().filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "distribution_pole" and not Ports.link_between(s.buildings, bar, c, "three_core_cable").is_empty())
	if not pole.is_empty():
		await make("motor_breaker", 1)
		var c: Vector2i = _free_near("motor_breaker", (bar + pole[0]) / 2)
		await go(w.build.model_position(c))
		place("motor_breaker", c, 0)
		mark("Mine line", c)
		await unwire(bar, pole[0], "three_core_cable")
		await wire(bar, c, "three_core_cable")
		await wire(c, pole[0], "three_core_cable", 1, 0)
	var cut: Vector2i = _mark("Mine line")
	if bool(s.buildings[cut].get("on", true)) != on:
		await go(w.build.model_position(cut))
		hand("")
		use(cut)
	check("mine_line.%s" % ("on" if on else "off"), bool(s.buildings[cut].get("on", true)) == on, "%.0f V at the works" % volts(_works(6, 0)))


# ------------------------------------------------------------------ 7: a station for the country

## Two places on the west bank where the stream is strong and a slab of four cells may be cast.
func _banks() -> Array[Vector2i]:
	var all: Array = []
	for z in range(66, 96):
		for x in range(152, 176):
			var c: Vector2i = Vector2i(x, z)
			var v: float = absf(MechSim.wheel_flow(w.gen, c, 2))
			if v > 1.3 and Concrete.outline(w.build, "concrete_foundation", c + Vector2i(-3, 0), c, 0, 0)["ok"]:
				all.append([v, c])
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var out_: Array[Vector2i] = []
	for x: Array in all:
		if out_.size() < 2 and out_.all(func(o_: Vector2i) -> bool: return absi(o_.y - (x[1] as Vector2i).y) >= 6):
			out_.append(x[1])
	return out_


func _hydro() -> void:
	await go(Vector3(158, 0, 80))
	var spots: Array[Vector2i] = _banks()
	if not check("hydro.places", spots.size() == 2, spots):
		return
	var wheels: Array[Vector2i] = []
	for c: Vector2i in spots:
		var p: Vector2i = c - site
		await cast("concrete_foundation", p.x - 3, p.y, p.x, p.y)
		var wheel: Vector2i = await build("hydro_turbine", p.x, p.y, 2)
		var box: Vector2i = await build("gearbox", p.x - 1, p.y, 2)
		var gen: Vector2i = await build("alternator", p.x - 2, p.y, 2)
		var from: Vector2i = gen
		for i in 2:
			var c2: Vector2i = _free_near("arc_floodlight", gen + Vector2i(-4, i * 4 - 1))
			await build("arc_floodlight", c2.x - site.x, c2.y - site.y)
			await wire(from, c2, "insulated_cable")
			from = c2
		var best: Array = [0.0, 0]
		for g in BuildingDB.GEARBOX.size(): # try each gear and keep the best
			await go(w.build.model_position(box))
			hand("")
			await machines(40.0)
			var own: float = float(w.sim.readings(wheel)["source"].get("own", 0.0))
			if own > best[0]:
				best = [own, int(s.buildings[box].get("gear", 0))]
			use(box)
		for _i in 6:
			if int(s.buildings[box].get("gear", 0)) != best[1]:
				use(box)
		await machines(40.0)
		note("river turbine: %.0f W at %.0f rpm, gearbox %s, alternator %.0f W %.0f V %.1f Hz" % [w.sim.readings(wheel)["source"].get("own", 0.0), absf(w.sim.rpm_of(wheel)), BuildingDB.GEARBOX_NAMES[best[1]], watts(gen), volts(gen), part(gen).zone.hz])
		wheels.append(wheel)
	var sum: float = 0.0
	for c: Vector2i in wheels:
		sum += float(w.sim.readings(c)["source"].get("own", 0.0))
	check("hydro.power", sum >= 1000.0, "%.0f W from two turbines" % sum)
	await view(wheels[0] + Vector2i(-2, 0), 12.0, 60, 25, "7_hydro")


func _phase_7() -> void:
	var works: Vector2i = site
	await tidy(24)
	if not s.buildings.values().any(func(b: Dictionary) -> bool: return b["kind"] == "turbo_alternator"): # "7a" goes on after it
		await _station(works)
	await _railway(works)
	site = works
	await stage_done(28)


func _station(works: Vector2i) -> void:
	await site_near(Vector2i(148, 81), 13, 10, "Power station")
	var station: Vector2i = site
	if not s.buildings.values().any(func(b: Dictionary) -> bool: return b["kind"] == "hydro_turbine"): # "7a" goes on after them
		await _hydro()
	var need: Dictionary = {"industrial_boiler": 1, "steam_main": 1, "steam_turbine": 1, "turbo_alternator": 1, "busbar": 1, "main_breaker": 1}
	await have_ready(need)
	await tidy(20)
	let_go(need)
	await cast("heavy_foundation", 0, 0, 1, 1)
	await cast("heavy_foundation", 3, 0, 8, 0)
	var fire: Vector2i = await build("industrial_boiler", 1, 0)
	await build("steam_main", 2, 0)
	var turbine: Vector2i = await build("steam_turbine", 5, 0)
	var gen: Vector2i = await build("turbo_alternator", 6, 0)
	var cut: Vector2i = await build("main_breaker", 7, 2)
	var bar: Vector2i = await build("busbar", 10, 2)
	await settle(turbine, 2)
	await wire(gen, cut, "feeder_cable")
	await wire(cut, bar, "feeder_cable", 1, 0)
	await pour(fire, 9)
	await gather("coal", 40)
	await go(w.build.model_position(fire))
	give(fire, "coal", 6)
	var took: float = await until(900.0, func() -> bool: return absf(w.sim.rpm_of(gen)) > 290.0)
	check("station.runs", absf(w.sim.rpm_of(gen)) > 290.0, "%.0f rpm after %.0f s, %.0f V, %s" % [w.sim.rpm_of(gen), took, volts(gen), why(gen)])
	await view(gen, 12.0, 30, 30, "7_power_station")
	# the works ask for more than their engine gives: the line from the station helps out
	var old: Vector2i = works + Vector2i(6, 0)
	var home_bar: Vector2i = works + Vector2i(8, 3)
	var line: Array[Vector2i] = _mine_line()
	var poles: Array[Vector2i] = await pole_line(station + Vector2i(9, 4), works + Vector2i(11, 9)) # wire is drawn while the works have current
	await wire(bar, poles[0], "overhead_line")
	await make("overhead_line", Ports.link_length(poles[-1], home_bar))
	await _mine_switch(true)
	await _feed_mine(line, 60)
	await keep_fire()
	await machines(60.0)
	note("overloaded: motor %s | contactor %s | overload relay %s" % [say(works + Vector2i(3, 4)), why(works + Vector2i(6, 3)), why(works + Vector2i(5, 3))])
	var before: Array = [volts(old), part(old).zone.hz, watts(old), watts(line[5])]
	site = works
	await wire(poles[-1], home_bar, "overhead_line")
	var most: Array = [0.0]
	watch = func() -> void: most[0] = maxf(most[0], CircuitGoals.have("central", s, w.sim))
	await _feed_mine(line, 60)
	await keep_fire()
	for _i in 10:
		if most[0] < 6000.0:
			await machines(40.0)
			await keep_fire()
	await machines(60.0) # and it lasts
	check("station.ends_the_bottleneck", volts(old) > before[0] or watts(line[5]) > before[3], "alone %.0f V %.1f Hz, engine set %.0f W, furnace %.0f W; together %.0f V %.1f Hz, %.0f and %.0f W, furnace %.0f W" % [
		before[0], before[1], before[2], before[3], volts(old), part(old).zone.hz, watts(old), watts(gen), watts(line[5])])
	check("station.6000_watts", most[0] >= 6000.0, "%.0f W taken at once; steam %s" % [most[0], say(turbine)])
	watch = Callable()
	await _mine_switch(false) # its furnace would eat the coal of both boilers while the railway is made


## The machines of the copper line, in their order.
func _mine_line() -> Array[Vector2i]:
	var drill: Vector2i = s.buildings.keys().filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "electric_drill")[0]
	var out_: Array[Vector2i] = []
	for i in 8:
		out_.append(drill + BuildingDB.dir_of(s.buildings[drill]["rot"]) * i)
	return out_


## Ore into the first crate of the line, so that the furnace has work.
func _feed_mine(line: Array[Vector2i], n: int) -> void:
	if int(Logistics.crate_items(s.buildings[line[3]]).get("copper_ore", 0)) < n:
		await gather("copper_ore", n)
		await go(w.build.model_position(line[3]))
		stock(line[3], "copper_ore", n)


func _railway(works: Vector2i) -> void:
	var mine: Vector2i = _mark("Copper mine")
	var x0: int = mine.x + 6
	var x1: int = works.x - 4
	var row: int = -1
	var fewest: int = 99
	for z in range(mine.y + 9, works.y + 12): # the straight row that is free all along, with room for the masts, and has the fewest steps; the platforms look for their own place
		await go(Vector3((x0 + x1) / 2, 0, z))
		if range(x0, x1 + 1).all(func(x: int) -> bool: return [0, -1].all(func(d: int) -> bool: return w.build.where.machine("rail", Vector2i(x, z + d), 0, true)["ok"])):
			var steep: int = range(x0, x1).filter(func(x: int) -> bool: return absf(w.build.model_position(Vector2i(x + 1, z)).y - w.build.model_position(Vector2i(x, z)).y) > 0.1).size()
			if steep < fewest:
				fewest = steep
				row = z
	if not check("rail.row", row > 0, "z %d from %d to %d, %d steps in the ground" % [row, x0, x1, fewest]):
		return
	site = Vector2i(x0, row)
	var n: int = x1 - x0
	var need: Dictionary = {"rail_buffer": 2, "rail": n - 1, "rail_station": 2, "traction_substation": 1, "rail_feeder": 1, "catenary_mast": ceili(n / 10.0) + 1, "contact_wire": n + 12, "railway_cable": 8, "ore_wagon": 1, "electric_locomotive": 1}
	await have_ready(need)
	save_ready()
	var cars: Dictionary = {"ore_wagon": 1, "electric_locomotive": 1}
	for id: String in cars:
		need.erase(id) # the cars wait in the bag until the track is there
	let_go(need)
	await go(w.build.model_position(at(0, 0)))
	place("rail_buffer", at(0, 0), 2)
	for x in range(1, n):
		await go(w.build.model_position(at(x, 0)))
		place("rail", at(x, 0), 0)
	place("rail_buffer", at(n, 0), 0)
	var stops: Array[Vector2i] = []
	for near_: int in [7, n - 10]: # beside the track where the ground is level with it, the locomotive under the wire
		var xs: Array = range(4, n - 3).filter(func(x: int) -> bool: return w.build.where.machine("rail_station", at(x, 1), 3, true)["ok"])
		xs.sort_custom(func(a: int, b: int) -> bool: return absi(a - near_) < absi(b - near_))
		if not check("rail.stop", not xs.is_empty() and absi(xs[0] - near_) < 8, "level at %s" % [xs]):
			return
		stops.append(await build("rail_station", xs[0], 1, 3))
	var from: Vector2i = stops[0]
	var to: Vector2i = stops[1]
	await cast("reinforced_foundation", n - 2, -4, n - 1, -4)
	var sub: Vector2i = await build("traction_substation", n - 2, -4)
	var feeder: Vector2i = await build("rail_feeder", n - 1, -1, 1)
	var masts: Array[Vector2i] = []
	for i in ceili((n - 4) / 10.0) + 1:
		masts.append(await build("catenary_mast", maxi(n - 3 - i * 10, 2), -1, 1))
	await wire(works + Vector2i(8, 3), sub, "reinforced_cable")
	await wire(sub, feeder, "railway_cable", 1, 0)
	await wire(feeder, masts[0], "contact_wire")
	for i in range(1, masts.size()):
		await wire(masts[i - 1], masts[i], "contact_wire")
	await machines(20.0)
	check("rail.contact_wire", w.sim.plant.current.between(part(feeder), 0, 1) > 500.0, "%.0f V over %d m of track, %s" % [w.sim.plant.current.between(part(feeder), 0, 1), n, why(sub)])
	# ore from the mine's crate into the platform
	var line: Array[Vector2i] = _mine_line()
	for c: Vector2i in [line[7], line[3]]:
		for id: String in Logistics.crate_items(s.buildings[c]).keys():
			await tidy(10)
			await go(w.build.model_position(c))
			var some: int = mini(int(Logistics.crate_items(s.buildings[c])[id]), 100)
			stock(c, id, -some)
			await go(w.build.model_position(from))
			stock(from, id, some)
	if Logistics.crate_total(s.buildings[from]) < 110:
		await gather("copper_ore", 110 - Logistics.crate_total(s.buildings[from]))
		await go(w.build.model_position(from))
		stock(from, "copper_ore", have("copper_ore"))
	await go(w.build.model_position(to))
	hand("")
	w.interaction.plant.configure(to)
	check("rail.platforms", int(s.buildings[to].get("set", 0)) == 1 and Logistics.crate_total(s.buildings[from]) >= 100, "%s waits at the mine" % s.buildings[from]["items"])
	# wagon and locomotive on the rails; the locomotive backs against the wagon and takes it along
	for x: Array in [["ore_wagon", 5], ["electric_locomotive", 14]]:
		await go(w.build.model_position(at(x[1], 0)))
		give(at(x[1], 0), x[0])
	let_go(cars)
	var trains: Trains = w.sim.plant.trains
	if not check("rail.cars", s.trains.size() == 2, said()):
		return
	var loco: Dictionary = s.trains[1]["cars"][0]
	w.rig.toggle_mode()
	while w.rig.is_switching():
		await frames(1)
	var r_: RailUse = w.interaction.rail
	r_.click(loco["id"])
	check("rail.in_the_cab", r_.riding == loco["id"], said())
	var sign_: float = 1.0
	for turn in 2:
		var x_was: float = trains.pose(loco).origin.x
		_key("move_forward")
		await machines(3.0)
		sign_ = signf(trains.pose(loco).origin.x - x_was)
		if sign_ < 0.0 or s.trains.size() == 1:
			break
		_key("jump")
		await machines(8.0)
		_key("build_rotate")
	for _i in 6: # W, notch by notch, until it moves up the grade
		var tr: Dictionary = trains.train_of(loco["id"])
		note("locomotive at %.1f m, notch %d, %.2f m/s, %s" % [trains.pose(loco).origin.x - at(0, 0).x, int(tr["notch"]), float(tr["v"]), trains.state(tr, loco)])
		if s.trains.size() == 1:
			break
		if absf(float(tr["v"])) < 0.3:
			_key("move_forward")
		await until(10.0, func() -> bool: return s.trains.size() == 1)
	var t0: float = await until(60.0, func() -> bool: return s.trains.size() == 1)
	_key("jump")
	await machines(3.0)
	check("rail.coupled", s.trains.size() == 1, "after %.0f s, train of %d cars" % [t0, s.trains[0]["cars"].size()])
	await frames(5)
	await shot("7_cab")
	_key("use")
	check("rail.out_again", r_.riding == 0, "")
	w.rig.toggle_mode()
	while w.rig.is_switching():
		await frames(1)
	r_.second(loco["id"])
	var fastest: Array = [0.0, 0.0]
	watch = func() -> void:
		fastest[0] = maxf(fastest[0], absf(float(s.trains[0]["v"])))
		fastest[1] = maxf(fastest[1], absf(trains.part_of(loco).watts) if trains.part_of(loco) != null else 0.0)
	var secs: float = 0.0
	while secs < 1500.0 and int(s.stats.get("hauled", 0)) < 100:
		await keep_fire()
		await machines(30.0)
		secs += 30.0
		if secs <= 180.0:
			note("train at %.1f m, %.1f m/s, notch %d, cargo %d, %s" % [trains.pose(loco).origin.x - at(0, 0).x, float(s.trains[0]["v"]), int(s.trains[0]["notch"]), Trains.load_of(s.trains[0]["cars"].filter(func(c: Dictionary) -> bool: return c != loco)[0]), trains.state(s.trains[0], loco)])
		if secs == 60.0:
			await view(at(n / 2, 0), 16.0, 20, 30, "7_railway")
	watch = Callable()
	check("rail.hauled", int(s.stats.get("hauled", 0)) >= 100, "%d pieces over %d m in %.0f s, up to %.1f m/s and %.0f W; %s at the works; %s" % [int(s.stats.get("hauled", 0)), to.x - from.x, secs, fastest[0], fastest[1], s.buildings[to].get("items", {}), trains.state(s.trains[0], loco)])


func _key(action: String) -> void:
	var e: InputEventAction = InputEventAction.new()
	e.action = action
	e.pressed = true
	w.interaction.rail.drive(e)


# ------------------------------------------------------------------ 8: an electrical plan

func _phase_8() -> void:
	var works: Vector2i = site
	await tidy(24)
	await make("charcoal_mark", 1)
	await make("blueprint_sheet", 1)
	await go(w.build.model_position(at(12, 3)))
	hand("blueprint_sheet")
	for corner: Vector2i in [at(10, 2), at(14, 3)]: # transformers, cabinet with its board, contactor
		w.interaction.pick(w.build.model_position(corner) + Vector3(0, 6, 0), Vector3.DOWN)
		w.interaction.primary_press()
	hand("")
	var plans: PlanUse = w.interaction.plans
	if not check("plan.drawn", not plans.plans.is_empty(), said()):
		return
	var plan: Dictionary = plans.plans[-1]
	var cost: Dictionary = Blueprints.cost(plan)
	note("the plan of the control circuit costs %s" % cost)
	await have_ready(cost)
	site = _mark("Power station")
	var before: int = s.buildings.size()
	var spot: Vector2i = at(4, 6)
	await go(w.build.model_position(spot))
	plans.start(plan)
	w.interaction.pick(w.build.model_position(spot) + Vector3(0, 9, 0), Vector3.DOWN)
	w.interaction.primary_press()
	plans.cancel()
	let_go(cost)
	var new_: Array = s.buildings.keys().slice(before)
	var box: Array = new_.filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "control_cabinet")
	if not check("plan.built", new_.size() == 4 and box.size() == 1 and (s.buildings[box[0]].get("board", {}).get("wires", []) as Array).size() == 8, "%d machines, %s" % [new_.size(), said()]):
		return
	# under current, with a push the relay in the copy works its contactor
	var t: Vector2i = new_.filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "lighting_transformer")[0]
	var low: Vector2i = new_.filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "control_transformer")[0]
	var k: Vector2i = new_.filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "contactor")[0]
	await wire(at(10, 2), t, "reinforced_cable")
	await wire(low, box[0], "control_wire", 2, 0)
	await machines(5.0)
	check("plan.works", s.buildings[k].get("in", false), "%s; %s" % [why(k), why(box[0])])
	await view(box[0], 10.0, 30, 30, "8_plan")
	app.hud.open_tab("Factory")
	await shot("8_statistics")
	app.hud.close_panels()
	w.interaction.set_process(false)
	site = works
	var file: FileAccess = FileAccess.open("user://era3_phases/state.json", FileAccess.WRITE)
	app.save_game()
	file.store_string(JSON.stringify({"all": everything(), "digest": digest(), "parts": s.structures.size(), "trains": _trains_text()}))
	file.close()


func _trains_text() -> String:
	return JSON.stringify(TrainIo.write(s), "", true)


# ------------------------------------------------------------------ 9: the same world again

func _phase_9() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://era3_phases/state.json"))
	var live: GameSession = s
	s = SaveManager.load_game(_file(8))["session"] # as read from the disk: the live world has run on for a moment
	var now: Dictionary = JSON.parse_string(JSON.stringify({"all": everything(), "digest": digest(), "parts": s.structures.size(), "trains": _trains_text()}))
	s = live
	var other: Array = want["all"].keys().filter(func(k: String) -> bool: return now["all"].get(k) != want["all"][k])
	check("reload.every_machine_as_it_was", other.is_empty() and now["all"].size() == want["all"].size(), "%d machines, different: %s" % [now["all"].size(), other.slice(0, 3).map(func(k: String) -> String: return "%s / %s" % [now["all"].get(k), want["all"][k]])])
	check("reload.same_items_goals_parts", now["digest"]["inventory"] == want["digest"]["inventory"] and now["digest"]["stage"] == want["digest"]["stage"] and now["parts"] == want["parts"], "stage %s, %d parts" % [now["digest"]["stage"], int(now["parts"])])
	var plain: Callable = func(text: String) -> String: return JSON.stringify(JSON.parse_string(text)) # 14 decimals: reading a number like 3e-14 back may change its last digit
	check("reload.same_trains", plain.call(now["trains"]) == plain.call(want["trains"]), plain.call(now["trains"]).left(200))
	var rack: Vector2i = at(12, 5)
	note("stored after loading: %.0f kJ in the rack, %.0f l in the tank, %.0f kJ of steam in the boilers" % [float(s.buildings[rack]["charge"]) / 1000.0, float(s.buildings[at(15, 0)].get("water", 0.0)),
		s.buildings.values().reduce(func(a: float, b: Dictionary) -> float: return a + float(b.get("steam", 0.0)) / 1000.0, 0.0)])
	var worked: Callable = func() -> int: return int(s.stats.get("worked:electric", 0)) + int(s.stats.get("worked:electric_furnace", 0))
	var runs: int = worked.call()
	var line: Array[Vector2i] = _mine_line()
	await _mine_switch(true)
	await _feed_mine(line, 40)
	await keep_fire()
	await machines(120.0)
	check("reload.current_flows", watts(at(6, 0)) > 50.0 and part(at(6, 0)).zone.hz > 40.0, "%.0f W at %.1f Hz" % [watts(at(6, 0)), part(at(6, 0)).zone.hz])
	check("reload.work_goes_on", worked.call() > runs, "%d runs more by machines on current" % (worked.call() - runs))
	await view(at(6, 3), 14.0, 30, 35, "9_after_loading")
	app.save_game() # a world at work, for the test of the exported game (scripts/server/exe_check.ps1)
	DirAccess.copy_absolute(ProjectSettings.globalize_path(app.save_path), ProjectSettings.globalize_path(_file(9)))
	note("book of energy: %s" % s.ledger)
	note("done in survival: %s" % [s.stats.keys().filter(func(k: String) -> bool: return k.contains(":")).size()])
