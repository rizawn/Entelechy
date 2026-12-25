extends "res://tests/career_kit.gd"
## Pictures of a new creative world from anywhere, for looking at a change of the visuals. Needs a window.
##   Godot --path entelechy -s res://tests/snap.gd -- <folder> [seed=42] [plan=BP-220@x,z] [run=seconds] [dusk] [bare] [ore] [big] [kind@x,z,rot ...] name:x,z,distance,yaw,pitch ...
## hill=side finds a slope that wide: every place then counts from its corner; `cut` levels it with charges first.
## `bare` leaves out everything that is written over the picture.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	out = args[0]
	var opt: Dictionary = {}
	for a: String in args.slice(1):
		if not a.contains(":"):
			opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	app = Main.new()
	root.add_child(app)
	await process_frame
	app.new_game(int(opt.get("seed", "42")), GameSession.MODE_CREATIVE)
	if opt.has("plan"): # nothing grows where it will stand
		var about: Vector2i = Vector2i(int(opt["plan"].get_slice("@", 1).get_slice(",", 0)), int(opt["plan"].get_slice(",", 1)))
		var g: WorldGen = WorldGen.new(app.session.world_seed)
		for cx in range(floori((about.x - 12) / 32.0), floori((about.x + 60) / 32.0) + 1):
			for cz in range(floori((about.y - 12) / 32.0), floori((about.y + 60) / 32.0) + 1):
				for r: Dictionary in g.chunk_resources(Vector2i(cx, cz)):
					if Rect2(about - Vector2i(4, 4), Vector2(44, 36)).has_point(Vector2(r["pos"].x, r["pos"].z)):
						app.session.depleted[r["id"]] = 0
	while app.state != Main.State.PLAYING:
		await process_frame
	w = app.world
	s = app.session
	w.rig.input_enabled = false
	if opt.has("plan"):
		var id: String = opt["plan"].get_slice("@", 0)
		var at: Vector2i = Vector2i(int(opt["plan"].get_slice("@", 1).get_slice(",", 0)), int(opt["plan"].get_slice(",", 1)))
		await go(Vector3(at.x, 0, at.y))
		var plan: Dictionary = SiteText.read(PlanBook.text(id, PlanBook.values(id, {})).get_slice("\ntrial\n", 0)).plan(id)
		var built: Dictionary = Blueprints.build_all(w.build, plan, at, true)
		print("SNAP plan %s x %s: %s" % [plan["w"], plan["d"], built.get("reason", "")])
	var from: Vector2i = Vector2i.ZERO
	if opt.has("hill"):
		var side: int = int(opt["hill"])
		var most: float = 0.0
		for z in range(-160, 161, 8):
			for x in range(-160, 161, 8):
				var hs: Array = range(9).map(func(k: int) -> float: return w.gen.height(x + side * (k % 3) / 2, z + side * (k / 3) / 2))
				if hs.min() > w.gen.water_level() + 1.0 and hs.max() - hs.min() > most and hs.max() - hs.min() < 6.0:
					most = hs.max() - hs.min()
					from = Vector2i(x, z)
		await go(Vector3(from.x, 0, from.y))
		print("SNAP slope of %.1f m at %s" % [most, from])
		if opt.has("cut"):
			var y: float = INF
			for k in (side + 1) * (side + 1):
				y = minf(y, w.gen.height(from.x + k % (side + 1), from.y + k / (side + 1)))
			var plan: Dictionary = Earthworks.survey(w.build, from, from + Vector2i(side - 1, side - 1), y, Earthworks.CHARGE_DEEP)
			print("SNAP charges took %.0f m3 away" % Earthworks.cut(w.build, plan, INF))
	for a: String in args.slice(1): # single machines, each on a floor of its own strength
		if a.contains("@") and not a.contains("="):
			var p: PackedStringArray = a.get_slice("@", 1).split(",")
			var c: Vector2i = Vector2i(int(p[0]), int(p[1])) + from
			await go(Vector3(c.x, 0, c.y))
			var y: float = w.build.base_y(c) + 0.15
			for d: Vector2i in BuildingDB.cells_of(c, {"kind": a.get_slice("@", 0), "rot": int(p[2])}):
				w.build.add_part("reinforced_foundation", d, 0, 0, y)
			print("SNAP ", a, " ", w.build.place(a.get_slice("@", 0), c, int(p[2]))["reason"])
	if opt.has("bare"):
		app.hud.visible = false
	if opt.has("ore"): # the mining view
		for x in range(-9, 10):
			for z in range(-9, 10):
				if not w.gen.fields_in(Vector2i(x, z)).is_empty():
					s.found[Vector2i(x, z)] = true
		while w.views.overlay != MachineViews.OVERLAYS.find("Ore fields"):
			w.views.toggle_overlay()
	if opt.has("dusk"):
		w.sky.sun.rotation_degrees.x = -19.0
		w.sky.sun.light_color = Color(1.0, 0.62, 0.32)
		w.sky.sun.light_energy = 3.0
		w.sky.env.ambient_light_energy = 0.9
		w.sky.env.background_energy_multiplier = 0.8
	if opt.has("run"):
		await machines(float(opt["run"]))
	for a: String in args.slice(1):
		if a.contains(":"):
			var v: PackedFloat64Array = a.get_slice(":", 1).split_floats(",")
			v[0] += from.x
			v[1] += from.y
			await go(Vector3(v[0], 0, v[1]))
			w.rig.focus.y = w.gen.height(v[0], v[1]) + 0.6
			w.rig.distance = v[2]
			w.rig._target_distance = v[2]
			w.rig.yaw = deg_to_rad(v[3])
			w.rig.pitch = deg_to_rad(v[4])
			await frames(90)
			for _i in 300:
				if w.far == null or w.far.pending() == 0:
					break
				await frames(1)
			if opt.has("big"):
				root.content_scale_size = Vector2i.ZERO
				root.size = Vector2i(1920, 1080)
				await frames(30)
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg(out.path_join(a.get_slice(":", 0) + ".jpg"), 0.88)
			else:
				await shot(a.get_slice(":", 0))
	quit()
