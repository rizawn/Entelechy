extends "res://tests/bench.gd"
## Full HD measurements for the performance update: a window without a frame, which may be larger than the desktop.
##   godot --path <game> -s res://tests/perf.gd -- parts <preset> [scale] [1920x1080] [meadow,works]    what every part of the picture costs
##   godot --path <game> -s res://tests/perf.gd -- views <preset> [scale] [1920x1080]    the same views of land and works, as a player sees them
##   godot --path <game> -s res://tests/perf.gd -- walk <preset> [scale] [1920x1080]     a run over the land, frame by frame
##   godot --path <game> -s res://tests/perf.gd -- played <preset> <scale> <1920x1080> <world.json> [soak seconds]
##   godot --path <game> -s res://tests/perf.gd -- works <preset> <scale> <1920x1080> <500,2000>    works of so many machines
##   godot --path <game> -s res://tests/perf.gd -- scene <preset> <scale> <1920x1080> <steam|era2|era3|campus>    the scenes of bench.gd
## Also runs on the sources of 1.0.1.

const VIEWS = {"meadow": [Vector3(4, 0, 4), 200, -4], "forest": [Vector3(-60, 0, -40), 60, 2], "river": [Vector3(142, 0, 0), 180, -3]}


func _run():
	var args = OS.get_cmdline_user_args()
	InputSetup.register()
	Settings.reset_defaults()
	Settings.apply_preset(int(args[1]))
	if args.size() > 2:
		Settings.render_scale = float(args[2])
	Settings.vsync = false
	Settings.fps_limit = 0 # the game itself would hold the limit of the preset
	_window()
	for i in 5:
		await process_frame
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	print("PERF %s, %s, preset %d, scale %.2f, mode %d" % [RenderingServer.get_video_adapter_name(), root.size, Settings.preset, root.scaling_3d_scale, root.scaling_3d_mode])
	w = WorldView.new()
	root.add_child(w)
	w.start(GameSession.create_new(42, "creative"))
	await call("_" + args[0])
	quit()


func _window():
	Settings.apply(root)
	var size = Vector2i(1920, 1080)
	if OS.get_cmdline_user_args().size() > 3:
		size = Vector2i(int(OS.get_cmdline_user_args()[3].get_slice("x", 0)), int(OS.get_cmdline_user_args()[3].get_slice("x", 1)))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(Vector2i.ZERO)
	Engine.max_fps = 0


## A world from a file in the whole game: with its simulation, sounds, status panels and windows.
func _played():
	w.free()
	var app = load("res://scenes/main.tscn").instantiate()
	app.save_path = OS.get_cmdline_user_args()[4]
	var keep = {}
	for key in Settings.SCHEMA:
		keep[key] = Settings.value(key)
	root.add_child(app)
	for key in keep:
		Settings.assign(key, keep[key])
	_window()
	app.continue_game()
	app.finish_loading_blocking()
	w = app.world
	var mids = w.session.buildings.keys().reduce(func(a, c): return a + BuildingDB.ground(c), Vector2i.ZERO) / w.session.buildings.size()
	var at = Vector3(mids.x, 0, mids.y)
	print("PLAYED %d buildings around %s" % [w.session.buildings.size(), at])
	await _look(true, at + Vector3(0, 0, 14), 180, -8)
	var view = func(name_):
		if app.state != Main.State.PLAYING: # a window that loses the focus pauses the game
			app.resume()
		await _measure("played, " + name_)
		_picture("played_" + name_)
	await view.call("on foot")
	await _look(false, at, 35, 50, 45.0)
	await view.call("from above")
	for tab in ["Inventory", "Factory", "Plans", "Journal"]:
		app.hud.open_tab(tab)
		await view.call("window " + tab)
	app.hud.close_panels()
	app.map.toggle()
	await view.call("map")
	app.map.toggle()
	await _soak(int(OS.get_cmdline_user_args()[5]) if OS.get_cmdline_user_args().size() > 5 else 0)


func _gpu(into, frames = 12):
	for i in 4: # the measured time is some frames old
		await process_frame
	for i in frames:
		await process_frame
		into.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))


func _mid(list):
	list.sort()
	return list[list.size() / 2]


func _all(node, test):
	var out = []
	for n in node.find_children("*", "GeometryInstance3D", true, false):
		if test.call(n):
			out.append(n)
	return out


func _parts():
	var only = OS.get_cmdline_user_args()[4].split(",") if OS.get_cmdline_user_args().size() > 4 else VIEWS.keys()
	for v in only:
		if v == "works":
			await _look(false, Vector3(0, 0, -5), 35, 50, 45.0)
			_line_up(500)
			await _settle()
		else:
			await _look(true, VIEWS[v][0], VIEWS[v][1], VIEWS[v][2])
		var env = w.sky.env
		var sun = w.sky.sun
		var plain = StandardMaterial3D.new()
		plain.albedo_color = Color(0.1, 0.13, 0.05)
		var ground = _all(w.chunks, func(n): return n.name == "Terrain")
		var far = _all(w.far, func(n): return n is MeshInstance3D)
		var trees = _all(w.chunks, func(n): return n.name != "Terrain")
		var bushes = _all(w.chunks, func(n): return n.name.begins_with("bush"))
		var machines = _all(w.build, func(n): return n.visible)
		var cards = _all(w.far, func(n): return n is MultiMeshInstance3D)
		var splits = sun.directional_shadow_mode
		var parts = {
			"nothing": [func(): pass, func(): pass],
			"all shadows": [func(): sun.shadow_enabled = false, func(): sun.shadow_enabled = true],
			"shadows: 2 of 4 steps": [func(): sun.directional_shadow_mode = 1, func(): sun.directional_shadow_mode = splits],
			"shadows: blend of steps": [func(): sun.directional_shadow_blend_splits = false, func(): sun.directional_shadow_blend_splits = true],
			"shadows of the ground": [func(): _cast(ground, false), func(): _cast(ground, true)],
			"shadows of trees, bushes": [func(): _cast(trees, false), func(): _cast(trees, true)],
			"shadows of bushes": [func(): _cast(bushes, false), func(): _cast(bushes, true)],
			"shadows of machines": [func(): _cast(machines, false), func(): _cast(machines, true)],
			"edge smoothing": [func(): root.screen_space_aa = 0, func(): root.screen_space_aa = 1],
			"glow": [func(): env.glow_enabled = false, func(): env.glow_enabled = true],
			"haze": [func(): env.fog_enabled = false, func(): env.fog_enabled = true],
			"colour correction": [func(): env.adjustment_enabled = false, func(): env.adjustment_enabled = true],
			"grass and small plants": [func(): w.cover.visible = false, func(): w.cover.visible = true],
			"near trees and rocks": [func(): _show(trees, false), func(): _show(trees, true)],
			"bushes": [func(): _show(bushes, false), func(): _show(bushes, true)],
			"machines": [func(): _show(machines, false), func(): _show(machines, true)],
			"far trees": [func(): _show(cards, false), func(): _show(cards, true)],
			"far land and far trees": [func(): w.far.visible = false, func(): w.far.visible = true],
			"shader of the near ground": [func(): _paint(ground, plain), func(): _paint(ground, null)],
			"shader of the far ground": [func(): _paint(far, plain), func(): _paint(far, null)],
			"water": [func(): _show([w.sky._water], false), func(): _show([w.sky._water], true)],
			"everything but the sky": [func(): _show([w.chunks, w.far, w.cover, w.sky._water, w.build], false), func(): _show([w.chunks, w.far, w.cover, w.sky._water, w.build], true)],
		}
		for p in parts:
			var with = []
			var without = []
			for i in 3: # by turns, because the clock of the graphics unit wanders
				await _gpu(with, 8)
				parts[p][0].call()
				await _gpu(without, 8)
				parts[p][1].call()
			print("PART %-8s %-28s %6.2f of %6.2f ms" % [v, p, _mid(with) - _mid(without), _mid(with)])


func _cast(nodes, on):
	for n in nodes:
		n.cast_shadow = 1 if on else 0


## Lines of five: crank, crusher, two belts, crate. All of them at work.
func _line_up(target):
	var s = w.session
	var n = s.buildings.size() / 5
	while n * 5 < target:
		var o = Vector2i((n % 8) * 6 - 24, (n / 8) * 2 - 24)
		for i in 5:
			s.buildings[o + Vector2i(i, 0)] = {"kind": ["crank", "crusher", "conveyor", "conveyor", "crate"][i], "rot": 0}
		s.crusher_entry(o + Vector2i(1, 0))["in"] = {"ore": 9999}
		for i in 5:
			w.build._spawn(o + Vector2i(i, 0))
		n += 1


func _show(nodes, on):
	for n in nodes:
		if n != null:
			n.visible = on


func _paint(nodes, mat):
	for n in nodes:
		n.material_override = mat


func _views():
	for v in VIEWS:
		await _look(true, VIEWS[v][0], VIEWS[v][1], VIEWS[v][2])
		await _measure(v)
		_picture(v)
	await _look(false, Vector3(10, 0, 10), 35, 50, 45.0)
	await _measure("land from above")
	await _works([100, 500, 1000])


func _scene():
	var name_ = OS.get_cmdline_user_args()[4]
	await callv("_" + name_, [0] if name_ in ["steam", "era3"] else [])


func _works(counts = OS.get_cmdline_user_args()[4].split(",")):
	await _look(false, Vector3(10, 0, 10), 35, 50, 45.0)
	fed = []
	w.sim.set_physics_process(false)
	var s = w.session
	for target in counts:
		_line_up(int(target))
		await _go_on("works, %d machines" % int(target), func(): return int(s.stats.get("made:crushed_ore", 0)))
		_picture("works%d" % int(target))


## Into user://perf, to see that nothing was lost.
func _picture(name_):
	DirAccess.make_dir_recursive_absolute("user://perf")
	root.get_texture().get_image().save_jpg("user://perf/%s.jpg" % name_, 0.9)


## Runs straight on at 9 m a second and turns the head; says when the long frames came.
func _walk():
	await _look(true, Vector3(4, 0, 4), 200, -4)
	var ms = []
	var t0 = Time.get_ticks_usec()
	var last = t0
	var log_ = []
	while last - t0 < 40000000:
		var dt = (Time.get_ticks_usec() - last) / 1.0e6
		var had = [w.chunks.chunks.size(), w.cover._done.size(), w.far._jobs.size()]
		w.rig.fp_pos += Vector3(-0.6, 0, -0.8) * 9.0 * minf(dt, 0.1)
		w.rig.focus = w.rig.fp_pos
		w.rig.yaw += 0.15 * dt
		last = Time.get_ticks_usec()
		await process_frame
		var took = (Time.get_ticks_usec() - last) / 1000.0
		ms.append(took)
		if took > 45.0:
			log_.append("%.1f s: %.0f ms, chunks %+d, cover %+d, far jobs %+d" % [(last - t0) / 1.0e6, took, w.chunks.chunks.size() - had[0], w.cover._done.size() - had[1], w.far._jobs.size() - had[2]])
	var sorted = ms.duplicate()
	sorted.sort()
	var sum = 0.0
	for v in ms:
		sum += v
	print("WALK %d frames, avg %.2f median %.2f p95 %.2f p99 %.2f max %.1f ms; over 33 ms: %d, over 50 ms: %d" % [ms.size(), sum / ms.size(), sorted[ms.size() / 2], sorted[int(ms.size() * 0.95)], sorted[int(ms.size() * 0.99)], sorted[-1],
		ms.filter(func(x): return x > 33.4).size(), ms.filter(func(x): return x > 50.0).size()])
	for l in log_.slice(0, 25):
		print("WALK   ", l)
