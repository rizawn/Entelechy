extends "res://tests/era4_check.gd"
## The last phases of era4_check.gd: controllers in the old works, expansion by blueprint, a power cut, the
## world again in a new process. Run this script for phases 7 to 9; it knows the earlier ones as well.


# ------------------------------------------------------------------ 7: control everywhere

func _phase_7() -> void:
	var works: Vector2i = _mark("Foundry works")
	# the pump that a float and a relay cabinet worked: a level sensor and a controller take over
	await make("motor_controller", 1)
	kept["motor_controller"] = 1
	await make("level_sensor", 1)
	kept["motor_controller"] = 0
	var lake: Vector2i = works + Vector2i(13, 0)
	var pump: Vector2i = works + Vector2i(14, 0)
	var tank: Vector2i = works + Vector2i(15, 0)
	var k2: Vector2i = works + Vector2i(14, 2)
	var box: Vector2i = works + Vector2i(12, 3)
	var t: Vector2i = works + Vector2i(10, 3)
	var low: Vector2i = works + Vector2i(11, 3)
	site = works
	var feel: Vector2i = await against("level_sensor", tank + Vector2i(1, 0), tank)
	var ctl: Vector2i = _free_near("motor_controller", works + Vector2i(16, 3))
	await tidy()
	await make("motor_controller", 1) # tidying may have put it away
	await go(w.build.model_position(ctl))
	place("motor_controller", ctl, 0)
	await unwire(box, k2, "control_wire", 3, 6)
	await wire(low, ctl, "insulated_cable", 1, 0)
	await wire(feel, ctl, "sensor_cable")
	await wire(t, ctl, "control_wire", 2, 16)
	await wire(ctl, k2, "control_wire", 17, 6)
	if float(s.buildings[lake].get("water", 0.0)) < 150.0:
		await pour(lake, 12)
	await machines(5.0)
	check("controller.sees", brain(ctl).cpu.m[Processor.IN + 2] > 20, "level sensor %s, controller %s" % [why(feel), why(ctl)])
	var was: int = int(s.stats.get("controller_switched", 0))
	for turn in 5:
		await bail(tank, lake, 0.2 * PlantSim.capacity(s.buildings[tank], "water"))
		await until(30.0, func() -> bool: return int(s.buildings[ctl].get("rel", 0)) == 1)
		var from: float = float(s.buildings[tank].get("water", 0.0))
		var on_: float = watts(pump)
		var took: float = await until(300.0, func() -> bool: return int(s.buildings[ctl].get("rel", 0)) == 0)
		await machines(2.0)
		if turn == 0 or on_ < 2.0 or watts(pump) > 0.1:
			check("pump.by_program", on_ > 2.0 and watts(pump) < 0.1, "started at %.0f l with %.0f W, stopped after %.0f s at %.0f l; %s" % [from, on_, took, float(s.buildings[tank].get("water", 0.0)), why(ctl)])
	check("controller.switches", int(s.stats.get("controller_switched", 0)) - was >= 10 and int(s.stats.get("smart_water", 0)) >= 2, "%d times" % (int(s.stats.get("controller_switched", 0)) - was))
	# the boiler of the power station tells its level, pressure and warmth to a screen in the electronics works
	var need: Dictionary = {"sensor_controller": 1, "level_sensor": 1, "pressure_sensor": 1, "temperature_sensor": 1, "data_hub": 1, "monitoring_station": 1}
	await have_ready(need)
	let_go(need)
	var fire: Vector2i = _mark("Power station") + Vector2i(1, 0)
	var sides: Array = [["level_sensor", Vector2i(-2, 0), Vector2i(-1, 0)], ["pressure_sensor", Vector2i(-2, 1), Vector2i(-1, 1)], ["temperature_sensor", Vector2i(-1, 2), Vector2i(-1, 1)]]
	var feels: Array[Vector2i] = []
	for x: Array in sides:
		feels.append(await against(x[0], fire + x[1], fire + x[2]))
	site = _mark("Power station")
	var tell: Vector2i = _free_near("sensor_controller", fire + Vector2i(-2, 4))
	await tidy()
	await make("sensor_controller", 1) # tidying may have put it away
	await go(w.build.model_position(tell))
	place("sensor_controller", tell, 0)
	var small: Array = s.buildings.keys().filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "control_transformer" and (c - fire).length() < 12)
	await wire(small[0], tell, "insulated_cable", 1, 0)
	for i in feels.size():
		await wire(feels[i], tell, "sensor_cable", 0, i)
	site = lab_site()
	await own("monitoring_station")
	var st: Vector2i = e4(PLACES["monitoring_station"])
	await make("data_hub", 1) # it may lie in a crate by now
	var hub: Vector2i = _free_near("data_hub", e4(Vector2i(4, 1)))
	await go(w.build.model_position(hub))
	place("data_hub", hub, 0)
	await wire(e4(HOT), hub, "reinforced_cable")
	await data_line(tell, hub)
	await data_line(hub, st)
	await machines(8.0)
	var v: LabView = await sit(st)
	var from_: int = int(s.buildings[tell]["node"])
	var names: Array = [["Boiler level", "level", 100.0], ["Boiler pressure", "pressure", 100.0], ["Boiler warmth", "heat", 1600.0]]
	for i in names.size():
		v.station.chosen = "%d.%d" % [from_, i + 1]
		v.station.watch().merge({"name": names[i][0], "what": names[i][1], "end": names[i][2]}, true)
	v.station.refresh()
	await machines(5.0)
	var b: Dictionary = s.buildings[fire]
	var real: Array = [ElSensors.value(w.sim.plant, fire, "level"), ElSensors.value(w.sim.plant, fire, "pressure"), ElSensors.value(w.sim.plant, fire, "heat")]
	var shown: Array = range(3).map(func(i: int) -> String: return v.station.st().read("%d.%d" % [from_, i + 1]))
	check("station.shows_the_boiler", range(3).all(func(i: int) -> bool: return absf(String(shown[i]).to_float() - real[i]) <= 0.03 * float(names[i][2])), "on the screen %s, at the boiler %s, %.0f l of water" % [shown, real.map(func(x: float) -> String: return "%.1f" % x), float(b.get("water", 0.0))])
	await rise()
	await stage_done(35)


# ------------------------------------------------------------------ 8: a line that runs by itself, twice; a power cut

func _phase_8() -> void:
	site = lab_site()
	await own("electronics_assembler")
	var tool: Vector2i = e4(PLACES["electronics_assembler"])
	var need: Dictionary = {"crate": 2, "electric_inserter": 2, "contactor": 1, "control_transformer": 1, "motor_controller": 1, "level_sensor": 1}
	await have_ready(need)
	let_go(need)
	var source: Vector2i = await build("crate", 8, 12)
	var arms: Array[Vector2i] = [await build("electric_inserter", 9, 12, 2), await build("electric_inserter", 12, 12, 2)]
	var goods: Vector2i = await build("crate", 13, 12)
	for c: Vector2i in arms:
		hand("")
		await go(w.build.model_position(c))
		if int(s.buildings[c].get("reach", 2)) != 1:
			w.interaction.plant.configure(c)
		await wire(e4(HOT) if c == arms[0] else e4(TURN), c, "reinforced_cable")
	# the assembler runs over a contactor that a controller holds as long as the crate behind it has room
	var k: Vector2i = await build("contactor", 9, 9)
	var low: Vector2i = await build("control_transformer", 7, 8)
	var ctl: Vector2i = await build("motor_controller", 10, 9)
	var feel: Vector2i = await against("level_sensor", e4(Vector2i(13, 13)), goods)
	yard.erase("electronics_assembler") # it belongs to the line now: from here on it stands until its controller lets it run
	await unwire(e4(BAR), tool, "three_core_cable")
	await wire(e4(BAR), k, "three_core_cable")
	await wire(k, tool, "three_core_cable", 1, 0)
	await wire(e4(HOT), low, "insulated_cable")
	await wire(low, ctl, "insulated_cable", 1, 0)
	await wire(feel, ctl, "sensor_cable")
	await wire(e4(HOT), ctl, "control_wire", 0, 16)
	await wire(ctl, k, "control_wire", 17, 6)
	await wire(k, e4(HOT), "control_wire", 7, 1)
	await machines(3.0)
	check("line.has_current", volts(tool) > 330.0, "%s; %s" % [why(tool), why(ctl)])
	await make("resistor_paste", 15) # twelve resistors of each: more than the eight tenths of the crate where it stops
	await make("ceramic_substrate", 15)
	await make("component_lead", 120)
	await go(w.build.model_position(tool))
	hand("")
	recipe(tool, "assemble_carbon_resistor")
	for x: Array in [["resistor_paste", 15], ["ceramic_substrate", 15], ["component_lead", 120]]:
		await go(w.build.model_position(source))
		stock(source, x[0], x[1])
	var took: float = await until(900.0, func() -> bool: return int(s.buildings[ctl].get("rel", 0)) == 0)
	var n: int = int(Logistics.crate_items(s.buildings[goods]).get("carbon_resistor", 0))
	check("line.stops_when_full", n >= 80 and volts(tool) < 1.0, "%d resistors in %.0f s without a hand on them, then the controller let go; %s" % [n, took, why(ctl)])
	await go(w.build.model_position(goods))
	stock(goods, "carbon_resistor", -n)
	await until(30.0, func() -> bool: return int(s.buildings[ctl].get("rel", 0)) == 1)
	check("line.goes_on", volts(tool) > 330.0, "with room again")
	# the line once more, from a drawing
	await _second_line(tool)
	# further controllers out of the assembler of the yard
	yard["electronics_assembler"] = tool
	var made: int = int(s.stats.get("made:sensor_controller", 0))
	await make("sensor_controller", 2)
	check("controllers.by_machine", int(s.stats.get("made:sensor_controller", 0)) >= made + 2 or have("sensor_controller") >= 2, "%d more" % (int(s.stats.get("made:sensor_controller", 0)) - made))
	await _power_cut()
	var file: FileAccess = FileAccess.open("user://era4_phases/state.json", FileAccess.WRITE)
	app.save_game()
	file.store_string(JSON.stringify({"all": everything(), "digest": digest(), "parts": s.structures.size(), "designs": s.designs.keys(), "minds": _minds()}))
	file.close()


## The assembler stands in a line now: its parts go into the crate before it, what it makes lies in the one behind it.
func process(way: String, runs: int) -> void:
	var r: Dictionary = RecipeDB.RECIPES[way]
	var source: Vector2i = e4(Vector2i(8, 12))
	var goods: Vector2i = e4(Vector2i(13, 12))
	if r["at"] != "electronics_assembler" or s.buildings.get(source, {}).get("kind", "") != "crate" or s.buildings.get(goods, {}).get("kind", "") != "crate":
		await super(way, runs)
		return
	var tool: Vector2i = e4(PLACES["electronics_assembler"])
	note(". %s x%d in the line at %d s" % [way, runs, int(machine_seconds)])
	for x: String in r["in"]:
		kept[x] = int(kept.get(x, 0)) + int(r["in"][x]) * runs
	await keep_fire()
	for x: String in r["in"]:
		kept[x] = int(kept[x]) - int(r["in"][x]) * runs
	await go(w.build.model_position(tool))
	hand("")
	recipe(tool, way)
	await go(w.build.model_position(source))
	for x: String in r["in"]:
		stock(source, x, int(r["in"][x]) * runs)
	var id: String = RecipeDB.product(way)
	var want: int = int(r["out"][id]) * runs
	await until(900.0, func() -> bool: return int(Logistics.crate_items(s.buildings[goods]).get(id, 0)) >= want)
	await go(w.build.model_position(goods))
	stock(goods, id, -int(Logistics.crate_items(s.buildings[goods]).get(id, 0)))


func _second_line(tool: Vector2i) -> void:
	await make("charcoal_mark", 1)
	await make("blueprint_sheet", 1)
	await go(w.build.model_position(e4(Vector2i(10, 12))))
	hand("blueprint_sheet")
	for corner: Vector2i in [e4(Vector2i(8, 12)), e4(Vector2i(13, 13))]:
		w.interaction.pick(w.build.model_position(corner) + Vector3(0, 6, 0), Vector3.DOWN)
		w.interaction.primary_press()
	hand("")
	var plans: PlanUse = w.interaction.plans
	if not check("plan.drawn", not plans.plans.is_empty(), said()):
		return
	var plan: Dictionary = plans.plans[-1]
	var cost: Dictionary = Blueprints.cost(plan)
	note("the plan of the line costs %s" % cost)
	await have_ready(cost)
	var spot: Variant = null
	for ring in range(3, 12):
		for x in range(-ring, ring + 1):
			for z in range(-ring, ring + 1):
				var c: Vector2i = e4(Vector2i(11, 13)) + Vector2i(x, z)
				if spot == null and maxi(absi(x), absi(z)) == ring and Blueprints.trial(w.build, plan, c - Vector2i(plan["w"], plan["d"]) / 2)["ok"]:
					spot = c
	if not check("plan.place", spot != null, "%s" % [spot]):
		return
	var before: int = s.buildings.size()
	await go(w.build.model_position(spot))
	plans.start(plan)
	w.interaction.pick(w.build.model_position(spot) + Vector3(0, 9, 0), Vector3.DOWN)
	w.interaction.primary_press()
	plans.cancel()
	let_go(cost)
	var new_: Array = s.buildings.keys().slice(before)
	var second: Array = new_.filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "electronics_assembler")
	if not check("plan.built", second.size() == 1 and new_.size() == 6, "%d machines, %s" % [new_.size(), said()]):
		return
	await wire(tool, second[0], "three_core_cable")
	for c: Vector2i in new_:
		if s.buildings[c]["kind"] == "electric_inserter":
			await wire(e4(HOT) if Ports.link_length(e4(HOT), c) <= 8 else e4(TURN), c, "reinforced_cable")
	var crates: Array = new_.filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "crate")
	crates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x)
	for x: Array in [["resistor_paste", 2], ["ceramic_substrate", 2], ["component_lead", 16]]:
		await make(x[0], x[1])
		await go(w.build.model_position(crates[0]))
		stock(crates[0], x[0], x[1])
	await until(200.0, func() -> bool: return int(Logistics.crate_items(s.buildings[crates[1]]).get("carbon_resistor", 0)) >= 24)
	check("plan.works", int(Logistics.crate_items(s.buildings[crates[1]]).get("carbon_resistor", 0)) >= 24, "the copy knows its recipe: %s; %s" % [s.crusher_entry(second[0]).get("recipe", ""), why(second[0])])


## What every program holds and shows.
func _minds() -> Dictionary:
	var out_: Dictionary = {}
	for c: Vector2i in w.sim.plant.boards.runs:
		var r: Object = w.sim.plant.boards.runs[c]
		if r is ElBrain or r is ElComputer:
			out_[str(c)] = {"rom": hash(r.cpu.program()), "node": int(s.buildings[c].get("node", 0)), "screen": r.screen if r is ElComputer else ""}
	return out_


## Pole, busbar and transformers lose the line: everything goes dark, and what comes back is what should.
func _power_cut() -> void:
	var pc: Vector2i = e4(PLACES["computer"])
	var pole: Vector2i = s.buildings.keys().filter(func(c: Vector2i) -> bool: return not Ports.link_between(s.buildings, c, e4(BAR), "overhead_line").is_empty())[0]
	var before: Dictionary = _minds()
	await unwire(pole, e4(BAR), "overhead_line")
	await machines(10.0)
	check("cut.dark", volts(e4(Vector2i(7, 6))) < 1.0 and not brain(pc).on and brain(pc).cpu.byte_at(0x800) == 0, "computer off, its memory empty, %s" % why(pc))
	await wire(pole, e4(BAR), "overhead_line")
	await machines(15.0)
	var r: ElComputer = brain(pc)
	check("cut.back", r.on and r.screen.contains("1+..+10=055") and r.cpu.byte_at(0x800) == 55, "it boots from its program memory and computes again: %s" % r.screen.c_escape())
	var after: Dictionary = _minds()
	check("cut.programs_kept", before.keys().all(func(c: String) -> bool: return after[c]["rom"] == before[c]["rom"] and after[c]["node"] == before[c]["node"]), "%d machines with a program" % before.size())
	var st: ElStation = brain(e4(PLACES["monitoring_station"]))
	check("cut.station_back", st.now.keys().filter(func(line: String) -> bool: return float(st.age[line]) < ElStation.STALE_S).size() >= 3, "measurements arrive again")


# ------------------------------------------------------------------ 9: the same world again

func _phase_9() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://era4_phases/state.json"))
	var live: GameSession = s
	s = SaveManager.load_game(_file(8))["session"]
	var now: Dictionary = JSON.parse_string(JSON.stringify({"all": everything(), "digest": digest(), "parts": s.structures.size(), "designs": s.designs.keys()}))
	s = live
	Designs.open(s) # reading the file once more has registered the designs of that copy
	var other: Array = want["all"].keys().filter(func(k: String) -> bool: return now["all"].get(k) != want["all"][k])
	check("reload.every_machine_as_it_was", other.is_empty() and now["all"].size() == want["all"].size(), "%d machines, different: %s" % [now["all"].size(), other.slice(0, 3).map(func(k: String) -> String: return "%s / %s" % [now["all"].get(k), want["all"][k]])])
	check("reload.same_items_goals_designs", now["digest"]["inventory"] == want["digest"]["inventory"] and now["digest"]["stage"] == want["digest"]["stage"] and now["parts"] == want["parts"] and now["designs"] == want["designs"], "stage %s, %d designs" % [now["digest"]["stage"], now["designs"].size()])
	await keep_fire()
	await machines(20.0)
	var minds: Dictionary = JSON.parse_string(JSON.stringify(_minds()))
	check("reload.minds", want["minds"].keys().all(func(c: String) -> bool: return minds.get(c, {}).get("rom") == want["minds"][c]["rom"] and minds[c]["node"] == want["minds"][c]["node"] and String(minds[c]["screen"]).begins_with(String(want["minds"][c]["screen"]).left(11))), "%d programs, addresses and screens: %s" % [minds.size(), str(minds).c_escape()])
	# production goes on
	var goods: Vector2i = e4(Vector2i(13, 12))
	var source: Vector2i = e4(Vector2i(8, 12))
	var n: int = int(Logistics.crate_items(s.buildings[goods]).get("carbon_resistor", 0))
	recipe(e4(PLACES["electronics_assembler"]), "assemble_carbon_resistor")
	for x: Array in [["resistor_paste", 3], ["ceramic_substrate", 3], ["component_lead", 24]]:
		await make(x[0], x[1])
		await go(w.build.model_position(source))
		stock(source, x[0], x[1])
	await until(200.0, func() -> bool: return int(Logistics.crate_items(s.buildings[goods]).get("carbon_resistor", 0)) >= n + 24)
	check("reload.factory_works", int(Logistics.crate_items(s.buildings[goods]).get("carbon_resistor", 0)) >= n + 24, "%d resistors more" % (int(Logistics.crate_items(s.buildings[goods]).get("carbon_resistor", 0)) - n))
	# and the pump still obeys its program
	var works: Vector2i = _mark("Foundry works")
	var tank: Vector2i = works + Vector2i(15, 0)
	var pump: Vector2i = works + Vector2i(14, 0)
	var smart: int = int(s.stats.get("smart_water", 0))
	await bail(tank, works + Vector2i(13, 0), 0.2 * PlantSim.capacity(s.buildings[tank], "water"))
	await until(30.0, func() -> bool: return watts(pump) > 2.0)
	var on_: float = watts(pump)
	await until(300.0, func() -> bool: return watts(pump) < 0.1)
	check("reload.water_control", on_ > 2.0 and watts(pump) < 0.1 and int(s.stats.get("smart_water", 0)) >= smart + 2, "pump %.0f W, then off at %.0f l" % [on_, float(s.buildings[tank].get("water", 0.0))])
	app.save_game() # a world at work, for the test of the exported game (scripts/server/exe_check.ps1)
	DirAccess.copy_absolute(ProjectSettings.globalize_path(app.save_path), ProjectSettings.globalize_path(_file(9)))
	note("book of energy: %s" % s.ledger)
