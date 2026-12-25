extends "res://tests/play_check.gd"
## The founder's walk through the game with real keys and mouse buttons, from the menu and empty hands:
## hotbar, inventory, crafting grid, recipe book, workbench, a stair to an upper floor, gate, map,
## worlds. Nothing is given. The industrial half is career_check.gd.
##   godot --path <game> -s res://tests/founder_check.gd -- <shots dir>     exit 0 = every check passed

const DIR: String = "user://founder_check"


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else DIR
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	root.mouse_passthrough = true # someone may be using the computer: only injected events count
	app = Main.new()
	root.add_child(app)
	app.save_path = DIR + "/world.json"
	for old: Dictionary in SaveManager.worlds(DIR):
		SaveManager.delete_all(old["path"])
	app.show_menu()
	await seconds(0.5)
	await _new_world()
	if app.world == null:
		quit(1)
		return
	await _movement(app.world.rig)
	await gather("wood", 33)
	await gather("stone", 17)
	await gather("ore", 7)
	await gather("plant_fiber", 8)
	await _hotbar()
	await _moving_items()
	await _grid()
	await _bench()
	await _upstairs()
	await _map()
	await _worlds()
	check("log.no_errors", AppLog.error_count() == 0, AppLog.error_count())
	print("PLAY RESULT %d passed, %d failed" % [passed, failed])
	app.quit_to_menu()
	for old: Dictionary in SaveManager.worlds(DIR):
		SaveManager.delete_all(old["path"])
	quit(1 if failed > 0 else 0)


func press(text: String, inside: Node = null) -> bool:
	for n: Node in (inside if inside != null else app).find_children("*", "Button", true, false):
		if (n as Button).text.to_lower() == text.to_lower() and (n as Button).is_visible_in_tree() and not (n as Button).disabled and not n.is_queued_for_deletion():
			await click((n as Button).get_global_rect().get_center())
			return true
	return false


func slot(address: Array) -> Vector2:
	for n: ItemSlot in get_nodes_in_group("item_slots"):
		if n.is_visible_in_tree() and n.address == address and not n.is_queued_for_deletion():
			return n.get_global_rect().get_center()
	check("slot.%s" % str(address), false, "not on the screen")
	return Vector2.INF


func drag(from: Array, to: Array) -> void:
	mouse(MOUSE_BUTTON_LEFT, true, slot(from))
	await frames(3)
	mouse(MOUSE_BUTTON_LEFT, false, slot(to))
	await frames(3)


func where(id: String) -> int:
	return range(Inventory.SIZE).map(app.session.inventory.id_at).find(id)


func _new_world() -> void:
	check("menu.new_game", await press("New Game"))
	app.menu._name_edit.text = "Founder world"
	app.menu._seed_edit.text = "42"
	await shot("new_world")
	check("menu.start", await press("Start"))
	while app.state == Main.State.LOADING:
		await frames(1)
	await seconds(0.8)
	check("world.starts", app.world != null)
	if app.world == null:
		return
	app.world.hands.impact.connect(func(a: String, _p: Vector3) -> void: heard[a] = int(heard.get(a, 0)) + 1)
	check("world.named_and_empty", app.session.world_name == "Founder world" and app.session.world_seed == 42 and app.session.inventory.total_items() == 0 and app.save_path.contains("founder_world"), app.save_path)


func _hotbar() -> void:
	var it: Interaction = app.world.interaction
	await tap(KEY_1)
	check("hotbar.key_1", it.selected == 0)
	await click(Vector2.INF, MOUSE_BUTTON_WHEEL_UP)
	check("hotbar.wheel_wraps_back", it.selected == 8, it.selected)
	await click(Vector2.INF, MOUSE_BUTTON_WHEEL_DOWN)
	check("hotbar.wheel_wraps_on", it.selected == 0, it.selected)
	for i in 9:
		await tap(KEY_1 + i as Key)
		if it.selected != i:
			check("hotbar.key_%d" % (i + 1), false, it.selected)
	check("hotbar.keys_1_to_9", it.selected == 8)
	await tap(KEY_1)


func _moving_items() -> void:
	var inv: Inventory = app.session.inventory
	await tap(KEY_I)
	check("inventory.i_opens", app.hud.crafting_open and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
	await tap(KEY_TAB)
	check("inventory.tab_closes", not app.hud.crafting_open and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	await tap(KEY_TAB)
	check("inventory.tab_opens", app.hud.crafting_open)
	await tap(KEY_I)
	check("inventory.i_closes", not app.hud.crafting_open)
	await tap(KEY_I)
	await tap(KEY_ESCAPE)
	check("inventory.esc_closes_only_it", not app.hud.crafting_open and app.state == Main.State.PLAYING)
	await tap(KEY_TAB)
	var all: Dictionary = inv.to_dict()
	var from: int = where("wood")
	var n: int = inv.count_at(from)
	await drag(["inv", from], ["inv", 30])
	check("inventory.drag", inv.id_at(30) == "wood" and inv.count_at(30) == n and inv.id_at(from) == "")
	await click(slot(["inv", 30]), MOUSE_BUTTON_RIGHT)
	await click(slot(["inv", 31]))
	check("inventory.right_click_halves", inv.count_at(30) + inv.count_at(31) == n and absi(inv.count_at(30) - inv.count_at(31)) <= 1, [inv.count_at(30), inv.count_at(31)])
	await click(slot(["inv", 31]))
	await shot("carrying")
	await click(slot(["inv", 30]))
	check("inventory.merge", inv.count_at(30) == n and inv.id_at(31) == "")
	await click(slot(["inv", 30]), MOUSE_BUTTON_LEFT, true)
	check("inventory.shift_click", inv.id_at(30) == "" and where("wood") < Inventory.QUICK)
	var a: int = where("wood")
	var b: int = where("stone")
	await click(slot(["inv", a]))
	await click(slot(["inv", b]))
	check("inventory.swap", inv.id_at(a) == "stone" and inv.id_at(b) == "wood")
	await click(slot(["inv", b]))
	await tap(KEY_I)
	check("inventory.close_while_carrying", inv.to_dict() == all and app.hud.inventory_panel().carry.is_empty(), "nothing lost or doubled")


func _grid() -> void:
	var inv: Inventory = app.session.inventory
	await tap(KEY_I)
	# A stone axe, laid by hand: stone, stone / branch, fibre.
	for piece: Array in [["stone", 0], ["stone", 1], ["branch", 2], ["plant_fiber", 3]]:
		await click(slot(["inv", where(piece[0])]))
		await click(slot(["grid", piece[1]]))
	var before: Dictionary = inv.to_dict()
	await shot("grid_axe")
	check("grid.craft_button", await press("Craft", app.hud.inventory_panel().pages["Inventory"]))
	check("grid.stone_axe", inv.count("stone_axe") == 1 and inv.count("stone") == int(before["stone"]) - 2 and inv.count("branch") == int(before["branch"]) - 1)
	if where("stone_axe") >= Inventory.QUICK:
		await click(slot(["inv", where("stone_axe")]), MOUSE_BUTTON_LEFT, true)
	await tap(KEY_I)
	await in_hand("stone_axe")
	await seconds(0.8)
	check("hands.hold_the_axe", app.world.hands.tool == "stone_axe", app.world.hands.tool)
	await gather("wood", inv.count("wood") + 9)
	await shot("axe_in_hand")


func book(id: String, button: String) -> bool:
	if not app.hud.crafting_open:
		await tap(KEY_I)
	await press("Recipes")
	var search: LineEdit = app.hud.inventory_panel().pages["Recipes"].find_children("*", "LineEdit", true, false)[0]
	await click(search.get_global_rect().get_center())
	search.select_all()
	for letter: String in ItemDB.item_name(id):
		var ev: InputEventKey = InputEventKey.new()
		ev.unicode = letter.unicode_at(0)
		ev.pressed = true
		Input.parse_input_event(ev)
	await frames(3)
	await click(slot(["", id]))
	await frames(6) # the page finds its size
	return await press(button, app.hud.inventory_panel().pages["Recipes"])


func _bench() -> void:
	var inv: Inventory = app.session.inventory
	check("book.workbench", await book("workbench", "Craft") and inv.count("workbench") == 1)
	await shot("recipe_book")
	await tap(KEY_I)
	var site: Vector2i = _flat(3, 2)
	await walk_to(app.world.build.model_position(site) + Vector3(0, 0, 3.0), 0.5)
	check("bench.placed", await build("workbench", site), [site, app.session.buildings.keys(), app.hud.toast_log[-1], app.world.rig.fp_pos])
	await aim_cell(site, 0.5)
	await click()
	check("bench.opens_close_up", app.bench.visible and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
	await seconds(0.5)
	await shot("bench")
	await tap(KEY_ESCAPE)
	check("bench.esc_leaves", not app.bench.visible and app.state == Main.State.PLAYING)
	await tap(KEY_I)
	check("bench.opens_3x3", app.hud.crafting_open and app.hud.inventory_panel().pages["Inventory"].width() == 3)
	await tap(KEY_I)
	check("book.pegs", await book("peg", "5") and inv.count("peg") == 20, inv.count("peg"))
	await book("rope", "Craft")
	check("book.show_in_grid", await book("hand_saw", "Show in grid"))
	await shot("bench_grid")
	await press("Craft", app.hud.inventory_panel().pages["Inventory"])
	check("bench.hand_saw", inv.count("hand_saw") == 1)
	for id: String in ["crank", "crusher"]:
		await book(id, "Craft")
		check("book.%s" % id, inv.count(id) == 1, inv.to_dict())
	await tap(KEY_I)
	await seconds(1.0)
	check("stage.2_opens", Quests.tier(app.session) == 2, app.hud.toast_log[-1])


## A free, level strip of w x d cells near the player; its first corner.
func _flat(wide: int, deep: int) -> Vector2i:
	var w: WorldView = app.world
	var here: Vector2i = BuildManager.cell_of(w.rig.fp_pos)
	for r in 40:
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var c: Vector2i = here + Vector2i(dx, dz)
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var free: bool = true
				for i in wide:
					for k in deep:
						var at: Vector2i = c + Vector2i(i, k)
						free = free and w.gen.cell_height(at) == w.gen.cell_height(c) and String(w.build.check_place("shaft", at, 0)["reason"]).begins_with("You have no")
				if free:
					return c
	check("site.found", false)
	return here


## Saws boards by hand, builds a stair, a post and an upper floor, and walks up there.
func _upstairs() -> void:
	var w: WorldView = app.world
	var inv: Inventory = app.session.inventory
	await book("planks", "5")
	await book("planks", "5")
	check("bench.planks", inv.count("planks") >= 10, inv.count("planks"))
	for _i in 3:
		await book("stairs", "Craft")
	await book("post", "Craft")
	await book("floor", "Craft")
	check("book.stairs", inv.count("stairs") == 3 and inv.count("floor") == 1 and inv.count("post") == 1)
	await tap(KEY_I)
	var c: Vector2i = _flat(4, 1)
	var y: float = w.build.base_y(c)
	await walk_to(w.build.model_position(c) + Vector3(1.0, 0, 3.0), 0.4)
	for i in 3:
		await build("stairs", c + Vector2i(i, 0), 0)
	await build("post", c + Vector2i(3, 0), 1)
	check("build.stairs", app.session.structures.size() == 4, app.session.structures.keys())
	await tap(KEY_PAGEUP)
	await in_hand("floor")
	look_at(Vector3(c.x + 3.5, y + 2.5, c.y + 0.5))
	await frames(4)
	await shot("upper_floor_preview")
	await click()
	await tap(KEY_PAGEDOWN)
	w.interaction.cancel_build()
	check("build.upper_floor", app.session.structures.has(Vector3i(c.x + 3, c.y, BuildParts.SLOT_COUNT)), w.interaction.prompt)
	await walk_to(Vector3(c.x - 0.8, y, c.y + 0.5), 0.3)
	await shot("stairs")
	look_at(Vector3(c.x + 9.0, y + 1.6, c.y + 0.5))
	key(KEY_W, true)
	var end: int = Time.get_ticks_msec() + 6000
	while w.rig.fp_pos.x < c.x + 3.5 and Time.get_ticks_msec() < end:
		key(KEY_W, true)
		await frames(1)
	key(KEY_W, false)
	await seconds(0.4)
	check("stairs.walked_up", absf(w.rig.fp_pos.y - y - 2.5) < 0.1, "%.2f m above the ground" % (w.rig.fp_pos.y - y))
	await shot("upstairs")
	await tap(KEY_Z)
	check("build.undo_floor", inv.count("floor") == 1, app.hud.toast_log[-1])
	await seconds(1.0)
	check("floor.gone_player_falls", w.rig.fp_pos.y < y + 0.2, "%.2f" % (w.rig.fp_pos.y - y))


func _map() -> void:
	var map: WorldMap = app.map
	await tap(KEY_M)
	check("map.m_opens", map.visible and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
	await seconds(2.0)
	var spot: Vector2 = map.get_global_rect().get_center() + Vector2(260, -90)
	await click(spot, MOUSE_BUTTON_RIGHT)
	check("map.marker", app.session.markers.size() == 1)
	await click(spot)
	check("map.waypoint", app.session.waypoint == 0)
	var zoom: int = map.zoom
	await click(spot, MOUSE_BUTTON_WHEEL_DOWN)
	check("map.wheel_zooms", map.zoom == zoom + 1)
	await seconds(1.5)
	await shot("map")
	await tap(KEY_M)
	check("map.m_closes", not map.visible and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	await tap(KEY_M)
	await tap(KEY_ESCAPE)
	check("map.esc_closes", not map.visible and app.state == Main.State.PLAYING)
	await seconds(0.3)
	await shot("waypoint")
	await tap(KEY_N)
	check("overlay.n", app.world.views.overlay > 0)
	await tap(KEY_N)


func _worlds() -> void:
	await tap(KEY_F5)
	var had: Dictionary = app.session.inventory.to_dict()
	var parts: int = app.session.structures.size()
	expect_pause = true
	await tap(KEY_ESCAPE)
	await press("Quit to main menu")
	expect_pause = false
	await seconds(0.3)
	check("menu.worlds", app.state == Main.State.MENU and await press("Worlds"))
	await shot("worlds")
	check("worlds.play", await press("Play"))
	while app.state == Main.State.LOADING:
		await frames(1)
	await seconds(0.6)
	check("worlds.restored", app.session.world_name == "Founder world" and app.session.inventory.to_dict() == had and app.session.structures.size() == parts and app.session.waypoint == 0, had)
