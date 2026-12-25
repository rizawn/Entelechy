extends SceneTree
## Pictures of the menus, each on the real theme: Godot --path entelechy -s res://tests/menu_shot.gd -- <folder> [width height]

func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	InputSetup.register()
	if a.size() > 2:
		root.size = Vector2i(int(a[1]), int(a[2]))
	var pages: Dictionary = {
		"main": func() -> Control:
			var m: MainMenu = MainMenu.new()
			m.set_save_info({"state": "ok", "name": "Riverside", "seed": 42, "mode": "survival", "minutes": 95})
			return m,
		"new": func() -> Control:
			var m: MainMenu = MainMenu.new()
			m._show_new.call_deferred()
			return m,
		"worlds": func() -> Control:
			var m: MainMenu = MainMenu.new()
			m.show_worlds()
			return m,
		"settings": func() -> Control: return SettingsMenu.new(),
		"display": func() -> Control:
			var m: SettingsMenu = SettingsMenu.new()
			m.show_page("Display")
			return m,
		"controls": func() -> Control:
			var m: ControlsPanel = ControlsPanel.new()
			m.visible = true
			return m,
		"pause": func() -> Control:
			var m: PauseMenu = PauseMenu.new()
			m.open(true)
			return m,
		"loading": func() -> Control:
			var m: LoadingScreen = LoadingScreen.new()
			m.visible = true
			m.modulate.a = 1.0
			m.set_progress(0.4, "Growing trees")
			return m,
	}
	for p: String in pages:
		var c: Control = pages[p].call()
		root.add_child(c)
		for _i in 6:
			await process_frame
		root.get_texture().get_image().save_png(a[0].path_join(p + ".png"))
		c.free()
	quit()
