extends "res://tests/lab_check.gd"
## The planner, the curves of goods, settings given on and every kind of lines, in a real window over a small sawmill line.
##   godot --path <game> -s res://tests/planner_check.gd -- <shots dir>     exit 0 = every check passed


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "user://planner_check"
	DirAccess.make_dir_recursive_absolute(out)
	app = Main.new()
	root.add_child(app)
	app.save_path = "user://planner_check/world.json"
	app.new_game(42, GameSession.MODE_CREATIVE)
	while app.state == Main.State.LOADING:
		await process_frame
	await seconds(0.5)
	s = app.session
	w = app.world
	lab = app.lab
	var at: Vector2i = _free(14, 8)
	for x: Array in [["crank", 0, 1, 0], ["junction", 1, 1, 0], ["sawmill", 2, 1, 0], ["conveyor", 3, 1, 0], ["conveyor", 4, 1, 0], ["conveyor", 5, 1, 0], ["crate_small", 6, 1, 0],
			["crank", 0, 4, 0], ["junction", 1, 4, 0], ["sawmill", 2, 4, 0], ["crate_small", 3, 4, 0], ["crusher", 9, 1, 0], ["crusher", 9, 4, 0], ["conveyor", 8, 6, 0]]:
		put(x[0], at + Vector2i(x[1], x[2]), x[3])
	for z: int in [1, 4]:
		w.sim.set_crank_driven(at + Vector2i(0, z), true)
		s.crusher_entry(at + Vector2i(2, z))["in"] = {"wood": 90}
	Logistics.crate_items(s.buildings[at + Vector2i(3, 4)])["stone"] = 60
	s.crusher_entry(at + Vector2i(2, 4))["out"] = {"planks": 99}
	await seconds(22.0)
	var bar: HFlowContainer = app.hud._lines
	check("lines.hidden", not bar.visible, "")
	w.rig.focus = Vector3(at.x + 5, w.gen.height(at.x + 5, at.y + 3) + 0.5, at.y + 3)
	w.rig._target_distance = 9.0
	for n in range(1, MachineViews.OVERLAYS.size()):
		w.views.toggle_overlay()
		await seconds(0.6)
		check("lines." + MachineViews.OVERLAYS[n], bar.visible and (bar.get_child(n - 1) as Button).button_pressed, "")
		if n > 5:
			await shot("lines_" + MachineViews.OVERLAYS[n].to_lower().replace(" ", "_"))
	w.views.toggle_overlay(-1)
	check("lines.back", MachineViews.OVERLAYS[w.views.overlay] == "Bottlenecks", "")
	(bar.get_child(-1) as Button).pressed.emit()
	await frames(3)
	check("lines.hide", not bar.visible and w.views._states._labels.is_empty(), "")
	Processing.set_recipe(s, at + Vector2i(9, 1), "gravel")
	w.interaction.hover = {"cell": at + Vector2i(9, 1)}
	w.interaction.hand.copy_hovered()
	w.interaction.hover = {"cell": at + Vector2i(9, 4)}
	w.interaction.hand.paste_hovered()
	check("settings.given", s.crusher_entry(at + Vector2i(9, 4))["recipe"] == "gravel", app.hud.toast_log[-1])
	app.hud.open_tab("Planner")
	await seconds(0.4)
	var tab: PlannerTab = app.hud.inventory_panel().find_children("*", "PlannerTab", true, false)[0]
	tab.item = "frame"
	tab.show_live(false)
	await seconds(0.2)
	await shot("planner_plan")
	tab.show_live(true)
	await seconds(0.2)
	await shot("planner_live")
	app.hud.open_tab("Factory")
	await seconds(0.4)
	var f: FactoryTab = app.hud.inventory_panel().find_children("*", "FactoryTab", true, false)[0]
	f.chosen = RecipeDB.product(s.crusher_entry(at + Vector2i(2, 1))["recipe"])
	f._draw_all()
	await seconds(0.2)
	await shot("factory_curve")
	print("LAB RESULT %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))
