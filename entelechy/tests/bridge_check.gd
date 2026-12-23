extends "res://tests/bridge_kit.gd"
## Era 1.5 in survival, from the world career_check.gd left behind to a steam line that makes cable
## by itself. The same rules: every piece is gathered, processed and crafted, every machine is
## worked by the calls a click makes; the player is moved instead of walked, machine time runs fast.
##   godot --path <game> -s res://tests/bridge_check.gd -- <dir> [first phase, A to H] [last phase]
## Each phase leaves a save, so a later one can be repeated alone. H is a new process that only loads.

const PHASES: String = "ABCDEFGH"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	_start()
	var first: String = args[1] if args.size() > 1 else "A"
	var last: String = args[2] if args.size() > 2 else first if first == "H" else "G"
	var from: String = SAVE if first == "A" else _file(PHASES[PHASES.find(first) - 1])
	app.save_path = "user://bridge/world.json" # its own folder: Continue takes the newest world of a folder
	for dir: String in ["user://bridge", "user://bridge_phases"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for end: String in [".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(app.save_path + end))
	DirAccess.copy_absolute(ProjectSettings.globalize_path(from), ProjectSettings.globalize_path(app.save_path))
	app.show_menu()
	await process_frame
	if not check("load.%s" % first, app.continue_game()):
		quit(1)
		return
	await _ready_world()
	w.sim.set_physics_process(false)
	raw.append_array(Deposits.PATCHES + PackedStringArray(["latex"]))
	locate()
	site = _find_mark()
	home = site
	for i in range(PHASES.find(first), PHASES.find(last) + 1):
		var t0: int = Time.get_ticks_msec()
		await call("_phase_" + PHASES[i].to_lower())
		if failed > 0:
			break
		if PHASES[i] != "H":
			app.save_game()
			DirAccess.copy_absolute(ProjectSettings.globalize_path(app.save_path), ProjectSettings.globalize_path(_file(PHASES[i])))
		print("BRIDGE phase %s took %.0f s" % [PHASES[i], (Time.get_ticks_msec() - t0) / 1000.0])
	check("log.no_errors", AppLog.error_count() == 0, AppLog.error_count())
	print("CAREER RESULT %d passed, %d failed; %d gathering hits, %.0f s of machine time" % [passed, failed, hits, machine_seconds])
	if failed > 0:
		print("BAG ", s.inventory.to_dict())
		await shot("failed")
	app.quit_to_menu()
	quit(1 if failed > 0 else 0)


func _file(phase: String) -> String:
	return "user://bridge_phases/%s.json" % phase


## The site is where the map marker says.
func _find_mark() -> Vector2i:
	for m: Dictionary in s.markers:
		if m["name"] == "Steam works":
			return Vector2i(floori(m["x"]), floori(m["z"]))
	return Vector2i.ZERO


func record(cell: Vector2i, phase: int) -> void:
	await make("charcoal_mark", 1)
	await make("blueprint_sheet", 1)
	await go(w.build.model_position(cell))
	await machines(1.0)
	hand("")
	use(cell)
	await machines(1.0)
	check("phase.%s_done" % PHASES[phase - 8], Quests.tier(s) == phase + 1, HudText.quest_text(s, w.sim) + " | " + said())


func desk() -> Vector2i:
	return s.buildings.keys().filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "research_workbench")[0]


# ------------------------------------------------------------------ A: how much one arm can do

func _phase_a() -> void:
	check("era1.done", Quests.tier(s) == 8, HudText.quest_text(s, w.sim))
	# What is not needed now goes into crates: the bag has 36 places.
	await find_site(16, 19)
	home = site
	(app.map as WorldMap).add_marker(Vector2(site.x + 0.5, site.y + 0.5))
	s.markers[-1]["name"] = "Steam works"
	for i in 4:
		await make("crate", 1)
		await go(w.build.model_position(at(12 + i, 18)))
		place("crate", at(12 + i, 18), 0)
	# One, two, three machines on the arm: the speed falls, the work per second does not grow.
	await make("wood", 60)
	await make("ore", 45)
	await make("crushed_ore", 12)
	var rpm: Array[float] = []
	var kinds: Array = [["crusher", "crushed_ore"], ["sawmill", "planks"], ["sifter", "copper_grit"]]
	for n in [1, 2, 3]:
		for k: Array in kinds.slice(0, n):
			await go(w.build.model_position(yard[k[0]]))
			hand("")
			recipe(yard[k[0]], k[1])
			use(yard[k[0]], 6)
		await hold(yard["crank"], 6.0)
		var src: Dictionary = w.sim.readings(yard["crank"])["source"]
		rpm.append(absf(w.sim.rpm_of(yard["crank"])))
		print("BRIDGE hand crank with %d machines: %.1f rpm, %.1f W, %s" % [n, rpm[-1], src["own"], kinds.slice(0, n).map(func(k: Array) -> String: return say(yard[k[0]]))])
		if n == 3:
			await machines(1.0)
		w.interaction.release_primary()
	check("crank.loads_cost_speed", rpm[0] > rpm[1] and rpm[1] > rpm[2], rpm)
	await hold(yard["crank"], 60.0)
	w.interaction.release_primary()
	for k: Array in kinds:
		use(yard[k[0]])
	var c: Vector2i = await build("research_workbench", 13, 15, 3)
	await record(c, 8)


# ------------------------------------------------------------------ B: fire

func _phase_b() -> void:
	await gather("clay", 40)
	await gather("sand", 16)
	await gather("coal", 30)
	yard["charcoal_kiln"] = await build("charcoal_kiln", 0, 17)
	yard["brick_kiln"] = await build("brick_kiln", 3, 17)
	await make("charcoal", 4)
	await make("fired_brick", 4)
	check("fire.brick_and_charcoal", have("fired_brick") >= 4 and have("charcoal") >= 4, said())
	yard["stone_furnace"] = await build("stone_furnace", 6, 17)
	hand("")
	check("furnace.says_what_is_missing", say(yard["stone_furnace"]).begins_with("INCOMPLETE"), say(yard["stone_furnace"]))
	await make("crucible", 1)
	await go(w.build.model_position(yard["stone_furnace"]))
	give(yard["stone_furnace"], "crucible")
	await make("refined_iron", 6)
	check("furnace.slag_kept", have("slag") >= 4, "%d slag" % have("slag"))
	await view(at(3, 17), 9.0, 20, 30, "b_fire")
	await record(desk(), 9)


# ------------------------------------------------------------------ C: water, rubber, wire

func _phase_c() -> void:
	await make("empty_bucket", 1)
	await fill_bucket()
	check("bucket.filled", have("filled_bucket") == 1, said())
	var tap: Variant = null
	for _i in 2:
		await make("tree_tap", 1)
		await make("collection_cup", 1)
		var c: Vector2i = _deposit("latex_tree")
		for r: Dictionary in w.gen.chunk_resources(c):
			var cell: Vector2i = BuildManager.cell_of(r["pos"])
			if r["kind"] == "latex_tree" and int(s.depleted.get(r["id"], 1)) > 0 and not s.buildings.has(cell):
				await go(r["pos"])
				place("tree_tap", cell, 0)
				give(cell, "collection_cup")
				tap = cell
				break
	await machines(120.0)
	check("latex.runs", tap != null and say(tap).begins_with("RUNNING") or say(tap).begins_with("FULL"), say(tap))
	await view(tap, 5.0, 40, 15, "c_tap")
	for tool: String in ["manual_shears", "bench_roller", "wire_drawer", "bench_press", "bench_insulation_jig"]:
		await make(tool, 1)
	# Plate to strip, strip to rod, rod to wire, sap to sheet, both to cable: the first of each by hand.
	await make("copper_strip", 4)
	await go(w.build.model_position(bench))
	work_at_bench("roll_rod")
	await make("copper_wire", 8)
	await make("insulated_cable", 4)
	check("cable.made", have("insulated_cable") >= 4, have("insulated_cable"))
	# A tank filled with the bucket, a hose to the next one: it needs the bulb once, then it runs alone.
	var high: Vector2i = await build("water_tank", 0, 15)
	await build("fluid_junction", 1, 15)
	var low: Vector2i = await build("water_tank", 5, 15)
	await pour(high, 4)
	check("tank.poured", float(s.buildings[high]["water"]) > 25.0, "%.1f l" % float(s.buildings[high]["water"]))
	await link(high, low, "water_hose")
	await machines(5.0)
	check("siphon.waits_for_the_bulb", float(s.buildings[low].get("water", 0.0)) < 0.01)
	await make("priming_bulb", 1)
	await go(w.build.model_position(high))
	give(high, "priming_bulb")
	await machines(60.0)
	check("siphon.runs", float(s.buildings[low].get("water", 0.0)) > 1.0, "%.1f l, %s" % [float(s.buildings[low].get("water", 0.0)), said()])
	await view(at(1, 15), 6.0, 10, 25, "c_water")
	await record(desk(), 10)


# ------------------------------------------------------------------ D: steam turns the shaft

func _phase_d() -> void:
	var boil: Vector2i = await build("boiler", 0, 3)
	await build("steam_junction", 1, 3)
	var crank: Vector2i = await build("steam_crank", 2, 3)
	await build("junction", 3, 3)
	var mill: Vector2i = await build("crusher", 4, 3)
	await build("conveyor", 5, 3)
	await build("conveyor", 6, 3)
	var store: Vector2i = await build("crate", 7, 3)
	await build("shaft", 3, 4, 1)
	for x in [3, 4, 5]:
		await build("junction", x, 5)
	await build("shaft", 5, 4, 1)
	await build("hopper", 4, 2, 1)
	var bin: Vector2i = await build("crate", 4, 1)
	var saw: Vector2i = await build("sawmill", 3, 6, 1)
	await make("ore", 40)
	await make("wood", 30)
	await go(w.build.model_position(mill))
	stock(bin, "ore", 40)
	hand("")
	recipe(saw, "planks")
	use(saw, 15)
	await machines(2.0)
	check("boiler.says_what_is_missing", say(boil).begins_with("LOW WATER"), say(boil))
	await pour(boil, 2)
	await make("coal", 10)
	await go(w.build.model_position(boil))
	give(boil, "coal", 2)
	use(crank) # the throttle stays shut until there is pressure
	var took: float = await until(300.0, func() -> bool: return PlantSim.pressure(s.buildings[boil]) > 0.6)
	check("boiler.under_pressure", PlantSim.pressure(s.buildings[boil]) > 0.6, "%s, %.0f %% after %.0f s" % [say(boil), PlantSim.pressure(s.buildings[boil]) * 100.0, took])
	await view(boil, 6.0, 320, 20, "d_boiler")
	use(crank)
	await machines(30.0)
	check("steam.drives_the_old_machines", say(mill) == "RUNNING" and say(saw) == "RUNNING", "%s / %s / %s" % [say(mill), say(saw), say(crank)])
	print("BRIDGE steam crank with 2 machines and belts: %.1f rpm, %.1f W" % [absf(w.sim.rpm_of(crank)), float(w.sim.readings(crank)["source"]["own"])])
	await view(at(4, 3), 9.0, 20, 32, "d_steam_line")
	await make("load", 2)
	await go(w.build.model_position(crank))
	place("load", at(2, 5), 2)
	use(at(2, 5))
	await machines(20.0)
	print("BRIDGE steam crank with a brake load: %.1f rpm, %.1f W" % [absf(w.sim.rpm_of(crank)), float(w.sim.readings(crank)["source"]["own"])])
	await until(600.0, func() -> bool: return int(Logistics.crate_items(s.buildings[store]).get("crushed_ore", 0)) >= 20)
	check("belt.carries_to_the_crate", int(Logistics.crate_items(s.buildings[store]).get("crushed_ore", 0)) >= 15, Logistics.crate_items(s.buildings[store]))
	# A beam pump on the same shaft keeps the boiler full, so nobody has to carry water there again.
	remove(at(2, 5))
	var low: Vector2i = await build("water_tank", 4, 6)
	var pump: Vector2i = await build("beam_water_pump", 5, 6)
	var lead: Vector2i = await build("fluid_junction", 6, 6)
	var funnel: Vector2i = await build("fill_funnel", 4, 7)
	await pour(funnel, 5)
	check("funnel.fills_the_tank", float(s.buildings[low]["water"]) > 30.0, "%.1f l in the tank, %.1f l in the funnel" % [float(s.buildings[low]["water"]), float(s.buildings[funnel]["water"])])
	var was: float = float(s.buildings[boil]["water"])
	await link(lead, boil, "water_hose")
	await machines(60.0) # the pump pushes the air out: this hose needs no bulb
	check("pump.feeds_the_boiler", float(s.buildings[boil]["water"]) > maxf(was, 18.0), "%.1f to %.1f l, %s" % [was, float(s.buildings[boil]["water"]), say(pump)])
	# Closed throttle: the line runs down.
	hand("")
	use(crank)
	await machines(60.0)
	check("throttle.stops_the_line", absf(w.sim.rpm_of(crank)) < 5.0, "%.1f rpm" % absf(w.sim.rpm_of(crank)))
	use(crank)
	await machines(20.0)
	await record(desk(), 11)


# ------------------------------------------------------------------ E: a little current

func _phase_e() -> void:
	for tool: String in ["bench_stripper", "bench_cutter", "bench_winder"]:
		await make(tool, 1)
	await build("steam_pipe", 1, 2, 1)
	await build("steam_junction", 1, 1)
	var conv: Vector2i = await build("steam_converter", 2, 0)
	var pole: Vector2i = await build("power_pole", 6, 0)
	var fuse: Vector2i = await build("fuse_module", 8, 0)
	var meter: Vector2i = await build("electric_meter", 9, 0)
	await link(conv, pole, "insulated_cable")
	await link(pole, fuse, "insulated_cable")
	await link(fuse, meter, "insulated_cable")
	var lamp: Vector2i = await build("electric_lamp", 9, 2)
	await link(meter, lamp, "insulated_cable")
	await _fire(12)
	await machines(40.0)
	check("lamp.lit", float(s.buildings[lamp].get("volts", 0.0)) > 12.0, "%.1f V, %s" % [float(s.buildings[lamp].get("volts", 0.0)), say(conv)])
	var motors: Array[Vector2i] = []
	var tools: Array[Vector2i] = []
	for i in 4:
		motors.append(await build("small_motor", 11, i * 2))
		tools.append(await build(["sifter", "sawmill", "sawmill", "sifter"][i], 12, i * 2))
		await link(meter if i < 2 else motors[i - 1], motors[i], "insulated_cable")
	await make("crushed_ore", 40)
	await make("planks", 40)
	await _fire(12)
	hand("")
	await make("wood", 1)
	await go(w.build.model_position(tools[1]))
	hand("")
	use(tools[1])
	await machines(10.0)
	check("motor.too_weak_is_named", say(tools[1]).begins_with("STALLED"), say(tools[1]))
	for c: Vector2i in tools.slice(1, 3):
		await go(w.build.model_position(c))
		recipe(c, "shingle") # thin boards need less torque than logs
	for i in 4:
		await go(w.build.model_position(tools[i]))
		use(tools[i], 10)
	await until(60.0, func() -> bool: return tools.all(func(c: Vector2i) -> bool: return say(c) == "RUNNING"))
	var net: Dictionary = w.sim.plant.current.island(meter)
	print("BRIDGE four motors and a lamp: wanted %.0f W, given %.0f W, used %.0f W, motors %s rpm, %s" % [net["wanted"], net["given"], net["used"],
		motors.map(func(c: Vector2i) -> int: return int(absf(w.sim.rpm_of(c)))), tools.map(say)])
	check("motors.drive_four_machines", tools.all(func(c: Vector2i) -> bool: return say(c) == "RUNNING"), tools.map(say))
	await view(at(10, 3), 9.0, 330, 35, "e_current")
	await machines(60.0)
	# Too much on purpose: brakes on every shaft.
	for z in [8, 10]:
		motors.append(await build("small_motor", 11, z))
		await link(motors[-2], motors[-1], "insulated_cable")
	await make("load", 6)
	await go(w.build.model_position(meter))
	for z in [8, 10]:
		place("load", at(12, z), 0)
		use(at(12, z))
	for i in 4:
		remove(tools[i])
		place("load", at(12, i * 2), 0)
		use(at(12, i * 2))
	await machines(20.0)
	net = w.sim.plant.current.island(meter)
	print("BRIDGE overload: wanted %.0f W, given %.0f W, fuse tripped %s, %s" % [net["wanted"], net["given"], s.buildings[fuse].get("tripped", false), say(fuse)])
	check("current.has_a_limit", float(net["given"]) <= PilotCurrent.DYNAMO_W + 0.5 and (s.buildings[fuse].get("tripped", false) or float(net["wanted"]) > float(net["given"])), say(meter))
	for z in [8, 10]:
		use(at(12, z)) # brakes off
	for i in 4:
		remove(at(12, i * 2))
		place(["sifter", "sawmill", "sawmill", "sifter"][i], at(12, i * 2), 0)
	hand("")
	var by_current: int = int(s.stats.get("made_by_current", 0))
	if s.buildings[fuse].get("tripped", false):
		await go(w.build.model_position(fuse))
		use(fuse)
	await machines(5.0)
	check("fuse.holds_after_reset", not s.buildings[fuse].get("tripped", false) and float(s.buildings[lamp].get("volts", 0.0)) > 12.0, "%s, lamp %.1f V" % [say(fuse), float(s.buildings[lamp].get("volts", 0.0))])
	await make("crushed_ore", 20)
	await _fire(12)
	await go(w.build.model_position(tools[0]))
	hand("")
	use(tools[0], 6)
	use(tools[3], 4)
	await machines(60.0)
	check("current.comes_back", int(s.stats.get("made_by_current", 0)) > by_current, "%d pieces, then %d, %s" % [by_current, int(s.stats.get("made_by_current", 0)), say(motors[0])])
	await record(desk(), 12)


## Keeps the boiler going: coal up to `n` pieces and a bucket of water when it runs low.
func _fire(n: int) -> void:
	var boil: Vector2i = at(0, 3)
	if Logistics.fuel_count(s.buildings[boil]) < n:
		await make("coal", n)
	await go(w.build.model_position(boil))
	hand("")
	if s.buildings[boil].has("tray"):
		use(boil)
	while Logistics.fuel_count(s.buildings[boil]) < n and have("coal") > 0:
		give(boil, "coal")
	if float(s.buildings[boil]["water"]) <= 10.0:
		await pour(boil, 1)


# ------------------------------------------------------------------ F: the line that feeds itself

func _phase_f() -> void:
	# Two belts bring wire and rubber, two arms feed the assembler, the crate behind it fills up.
	for z in [4, 5, 6, 7]:
		await build("steam_pipe", 1, z, 1)
	await build("steam_junction", 1, 8)
	for x in [2, 3]:
		await build("steam_pipe", x, 8)
	for z in [8, 9, 10, 11]:
		await build("steam_junction", 4, z)
	var asm: Vector2i = await build("steam_assembler", 6, 9)
	var goods: Vector2i = await build("crate", 7, 9)
	var arms: Array[Vector2i] = [await build("steam_inserter", 5, 8, 3), await build("steam_inserter", 5, 11, 1)]
	var bins: Array[Vector2i] = []
	for z in [7, 12]:
		for x in [5, 6, 7]:
			await build("conveyor", x, z, 2)
		await build("hopper", 8, z, 2)
		bins.append(await build("crate", 9, z))
	var pole: Vector2i = await build("power_pole", 10, 7)
	await link(at(9, 0), pole, "insulated_cable")
	var motor: Vector2i = await build("small_motor", 7, 13, 3)
	await link(pole, motor, "insulated_cable")
	await make("copper_wire", 48)
	await make("rubber_sheet", 24)
	await go(w.build.model_position(bins[0]))
	stock(bins[0], "copper_wire", 48)
	stock(bins[1], "rubber_sheet", 24)
	hand("")
	recipe(asm, "steam_cable")
	for a: Vector2i in arms:
		w.interaction.plant.configure(a) # [T]: one cell ahead instead of two
	await _fire(16)
	await machines(60.0)
	print("BRIDGE line: %s / %s / %s / belts %s, %s" % [say(asm), say(arms[0]), say(arms[1]), say(at(6, 7)), say(at(6, 12))])
	for _i in 20:
		if int(Logistics.crate_items(s.buildings[goods]).get("insulated_cable", 0)) >= 20:
			break
		await machines(30.0)
		await _fire(12)
	check("line.cable_by_itself", int(Logistics.crate_items(s.buildings[goods]).get("insulated_cable", 0)) >= 20, "%s, %s" % [Logistics.crate_items(s.buildings[goods]), say(asm)])
	await view(at(5, 9), 9.0, 30, 38, "f_cable_line")
	# Full or missing storage stops it by name, and it goes on when the way is free again.
	hand("")
	await tidy()
	await go(w.build.model_position(goods))
	stock(goods, "insulated_cable", -int(Logistics.crate_items(s.buildings[goods]).get("insulated_cable", 0)))
	remove(goods)
	await machines(90.0)
	var made: int = int(s.stats.get("assembled:insulated_cable", 0))
	var why: String = say(asm)
	await machines(60.0)
	check("line.blocked_is_named", int(s.stats.get("assembled:insulated_cable", 0)) == made and not why.begins_with("RUNNING"), why)
	place("crate", goods, 0)
	# Far away and back: the world unloads and comes back as it was.
	await go(w.build.model_position(goods) + Vector3(600, 0, 0))
	await machines(30.0)
	await go(w.build.model_position(goods))
	await _fire(12)
	await machines(60.0)
	check("line.recovers", int(Logistics.crate_items(s.buildings[goods]).get("insulated_cable", 0)) >= 2, "%s, %s" % [Logistics.crate_items(s.buildings[goods]), say(asm)])
	for _i in 12:
		if int(s.stats.get("stored_auto", 0)) >= 200:
			break
		await make("ore", 60)
		await go(w.build.model_position(at(4, 1)))
		stock(at(4, 1), "ore", 60)
		await _fire(12)
		await machines(200.0)
	print("BRIDGE steam and energy book: %s" % s.ledger)
	await record(desk(), 13)


# ------------------------------------------------------------------ G: up a storey, own gears, a plan

func _phase_g() -> void:
	await find_site(12, 8)
	for x in [5, 6, 7]:
		for rot in [1, 3]:
			await make("wall", 1)
			await go(w.build.model_position(at(x, 0)))
			place("wall", at(x, 0), rot)
	for x in [5, 6, 7]:
		await build_up("floor", x, 0)
	var bin: Vector2i = await build("crate", 0, 0)
	await build("hopper", 1, 0)
	var ramp: Vector2i = await build("inclined_conveyor", 2, 0)
	await build_up("conveyor", 5, 0)
	await build_up("crate", 6, 0)
	await build_up("upper_floor_mount", 7, 0)
	await build_up("sifter", 7, 0)
	var top: Vector2i = BuildingDB.on_storey(at(6, 0), 1)
	check("upper.machine_stands", s.buildings.get(BuildingDB.on_storey(at(7, 0), 1), {}).get("kind") == "sifter")
	var drive: Vector2i = await build("custom_drive", 2, 1, 3)
	var crank: Vector2i = await build("crank", 2, 2, 3)
	await make("gear_large", 1)
	await make("gear_wood", 1)
	await make("iron_gear", 1)
	await go(w.build.model_position(drive))
	var ratios: Array[float] = []
	for pair: Array in [["gear_wood", "gear_large"], ["gear_wood", "iron_gear"]]:
		for g: String in pair:
			give(drive, g)
		await hold(crank, 6.0)
		ratios.append(absf(w.sim.rpm_of(ramp) / w.sim.rpm_of(crank)))
		print("BRIDGE own gears %s: %.1f rpm in, %.1f rpm out" % [pair, absf(w.sim.rpm_of(crank)), absf(w.sim.rpm_of(ramp))])
		w.interaction.release_primary()
		if pair[1] == "gear_large":
			use(drive, 2) # both come back into the bag
			check("drive.gears_come_back", have("gear_wood") >= 1 and have("gear_large") >= 1)
	check("drive.two_ratios", absf(ratios[0] - 0.5) < 0.02 and absf(ratios[1] - 0.75) < 0.02, ratios)
	await make("ore", 12)
	await go(w.build.model_position(bin))
	stock(bin, "ore", 12)
	await hold(crank, 60.0)
	w.interaction.release_primary()
	check("incline.carries_up", int(Logistics.crate_items(s.buildings[top]).get("ore", 0)) == 12, Logistics.crate_items(s.buildings[top]))
	await view(at(4, 1), 9.0, 20, 25, "g_upstairs")
	# The whole thing on a sheet, turned, paid for and built again.
	await tidy(24)
	await make("charcoal_mark", 1)
	await make("blueprint_sheet", 1)
	await go(w.build.model_position(at(4, 1)))
	hand("blueprint_sheet")
	for corner: Vector2i in [at(0, 0), at(7, 2)]:
		w.interaction.pick(w.build.model_position(corner) + Vector3(0, 6, 0), Vector3.DOWN)
		w.interaction.primary_press()
	hand("")
	var plans: PlanUse = w.interaction.plans
	check("plan.drawn", not plans.plans.is_empty() and int(s.stats.get("plan_drawn", 0)) == 1, said())
	var plan: Dictionary = plans.plans[-1]
	var cost: Dictionary = Blueprints.cost(plan)
	for id: String in cost:
		await make(id, int(cost[id]))
		kept[id] = int(kept.get(id, 0)) + int(cost[id])
	for id: String in cost:
		kept[id] = int(kept[id]) - int(cost[id])
	var before: int = s.buildings.size()
	await go(w.build.model_position(at(8, 4)))
	plans.start(plan)
	plans.turn()
	w.interaction.pick(w.build.model_position(at(10, 4)) + Vector3(0, 9, 0), Vector3.DOWN)
	w.interaction.primary_press()
	var lists: Array = [Blueprints.missing(s, plan)]
	check("plan.built_turned", int(s.stats.get("plan_built", 0)) == 1 and s.buildings.size() == before + 9, "%d machines more, %s" % [s.buildings.size() - before, said()])
	check("plan.is_paid_and_empty", not lists[0].is_empty() and s.buildings.values().filter(func(b: Dictionary) -> bool: return b["kind"] == "crate").slice(-2).all(func(b: Dictionary) -> bool: return (b.get("items", {}) as Dictionary).is_empty()))
	await view(at(8, 3), 13.0, 25, 30, "g_plan")
	site = home
	await go(w.build.model_position(at(4, 3)))
	await _fire(12)
	print("BRIDGE bag at the end: ", s.inventory.to_dict())
	print("BRIDGE book of energy and water: ", s.ledger)
	var file: FileAccess = FileAccess.open("user://bridge_phases/state.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"all": everything(), "digest": digest()}))
	file.close()


# ------------------------------------------------------------------ H: another process, the same world

func _phase_h() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://bridge_phases/state.json"))
	var now: Dictionary = JSON.parse_string(JSON.stringify({"all": everything(), "digest": digest()}))
	var other: Array = want["all"].keys().filter(func(k: String) -> bool: return now["all"].get(k) != want["all"][k])
	check("reload.every_machine_as_it_was", other.is_empty() and now["all"].size() == want["all"].size(), "%d machines, different: %s" % [now["all"].size(), other.slice(0, 3).map(func(k: String) -> String: return "%s / %s" % [now["all"].get(k), want["all"][k]])])
	check("reload.same_items_and_goals", now["digest"]["inventory"] == want["digest"]["inventory"] and now["digest"]["stage"] == want["digest"]["stage"], "stage %s" % now["digest"]["stage"])
	var made: int = int(s.stats.get("made_by_steam", 0))
	await _fire(12)
	await make("ore", 20)
	await go(w.build.model_position(at(4, 1)))
	stock(at(4, 1), "ore", 20)
	await machines(200.0)
	check("reload.steam_goes_on", int(s.stats.get("made_by_steam", 0)) > made, "%d pieces more, %s" % [int(s.stats.get("made_by_steam", 0)) - made, say(at(4, 3))])
	await view(at(4, 5), 14.0, 25, 40, "h_after_loading")
