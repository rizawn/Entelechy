extends "res://tests/lab_check.gd"
## The design desk and the devices of Era V in a real window, by mouse and keys.
##   godot --path <game> -s res://tests/desk_check.gd -- <shots dir>     exit 0 = every check passed


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "user://desk_check"
	DirAccess.make_dir_recursive_absolute(out)
	app = Main.new()
	root.add_child(app)
	app.save_path = "user://desk_check/world.json"
	app.new_game(42, GameSession.MODE_CREATIVE)
	while app.state == Main.State.LOADING:
		await process_frame
	await seconds(0.5)
	s = app.session
	w = app.world
	lab = app.lab
	await _yard()
	await _blueprints()
	await _draw()
	await _tests()
	await _logic()
	await _boards()
	await _devices()
	await _orders()
	print("LAB RESULT %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))


func _yard() -> void:
	var at: Vector2i = _free(14, 8)
	desk = put("design_desk", at + Vector2i(6, 1))
	var bat: Vector2i = put("battery_bank", at + Vector2i(6, 5))
	s.buildings[bat]["charge"] = float(EraThree.el_of("battery_bank")["kj"]) * 1000.0
	for x in 2:
		for z in 2:
			w.build.add_part("heavy_foundation", at + Vector2i(1 + x, 1 + z), 0, 0, w.build.base_y(at + Vector2i(1, 1)))
	yard = {"rack": put("control_rack", at + Vector2i(8, 5)), "panel": put("operator_panel", at + Vector2i(10, 5)), "interface": put("machine_interface", at + Vector2i(12, 5)), "reader": put("item_reader", at + Vector2i(13, 5)),
		"gate": put("route_gate", at + Vector2i(13, 4)), "tower": put("signal_tower", at + Vector2i(4, 5)), "feeder": put("component_feeder", at + Vector2i(2, 5)), "assembler": put("industrial_electronics_assembler", at + Vector2i(1, 1))}
	tie(bat, yard["rack"])
	for k: String in ["panel", "interface", "reader", "gate", "tower"]:
		tie(yard["rack"], yard[k], "insulated_cable", EraThree.ways_of("control_rack", 2).find_custom(func(x: Array) -> bool: return x[0] == "+ and -"), EraThree.ways_of(s.buildings[yard[k]]["kind"], 2).find_custom(func(x: Array) -> bool: return x[0] == "+ and -"))
	fed = []
	await seconds(1.0)
	await stand_at(desk, Vector3(0.4, 0.8, 0.0), 3.6, 35.0, 28.0)
	await shot("world_desk")
	for k: String in ["interface", "assembler"]:
		await stand_at(yard[k], Vector3(0.4, 0.8, 0.0), 3.4, 35.0, 28.0)
		await shot("world_" + k)


func _blueprints() -> void:
	lab.open(desk)
	await seconds(0.4)
	check("desk.pages", lab.pages_of("design_desk") == ["Blueprints", "Circuit drawings", "Tests", "Logic", "Circuit boards", "Plans"], str(lab.pages_of("design_desk")))
	check("desk.first", lab.page == "Blueprints", lab.page)
	await shot("desk_empty")
	check("book.open", await press("001  NAND"), "NAND is in the list")
	await frames(4)
	await shot("desk_nand")
	check("book.params", await press(">"), "a setting turns")
	await frames(4)
	check("book.other", int(lab.designs.values["make"]) == 1, str(lab.designs.values))
	for id: String in ["BP-011", "BP-024", "BP-030"]:
		lab.designs.open(id)
		await frames(6)
		await shot("desk_" + id.to_lower())
	lab.designs.open("BP-002")
	await frames(4)
	check("book.mark", await press("Mark"), "")
	check("book.marked", s.shelf["fav"] == ["BP-002"], str(s.shelf))
	check("book.copy", await press("Take a copy to work on"), "")
	await frames(6)
	check("draw.open", lab.page == "Circuit drawings" and lab.sheet.has_sheet(), lab.page)


## Where a pin is on the screen.
func pin(end: Array) -> Vector2:
	return lab.sheet.canvas.global_position + lab.sheet.canvas.screen(lab.sheet.canvas.place(end))


func _draw() -> void:
	var p: SheetPage = lab.sheet
	p.id = Designs.add(s, SheetDesigns.fresh("Pump may run"))
	p.open(p.id)
	await frames(4)
	for x: Array in [["in", Vector2i(2, 4)], ["in", Vector2i(2, 12)], ["out", Vector2i(34, 8)]]:
		check("draw.take", await press(SheetPage.title_of(x[0])), x[0])
		await click(p.canvas.global_position + p.canvas.screen(Vector2(x[1])))
		await tap(KEY_ESCAPE)
	check("draw.ports", (p.edit.s()["ports"] as Array).size() == 3, str(p.edit.s()["ports"]))
	check("draw.gate", await press("NOR"), "")
	await click(p.canvas.global_position + p.canvas.screen(Vector2(18, 8)))
	await tap(KEY_ESCAPE)
	check("draw.part", (p.edit.s()["parts"] as Array).size() == 1, str(p.edit.s()["parts"]))
	for x: Array in [[[-1, 0], [0, "A"]], [[-1, 1], [0, "B"]], [[0, "Y"], [-1, 2]]]:
		await click(pin(x[0]))
		await click(pin(x[1]))
	await frames(3)
	await shot("draw_nor")
	check("draw.joined", (p.edit.s()["parts"][0]["n"] as Dictionary).size() == 3, str(p.edit.s()["parts"][0]["n"]))
	check("draw.rules", await press("Check the drawing"), "")
	check("draw.good", SheetRules.hard(p.canvas.faults) == 0, str(p.canvas.faults).left(200))
	await tap(KEY_Z, true)
	check("draw.undo", (p.edit.s()["parts"][0]["n"] as Dictionary).size() == 2, str(p.edit.s()["parts"][0]["n"]))
	await tap(KEY_Y, true)
	check("draw.redo", (p.edit.s()["parts"][0]["n"] as Dictionary).size() == 3, "")


func tap(code: Key, ctrl: bool = false) -> void:
	for down: bool in [true, false]:
		var e: InputEventKey = InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		e.ctrl_pressed = ctrl
		root.push_input(e)
		await frames(1)


func _tests() -> void:
	check("tests.page", await press("Tests"), "")
	await seconds(0.3)
	var t: TestPage = lab.tests
	check("trial.runs", t.bench != null, "")
	check("trial.one", await press("1"), "the first input goes high")
	await seconds(0.3)
	await shot("test_trial")
	check("test.of_now", await press("Make a test of this"), "")
	check("test.text", (t.d()["tests"] as Array).size() == 1 and String(t.d()["tests"][0]["x"]).contains("?0"), str(t.d()["tests"]))
	check("test.run", await press("Run all tests"), "")
	await seconds(0.4)
	check("test.ok", t.found.get("ok", false), str(t.found).left(200))
	check("test.close", await press("Close as a revision"), "")
	check("test.revision", SheetDesigns.last(t.d()).get("n", 0) == 1, str(SheetDesigns.last(t.d()).keys()))
	await shot("test_closed")
	lab.sheet.id = SheetDesigns.from_official(s, "BP-014", {})
	lab.show_page("Tests")
	await frames(4)
	check("clock.on", await press("Clock"), "")
	await seconds(2.5)
	await shot("test_counter")


func _logic() -> void:
	check("logic.page", await press("Logic"), "")
	var p: LogicPage = lab.logic
	p.read("Y = (A & B) | (A & C) | (B & C)")
	await frames(4)
	await shot("logic_majority")
	check("logic.draw", await press("Draw it"), "")
	await frames(4)
	check("logic.drawn", lab.page == "Circuit drawings" and (lab.sheet.edit.s()["parts"] as Array).size() == 5, "%d gates" % (lab.sheet.edit.s()["parts"] as Array).size())
	await shot("logic_drawn")


func _boards() -> void:
	var id: String = SheetDesigns.from_official(s, "BP-002", {})
	SheetDesigns.freeze(s, id, SheetDesigns.examine(s.designs[id]["sheet"], s.designs[id]["tests"], id))
	lab.show_page("Blueprints")
	lab.designs.open(id)
	await frames(4)
	await shot("own_design")
	check("board.make", await press("Make a board of revision 1"), "")
	await frames(4)
	check("board.page", lab.page == "Circuit boards", lab.page)
	check("board.stuff", await press("Of fibreglass"), "")
	check("board.auto", await press("Do it all"), "")
	await frames(4)
	check("board.copper", await press("Try its tests on this copper"), "")
	await frames(3)
	await shot("board_tests")
	check("board.release", await press("Release for making"), "")
	yard["item"] = "board_" + lab.boards.id
	check("board.made", ItemDB.is_item(yard["item"]), yard["item"])
	lab.close()


func _devices() -> void:
	s.inventory.add(yard["item"], 3)
	for k: String in ["rack", "panel", "interface", "reader"]:
		lab.open(yard[k])
		await seconds(0.3)
		check(k + ".page", lab.page == "Settings", lab.page)
		match k:
			"rack":
				for _i in 2:
					check("rack.put", await press("%s  x%d" % [Designs.title(yard["item"]), s.inventory.count(yard["item"])]), lab.device.note)
				check("rack.two", ElRack.all_in(s.buildings[yard["rack"]]).size() == 2, "")
			"panel":
				check("panel.key", await press("Key 1: up"), "")
				check("panel.down", int(s.buildings[yard["panel"]].get("keys", 0)) == 1, "")
			"interface":
				check("interface.hand", await press("By Hand"), "")
				check("interface.mode", int(s.buildings[yard["interface"]].get("mode", 0)) == ElGadgets.HAND, "")
			"reader":
				lab.device.pick("copper_wire")
				check("reader.pick", s.buildings[yard["reader"]]["picks"][0] == "copper_wire", "")
		await seconds(0.3)
		await shot("device_" + k)
		lab.close()


func _orders() -> void:
	app.hud.open_machine(yard["assembler"])
	await seconds(0.3)
	await shot("orders_empty")
	for b: Node in app.hud.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree() and (b as Button).text == "Order":
			await click((b as Button).get_global_rect().get_center())
			break
	await seconds(0.3)
	check("orders.one", int(s.crusher_entry(yard["assembler"]).get("left", 0)) == 5, str(s.crusher_entry(yard["assembler"]).get("left", 0)))
	await shot("orders_one")
