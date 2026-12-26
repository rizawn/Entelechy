extends "res://tests/era3_grid.gd"
## Era III in survival, from the world era2_check.gd left behind. Same rules: every piece is dug,
## processed, cast and crafted; the player is moved instead of walked, machine time runs fast.
##   godot --path <game> -s res://tests/era3_check.gd -- <dir> [first phase] [last phase]
## One phase for each stage of the era, then expansion by blueprint, then a new process that only loads.


# ------------------------------------------------------------------ 1: direct current

func _phase_1() -> void:
	check("era2.done", Quests.tier(s) == 22, HudText.quest_text(s, w.sim))
	await clear([[11, 3], [12, 3], [13, 3], [14, 3], [11, 9], [12, 9], [13, 9], [14, 9], [8, 2], [6, 0]])
	var desk_: Vector2i = await build("electrical_workstation", 13, 9)
	var v: BoardView = await wire_board(desk_, [["hand_generator", 0, 0], ["toggle_switch", 4, 0], ["cartridge_fuse", 6, 0], ["panel_ammeter", 9, 0], ["indicator_lamp", 12, 0], ["panel_voltmeter", 9, 3]],
		[[0, 0, 1, 0], [1, 1, 2, 0], [2, 1, 3, 0], [3, 1, 4, 0], [4, 1, 0, 1], [5, 0, 4, 0], [5, 1, 4, 1]])
	v.operate(1)
	for _i in 20:
		v.operate(0)
		await machines(0.25)
	var volt: String = CircuitText.reading(on_board(desk_, 5))
	check("bench.lamp_glows", on_board(desk_, 4).watts > 2.0, "%.1f W, voltmeter %s, ammeter %s" % [on_board(desk_, 4).watts, volt, CircuitText.reading(on_board(desk_, 3))])
	await shot("1_board")
	shut(v)
	# 120 V from the industrial engine to a motor at the shaft place
	var need: Dictionary = {"dc_generator": 1, "heavy_dc_motor": 1, "line_breaker": 1, "ammeter": 1, "reinforced_cable": 14, "multimeter": 1}
	await have_ready(need)
	let_go(need)
	await cast("concrete_foundation", 2, 4, 3, 4)
	await settle(at(5, 0), 3)
	var gen: Vector2i = await build("dc_generator", 6, 0)
	var cut: Vector2i = await build("line_breaker", 7, 2)
	var meter: Vector2i = await build("ammeter", 6, 2)
	var motor: Vector2i = await build("heavy_dc_motor", MOTOR_AT.x, MOTOR_AT.y)
	await wire(gen, cut, "reinforced_cable")
	await wire(cut, meter, "reinforced_cable", 1, 0)
	await wire(meter, motor, "reinforced_cable", 1, 0)
	await keep_fire()
	await until(300.0, func() -> bool: return absf(w.sim.rpm_of(motor)) > 100.0)
	check("dc.motor_turns", absf(w.sim.rpm_of(motor)) > 100.0, "%.0f rpm, %.0f V, %s; generator %.0f rpm %s; engine %s" % [w.sim.rpm_of(motor), volts(motor), why(motor), w.sim.rpm_of(gen), why(gen), say(at(5, 0))])
	note("test meter: %s" % (await measure(motor)).replace("\n", " | "))
	await view(motor, 9.0, 40, 30, "1_dc_line")
	# the shaft place works on current now
	var most: Array = [0.0]
	yard["wire_mill"] = at(SHAFT_AT.x, SHAFT_AT.y)
	var runs: int = int(s.stats.get("worked:wire_mill", 0))
	watch = func() -> void: most[0] = maxf(most[0], watts(motor))
	await make("copper_wire", have("copper_wire") + 40)
	await make("electrical_sheet", have("electrical_sheet") + 24)
	watch = Callable()
	check("dc.machine_works", int(s.stats.get("worked:wire_mill", 0)) > runs and most[0] > 300.0, "motor up to %.0f W, ammeter %s, %.0f V" % [most[0], CircuitText.reading(part(meter)), volts(motor)])
	await stage_done(22)


# ------------------------------------------------------------------ 2: alternating current

func _phase_2() -> void:
	var need: Dictionary = {"three_phase_alternator": 1, "three_phase_motor": 1, "motor_breaker": 1, "frequency_meter": 1, "power_factor_meter": 1, "three_core_cable": 12, "reinforced_cable": 6}
	await have_ready(need)
	await recast("reinforced_foundation", 6, 0, 7, 0)
	await clear([[7, 2], [6, 2], [3, 4]])
	let_go(need)
	var gen: Vector2i = await build("three_phase_alternator", 6, 0)
	var cut: Vector2i = await build("motor_breaker", 6, 2)
	var motor: Vector2i = await build("three_phase_motor", MOTOR_AT.x, MOTOR_AT.y)
	var hz: Vector2i = await build("frequency_meter", 8, 2)
	await wire(gen, cut, "three_core_cable")
	await wire(cut, motor, "three_core_cable", 1, 0)
	await wire(gen, hz, "reinforced_cable")
	await keep_fire()
	await until(300.0, func() -> bool: return absf(w.sim.rpm_of(motor)) > 120.0)
	check("ac.motor_turns", absf(w.sim.rpm_of(motor)) > 120.0, "%.0f rpm, %.0f V, %s, frequency meter %s" % [w.sim.rpm_of(motor), volts(motor), why(motor), CircuitText.reading(part(hz))])
	await view(gen, 9.0, 40, 30, "2_alternator")
	var most: Array = [0.0, 0.0]
	watch = func() -> void:
		if watts(motor) > most[0]:
			most[0] = watts(motor)
			most[1] = part(gen).zone.hz
	await make("steel_plate", have("steel_plate") + 12)
	await make("electrical_sheet", have("electrical_sheet") + 48)
	watch = Callable()
	check("ac.rolling_mill", most[0] > 500.0, "motor up to %.0f W at %.1f Hz" % most)
	await stage_done(23)


# ------------------------------------------------------------------ 3: distribution

func _phase_3() -> void:
	var need: Dictionary = {"step_up_transformer": 1, "step_down_transformer": 1, "lighting_transformer": 1, "busbar": 1, "grounding_rod": 2, "arc_floodlight": 3, "fuse_box": 1, "knife_switch": 1}
	await have_ready(need)
	await tidy(20)
	let_go(need)
	var works: Vector2i = site
	var gen: Vector2i = at(6, 0)
	var bar: Vector2i = await build("busbar", 8, 3)
	await wire(gen, bar, "three_core_cable")
	await cast("reinforced_foundation", 1, 9, 2, 9)
	var up: Vector2i = await build("step_up_transformer", 1, 9)
	await build("grounding_rod", 1, 11)
	await wire(bar, up, "three_core_cable")
	# the copper mine: a second works of its own
	site = Vector2i(69, 42) # beside the copper patches at (75, 37), looked up on the map
	await go(Vector3(75, 0, 46))
	mark("Copper mine", site)
	var mine: Vector2i = site
	await cast("reinforced_foundation", 9, 1, 10, 1)
	var down: Vector2i = await build("step_down_transformer", 9, 1)
	await build("grounding_rod", 9, 3)
	var poles: Array[Vector2i] = await pole_line(works + Vector2i(-1, 10), mine + Vector2i(12, 2))
	site = works
	await wire(up, poles[0], "overhead_line", 1, 0)
	site = mine
	await wire(poles[-1], down, "overhead_line")
	var t: Vector2i = await build("lighting_transformer", 7, 1)
	await wire(down, t, "reinforced_cable", 1, 0)
	var fuse: Vector2i = await build("fuse_box", 5, 1)
	await wire(t, fuse, "reinforced_cable", 1, 0)
	var lamps: Array[Vector2i] = []
	for x in 3:
		lamps.append(await build("arc_floodlight", 1 + x * 4, 6))
		await wire(fuse if x == 0 else lamps[-2], lamps[-1], "insulated_cable", 1 if x == 0 else 0, 0)
	await keep_fire()
	await until(120.0, func() -> bool: return watts(lamps[2]) > 300.0)
	await go(w.build.model_position(at(5, 4)))
	await machines(2.0)
	check("line.lights_the_mine", watts(lamps[2]) > 300.0, "lamps %s W, %.0f V at the poles, %.0f V behind the transformer, %d m of line" % [lamps.map(func(c: Vector2i) -> int: return int(watts(c))), volts(poles[-1]), volts(t), int(Vector2(works - mine).length())])
	await view(down, 14.0, 215, 30, "3_mine_in_light")
	# a short circuit behind the fuse: the switch joins both wires
	var bad: Vector2i = await build("knife_switch", 5, 3)
	await wire(fuse, bad, "control_wire", 2, 0)
	await wire(fuse, bad, "control_wire", 3, 2)
	use(bad)
	var took: float = await until(60.0, func() -> bool: return s.buildings[fuse].get("tripped", false))
	check("fuse.opens", s.buildings[fuse].get("tripped", false) and watts(lamps[0]) < 1.0, "a short circuit blows it within %.0f s: %s" % [took, why(fuse)])
	use(bad)
	remove(bad)
	await make("copper_wire", 1)
	await go(w.build.model_position(fuse))
	give(fuse, "copper_wire")
	await machines(5.0)
	check("fuse.mended", watts(lamps[0]) > 300.0, "%s, %d resets" % [said(), int(s.stats.get("breaker_reset", 0))])
	site = works
	await view(up, 12.0, 30, 25, "3_step_up")
	await stage_done(24)


# ------------------------------------------------------------------ 4: contacts that work contacts

func _phase_4() -> void:
	var need: Dictionary = {"lighting_transformer": 1, "control_transformer": 1, "contactor": 2, "overload_relay": 1, "emergency_stop": 1, "control_cabinet": 1, "float_switch": 1, "electric_pump": 1, "water_tank": 1}
	await have_ready(need)
	await tidy(20)
	let_go(need)
	var bar: Vector2i = at(8, 3)
	var cut: Vector2i = at(6, 2)
	var motor: Vector2i = at(MOTOR_AT.x, MOTOR_AT.y)
	var t: Vector2i = await build("lighting_transformer", 10, 3)
	await wire(bar, t, "reinforced_cable")
	# the motor of the shaft place gets a contactor, an overload relay and a red button
	var k: Vector2i = await build("contactor", 6, 3)
	var guard: Vector2i = await build("overload_relay", 5, 3)
	var stop: Vector2i = await build("emergency_stop", 6, 4)
	await unwire(cut, motor, "three_core_cable", 1, 0)
	await wire(cut, k, "three_core_cable", 1, 0)
	await wire(k, guard, "three_core_cable", 1, 0)
	await wire(guard, motor, "three_core_cable", 1, 0)
	await wire(t, stop, "control_wire", 2, 0)
	await wire(stop, guard, "control_wire", 1, 6)
	await wire(guard, k, "control_wire", 7, 6)
	await wire(k, t, "control_wire", 7, 3)
	await keep_fire()
	await until(120.0, func() -> bool: return absf(w.sim.rpm_of(motor)) > 120.0)
	check("control.contactor_starts_the_motor", absf(w.sim.rpm_of(motor)) > 120.0, "%.0f rpm, contactor %s" % [w.sim.rpm_of(motor), why(k)])
	for _i in 3:
		await go(w.build.model_position(stop))
		hand("")
		use(stop)
		await machines(1.0)
		var off: float = watts(motor)
		use(stop)
		await machines(5.0)
		if off > 0.1 or watts(motor) < 1.0:
			check("control.stop_button", false, "%.1f W stopped, %.1f W after" % [off, watts(motor)])
	note("the red button: %d switchings by relays and contactors" % int(s.stats.get("relay_switched", 0)))
	await view(k, 7.0, 30, 35, "4_motor_control")
	# a tank that keeps itself full: 24 V float, a relay in a cabinet, 230 V on the contactor of the pump
	var lake: Vector2i = at(13, 0)
	if float(s.buildings[lake].get("water", 0.0)) < 150.0:
		await pour(lake, 15)
	var pump: Vector2i = await build("electric_pump", 14, 0)
	var tank: Vector2i = await build("water_tank", 15, 0)
	var float_: Vector2i = await build("float_switch", 15, 1, 1)
	await settle(float_, 3)
	var low: Vector2i = await build("control_transformer", 11, 3)
	var box: Vector2i = await build("control_cabinet", 12, 3)
	var k2: Vector2i = await build("contactor", 14, 2)
	var v: BoardView = await wire_board(box, [["relay", 0, 0], ["cartridge_fuse", 4, 0], ["toggle_switch", 8, 0], ["indicator_lamp", 11, 0]],
		[[-1, 0, 1, 0], [1, 1, 2, 0], [2, 1, 0, 0], [0, 1, -1, 1], [3, 0, 0, 0], [3, 1, 0, 1], [-1, 2, 0, 2], [0, 3, -1, 3]])
	v.operate(2)
	await shot("4_cabinet_board")
	shut(v)
	await wire(t, low, "insulated_cable", 1, 0)
	await wire(low, float_, "control_wire", 2, 0)
	await wire(float_, box, "control_wire", 2, 0)
	await wire(low, box, "control_wire", 3, 1)
	await wire(t, box, "control_wire", 2, 2)
	await wire(box, k2, "control_wire", 3, 6)
	await wire(k2, t, "control_wire", 7, 3)
	await wire(t, k2, "insulated_cable", 1, 0)
	await wire(k2, pump, "insulated_cable", 1, 0)
	await machines(5.0)
	check("pump.starts_by_itself", watts(pump) > 2.0, "%.0f W, %s; contactor %s; tank %.0f l" % [watts(pump), why(pump), why(k2), float(s.buildings[tank].get("water", 0.0))])
	for turn in 2:
		var took: float = await until(600.0, func() -> bool: return watts(pump) < 0.1)
		var full: float = float(s.buildings[tank].get("water", 0.0))
		check("pump.stops_when_full", watts(pump) < 0.1 and full > 40.0, "after %.0f s with %.0f l" % [took, full])
		for _i in 6:
			if watts(pump) < 0.1:
				await make("empty_bucket", 1)
				await go(w.build.model_position(tank))
				give(tank, "empty_bucket")
				if have("filled_bucket") == 0:
					break
				await go(w.build.model_position(lake))
				give(lake, "filled_bucket")
				give(lake, "half_bucket")
				await machines(2.0)
		check("pump.starts_again", watts(pump) > 2.0, "at %.0f l, %.0f W" % [float(s.buildings[tank].get("water", 0.0)), watts(pump)])
	await view(pump, 8.0, 20, 35, "4_automatic_pump")
	# a jammed machine: the overload relay takes the motor off before it burns
	await settle(guard, 0)
	var jam: Vector2i = at(SHAFT_AT.x, SHAFT_AT.y)
	await clear([[SHAFT_AT.x, SHAFT_AT.y]])
	await build("brake", SHAFT_AT.x, SHAFT_AT.y, 1)
	use(jam)
	var opened: float = await until(120.0, func() -> bool: return s.buildings[guard].get("tripped", false))
	check("overload.takes_it_off", s.buildings[guard].get("tripped", false) and watts(motor) < 0.1 and not s.buildings[motor].get("tripped", false), "after %.0f s: %s" % [opened, why(guard)])
	await clear([[SHAFT_AT.x, SHAFT_AT.y]])
	await settle(guard, 2)
	await go(w.build.model_position(guard))
	use(guard)
	await until(60.0, func() -> bool: return absf(w.sim.rpm_of(motor)) > 120.0)
	check("overload.reset", absf(w.sim.rpm_of(motor)) > 120.0, "%.0f rpm, %d switchings" % [w.sim.rpm_of(motor), int(s.stats.get("relay_switched", 0))])
	await stage_done(25)


# ------------------------------------------------------------------ 5: a line without shaft or steam

## A place for the drill on a patch with `n` free cells in a row before it.
func _line_spot(vein: String, n: int) -> Array:
	var best: Array = []
	for ch in 9:
		for r: Dictionary in w.gen.chunk_resources(WorldGen.chunk_of(Vector3(site.x, 0, site.y)) + Vector2i(ch % 3 - 1, ch / 3 - 1)):
			if r["kind"] != vein or int(s.depleted.get(r["id"], 90)) < 60:
				continue
			for k in 100:
				var c: Vector2i = Vector2i(floori(r["pos"].x) + k % 5 - 2, floori(r["pos"].z) + k / 5 % 5 - 2)
				var d: Vector2i = BuildingDB.dir_of(k / 25)
				if w.build.where.vein_id(c, [vein]) == r["id"] and w.build.where.machine("industrial_drill", c, k / 25, true)["ok"] \
						and range(1, n + 1).all(func(i: int) -> bool: return w.build.where.machine("crate", c + d * i, 0, true)["ok"]):
					var far: float = Vector2(c + d * 4 - site - Vector2i(6, 2)).length()
					if best.is_empty() or far < best[2]:
						best = [c, k / 25, far]
	return best


func _phase_5() -> void:
	var works: Vector2i = site
	var need: Dictionary = {"busbar": 1, "electric_drill": 1, "electric_conveyor": 1, "fast_conveyor": 1, "steel_crate": 2, "electric_inserter": 4, "resistance_furnace": 1, "electric_assembler": 1}
	await make("industrial_assembler", 2) # one becomes the electric assembler, the yard goes on with the other
	save_ready()
	await have_ready(need)
	await tidy(20)
	let_go(need)
	await _mine_switch(true) # while there is current to make it with
	save_ready()
	site = _mark("Copper mine")
	await go(w.build.model_position(at(6, 2)))
	var spot: Array = _line_spot("copper_ore", 7)
	if not check("line.spot", not spot.is_empty(), spot):
		return
	var d: Vector2i = BuildingDB.dir_of(spot[1])
	var o: Vector2i = spot[0] - site
	var kinds: Array = [["electric_drill", spot[1]], ["electric_conveyor", spot[1]], ["fast_conveyor", spot[1]], ["steel_crate", 0], ["electric_inserter", spot[1] + 2], ["resistance_furnace", 0], ["electric_inserter", spot[1] + 2], ["steel_crate", 0]]
	var mine: Vector2i = site
	site = spot[0]
	turn_ = 0
	var even: bool = await _even(range(kinds.size()).map(func(i: int) -> Vector2i: return d * i))
	site = mine
	print("ERA3 row: %s" % ("made level with the hoe" if even else "too steep for the hoe, stone footings carry it at the height of the drill"))
	for i in range(1, 1 if even else kinds.size()):
		await build("foundation", o.x + d.x * i, o.y + d.y * i)
	var line: Array[Vector2i] = []
	for i in kinds.size():
		line.append(await build(kinds[i][0], o.x + d.x * i, o.y + d.y * i, kinds[i][1]))
	for i: int in [4, 6]:
		await go(w.build.model_position(line[i]))
		hand("")
		if int(s.buildings[line[i]].get("reach", 2)) != 1:
			w.interaction.plant.configure(line[i])
	var down: Vector2i = at(9, 1)
	var bar: Vector2i = _free_near("busbar", (line[3] + down) / 2)
	await build("busbar", bar.x - site.x, bar.y - site.y)
	await wire(down, bar, "three_core_cable", 1, 0)
	await wire(bar, line[0], "three_core_cable")
	await wire(bar, line[5], "reinforced_cable")
	await wire(at(7, 1), line[1], "reinforced_cable", 1, 0)
	await wire(line[1], line[4], "insulated_cable")
	await wire(line[4], line[6], "insulated_cable")
	recipe(line[5], "refined_copper")
	await keep_fire()
	var t: float = 0.0
	while t < 4000.0 and int(s.stats.get("worked:electric_furnace", 0)) < 22:
		await keep_fire()
		await machines(60.0)
		t += 60.0
	await go(w.build.model_position(line[3]))
	note("line after %.0f s: drill %s %.0f W, belt %s, furnace %s %.0f W, arm %s; alternator %.0f W %.1f Hz %.0f V" % [t, say(line[0]), watts(line[0]), why(line[1]), say(line[5]), watts(line[5]), say(line[4]),
		watts(_works(6, 0)), part(_works(6, 0)).zone.hz, volts(_works(6, 0))])
	check("line.ore_to_copper", int(Logistics.crate_items(s.buildings[line[7]]).get("refined_copper", 0)) >= 15, "%s in the last crate, %s in the first" % [Logistics.crate_items(s.buildings[line[7]]), Logistics.crate_items(s.buildings[line[3]])])
	await view(line[3], 12.0, 30, 35, "5_electric_line")
	# electrical parts made by the third assembler, fed and emptied by electric arms
	site = works
	await _mine_switch(false) # the furnace pulls the whole works down to 35 Hz
	await keep_fire()
	await until(300.0, func() -> bool: return volts(_works(6, 0)) > 300.0) # a motor started before that stalls and holds the alternator down
	check("works.recovers", volts(_works(6, 0)) > 300.0, "%.0f V" % volts(_works(6, 0)))
	await cast("concrete_foundation", 10, 11, 11, 12)
	var tool: Vector2i = await build("electric_assembler", 10, 11)
	var source: Vector2i = await build("crate", 8, 11)
	var goods: Vector2i = await build("crate", 13, 11)
	var arms: Array[Vector2i] = [await build("electric_inserter", 9, 11, 2), await build("electric_inserter", 12, 11, 2)]
	for c: Vector2i in arms:
		hand("")
		if int(s.buildings[c].get("reach", 2)) != 1:
			w.interaction.plant.configure(c)
	await wire(at(8, 3), tool, "three_core_cable")
	await wire(at(10, 3), arms[0], "reinforced_cable", 1, 0)
	await wire(arms[0], arms[1], "insulated_cable")
	recipe(tool, "make_contact")
	for x: Array in [["copper_bar", 15], ["tin_ingot", 15], ["steel_spring", 30]]:
		await make(x[0], x[1])
		await go(w.build.model_position(source))
		stock(source, x[0], x[1])
	await keep_fire()
	await until(600.0, func() -> bool: return int(Logistics.crate_items(s.buildings[goods]).get("contact_tip", 0)) >= 60)
	check("assembler.makes_electrical_parts", int(Logistics.crate_items(s.buildings[goods]).get("contact_tip", 0)) >= 60, "%s, %s, arms %s / %s" % [Logistics.crate_items(s.buildings[goods]), say(tool), say(arms[0]), say(arms[1])])
	await view(tool, 9.0, 30, 35, "5_assembler")
	note("runs of machines with their own motor: %d" % int(s.stats.get("worked:electric", 0)))
	await until(3000.0, func() -> bool: return Quests.tier(s) > 26)
	await stage_done(26)
