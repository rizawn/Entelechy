extends SceneTree
## Measures the running game in a window. Prints one line per scene; asserts nothing.
##   godot --path <game> --resolution 1920x1080 -s res://tests/bench.gd -- world [preset]
##   godot --path <game> --resolution 1920x1080 -s res://tests/bench.gd -- industry [preset]
##   godot --path <game> --resolution 1920x1080 -s res://tests/bench.gd -- steam [preset] [soak seconds]
##   godot --path <game> --resolution 1920x1080 -s res://tests/bench.gd -- era2 [preset]
##   godot --path <game> --resolution 1920x1080 -s res://tests/bench.gd -- era3 [preset] [soak seconds]
##   godot --path <game> --resolution 1920x1080 -s res://tests/bench.gd -- factory [preset]
##   godot --path <game> --resolution 1920x1080 -s res://tests/bench.gd -- save [preset] <world.json>
## Untyped on purpose: the "world" part also runs against the released v0.2.0 sources.

const SHOP = ["crank", "shaft", "gears", "shaft", "crusher"]

var app
var w
var fed = []


func _initialize():
	_run.call_deferred()


func _run():
	var args = OS.get_cmdline_user_args()
	InputSetup.register()
	Settings.reset_defaults()
	Settings.apply_preset(int(args[1]) if args.size() > 1 else 2)
	Settings.vsync = false
	Settings.apply(root)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	print("BENCH %s, %s, %s, preset %d" % [RenderingServer.get_video_adapter_name(), OS.get_processor_name(), root.size, Settings.preset])
	w = WorldView.new()
	root.add_child(w)
	w.start(SaveManager.load_game(args[2])["session"] if args[0] == "save" else GameSession.create_new(42, "creative"))
	if args[0] == "world":
		await _world()
	elif args[0] == "steam":
		await _steam(int(args[2]) if args.size() > 2 else 0)
	elif args[0] == "factory":
		await _factory()
	elif args[0] == "save":
		await _look(false, Vector3(w.session.buildings.keys()[-1].x, 0, w.session.buildings.keys()[-1].y), 35, 40, 45.0)
		await _measure("played world", "| %d machines, %d parts, %d trains" % [w.session.buildings.size(), w.session.structures.size(), w.session.trains.size()])
	elif args[0] == "era2":
		await _era2()
	elif args[0] == "era3":
		await _era3(int(args[2]) if args.size() > 2 else 0)
	else:
		await _industry()
	quit()


func _settle():
	var t0 = Time.get_ticks_msec()
	var n = 0
	while n < 40 or ((w.chunks._jobs.size() + w.chunks.pending_count() + w.far.pending() + w.cover._jobs.size() > 0) and Time.get_ticks_msec() - t0 < 9000):
		await process_frame
		n += 1


func _look(fp, at, yaw, pitch, dist = 20.0):
	var rig = w.rig
	rig.first_person = fp
	rig.focus = at
	rig.fp_pos = at
	rig._snap_focus()
	rig.fp_pos.y = w.gen.height(at.x, at.z)
	rig.yaw = deg_to_rad(yaw)
	rig.fp_pitch = deg_to_rad(pitch)
	rig.pitch = deg_to_rad(pitch)
	rig.distance = dist
	rig._target_distance = dist
	if w.has_method("_shape_trees"): # since 1.0.2; the game does it when the view is switched
		w._shape_trees(fp)
	await _settle()


func _measure(name_, extra = "", move = Vector3.ZERO):
	var ms = []
	var cpu = 0.0
	var gpu = 0.0
	var last = Time.get_ticks_usec()
	for i in 300:
		w.rig.focus += move
		w.rig.fp_pos += move
		await process_frame
		var now = Time.get_ticks_usec()
		ms.append((now - last) / 1000.0)
		last = now
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
	var sum = 0.0
	for v in ms:
		sum += v
	ms.sort()
	print("BENCH %-22s avg %.2f ms (%.0f fps) p95 %.2f p99 %.2f max %.1f | cpu %.2f gpu %.2f | draws %d prims %.2fM chunks %d | ram %d vram %d MB %s" % [
		name_, sum / 300.0, 300000.0 / sum, ms[285], ms[297], ms[299], cpu / 300.0, gpu / 300.0,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1.0e6,
		w.chunks.chunks.size(), OS.get_static_memory_usage() / 1048576, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576, extra])


func _world():
	await _look(true, Vector3(4, 0, 4), 200, -4)
	await _measure("grassland, first person")
	await _look(true, Vector3(-60, 0, -40), 60, 2)
	await _measure("forest, first person")
	await _look(true, Vector3(142, 0, 0), 180, -3)
	await _measure("river valley")
	for i in SHOP.size():
		w.build.place(SHOP[i], Vector2i(2 + i, 6), 0)
	w.sim.set_crank_driven(Vector2i(2, 6), true)
	await _look(false, Vector3(4, 0, 6), 25, 40, 12.0)
	await _measure("small workshop")
	await _look(true, Vector3(4, 0, 8), 0, -20)
	await _measure("machine, first person")
	for alt in [500.0, 3000.0, 10000.0]:
		await _look(false, Vector3(0, 0, 20), 35, 60, alt)
		await _measure("altitude %d m" % alt)
	await _look(false, Vector3(300, 0, 300), 35, 40, 40.0)
	await _measure("flight 20 m per frame", "", Vector3(20, 0, 3))


## Synthetic lines of ten: crank or wheel-less source, transmission, junctions and two loads.
func _industry():
	var kinds = ["crank", "flywheel", "clutch", "gearbox", "shaft", "junction", "shaft", "brake", "junction", "crusher"]
	await _look(false, Vector3(20, 0, 20), 35, 50, 45.0)
	var count = 0
	var s = w.session
	w.sim.set_physics_process(false)
	for target in [10, 20, 100, 500, 1000]:
		while count < target:
			var row = count / 10
			var cell = Vector2i(count % 10 + 12 * (row % 5) - 10, (row / 5) * 2 - 10)
			s.buildings[cell] = {"kind": kinds[count % 10], "rot": 0}
			if count % 10 == 9:
				s.crusher_entry(cell)["in"] = {"ore": 50}
			w.build._spawn(cell)
			count += 1
		var t = Time.get_ticks_usec()
		w.sim.mark_dirty()
		w.sim.refresh()
		var rebuild = (Time.get_ticks_usec() - t) / 1000.0
		var core = Time.get_ticks_usec()
		for i in 100:
			(SimBridge as GDScript).call("net_step", w.sim._inputs, 1)
		core = (Time.get_ticks_usec() - core) / 100000.0
		for cell in s.buildings:
			if s.buildings[cell]["kind"] == "crank":
				w.sim.set_crank_driven(cell, true)
		var made = int(s.stats.get("made:crushed_ore", 0))
		t = Time.get_ticks_usec()
		for i in 600:
			w.sim.advance(1.0 / 60.0)
		var tick = (Time.get_ticks_usec() - t) / 600000.0
		w.sim.set_physics_process(true)
		await _measure("%d components" % count, "| networks %d, rebuild %.2f ms, whole tick %.3f ms, native step %.4f ms, %d pieces in 10 s" % [
			w.sim.net_count, rebuild, tick, core, int(s.stats.get("made:crushed_ore", 0)) - made])
		w.sim.set_physics_process(false)


## Steam works of twenty pieces each: boiler, pipes, steam crank, crusher, belts, crate, engine, dynamo, lamps.
func _steam(soak):
	await _look(false, Vector3(10, 0, 10), 35, 50, 45.0)
	var s = w.session
	var line = ["boiler", "steam_junction", "steam_crank", "junction", "crusher", "conveyor", "conveyor", "conveyor", "crate", "water_tank",
		"steam_pipe", "steam_junction", "", "steam_engine", "small_dynamo", "power_pole", "electric_lamp", "electric_lamp", "electric_lamp", "electric_lamp", "electric_meter"]
	w.sim.set_physics_process(false)
	var works = 0
	for target in [5, 25, 50]:
		while works < target:
			var o = Vector2i((works % 5) * 13 - 25, (works / 5) * 4 - 15)
			var cells = []
			for i in line.size():
				cells.append(o + (Vector2i(i, 0) if i < 10 else Vector2i(i - 9, 1)))
				if line[i] != "":
					s.buildings[cells[i]] = {"kind": line[i], "rot": 1 if i == 10 else 0}
			s.buildings[o].merge({"water": 20.0, "heat": 240000.0, "steam": 60000.0}, true)
			Logistics.stoke(s.buildings[o], "coal", 20)
			s.crusher_entry(o + Vector2i(4, 0))["in"] = {"ore": 9999}
			for i in range(15, 21):
				s.buildings[cells[i]]["links"] = [{"to": cells[i - 1], "item": "insulated_cable", "n": 1, "fill": 0.0}]
			works += 1
			for c in cells:
				if s.buildings.has(c):
					w.build._spawn(c)
		s.index_covers()
		w.build.buildings_changed.emit()
		w.sim.refresh()
		var t = Time.get_ticks_usec()
		for i in 600:
			w.sim.advance(1.0 / 60.0)
		var tick = (Time.get_ticks_usec() - t) / 600000.0
		w.sim.set_physics_process(true)
		await _measure("steam, %d machines" % (works * 20), "| whole tick %.3f ms, %d pieces so far" % [tick, int(s.stats.get("made:crushed_ore", 0))])
		w.sim.set_physics_process(false)
	w.sim.set_physics_process(true)
	await _soak(soak)


func _soak(soak):
	for i in range(0, soak, 60):
		var t0 = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 60000:
			await process_frame
		await _measure("soak %d s" % (i + 60), "| nodes %d objects %d" % [Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT)])


## Works of twenty Era II pieces: industrial boiler, main, engine, dynamo, ore crusher, fast belts, steel
## crate, panel, motors with loads. Then the largest site of concrete and a house of four storeys.
func _era2():
	await _look(false, Vector3(10, 0, 10), 35, 50, 45.0)
	var s = w.session
	var line = [["industrial_boiler", 1, 0, 0], ["steam_main", 2, 0, 0], ["industrial_engine", 5, 0, 0], ["junction", 6, 0, 0], ["junction", 7, 0, 0], ["industrial_dynamo", 8, 0, 0],
		["ore_crusher", 6, 1, 1], ["steel_shaft", 7, 1, 1], ["steel_shaft", 7, 2, 1], ["fast_conveyor", 6, 3, 0], ["fast_conveyor", 7, 3, 0], ["fast_conveyor", 8, 3, 0], ["steel_crate", 9, 3, 0],
		["distribution_panel", 10, 0, 0], ["industrial_motor", 10, 1, 0], ["load", 11, 1, 0], ["industrial_motor", 10, 2, 0], ["load", 11, 2, 0], ["industrial_motor", 10, 3, 0], ["load", 11, 3, 0]]
	w.sim.set_physics_process(false)
	var works = 0
	for target in [5, 25, 50]:
		while works < target:
			var o = Vector2i((works % 5) * 13 - 25, (works / 5) * 5 - 15)
			for p in line:
				s.buildings[o + Vector2i(p[1], p[2])] = {"kind": p[0], "rot": p[3]}
			s.buildings[o + Vector2i(1, 0)].merge({"water": 120.0, "heat": 1440000.0, "steam": 360000.0}, true)
			Logistics.stoke(s.buildings[o + Vector2i(1, 0)], "coal", 20)
			Processing.set_recipe(s, o + Vector2i(6, 1), "crush_limestone_fast")
			s.crusher_entry(o + Vector2i(6, 1))["in"] = {"limestone": 9999}
			for l in [[10, 0, 8, 0], [10, 1, 10, 0], [10, 2, 10, 1], [10, 3, 10, 2]]:
				s.buildings[o + Vector2i(l[0], l[1])]["links"] = [{"to": o + Vector2i(l[2], l[3]), "item": "reinforced_cable", "n": 1, "fill": 0.0}]
			works += 1
			for p in line:
				w.build._spawn(o + Vector2i(p[1], p[2]))
		s.index_covers()
		w.build.buildings_changed.emit()
		w.sim.refresh()
		var t = Time.get_ticks_usec()
		for i in 600:
			w.sim.advance(1.0 / 60.0)
		var tick = (Time.get_ticks_usec() - t) / 600000.0
		w.sim.set_physics_process(true)
		var o0 = Vector2i(-25, -15)
		await _measure("era 2, %d machines" % (works * 20), "| whole tick %.3f ms, engine %.0f rpm, motor %.0f rpm, %d in the first crate" % [tick, w.sim.rpm_of(o0 + Vector2i(5, 0)), w.sim.rpm_of(o0 + Vector2i(10, 1)), Logistics.crate_total(s.buildings[o0 + Vector2i(9, 3)])])
		w.sim.set_physics_process(false)
	w.sim.set_physics_process(true)
	var a = Vector2i(90, 90)
	var plan = {"ok": false}
	for i in 400: # the first place that a player could cast on without levelling
		a = Vector2i(90 + i % 20 * 10, 90 + i / 20 * 10)
		await _look(false, Vector3(a.x + 10, 0, a.y + 10), 35, 45, 35.0)
		plan = Concrete.outline(w.build, "concrete_foundation", a, a + Vector2i(19, 19), 0, 0)
		if plan["ok"]:
			break
	var key = Concrete.mark(s, "concrete_foundation", plan, 0)
	Concrete.set_formwork(s.sites[key])
	Concrete.pour(s.sites[key], 700)
	await _measure("site of %d cells" % plan["cells"].size(), "| %s %s" % [plan["ok"], plan["reason"]])
	for level in 4:
		for x in 12:
			for z in 12:
				w.build.add_part("concrete_floor" if level > 0 else "reinforced_foundation", Vector2i(130 + x, 90 + z), 0, level, w.build.base_y(Vector2i(130, 90)))
				if x % 3 == 0 and z % 3 == 0:
					w.build.add_part("reinforced_column", Vector2i(130 + x, 90 + z), 0, level, w.build.base_y(Vector2i(130, 90)))
	await _look(false, Vector3(136, 0, 96), 35, 30, 30.0)
	await _measure("four storeys", "| %d parts" % s.structures.size())


## Electrical works of twenty pieces: alternator with its engine, busbar, breaker, transformer, contactor, meters,
## lamps, motors with loads, battery with its charger. All of them on their own cables, all under current.
func _era3(soak):
	await _look(false, Vector3(10, 0, 10), 35, 50, 45.0)
	var s = w.session
	var line = [["industrial_engine", 2, 0], ["three_phase_alternator", 3, 0], ["busbar", 5, 0], ["motor_breaker", 6, 0], ["three_phase_motor", 9, 0], ["load", 10, 0], ["lighting_transformer", 5, 1], ["line_breaker", 6, 1],
		["factory_lamp", 7, 1], ["induction_motor", 8, 1], ["load", 9, 1], ["battery_charger", 5, 2], ["battery_bank", 6, 2], ["electric_lamp", 7, 2], ["control_transformer", 8, 2], ["control_contactor", 9, 2],
		["signal_lamp", 10, 2], ["voltmeter", 10, 1], ["frequency_meter", 0, 1], ["wattmeter", 1, 1]]
	# from, to, cable, posts at each end
	var cables = [[1, 2, "three_core_cable", 0, 0], [2, 3, "three_core_cable", 0, 0], [3, 4, "three_core_cable", 1, 0], [2, 6, "reinforced_cable", 0, 0], [6, 7, "reinforced_cable", 1, 0], [7, 8, "insulated_cable", 1, 0],
		[8, 9, "insulated_cable", 0, 0], [6, 11, "insulated_cable", 1, 0], [11, 12, "insulated_cable", 1, 0], [12, 13, "insulated_cable", 0, 0], [7, 14, "insulated_cable", 1, 0], [14, 15, "control_wire", 2, 6], [14, 15, "control_wire", 3, 7],
		[14, 16, "insulated_cable", 1, 0], [8, 17, "insulated_cable", 0, 0], [6, 18, "insulated_cable", 1, 0], [6, 19, "insulated_cable", 1, 0]]
	w.sim.set_physics_process(false)
	var works = 0
	process_frame.connect(func(): _steam_for(s.buildings.size() / 20)) # full boilers, or the engines run dry within seconds
	for target in [1, 5, 25, 50]:
		while works < target:
			var o = Vector2i((works % 5) * 13 - 25, (works / 5) * 5 - 15)
			for p in line:
				s.buildings[o + Vector2i(p[1], p[2])] = {"kind": p[0], "rot": 0}
			s.buildings[o + Vector2i(2, 0)]["set"] = 3
			for l in cables:
				var from = s.buildings[o + Vector2i(line[l[0]][1], line[l[0]][2])]
				if not from.has("links"):
					from["links"] = []
				from["links"].append({"to": o + Vector2i(line[l[1]][1], line[l[1]][2]), "item": l[2], "n": 2, "fill": 0.0, "a": l[3], "b": l[4]})
			works += 1
			for p in line:
				w.build._spawn(o + Vector2i(p[1], p[2]))
		s.index_covers()
		w.build.buildings_changed.emit()
		var t = Time.get_ticks_usec()
		w.sim.mark_dirty()
		w.sim.refresh()
		var rebuild = (Time.get_ticks_usec() - t) / 1000.0
		_steam_for(works)
		for i in 3600:
			if i % 60 == 0:
				_steam_for(works)
			w.sim.advance(1.0 / 60.0)
		_steam_for(works)
		t = Time.get_ticks_usec()
		for i in 600:
			if i % 60 == 0:
				_steam_for(works)
			w.sim.advance(1.0 / 60.0)
		var tick = (Time.get_ticks_usec() - t) / 600000.0
		var o0 = Vector2i(-25, -15)
		# Read before the steps below: they take current without turning the shafts, and the alternators run empty.
		var lit = "motor %.0f rpm, lamp %.0f W" % [w.sim.rpm_of(o0 + Vector2i(9, 0)), w.sim.plant.current.by_cell[o0 + Vector2i(7, 1)].watts]
		var step = 0
		t = Time.get_ticks_usec()
		for i in 60:
			w.sim.plant.current.step()
			step += 1
		step = (Time.get_ticks_usec() - t) / 1000.0 / step
		_steam_for(works)
		for i in 60: # everything under current again before the frames are measured
			w.sim.advance(1.0 / 60.0)
		w.sim.set_physics_process(true)
		await _measure("era 3, %d machines" % (works * 20), "| rebuild %.1f ms, whole tick %.3f ms, one current step %.3f ms, %d parts, %s" % [
			rebuild, tick, step, w.sim.plant.current.parts.size(), lit])
		w.sim.set_physics_process(false)
	w.sim.set_physics_process(true)
	await _soak(soak)
	var o = Vector2i(-25, -15)
	print("BENCH at the end: motor %.0f rpm, lamp %.0f W" % [w.sim.rpm_of(o + Vector2i(9, 0)), w.sim.plant.current.by_cell[o + Vector2i(7, 1)].watts])


func _steam_for(works):
	for n in works:
		var e = w.session.buildings[Vector2i((n % 5) * 13 - 25, (n / 5) * 5 - 15) + Vector2i(2, 0)]
		e["steam"] = PlantSim.capacity(e, "steam")


## Drills on ore with belts to crates, robots that carry from crate to crate, the Genesis campus. Runs on the sources of
## 1.0.0 as well, on the same land with the same machines, so the two can be compared.
func _factory():
	process_frame.connect(_feed)
	await _look(false, Vector3(10, 0, 10), 35, 50, 45.0)
	var s = w.session
	w.sim.set_physics_process(false)
	# One far deposit without end for every drill: 1.0.0 knows no other ground, and a loaded one would be redrawn at every stroke.
	var loose = ""
	for x in range(40, 90):
		for r in w.gen.chunk_resources(Vector2i(x, 40)):
			if r["kind"] == "copper_ore":
				loose = r["id"]
	s.depleted[loose] = 1000000000
	await _mine("mining", loose)
	if w.chunks.has_method("dig"): # fields of ore came with 1.0.1
		await _new_world()
		s = w.session
		var field = ""
		for x in range(-300, 300, 4):
			for z in range(-300, 300, 4):
				if field == "" and w.build.where.vein_id(Vector2i(x, z), ["copper_ore"]).get_slice(":", 2).length() == 4 and w.gen.fields_in(WorldGen.chunk_of(Vector3(x, 0, z))).any(func(f): return f["id"] == w.build.where.vein_id(Vector2i(x, z), ["copper_ore"])):
					field = w.build.where.vein_id(Vector2i(x, z), ["copper_ore"])
		await _mine("mining a field", field)
	await _new_world()
	s = w.session
	var arms = []
	fed = arms
	for target in [10, 50, 100]: # five pieces a cell: robot, three crates, terminal
		while arms.size() < target:
			var o = Vector2i((arms.size() % 10) * 6 - 24, (arms.size() / 10) * 5 - 20)
			arms.append(o)
			for p in [[0, 0, "cartesian_robot"], [1, 1, "steel_crate"], [1, -1, "steel_crate"], [2, 0, "steel_crate"], [-2, 0, "wall_terminal"]]:
				s.buildings[o + Vector2i(p[0], p[1])] = {"kind": p[2], "rot": 0}
			s.buildings[o + Vector2i(2, 0)]["items"] = {"copper_plate": 400}
			s.buildings[o]["links"] = [{"to": o + Vector2i(-2, 0), "item": "insulated_cable", "n": 2, "fill": 0.0}]
			for p in [[0, 0], [1, 1], [1, -1], [2, 0], [-2, 0]]:
				w.build._spawn(o + Vector2i(p[0], p[1]))
			s.index_covers()
			w.build.buildings_changed.emit()
			w.sim.refresh()
			var u = w.sim.plant.boards.runs[o]
			var why = u.deploy("arm cartesian\nuse electric_gripper\nplace A any 2 0\nplace B any 1 1\nplace C any 1 -1\nhome\nN:\npick A any\nput B\npick A any\nput C\ngo N")
			if why != "":
				print("BENCH robot: ", why)
			u.core.s["tool"] = "electric_gripper"
		await _go_on("robots, %d machines" % (arms.size() * 5), func(): return s.buildings.values().filter(func(b): return b["kind"] == "cartesian_robot").reduce(func(a, b): return a + int(b["robot"]["sum"]), 0))
	await _campus()


func _campus():
	fed = []
	await _new_world()
	var s = w.session
	var site = SiteBench.new(PlanBook.text("BP-250", PlanBook.values("BP-250", {})))
	s.designs = site.s.designs.duplicate(true)
	Designs.open(s)
	var plan = site.text.plan("campus", true)
	site.close()
	var spot = Vector2i(8, 8)
	var flat = {}
	for x in range(-2, int(plan["w"]) + 3):
		for z in range(-2, int(plan["d"]) + 3):
			flat[spot + Vector2i(x, z)] = w.gen.cell_height(spot)
	w.chunks.reshape(flat)
	for x in range(-1, int(plan["w"]) / 32 + 2):
		for z in range(-1, int(plan["d"]) / 32 + 2):
			for r in w.gen.chunk_resources(Vector2i(x, z)):
				var chunk = w.chunks.get_chunk(Vector2i(x, z))
				if chunk != null and chunk.resources.has(r["id"]):
					chunk.resources[r["id"]]["remaining"] = 1
					chunk.hit(r["id"])
				s.depleted[r["id"]] = 0
	await _look(false, Vector3(spot.x + plan["w"] / 2, 0, spot.y + plan["d"] / 2), 35, 50, 45.0)
	var built = Blueprints.build_all(w.build, plan, spot)
	print("BENCH campus: ", built["ok"], " ", built.get("reason", ""))
	await _go_on("campus, %d machines" % s.buildings.size(), func(): return 0)


func _mine(name_, vein):
	var s = w.session
	var n = 0
	for target in [100, 500, 1000]: # five pieces a line: crank, drill, two belts, crate
		while n * 5 < target:
			var o = Vector2i((n % 8) * 6 - 24, (n / 8) * 2 - 24)
			for i in 5:
				s.buildings[o + Vector2i(i, 0)] = {"kind": ["crank", "drill", "conveyor", "conveyor", "crate"][i], "rot": 0}
			s.buildings[o + Vector2i(1, 0)]["vein"] = vein
			s.crusher_entry(o + Vector2i(1, 0))["recipe"] = "drill_copper_ore"
			for i in 5:
				w.build._spawn(o + Vector2i(i, 0))
			n += 1
		await _go_on("%s, %d machines" % [name_, n * 5], func(): return s.crushers.values().reduce(func(a, e): return a + _sum(e["out"]) + 2.0 * int(e["done"]) / RecipeDB.work(e["recipe"]), 0.0) + s.buildings.values().reduce(func(a, b): return a + (_sum(b.get("items", {})) if b["kind"] == "crate" else 0), 0))


func _sum(items):
	return items.values().reduce(func(a, x): return a + int(x), 0)


## As if a cable fed the robots.
func _feed():
	for c in fed:
		w.session.buildings[c]["heat"] = 300.0


func _new_world():
	w.queue_free()
	await process_frame
	w = WorldView.new()
	root.add_child(w)
	w.start(GameSession.create_new(42, "creative"))
	w.sim.set_physics_process(false)
	await _look(false, Vector3(10, 0, 10), 35, 50, 45.0)


## Ten seconds of the works without pictures for its own time, then the frames with it at work.
func _go_on(name_, made):
	w.session.index_covers()
	w.build.buildings_changed.emit()
	w.sim.refresh()
	for c in w.session.buildings:
		if w.session.buildings[c]["kind"] == "crank":
			w.sim.set_crank_driven(c, true)
	var had = made.call()
	var worst = 0.0
	var t = Time.get_ticks_usec()
	for i in 1800:
		_feed()
		var a = Time.get_ticks_usec()
		w.sim.advance(1.0 / 60.0)
		worst = maxf(worst, (Time.get_ticks_usec() - a) / 1000.0)
	var tick = (Time.get_ticks_usec() - t) / 1800000.0
	var got = made.call() - had
	w.sim.set_physics_process(true)
	await _measure(name_, "| whole tick %.3f ms, at most %.1f ms, %d pieces in 30 s" % [tick, worst, got])
	w.sim.set_physics_process(false)
