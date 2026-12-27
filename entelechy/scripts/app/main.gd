class_name Main
extends Node
## Application root and state machine: MENU -> LOADING -> PLAYING <-> PAUSED.
## Public methods (new_game, continue_game, save_game, quit_to_menu, ...) are the same code
## paths the buttons use, so the headless tests exercise the real flow.

enum State { MENU, LOADING, PLAYING, PAUSED }

const MIN_LOADING_SECONDS: float = 0.6

var state: State = State.MENU
var session: GameSession = null
var world: WorldView = null
var hud: Hud = null

var ui: CanvasLayer = CanvasLayer.new()
var menu: MainMenu = null
var pause_menu: PauseMenu = null
var loading: LoadingScreen = null
var native_error: NativeErrorPanel = null
var settings_menu: SettingsMenu = null
var save_path: String = SaveManager.DEFAULT_PATH # file of the world being played, or of the last one
var map: WorldMap = null
var bench: BenchView = null
var board: BoardView = null
var lab: LabView = null
var wave: WaveView = null

var _loading_time: float = 0.0
var smoke: bool = false
var _frames: PackedFloat32Array = [] # ms of the last frames, only while the F3 panel is open
var _frame_at: int = 0
var _debug_said: String = ""
var _debug_at: int = -1000


func _ready() -> void:
	get_tree().node_added.connect(func(n: Node) -> void:
		if n is BaseButton:
			(n as BaseButton).pressed.connect(_click))
	get_tree().auto_accept_quit = false # closing the window must not lose unsaved play
	InputSetup.register()
	if not Settings.load_from():
		Settings.fit_card()
	Settings.apply(get_window())
	AppLog.info("app", "Entelechy starting, Godot %s, display %s" % [
		Engine.get_version_info()["string"], DisplayServer.get_name()])
	ui.layer = 10
	ui.name = "UI"
	add_child(ui)
	menu = MainMenu.new()
	menu.continue_pressed.connect(continue_game)
	menu.worlds.play_pressed.connect(play_world)
	menu.new_game_pressed.connect(new_game)
	menu.settings_pressed.connect(open_settings)
	menu.exit_pressed.connect(exit_game)
	ui.add_child(menu)
	pause_menu = PauseMenu.new()
	pause_menu.visible = false
	pause_menu.resume_pressed.connect(resume)
	pause_menu.save_pressed.connect(func() -> void: save_game(true))
	pause_menu.settings_pressed.connect(open_settings)
	pause_menu.quit_to_menu_pressed.connect(quit_to_menu)
	pause_menu.exit_pressed.connect(exit_game)
	ui.add_child(pause_menu)
	loading = LoadingScreen.new()
	ui.add_child(loading)
	native_error = NativeErrorPanel.new()
	ui.add_child(native_error)
	show_menu()
	native_ok()
	if "--smoke" in OS.get_cmdline_user_args():
		smoke = true
		var script: Variant = load("res://tests/smoke_run.gd") if ResourceLoader.exists("res://tests/smoke_run.gd") else null
		if script is GDScript:
			var runner: Node = (script as GDScript).new()
			add_child(runner)
			runner.call("run", self)
		else:
			AppLog.error("app", "--smoke requested but res://tests/smoke_run.gd is missing")


# ------------------------------------------------------------------ menu / flow

func show_menu() -> void:
	state = State.MENU
	menu.visible = true
	menu.worlds.dir = save_path.get_base_dir()
	var info: Dictionary = _save_info()
	save_path = info.get("path", save_path)
	menu.set_save_info(info)
	menu.show_main()
	pause_menu.visible = false


## True when the native mechanics core is usable. Otherwise logs diagnostics and shows a blocking
## error: there is no substitute simulation in the game.
func native_ok() -> bool:
	var problem: String = SimBridge.problem()
	if problem == "":
		if native_error != null:
			native_error.visible = false
		AppLog.info("sim", "native mechanics ready: %s, %d Hz, %d units per ore" % [
			SimBridge.source_name(), SimBridge.tick_hz(), SimBridge.crush_full()])
		return true
	AppLog.error("sim", "native mechanics unavailable: %s" % problem)
	AppLog.error("sim", "diagnostics: class_registered=%s missing_methods=%s engine=%s os=%s" % [
		ClassDB.class_exists(SimBridge.BRIDGE_CLASS), ", ".join(SimBridge.missing_methods()),
		Engine.get_version_info()["string"], OS.get_name()])
	if native_error != null:
		native_error.show_problem(problem)
	return false


func _save_info() -> Dictionary:
	var all: Array[Dictionary] = SaveManager.worlds(save_path.get_base_dir())
	return all[0] if not all.is_empty() else {"state": "none"}


## With a name the world gets a file of its own; without one it uses save_path (tests).
func new_game(world_seed: int, mode: String, world_name: String = "", setup: Dictionary = {}) -> void:
	if not native_ok():
		return
	var s: GameSession = GameSession.create_new(world_seed, mode, setup)
	if world_name != "":
		s.world_name = world_name
		save_path = SaveManager.free_path(world_name, save_path.get_base_dir())
	AppLog.info("app", "new game seed=%d mode=%s" % [s.world_seed, s.mode])
	_begin_world(s)


func play_world(path: String) -> void:
	save_path = path
	continue_game()


func continue_game() -> bool:
	if not native_ok():
		return false
	var r: Dictionary = SaveManager.load_game(save_path)
	if not r["ok"]:
		AppLog.error("app", "continue failed: %s" % r["error"])
		menu.set_save_info({"state": "damaged", "error": r["error"]})
		return false
	AppLog.info("app", "continue seed=%d" % (r["session"] as GameSession).world_seed)
	_begin_world(r["session"])
	return true


func _begin_world(s: GameSession) -> void:
	_teardown_world()
	session = s
	state = State.LOADING
	_loading_time = 0.0
	loading.set_progress(0.0, "Generating terrain")
	loading.fade_to(1.0, 0.25)
	menu.visible = false
	pause_menu.visible = false
	world = WorldView.new()
	add_child(world)
	hud = Hud.new()
	hud.visible = false
	ui.add_child(hud)
	ui.move_child(hud, menu.get_index() + 1)
	world.start(session, hud.pointer_over_ui)
	hud.bind(session, world.interaction, world.rig, _debug_text)
	hud.views = world.views
	map = WorldMap.new(world, session)
	map.toggled.connect(func(open: bool) -> void: world.set_panel_open(open))
	ui.add_child(map)
	ui.move_child(map, hud.get_index() + 1)
	hud.add_child(WorldMap.Waypoint.new(world, session))
	bench = BenchView.new(world, session)
	bench.toggled.connect(func(open: bool) -> void:
		hud.visible = not open
		world.set_panel_open(open))
	bench.worked.connect(func(what: String) -> void: world.sound._contact(what, world.rig.stream_point()))
	ui.add_child(bench)
	ui.move_child(bench, hud.get_index() + 1)
	board = BoardView.new(world, session)
	board.toggled.connect(func(open: bool) -> void:
		hud.visible = not open
		world.set_panel_open(open))
	board.worked.connect(func(what: String) -> void: world.sound._contact(what, world.rig.stream_point()))
	wave = WaveView.new(world)
	wave.toggled.connect(func(open: bool) -> void: world.set_panel_open(open))
	lab = LabView.new(world, session)
	lab.toggled.connect(func(open: bool) -> void:
		hud.visible = not open
		world.set_panel_open(open))
	lab.worked.connect(func(what: String) -> void: world.sound._contact(what, world.rig.stream_point()))
	for view: Control in [board, wave, lab]:
		ui.add_child(view)
		ui.move_child(view, hud.get_index() + 1)
	world.interaction.board_opened.connect(func(cell: Vector2i) -> void:
		if BuildingDB.INFO[session.buildings[cell]["kind"]].has("board"):
			board.open(cell)
		elif ElText.opens(session.buildings[cell]["kind"]) or not Starters.at(session.buildings[cell]["kind"]).is_empty():
			lab.open(cell)
		else:
			wave.open(cell))
	world.toast.connect(hud.show_toast)
	hud.panel_toggled.connect(world.set_panel_open)
	world.quests_changed.connect(hud.refresh_inventory)
	world.interaction.crate_opened.connect(hud.open_crate)
	world.interaction.machine_opened.connect(func(cell: Vector2i) -> void:
		if session.buildings[cell]["kind"] == "workbench":
			bench.open(cell)
		else:
			hud.open_machine(cell))
	hud.world_event.connect(func(what: String) -> void: world.sound._contact(what, world.rig.stream_point()))


func _teardown_world() -> void:
	if map != null:
		map.queue_free()
		map = null
	if bench != null:
		bench.queue_free()
		bench = null
		board.queue_free()
		board = null
		lab.queue_free()
		lab = null
		wave.queue_free()
		wave = null
	if world != null:
		world.shutdown()
		world.queue_free()
		world = null
	if hud != null:
		hud.queue_free()
		hud = null


func finish_loading() -> void:
	state = State.PLAYING
	hud.visible = true
	world.set_playing(true)
	loading.fade_to(0.0, 0.3)
	if DisplayServer.get_name() != "headless":
		Icons.warm()
	AppLog.info("app", "world ready: %d chunks, seed %d" % [world.chunks.loaded_count(), session.world_seed])


## Blocking variant for tests and smoke runs: stream everything needed, then start playing.
func finish_loading_blocking() -> void:
	var guard: int = 0
	while not world.is_loaded() and guard < 400:
		world.load_step()
		guard += 1
	finish_loading()


func pause() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	world.set_playing(false)
	pause_menu.open(session.dirty)


func resume() -> void:
	if state != State.PAUSED:
		return
	state = State.PLAYING
	pause_menu.visible = false
	world.set_playing(true)
	world.set_panel_open(hud.crafting_open or map.visible or bench.visible or board.visible or wave.visible or lab.visible)


func save_game(from_pause: bool = false) -> bool:
	if session == null or world == null:
		return false
	world.rig.write_session(session)
	world.sim.store_spin()
	var r: Dictionary = SaveManager.save_game(session, save_path)
	if r["ok"]:
		if from_pause:
			pause_menu.set_status("Game saved", true)
		hud.show_toast("Game saved", 1)
	else:
		if from_pause:
			pause_menu.set_status("Save failed: %s" % r["error"], false)
		hud.show_toast("Save failed: %s" % r["error"], 2)
	return bool(r["ok"])


func quit_to_menu() -> void:
	_teardown_world()
	session = null
	pause_menu.visible = false
	show_menu()


func exit_game() -> void:
	Settings.save_to()
	_teardown_world()
	AppLog.info("app", "exit")
	get_tree().quit()


func open_settings() -> void:
	if settings_menu != null and is_instance_valid(settings_menu):
		return
	settings_menu = SettingsMenu.new()
	ui.add_child(settings_menu)
	settings_menu.closed.connect(func() -> void:
		settings_menu = null
		if world != null:
			world.apply_settings())


func _settings_open() -> bool:
	return settings_menu != null and is_instance_valid(settings_menu)


# ------------------------------------------------------------------ per frame / input

func _process(delta: float) -> void:
	_measure()
	# Menus and the pause screen need few frames, a window in the background even fewer.
	Settings.pace(0 if state in [State.PLAYING, State.LOADING] else 60 if get_window().has_focus() else 15)
	if state == State.LOADING and world != null:
		_loading_time += delta
		var p: float = world.load_step()
		loading.set_progress(p, "Streaming terrain: %d chunks ready" % world.chunks.loaded_count())
		if world.is_loaded() and _loading_time >= MIN_LOADING_SECONDS and not smoke:
			finish_loading()


func _unhandled_input(event: InputEvent) -> void:
	if _settings_open():
		return
	if state == State.PLAYING:
		if event.is_action_pressed("pause"):
			if map.visible:
				map.toggle()
			elif not world.interaction.cancel_build() and not hud.close_panels():
				pause()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("map"):
			hud.close_panels()
			map.toggle()
		elif map.visible:
			return
		elif event.is_action_pressed("inventory"):
			hud.toggle_crafting()
		elif event.is_action_pressed("journal"):
			hud.open_tab("Journal")
		elif event.is_action_pressed("net_overlay"):
			hud.show_toast(world.views.toggle_overlay(-1 if event is InputEventKey and event.shift_pressed else 1), 0)
		elif event.is_action_pressed("debug_overlay"):
			hud.toggle_debug()
		elif event.is_action_pressed("quick_save"):
			save_game()
	elif state == State.PAUSED:
		if event.is_action_pressed("pause"):
			resume()
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == State.PLAYING:
		pause()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		request_close()


## Closing the window: unsaved play stops at the pause menu once, a second close leaves.
func request_close() -> bool:
	if state in [State.PLAYING, State.PAUSED] and session.dirty and not pause_menu.exit_armed():
		if state == State.PLAYING:
			pause()
		pause_menu.arm_exit()
		return false
	exit_game()
	return true


## Takes the time of every frame while the F3 panel is open; closed, it costs nothing.
func _measure() -> void:
	var looks: bool = hud != null and hud.debug_open
	if looks != (_frame_at > 0):
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), looks)
		_frames.clear()
		_frame_at = 0
	if looks:
		var now: int = Time.get_ticks_usec()
		if _frame_at > 0:
			_frames.append((now - _frame_at) / 1000.0)
			if _frames.size() > 600:
				_frames.remove_at(0)
		_frame_at = now


func _debug_text() -> String:
	if Time.get_ticks_msec() - _debug_at < 250: # the panel asks in every frame
		return _debug_said
	_debug_at = Time.get_ticks_msec()
	var lines: PackedStringArray = []
	lines.append(HudText.frame_line(_frames))
	var view: RID = get_viewport().get_viewport_rid()
	lines.append("Processor %.1f ms for drawing   graphics %.1f ms   slowest simulation step %.1f ms" % [
		RenderingServer.viewport_get_measured_render_time_cpu(view) + RenderingServer.get_frame_setup_time_cpu(),
		RenderingServer.viewport_get_measured_render_time_gpu(view), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	lines.append("Visible objects %d   draw calls %d   triangles %.2f M   %s at scale %.2f" % [
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1.0e6, get_window().size, get_viewport().scaling_3d_scale])
	lines.append("Memory %.0f MB static   objects %d   nodes %d" % [
		OS.get_static_memory_usage() / 1048576.0,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	if world != null:
		var c: ChunkManager = world.chunks
		lines.append("Chunks loaded %d  pending %d  built %d  evicted %d  (render distance %d)" % [
			c.loaded_count(), c.pending_count(), c.total_built, c.total_evicted, c.render_distance])
		var p: Vector3 = world.rig.stream_point()
		lines.append("Seed %d  %s  %s  at %.1f, %.1f, %.1f" % [
			session.world_seed, session.mode, "first person" if world.rig.first_person else "engineering",
			p.x, p.y, p.z])
		lines.append("Machines %d  with work %d of %d  parts %d  lines %d  rebuilds %d  sim ticks %d" % [session.buildings.size(),
			session.crushers.values().reduce(func(n: int, e: Dictionary) -> int: return n + int(Processing.can_work(e)), 0), session.crushers.size(),
			session.structures.size(), world.sim.net_count, world.sim.rebuilds, world.sim.ticks_run])
	lines.append("Simulation: %s" % SimBridge.source_name())
	lines.append("UI theme: %s" % UiKit.theme_source)
	lines.append("Log: %d errors, %d warnings" % [AppLog.error_count(), AppLog.warn_count()])
	for l: String in AppLog.recent(5):
		lines.append("  " + l.left(110))
	_debug_said = "\n".join(lines)
	return _debug_said


func _click() -> void:
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = load("res://audio/tap_1.ogg")
	p.bus = &"Interface"
	p.volume_db = -10.0
	p.pitch_scale = 1.5
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()
