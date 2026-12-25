extends "res://tests/lab_check.gd"
## The page for a new world with every kind of it, a challenge and a laboratory, in a real window.
##   godot --path <game> -s res://tests/modes_check.gd -- <shots dir>     exit 0 = every check passed


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "user://modes_check"
	DirAccess.make_dir_recursive_absolute(out)
	app = Main.new()
	root.add_child(app)
	app.save_path = "user://modes_check/world.json"
	await seconds(1.0)
	app.menu._show_new()
	for n in WorldRules.NAMES.size():
		app.menu._mode.select(n)
		app.menu._show_mode()
		await seconds(0.3)
		await shot("new_" + app.menu.mode_now())
		var r: Rect2 = app.menu._new_box.get_global_rect()
		check("menu.fits." + app.menu.mode_now(), r.position.y >= 0.0 and r.end.y <= app.menu.get_global_rect().end.y, r)
	app.menu._mode.select(3)
	app.menu._show_mode()
	check("menu.setup", Challenges.LIST.has(app.menu.setup_now().get("id", "")), app.menu.setup_now())
	app.new_game(42, GameSession.MODE_CHALLENGE, "", {"id": "plate"})
	await _loaded()
	await seconds(2.0)
	check("challenge.shown", app.hud._quest.visible and app.hud._quest_text.text.contains("Steel plate"), app.hud._quest_text.text)
	await shot("challenge_yard")
	app.hud.open_tab("Journal")
	await seconds(0.4)
	await shot("challenge_journal")
	app.new_game(42, GameSession.MODE_CHALLENGE, "", {"id": "water"})
	await _loaded()
	await seconds(2.0)
	await shot("challenge_river")
	app.new_game(42, GameSession.MODE_LAB)
	await _loaded()
	put("water_tank", Vector2i(3, 3))
	put("crate", Vector2i(6, 3))
	put("sawmill", Vector2i(9, 3))
	await seconds(0.5)
	w.interaction.fixture_opened.emit(Vector2i(3, 3))
	await seconds(0.4)
	for b: Button in app.hud.inventory_panel().find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text == "Kept at a level 75 %":
			b.pressed.emit()
			break
	await seconds(0.4)
	check("lab.holds", s.buildings[Vector2i(3, 3)].get("fixture", {}).get("p", 0) == 75 and float(s.buildings[Vector2i(3, 3)].get("water", 0.0)) > 1.0, s.buildings[Vector2i(3, 3)])
	await shot("laboratory")
	print("LAB RESULT %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))


func _loaded() -> void:
	while app.state != Main.State.PLAYING:
		await process_frame
	s = app.session
	w = app.world
	lab = app.lab
