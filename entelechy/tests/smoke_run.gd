extends "res://tests/smoke_kit.gd"
## Windowed smoke run (needs a real renderer AND the native MechanicalBridge).
##   APPDATA=<isolated dir> godot --path <game> -- --smoke --shots=<dir> [--report=<json>]
## Plays a scripted SURVIVAL session through the same code paths the player uses. Explicit
## camera rays stand in for the mouse pointer (same Interaction.pick / primary_press calls).
## Captures the ten Directive section 21 views plus a window-size matrix and writes a JSON
## report. Exit 0 only when every check passes, 1 on any failed check, 2 when a precondition
## fails (native bridge missing, or user data not isolated). No test double is ever injected.
## Helpers (aiming, waits, screenshots, report) live in smoke_kit.gd.

const SEED: int = 20260101
const SIZES: Array = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(1024, 768)]
const SAVE_PATH: String = "user://smoke_saves/world.json"


func run(main: Main) -> void:
	app = main
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--report="):
			report_path = a.substr(9)
	if report_path == "":
		report_path = shots_dir.path_join("smoke_report.json")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shots_dir))
	if not _preconditions():
		_finish(true)
		return
	get_window().size = Vector2i(1280, 720)
	app.save_path = SAVE_PATH
	SaveManager.delete_all(SAVE_PATH) # only the smoke's own file, inside isolated user data
	app.show_menu()
	await _frames(30)
	await _menu_and_world()
	if row_cells.size() == ROW.size():
		await _network()
		await _first_person()
		await _release_check()
		await _esc_order()
		await _save_load()
		await _size_matrix()
	check("log.no_errors", AppLog.error_count() == 0, "errors %d, warnings %d" % [AppLog.error_count(), AppLog.warn_count()])
	_finish(false)


func _preconditions() -> bool:
	var native: bool = SimBridge.provider == null and SimBridge.available() and SimBridge.has_crusher_step() and SimBridge.crush_full() > 0
	check("native.required", native, "source=%s crush_full=%d" % [SimBridge.source_name(), SimBridge.crush_full()])
	var ud: String = OS.get_user_data_dir().replace("\\", "/").to_lower()
	var prof: String = OS.get_environment("USERPROFILE").replace("\\", "/").to_lower()
	var isolated: bool = prof != "" and not ud.begins_with(prof.path_join("appdata/roaming"))
	check("isolation.user_data", isolated, OS.get_user_data_dir())
	facts["user_data_dir"] = OS.get_user_data_dir()
	facts["simulation"] = SimBridge.source_name()
	facts["fps_note"] = "frame-count waits replaced by wall-clock waits; physics ticks at 60 Hz"
	facts["renderer"] = "%s / %s" % [RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_name()]
	return native and isolated


func _menu_and_world() -> void:
	check("theme.source", UiKit.theme_source == "res://visuals/theme.tres", UiKit.theme_source)
	check("menu.version", app.menu.version_label.text.contains(String(ProjectSettings.get_setting("application/config/version"))) and app.menu.version_label.is_visible_in_tree(), app.menu.version_label.text)
	check("menu.no_save_yet", app.menu.continue_button().disabled, app.menu.info_text())
	await _shot("01_main_menu")
	app.new_game(SEED, GameSession.MODE_SURVIVAL)
	await _load_world()
	check("world.playing", app.state == Main.State.PLAYING and not app.session.is_creative(), "mode %s" % app.session.mode)
	await _shot("02_new_world")
	var inv: Inventory = app.session.inventory
	inv.add("wood", 20)
	inv.add("stone", 12)
	inv.add("ore", 8)
	notes.append("Survival inventory seeded with 20 wood, 12 stone, 8 ore as test setup (gathering is covered by run_tests.gd).")
	for g: Array in Quests.TIERS[0]["goals"]:
		app.session.goals[Quests.goal_key(1, g[0])] = true # stage 1 done: opens the gear pair
	app.hud.toggle_crafting()
	await _frames(5)
	check("cursor.free_in_inventory", Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "mode %d" % Input.mouse_mode)
	var crafted: bool = true
	for kind: String in ["crank", "shaft", "shaft", "gears", "crusher"]:
		var b: Button = _craft_button(kind)
		if b == null or b.disabled:
			crafted = false
		else:
			b.pressed.emit()
		await _frames(2)
	var counts: String = "crank %d shaft %d gears %d crusher %d" % [inv.count("crank"), inv.count("shaft"), inv.count("gears"), inv.count("crusher")]
	check("craft.via_buttons", crafted and counts == "crank 1 shaft 2 gears 1 crusher 1", counts)
	app.hud.inventory_panel().show_tab("Inventory")
	await _frames(2)
	var texts: Dictionary = app.hud.inventory_panel().item_texts()
	check("inventory.shows_counts", String(texts.get("crank", "")) == "%s  1" % ItemDB.item_name("crank") and String(texts.get("ore", "")) == "%s  6" % ItemDB.item_name("ore"), str(texts))
	check("inventory.alone", app.hud.inspector_text() == "" and not app.hud.debug_open and app.world.interaction.build_kind == "", "no inspector, debug or build mode")
	_layout_check("layout.inventory_1280x720")
	await _shot("05_inventory")
	app.hud.close_panels()
	row_cells = _find_row()
	check("build.row_found", row_cells.size() == ROW.size(), str(row_cells))
	if row_cells.is_empty():
		return
	var w: WorldView = app.world
	w.rig.focus = w.build.model_position(row_cells[2])
	w.rig.distance = 8.0 # inside the player's zoom range (6..80 m)
	w.rig._target_distance = 8.0
	await _frames(20)


func _network() -> void:
	var w: WorldView = app.world
	await _place(0, "")
	await _place(1, "")
	check("aim.crank", _aim_building(row_cells[0]), w.interaction.prompt)
	await _frames(5)
	await _shot("03_isometric_gameplay")
	await _place(2, "06_construction_preview")
	await _place(3, "")
	await _place(4, "")
	var cc: Vector2i = row_cells[4]
	check("aim.crusher", _aim_building(cc), w.interaction.prompt)
	for _i in 3:
		w.interaction.primary_press()
		await _frames(2)
	var e: Dictionary = app.session.crusher_entry(cc)
	check("crusher.fed_from_inventory", int(e["in"].get("ore", 0)) == 3 and app.session.inventory.count("ore") == 3, "hopper %d ore left %d" % [int(e["in"].get("ore", 0)), app.session.inventory.count("ore")])
	await _drive(true)
	await _seconds(0.3)
	var rpm0: float = w.sim.rpm_of(row_cells[0])
	var rpm2: float = w.sim.rpm_of(row_cells[2])
	check("sim.native_running", w.sim.has_native() and w.sim.is_crank_driven(row_cells[0]) and rpm0 != 0.0, str(w.sim.readings(row_cells[0])))
	check("sim.gearbox_reverses", rpm0 > 0.0 and rpm2 < 0.0, "crank %.1f rpm, gear pair out %.1f rpm" % [rpm0, rpm2])
	await _signed_motion()
	_aim_building(row_cells[0])
	await _frames(3)
	await _shot("07_completed_network")
	_aim_building(cc)
	var txt: String = ""
	var pct: int = -1
	var t_end: int = Time.get_ticks_msec() + 10000
	while Time.get_ticks_msec() < t_end:
		await _frames(1)
		txt = app.hud.inspector_text()
		pct = _crushing_pct(txt)
		if pct >= 15 and pct <= 85 and txt.contains("PROCESSING"):
			break
	check("crusher.progress_shown", pct >= 1 and pct <= 99 and txt.contains("PROCESSING"), txt.replace("\n", " | "))
	facts["inspector_crusher"] = txt
	await _shot("08_operating_crusher")
	_aim_building(row_cells[2])
	await _frames(5)
	var gt: String = app.hud.inspector_text()
	check("inspector.gearbox_units", gt.contains(", out -") and gt.contains("N·m") and gt.contains(" W") and gt.contains("rpm"), gt.replace("\n", " | "))
	facts["inspector_gearbox"] = gt
	await _shot("09_mechanical_inspector")
	# Native rate: 72,000,000 units per piece, 5 units per tick per milli-rpm, so 8 s at 30 rpm.
	var t0: int = Time.get_ticks_msec()
	while int(e["out"].get("crushed_ore", 0)) < 1 and Time.get_ticks_msec() - t0 < 15000:
		await _frames(1)
	facts["crusher_piece_wait_ms"] = Time.get_ticks_msec() - t0
	check("crusher.produced_output", int(e["out"].get("crushed_ore", 0)) >= 1 and int(e["in"].get("ore", 0)) == 2, "hopper %d output %d" % [int(e["in"].get("ore", 0)), int(e["out"].get("crushed_ore", 0))])


func _first_person() -> void:
	var w: WorldView = app.world
	_aim_on = false
	w.rig.toggle_mode()
	await _wait_switch()
	var gp: Vector3 = w.build.model_position(row_cells[2])
	var target: Vector3 = gp + Vector3(0, 0.6, 0)
	var found: bool = false
	for off: Vector3 in [Vector3(-1.0, 0, 2.8), Vector3(1.0, 0, 2.8), Vector3(-1.0, 0, -2.8), Vector3(1.0, 0, -2.8), Vector3(0, 0, 3.2), Vector3(0, 0, -3.2)]:
		var p: Vector3 = gp + off
		p.y = w.chunks.terrain_height(p.x, p.z)
		if w.chunks.blocks_cell(BuildManager.cell_of(p)):
			continue
		w.rig.fp_pos = p
		var d: Vector3 = (target - (p + Vector3.UP * CameraRig.EYE_HEIGHT)).normalized()
		w.rig.fp_pitch = asin(d.y)
		w.rig.yaw = atan2(-d.x, -d.z)
		_aim_center = true
		await _frames(4)
		var hv: Dictionary = w.interaction.hover
		if String(hv.get("type", "")) == "building" and hv.get("cell") == row_cells[2]:
			found = true
			break
	check("first_person.inspects_gearbox", w.rig.first_person and found and app.hud.inspector_text().begins_with(BuildingDB.display_name("gears")), app.hud.inspector_text().replace("\n", " | "))
	await _frames(3)
	await _shot("04_first_person")
	_aim_center = false
	w.rig.toggle_mode()
	await _wait_switch()
	check("first_person.back_to_engineering", not w.rig.first_person, "")


func _release_check() -> void:
	var w: WorldView = app.world
	await _drive(false)
	await _seconds(3.0) # the line has inertia: it runs down, it does not freeze
	var before: Dictionary = _pivot_angles()
	await _seconds(0.5)
	var after: Dictionary = _pivot_angles()
	var moved: PackedStringArray = []
	for k: String in before:
		if absf(angle_difference(float(before[k]), float(after.get(k, before[k])))) > 0.0001:
			moved.append(k)
	check("motion.stops_after_release", moved.is_empty() and not w.sim.is_crank_driven(row_cells[0]), "still moving: %s" % ", ".join(moved))


func _esc_order() -> void:
	var w: WorldView = app.world
	app.hud.toggle_crafting()
	await _frames(3)
	await _esc()
	check("esc.1_closes_inventory", not app.hud.crafting_open and app.state == Main.State.PLAYING, "state %d" % app.state)
	w.interaction.select_build("crank")
	await _esc()
	check("esc.2_cancels_build", w.interaction.build_kind == "" and app.state == Main.State.PLAYING, "state %d" % app.state)
	_expect_paused = true
	await _esc()
	check("esc.3_pauses", app.state == Main.State.PAUSED and app.pause_menu.visible, "state %d" % app.state)
	app.pause_menu.open_controls()
	await _frames(3)
	check("controls.pause_rows", app.pause_menu.controls.visible and app.pause_menu.controls.row_count() == InputSetup.controls_list().size(), "rows %d" % app.pause_menu.controls.row_count())
	await _esc()
	check("esc.4_controls_consume", not app.pause_menu.controls.visible and app.state == Main.State.PAUSED, "state %d" % app.state)
	await _esc()
	_expect_paused = false
	check("esc.5_resumes", app.state == Main.State.PLAYING and not app.pause_menu.visible, "state %d" % app.state)


func _save_load() -> void:
	_expect_paused = true
	app.pause()
	await _frames(5)
	check("pause.dirty_status", app.pause_menu.status_text() == "Unsaved changes", app.pause_menu.status_text())
	app.pause_menu.quit_button().pressed.emit()
	await _frames(2)
	check("pause.quit_armed", app.pause_menu.quit_text() == PauseMenu.ARMED_TEXT and app.state == Main.State.PAUSED, app.pause_menu.quit_text())
	var t0: int = app.hud.toast_total
	app.pause_menu.save_pressed.emit() # what the "Save game" button emits
	await _frames(5)
	check("save.pause_status", app.pause_menu.status_text() == "Game saved" and SaveManager.has_valid_save(SAVE_PATH), app.pause_menu.status_text())
	check("save.label_not_stale", app.pause_menu.quit_text() == PauseMenu.QUIT_TEXT, app.pause_menu.quit_text())
	check("toast.single_on_save", app.hud.toast_total - t0 == 1, "+%d" % (app.hud.toast_total - t0))
	await _shot("10_save_load_1_pause_saved")
	var want: Dictionary = _state_digest()
	app.pause_menu.quit_button().pressed.emit()
	await _frames(10)
	var info: String = app.menu.info_text()
	check("load.menu_continue", app.state == Main.State.MENU and not app.menu.continue_button().disabled and info.begins_with("World: seed %d, survival mode" % SEED), info)
	await _shot("10_save_load_2_menu_continue")
	app.menu.continue_button().pressed.emit()
	_expect_paused = false
	await _load_world()
	var got: Dictionary = _state_digest()
	check("load.state_restored", app.state == Main.State.PLAYING and got == want, "want %s got %s" % [want, got])
	var w: WorldView = app.world
	w.rig.focus = w.build.model_position(row_cells[2])
	w.rig.distance = 8.0 # inside the player's zoom range (6..80 m)
	w.rig._target_distance = 8.0
	await _frames(15)
	await _drive(true)
	await _seconds(0.5)
	check("load.runs_again_native", w.sim.has_native() and w.sim.rpm_of(row_cells[2]) < 0.0, "%.1f rpm" % w.sim.rpm_of(row_cells[2]))
	_aim_building(row_cells[2])
	await _frames(3)
	await _shot("10_save_load_3_reloaded")
	await _drive(false)


func _size_matrix() -> void:
	var win: Window = get_window()
	var scale0: float = win.content_scale_factor
	facts["screen_usable"] = str(DisplayServer.screen_get_usable_rect(win.current_screen))
	var cases: Array = []
	for s: Vector2i in SIZES:
		cases.append([s, 1.0])
	cases.append([Vector2i(1280, 720), 1.5])
	for c: Array in cases:
		var sz: Vector2i = c[0]
		var sc: float = c[1]
		win.size = sz
		win.content_scale_factor = sc
		await _frames(15)
		if not app.hud.crafting_open:
			app.hud.toggle_crafting()
		if not app.hud.debug_open:
			app.hud.toggle_debug()
		_aim_building(row_cells[2])
		app.hud.show_toast("Window %dx%d, UI scale %.1f" % [sz.x, sz.y, sc], 0)
		await _frames(10)
		var tag: String = "%dx%d_s%.1f" % [sz.x, sz.y, sc]
		if win.size != sz:
			notes.append("Window %s requested, OS gave %s." % [str(sz), str(win.size)])
		_layout_check("layout.%s" % tag)
		await _shot("11_size_%s" % tag)
	app.hud.close_panels()
	app.hud.toggle_debug()
	win.content_scale_factor = scale0
	win.size = Vector2i(1280, 720)
	await _frames(5)


func _load_world() -> void:
	var guard: int = 0
	while not app.world.is_loaded() and guard < 900:
		await _frames(1) # Main._process streams chunks while LOADING
		guard += 1
	app.finish_loading()
	app.world.interaction.set_process(false) # explicit rays replace the OS pointer
	var t_end: int = Time.get_ticks_msec() + 3000 # wall clock: wait out the 0.3 s overlay fade
	while app.loading.visible and Time.get_ticks_msec() < t_end:
		await _frames(1)
	check("load.overlay_cleared", not app.loading.visible, "loading overlay alpha %.2f" % app.loading.modulate.a)
	await _seconds(0.2)


func _place(i: int, shot_name: String) -> void:
	var w: WorldView = app.world
	var kind: String = ROW[i]
	var cell: Vector2i = row_cells[i]
	w.interaction.cancel_build()
	w.interaction.build_rot = 0
	w.interaction.select_build(kind)
	_aim(w.build.model_position(cell))
	await _frames(3)
	var aimed: bool = w.interaction.hover.get("cell") == cell and w.interaction.prompt.begins_with("[LMB] Place")
	if shot_name != "":
		check("preview.visible", aimed and w.build.has_preview(), w.interaction.prompt)
		await _shot(shot_name)
	var t0: int = app.hud.toast_total
	w.interaction.primary_press()
	var added: int = app.hud.toast_total - t0
	_aim_on = false
	w.interaction.cancel_build()
	var placed: bool = app.session.buildings.has(cell) and String(app.session.buildings[cell]["kind"]) == kind
	check("build.place_%d_%s" % [i, kind], aimed and placed, "cell %s" % str(cell))
	var last: String = app.hud.toast_log[app.hud.toast_log.size() - 1] if app.hud.toast_log.size() > 0 else ""
	check("toast.single_on_place_%d" % i, added == 1, "+%d '%s'" % [added, last])
	await _frames(2)


func _drive(on: bool) -> void:
	var w: WorldView = app.world
	if on:
		_aim_building(row_cells[0])
		w.interaction.primary_press()
		_drive_cell = row_cells[0]
	else:
		w.interaction.release_primary()
		_drive_cell = null
	await _frames(2)


func _signed_motion() -> void:
	var prev: Dictionary = _pivot_angles()
	var acc: Dictionary = {}
	for k: String in prev:
		acc[k] = 0.0
	var t_end: int = Time.get_ticks_msec() + 600
	while Time.get_ticks_msec() < t_end:
		await _frames(1)
		var cur: Dictionary = _pivot_angles()
		for k: String in cur:
			acc[k] = float(acc.get(k, 0.0)) + angle_difference(float(prev.get(k, cur[k])), float(cur[k]))
		prev = cur
	var bad: PackedStringArray = []
	var rows: PackedStringArray = []
	for cell: Vector2i in row_cells:
		var rpm: float = app.world.sim.rpm_of(cell)
		for p: Node in app.world.build.nodes[cell].find_children("Pivot_*", "Node3D", true, false):
			var k: String = "%s/%s" % [str(cell), p.name]
			var ratio: float = float(p.get_meta("spin_ratio", 1.0))
			var expect: float = signf(ratio * rpm)
			var got: float = float(acc.get(k, 0.0))
			rows.append("%s rpm %.0f ratio %.0f moved %+.2f rad" % [k, rpm, ratio, got])
			if expect == 0.0 or signf(got) != expect or absf(got) < 0.05:
				bad.append(k)
	facts["signed_motion"] = rows
	check("motion.signed_pivots", bad.is_empty() and rows.size() >= 10, "%d pivots, wrong: %s" % [rows.size(), ", ".join(bad)])
