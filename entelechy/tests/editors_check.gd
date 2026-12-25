extends "res://tests/lab_check.gd"
## The editors that work with the mouse, in a real window: a program built as a ladder and as blocks and then run.
##   godot --path <game> -s res://tests/editors_check.gd -- <shots dir>     exit 0 = every check passed

var all: Dictionary = {}


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "user://editors_check"
	DirAccess.make_dir_recursive_absolute(out)
	app = Main.new()
	root.add_child(app)
	app.save_path = "user://editors_check/world.json"
	app.new_game(42, GameSession.MODE_CREATIVE)
	while app.state == Main.State.LOADING:
		await process_frame
	await seconds(0.5)
	s = app.session
	w = app.world
	lab = app.lab
	var at: Vector2i = _free(16, 8)
	for x: Array in [["plc_supply", 0, 0], ["plc_cpu", 0, 1], ["hmi_panel", 0, 2], ["scara_robot", 7, 3], ["crate", 8, 3], ["assembly_station", 7, 4], ["electronics_workbench", 4, 0]]:
		all[x[0]] = put(x[0], at + Vector2i(x[1], x[2]))
	await seconds(1.0)
	await _rungs()
	await _screen()
	await _robot()
	await _part()
	print("LAB RESULT %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))


func _rungs() -> void:
	lab.open(all["plc_cpu"])
	await seconds(0.2)
	check("ladder.opens", await press("Ladder"), "")
	var page: UnitPage = lab.unit
	var r: RungPanel = page._rungs
	r.new_name("switch", "AUTO", "")
	r.new_name("num", "LEVEL", "")
	r.new_name("bit", "PUMP", "")
	r.new_name("bit", "HORN", "")
	await frames(3)
	check("ladder.new_rung", await press("Put it in"), r._said.text)
	await frames(3)
	check("ladder.open_place", r._said.text.contains("open"), r._said.text)
	await _on(r.view, func(h: Array) -> bool: return h[1][1] == "of")
	await press("AUTO")
	await frames(3)
	check("ladder.contact", page._code.text.contains("PUMP = AUTO"), page._code.text)
	await _on(r.view, func(h: Array) -> bool: return h[1][1] == "of")
	await press("Branch")
	await frames(3)
	await press("LEVEL")
	await frames(3)
	check("ladder.branch", page._code.text.contains("PUMP = AUTO | LEVEL > 0"), page._code.text)
	await press("In line")
	await frames(2)
	r.type_in("!HORN")
	await frames(3)
	await shot("ladder")
	await press("Blocks")
	await frames(4)
	r.new_rung("on", "WAIT")
	r.view.place = [r.view.place[0], "if", []]
	r.type_in("PUMP & !HORN")
	r.new_rung("coil", "HORN")
	r.type_in("WAIT & LEVEL + 5 > 100")
	await frames(4)
	await shot("blocks")
	check("blocks.program", PlcText.read(page._code.text).good(), page._code.text)
	check("blocks.load", await press("Load it") and s.buildings[all["plc_cpu"]].get("text", "").contains("HORN ="), page._said.text)
	lab.close()


func _screen() -> void:
	var u: PlcUnit = w.sim.plant.boards.runs[all["plc_cpu"]]
	process_frame.connect(func() -> void: s.buildings[all["plc_supply"]]["heat"] = 300.0) # as if it hung on a line
	await seconds(1.0)
	u.b["paused"] = true
	u.deploy("switch AUTO \"Works by itself\"\nset MARK 0..100 = 40 \"Begin at\"\nnum LEVEL\nbit PUMP\nshow LEVEL \"Level\" in \"%\"\nbar LEVEL 0..100 \"Tank\"\nlamp PUMP \"Pump\"\nPUMP = AUTO & LEVEL < MARK\nLEVEL = LEVEL + 1 if SECOND & LEVEL < 90\nalarm HIGH if LEVEL > 95 \"Too full\"")
	u.b.erase("paused")
	lab.open(all["hmi_panel"])
	await seconds(0.3)
	var page: PanelPage = lab.screen
	check("screen.found", page.unit().unit() == u, page.unit().state())
	check("screen.arrange", await press("Arrange this screen"), "")
	await frames(3)
	page.put_on("trend", "LEVEL", "How it rose")
	await frames(3)
	page._board.line = -1
	var from: Rect2 = page._board._box(page._board._all[0][1])
	var to: Vector2 = page._board._box(Rect2i(9, 9, 3, 1)).get_center()
	for x: Array in [[from.get_center(), true], [to, true], [to, false]]:
		var e: InputEvent = InputEventMouseMotion.new() if x[0] == to and x[1] else InputEventMouseButton.new()
		if e is InputEventMouseButton:
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = x[1]
		e.position = x[0]
		page._board._gui_input(e)
	await frames(3)
	check("screen.drawn_about", page._draft.contains("\"Works by itself\" at 9 9 3 1"), page._draft)
	await shot("screen_arranging")
	check("screen.keep", await press("Keep it so") and u.b["text"].contains(" at 9 9 3 1") and u.core.get_("LEVEL") >= 0, page.note)
	await seconds(3.0)
	await shot("screen")
	lab.close()


func _robot() -> void:
	lab.open(all["scara_robot"])
	await seconds(0.3)
	check("robot.teach", await press("Teach"), "")
	await frames(3)
	var t: RobotTeach = lab.unit._teach
	t.aim(Vector3(1.0, 0.0, 1.1))
	t._name.text = "ABOVE"
	await shot("teach")
	check("robot.keep", await press("Keep it and go there"), t._said.text)
	await frames(2)
	check("robot.written", lab.unit._code.text == "arm scara\npoint ABOVE 1.0 0.0 1.1\nmove ABOVE", lab.unit._code.text)
	t.aim(Vector3(1.0, 0.0, 0.5))
	check("robot.in_the_way", t.why().contains("in the way"), t.why())
	t.aim(Vector3(4.0, 0.0, 1.0))
	check("robot.too_far", t.why().contains("too far"), t.why())
	await shot("teach_far")
	lab.close()


func _part() -> void:
	lab.open(all["electronics_workbench"])
	await seconds(0.2)
	lab.show_page("Plans")
	await frames(3)
	for x: Array in [["BP-176", "The drawing"], ["BP-191", "The way of the tool"], ["BP-193", "The way of the tool"], ["BP-182", "The drawing"]]:
		lab.plans._seen = false
		lab.plans.open(x[0])
		await frames(2)
		check("part.%s" % x[0], await press(x[1]) and lab.plans._view.visible, lab.plans.sort())
		await seconds(0.3)
		await shot("part_%s" % x[0])
		if x[1] == "The way of the tool":
			for i in lab.plans._view._job.ops.size():
				await press(">")
				if i in [2, 3]:
					await shot("job_%s_%d" % [x[0], i])
			check("job.done", lab.plans._view._said.text.begins_with("Done"), lab.plans._view._said.text)
	lab.close()


## Clicks the first place of a drawing that fits.
func _on(v: LadderView, fits: Callable) -> void:
	await frames(2)
	for h: Array in v._hits:
		if fits.call(h):
			var at: Vector2 = v.get_global_transform_with_canvas() * (h[0] as Rect2).get_center()
			await click(at)
			await frames(2)
			return
	check("place", false, "nothing fits")
