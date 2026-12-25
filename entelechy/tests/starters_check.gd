extends "res://tests/lab_check.gd"
## The page with programs to begin with, in a real window: opened, set, taken over, loaded, and a robot led line by line.
##   godot --path <game> -s res://tests/starters_check.gd -- <shots dir>     exit 0 = every check passed


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "user://starters_check"
	DirAccess.make_dir_recursive_absolute(out)
	app = Main.new()
	root.add_child(app)
	app.save_path = "user://starters_check/world.json"
	app.new_game(42, GameSession.MODE_CREATIVE)
	while app.state == Main.State.LOADING:
		await process_frame
	await seconds(0.5)
	s = app.session
	w = app.world
	lab = app.lab
	var at: Vector2i = _free(16, 8)
	var all: Dictionary = {}
	var x: int = 0
	for kind: String in ["plc_cpu", "cartesian_robot", "control_station", "hmi_panel", "sensor_controller", "computer", "route_gate", "machine_interface", "rail_signal", "agv_control"]:
		all[kind] = put(kind, at + Vector2i(x % 5 * 3, x / 5 * 4))
		x += 1
	await seconds(1.0)
	for kind: String in all:
		lab.open(all[kind])
		await seconds(0.2)
		check(kind + ".button", lab.pages_of(kind).has("Templates"), str(lab.pages_of(kind)))
		lab.show_page("Templates")
		await frames(4)
		check(kind + ".shows", lab.starters.visible and lab.starters.text() != "", lab.starters.chosen)
		await shot("templates_" + kind)
		lab.close()
	lab.open(all["cartesian_robot"])
	check("robot.page", await press("Templates"), "a button of its own")
	check("robot.choose", await press("Front to both sides in turn"), "in the list")
	var far: int = lab.starters.values["far"]
	check("robot.set", await press("+"), "a setting")
	check("robot.other", lab.starters.values["near"] + lab.starters.values["far"] > far + 1, str(lab.starters.values))
	lab.starters._code.set_caret_line(9)
	await frames(3)
	check("robot.explains", lab.starters._line.text != "", lab.starters._line.text)
	await shot("templates_robot_set")
	check("robot.keep", await press("Keep as my own") and s.designs.values().any(func(d: Dictionary) -> bool: return d["name"].begins_with("Front to both")), lab.starters.note)
	check("robot.take", await press("Take it over"), "")
	await frames(3)
	check("robot.only_written", lab.page == "Control" and s.buildings[all["cartesian_robot"]].get("text", "") == "", lab.page)
	await shot("templates_taken")
	check("robot.load", await press("Load it") and s.buildings[all["cartesian_robot"]].get("text", "").contains("arm cartesian"), "")
	check("robot.one_line", await press("One line") and s.buildings[all["cartesian_robot"]].get("paused", false), "")
	lab.close()
	print("LAB RESULT %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))
