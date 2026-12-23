extends "res://tests/bridge_late.gd"
## Era 1.5 in survival, from the world career_check.gd left behind to a steam line that makes cable
## by itself. The same rules: every piece is gathered, processed and crafted, every machine is
## worked by the calls a click makes; the player is moved instead of walked, machine time runs fast.
##   godot --path <game> -s res://tests/bridge_check.gd -- <dir> [first phase, A to H] [last phase]
## Each phase leaves a save, so a later one can be repeated alone. H is a new process that only loads.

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
	while app.state == Main.State.LOADING:
		await process_frame
	app.world.sim.set_physics_process(false) # at once: phase H compares with the moment of saving
	await _ready_world()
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
