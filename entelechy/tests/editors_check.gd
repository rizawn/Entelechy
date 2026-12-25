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
	for x: Array in [["plc_cpu", 0, 0]]:
		all[x[0]] = put(x[0], at + Vector2i(x[1], x[2]))
	await seconds(1.0)
	await _rungs()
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
