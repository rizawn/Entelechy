extends SceneTree
## Plays the real game in a window through injected keys and mouse buttons: gathers from an
## empty inventory, builds and runs a line, saves, reloads and explores.
##   godot --path <game> -s res://tests/play_check.gd -- <shots dir>     exit 0 = every check passed
## Aiming turns the player's head directly (there is no pointer to move); everything else is input.

const SAVE: String = "user://play_check/world.json"
const LINE: PackedStringArray = ["crank", "shaft", "gears", "shaft", "crusher"]

var app: Main = null
var out: String = ""
var passed: int = 0
var failed: int = 0
var expect_pause: bool = false
var heard: Dictionary = {}


func _initialize() -> void:
	_run.call_deferred()


func check(name_: String, ok: bool, detail: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("PLAY %s %s  %s" % ["PASS" if ok else "FAIL", name_, str(detail)])


func frames(n: int) -> void:
	for _i in n:
		await process_frame
		if app.state == Main.State.PAUSED and not expect_pause:
			app.resume() # the window lost focus


func seconds(s: float) -> void:
	var end: int = Time.get_ticks_msec() + int(s * 1000.0)
	while Time.get_ticks_msec() < end:
		await frames(1)


func key(code: Key, down: bool) -> void:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)


func tap(code: Key) -> void:
	key(code, true)
	await frames(2)
	key(code, false)
	await frames(2)


func wheel(button: MouseButton, times: int) -> void:
	for _i in times:
		for down: bool in [true, false]:
			var ev: InputEventMouseButton = InputEventMouseButton.new()
			ev.button_index = button
			ev.pressed = down
			ev.position = root.size / 2.0
			Input.parse_input_event(ev)
		await frames(1)
	await seconds(0.7)


func mouse(button: MouseButton, down: bool, at: Vector2 = Vector2.INF, shift: bool = false) -> void:
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = down
	ev.shift_pressed = shift
	ev.position = root.size / 2.0 if at == Vector2.INF else root.get_final_transform() * at
	ev.global_position = ev.position
	Input.parse_input_event(ev)


func click(at: Vector2 = Vector2.INF, button: MouseButton = MOUSE_BUTTON_LEFT, shift: bool = false) -> void:
	mouse(button, true, at, shift)
	await frames(2)
	mouse(button, false, at, shift)
	await frames(3)


## Selects an item in the hotbar with its number key; brings it there first when it lies elsewhere.
func in_hand(id: String) -> void:
	if range(Inventory.QUICK).map(app.session.quick_id).find(id) < 0:
		app.world.interaction.select_build(id)
	await tap(KEY_1 + range(Inventory.QUICK).map(app.session.quick_id).find(id) as Key)
	if BuildingDB.is_placeable(id) and app.world.interaction.build_kind != id: # the key on a selected slot puts it away
		await tap(KEY_1 + app.world.interaction.selected as Key)


func build(kind: String, cell: Vector2i, rot: int = 0) -> bool:
	await in_hand(kind)
	look_at(Vector3(cell.x + 0.5, app.world.chunks.terrain_height(cell.x + 0.5, cell.y + 0.5), cell.y + 0.5))
	await frames(4)
	while app.world.interaction.build_rot != rot:
		await tap(KEY_R)
	await click()
	await seconds(0.3)
	app.world.interaction.cancel_build()
	return String(app.session.buildings.get(cell, {}).get("kind", "")) == kind


func shot(name_: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name_ + ".png"))


func look_at(p: Vector3) -> void:
	var d: Vector3 = (p - app.world.rig.camera.global_position).normalized()
	app.world.rig.yaw = atan2(-d.x, -d.z)
	app.world.rig.fp_pitch = asin(d.y)


## Walk with W towards p, sidestepping when something solid is in the way.
func walk_to(p: Vector3, near: float, sprint: bool = false) -> bool:
	var rig: CameraRig = app.world.rig
	var end: int = Time.get_ticks_msec() + 14000
	key(KEY_W, true)
	if sprint:
		key(KEY_SHIFT, true)
	var last: Vector3 = rig.fp_pos
	var side: Key = KEY_D
	while Vector2(rig.fp_pos.x - p.x, rig.fp_pos.z - p.z).length() > near and Time.get_ticks_msec() < end:
		look_at(p)
		key(KEY_W, true) # a window that loses focus lets go of every key
		await frames(6)
		if rig.fp_pos.distance_to(last) < 0.02:
			key(side, true)
			await seconds(0.45)
			key(side, false)
			side = KEY_A if side == KEY_D else KEY_D
		last = rig.fp_pos
	key(KEY_W, false)
	key(KEY_SHIFT, false)
	await frames(3)
	return Time.get_ticks_msec() < end


func nearest(item: String) -> String:
	var best: String = ""
	var dist: float = INF
	for c: Vector2i in app.world.chunks.chunks:
		var res: Dictionary = app.world.chunks.get_chunk(c).resources
		for id: String in res:
			var d: float = (res[id]["pos"] as Vector3).distance_to(app.world.rig.fp_pos)
			if (ItemDB.RESOURCES[res[id]["kind"]]["item"] == item or (ItemDB.RESOURCES[res[id]["kind"]]["extra"] as Dictionary).has(item)) and d < dist:
				best = id
				dist = d
	return best


func gather(item: String, want: int) -> void:
	var w: WorldView = app.world
	var inv: Inventory = app.session.inventory
	for _i in 24:
		if inv.count(item) >= want:
			break
		var id: String = nearest(item)
		var r: Dictionary = w.chunks.get_resource(id)
		await walk_to(r["pos"], 2.3)
		for h: float in [1.0, 0.5, 1.5, 0.2]:
			look_at((r["pos"] as Vector3) + Vector3.UP * h)
			await frames(3)
			if String(w.interaction.hover.get("id", "")) == id:
				break
		await shot("gather_%s" % item)
		var tries: int = 0
		while w.interaction.hover.get("type", "") == "resource" and tries < 8:
			tries += 1
			key(KEY_F, true)
			await seconds(0.18)
			if tries == 1:
				await shot("hit_%s" % item)
			key(KEY_F, false)
			await seconds(0.35)
	check("gather.%s" % item, inv.count(item) >= want, inv.count(item))


func aim_cell(cell: Vector2i, up: float = 0.6) -> void:
	look_at(app.world.build.model_position(cell) + Vector3.UP * up)
	await frames(4)


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "user://play_check"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	app = Main.new()
	root.add_child(app)
	app.save_path = SAVE
	SaveManager.delete_all(SAVE)
	app.show_menu()
	await seconds(0.5)
	await shot("menu")
	app.new_game(42, GameSession.MODE_SURVIVAL)
	while app.state == Main.State.LOADING:
		await frames(1)
	await seconds(0.8)
	var w: WorldView = app.world
	var rig: CameraRig = w.rig
	var inv: Inventory = app.session.inventory
	w.hands.impact.connect(func(a: String, _p: Vector3) -> void: heard[a] = int(heard.get(a, 0)) + 1)
	check("start.native_and_empty", app.native_ok() and inv.count("wood") == 0)
	await _movement(rig)
	await gather("wood", 24)
	await gather("stone", 14)
	await gather("ore", 7)
	check("contacts.heard", heard.has("tree") and heard.has("rock"), heard)
	await _inventory()
	check("craft.line", inv.count("crusher") == 1 and inv.count("shaft") == 2 and inv.count("gears") == 1)
	var cells: Array[Vector2i] = await _build_line()
	await _run_line(cells)
	await _pause_save_reload(cells)
	await _swim()
	await _explore()
	check("log.no_errors", AppLog.error_count() == 0, AppLog.error_count())
	print("PLAY RESULT %d passed, %d failed" % [passed, failed])
	app.quit_to_menu()
	SaveManager.delete_all(SAVE)
	quit(1 if failed > 0 else 0)


## Walks into the river with the keys, swims, dives, comes up and walks out on the far bank.
func _swim() -> void:
	var w: WorldView = app.world
	var rig: CameraRig = w.rig
	if not rig.first_person:
		await tap(KEY_V)
		await seconds(1.5)
	var deep: Vector3 = Vector3.INF
	for z in range(-300, 300, 4):
		for x in range(-300, 300, 4):
			if w.gen.height(x, z) < w.gen.water_level() - 2.5 and Vector3(x, 0, z).length() < deep.length():
				deep = Vector3(x, 0, z)
	var shore: Vector3 = deep
	while w.gen.height(shore.x, shore.z) < w.gen.water_level() + 0.3:
		shore.x -= 1.0
	rig.fp_pos = Vector3(shore.x, w.gen.height(shore.x, shore.z), shore.z) # the walk to the river is walked in founder_check
	while not w.chunks.is_ready_around(rig.fp_pos, 1):
		await frames(2)
	await walk_to(deep, 1.0)
	check("swim.floats", rig.swimming and not rig.is_under_water(), "eyes %.2f m over the water" % (rig.camera.global_position.y - w.gen.water_level()))
	look_at(rig.camera.global_position + Vector3(10, -0.6, 0))
	await shot("swim")
	key(KEY_CTRL, true)
	await seconds(1.2)
	check("swim.dives", rig.is_under_water(), "%.2f m" % (rig.camera.global_position.y - w.gen.water_level()))
	look_at(rig.camera.global_position + Vector3(10, -0.6, 4))
	await shot("dive")
	key(KEY_CTRL, false)
	key(KEY_SPACE, true)
	await seconds(2.0)
	key(KEY_SPACE, false)
	check("swim.comes_up", not rig.is_under_water())
	await walk_to(shore, 1.0)
	check("swim.walks_out", not rig.swimming and rig.fp_pos.y > w.gen.water_level(), "%.2f m" % (rig.fp_pos.y - w.gen.water_level()))


## The founder's request: the pointer is free while the inventory is open, and the stage goals
## open new machines.
func _inventory() -> void:
	var inv: Inventory = app.session.inventory
	check("cursor.captured_in_first_person", Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, Input.mouse_mode)
	check("stage.gears_locked", not Quests.unlocked(app.session, "gears") and Quests.tier(app.session) == 1, HudText.quest_text(app.session, app.world.sim))
	await tap(KEY_I)
	check("cursor.free_in_inventory", Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, Input.mouse_mode)
	var yaw: float = app.world.rig.yaw
	var move: InputEventMouseMotion = InputEventMouseMotion.new()
	move.relative = Vector2(120, 0)
	Input.parse_input_event(move)
	await frames(3)
	check("cursor.does_not_turn_head", app.world.rig.yaw == yaw)
	await shot("inventory")
	for kind: String in ["workbench", "crank", "shaft", "shaft", "crusher"]:
		app.hud.craft(kind)
	await seconds(0.8)
	check("stage.opens_gears", Quests.tier(app.session) == 2 and Quests.unlocked(app.session, "gears"), app.hud.toast_log[-1])
	app.hud.craft("gears")
	check("inventory.craft", inv.count("gears") == 1)
	await tap(KEY_J)
	await shot("journal")
	await tap(KEY_J)
	check("cursor.captured_again", not app.hud.crafting_open and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, Input.mouse_mode)


func _movement(rig: CameraRig) -> void:
	if not rig.first_person:
		await tap(KEY_V)
		await seconds(0.9)
	check("camera.first_person", rig.first_person and app.world.hands.visible)
	await shot("fp_idle")
	var from: Vector3 = rig.fp_pos
	key(KEY_W, true)
	await seconds(0.7)
	var walk: float = rig.speed
	await shot("fp_walk")
	key(KEY_SHIFT, true)
	await seconds(0.6)
	check("move.walk_and_sprint", rig.fp_pos.distance_to(from) > 2.0 and rig.speed > walk + 1.0, "%.1f then %.1f m/s" % [walk, rig.speed])
	await shot("fp_sprint")
	key(KEY_SHIFT, false)
	key(KEY_W, false)
	await seconds(0.3)
	var eye: float = rig.camera.global_position.y - rig.fp_pos.y
	key(KEY_CTRL, true)
	await seconds(0.5)
	var low: float = rig.camera.global_position.y - rig.fp_pos.y
	key(KEY_CTRL, false)
	await seconds(0.5)
	key(KEY_SPACE, true)
	await seconds(0.25)
	var high: float = rig.camera.global_position.y - rig.fp_pos.y
	key(KEY_SPACE, false)
	await seconds(0.7)
	check("move.crouch_and_jump", low < eye - 0.3 and high > eye + 0.2, "eye %.2f crouch %.2f jump %.2f" % [eye, low, high])


func _build_line() -> Array[Vector2i]:
	var w: WorldView = app.world
	var cells: Array[Vector2i] = []
	var here: Vector2i = BuildManager.cell_of(w.rig.fp_pos)
	for r in 40:
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var c: Vector2i = here + Vector2i(dx, dz)
				if maxi(absi(dx), absi(dz)) != r or not cells.is_empty():
					continue
				var free: bool = true
				for i in LINE.size():
					var at: Vector2i = c + Vector2i(i, 0)
					free = free and w.gen.cell_height(at) == w.gen.cell_height(c) and bool(w.build.check_place("shaft", at, 0)["ok"])
					for s: int in [1, 2, 3]:
						free = free and not w.chunks.blocks_cell(at + Vector2i(0, s))
				if free:
					for i in LINE.size():
						cells.append(c + Vector2i(i, 0))
	check("build.site", cells.size() == LINE.size(), cells)
	for i in LINE.size():
		await walk_to(w.build.model_position(cells[i]) + Vector3(0, 0, 2.6), 0.5)
		await in_hand(LINE[i])
		await aim_cell(cells[i], 0.0)
		while w.interaction.build_rot != 0:
			await tap(KEY_R)
		if i == 2:
			await shot("construction_preview")
		mouse(MOUSE_BUTTON_LEFT, true)
		await seconds(0.16)
		if i == 2:
			await shot("construction_hammer")
		mouse(MOUSE_BUTTON_LEFT, false)
		await seconds(0.5)
		w.interaction.cancel_build()
		check("build.%s" % LINE[i], String(app.session.buildings.get(cells[i], {}).get("kind", "")) == LINE[i], w.interaction.prompt)
	return cells


func _run_line(cells: Array[Vector2i]) -> void:
	var w: WorldView = app.world
	var ore: int = app.session.inventory.count("ore")
	await aim_cell(cells[4], 0.8)
	await tap(KEY_F)
	await seconds(0.3)
	await shot("feed")
	check("crusher.fed", app.session.inventory.count("ore") == ore - 1, app.hud.toast_log[-1])
	await walk_to(w.build.model_position(cells[0]) + Vector3(-0.4, 0, 1.4), 0.4)
	await aim_cell(cells[0], 0.6)
	key(KEY_F, true)
	await seconds(1.5)
	w.rig.fp_pitch = -0.75
	await seconds(0.3)
	var pivot: Node3D = w.build.nodes[cells[0]].find_child("Pivot_Main", true, false)
	var worst: float = 0.0
	for i in 40:
		await frames(2)
		var fist: Vector3 = (w.hands._hands[0]["root"] as Node3D).global_transform * Viewmodel.GRIP
		worst = maxf(worst, fist.distance_to(pivot.global_transform * BuildingDB.CRANK_GRIP))
		if i in [5, 25]:
			await shot("crank_%d" % i)
	check("crank.hand_follows", w.hands.reach > 0.99 and worst < 0.06, "worst %.3f m" % worst)
	check("crank.line_runs", w.sim.rpm_of(cells[4]) != 0.0, w.sim.rpm_of(cells[4]))
	check("sound.machines", w.sound._voices.size() == LINE.size(), w.sound._voices.size())
	var end: int = Time.get_ticks_msec() + 12000
	while int(app.session.crusher_entry(cells[4])["out"].get("crushed_ore", 0)) < 1 and Time.get_ticks_msec() < end:
		await frames(1)
	key(KEY_F, false)
	var free: int = Time.get_ticks_msec() + 25000 # inertia: an unloaded line runs down slowly
	while w.sim.rpm_of(cells[4]) != 0.0 and Time.get_ticks_msec() < free:
		await frames(1)
	await seconds(0.3)
	check("crank.stops", w.sim.rpm_of(cells[4]) == 0.0 and w.sound._voices.is_empty() and w.rig.work_spot == null)
	await walk_to(w.build.model_position(cells[4]) + Vector3(0, 0, 2.2), 0.5)
	await aim_cell(cells[4], 0.8)
	await shot("workshop")
	await tap(KEY_F)
	await seconds(0.4)
	check("crusher.collected", app.session.inventory.count("crushed_ore") >= 1, app.hud.toast_log[-1])


func _pause_save_reload(cells: Array[Vector2i]) -> void:
	expect_pause = true
	await tap(KEY_ESCAPE)
	var hand: Vector3 = (app.world.hands._hands[0]["root"] as Node3D).position
	var doing: String = app.world.hands.action
	key(KEY_F, true)
	await seconds(0.3)
	key(KEY_F, false)
	check("pause.hands_still", app.state == Main.State.PAUSED and hand == (app.world.hands._hands[0]["root"] as Node3D).position and app.world.hands.action == doing)
	await tap(KEY_ESCAPE)
	expect_pause = false
	await tap(KEY_F5)
	var at: Vector3 = app.world.rig.fp_pos
	var items: Dictionary = {}
	for id: String in ["wood", "stone", "ore", "crushed_ore"]:
		items[id] = app.session.inventory.count(id)
	app.quit_to_menu()
	await seconds(0.3)
	check("save.continue", app.continue_game())
	while app.state == Main.State.LOADING:
		await frames(1)
	await seconds(0.6)
	var same: bool = app.world.rig.fp_pos.distance_to(at) < 0.1 and app.session.buildings.size() == cells.size()
	for id: String in items:
		same = same and app.session.inventory.count(id) == items[id]
	check("save.restored", same, "%s, %d machines" % [items, app.session.buildings.size()])
	await shot("reloaded")


func _explore() -> void:
	var w: WorldView = app.world
	var home: Vector3 = w.rig.fp_pos
	if w.rig.first_person:
		await tap(KEY_V)
		await seconds(0.9)
	var loaded: int = w.chunks.chunks.size()
	await wheel(MOUSE_BUTTON_WHEEL_UP, 30)
	await shot("zoom_close")
	check("zoom.closest", w.rig.distance < 0.2, "%.2f m" % w.rig.distance)
	await wheel(MOUSE_BUTTON_WHEEL_DOWN, 42)
	await seconds(2.0)
	await shot("zoom_region")
	await wheel(MOUSE_BUTTON_WHEEL_DOWN, 24)
	check("zoom.farthest", w.rig.distance > 50000.0, "%.0f m" % w.rig.distance)
	await tap(KEY_HOME)
	await seconds(1.5)
	check("zoom.back_to_player", w.rig.distance < 40.0 and Vector2(w.rig.focus.x - home.x, w.rig.focus.z - home.z).length() < 1.0, "%.1f m" % w.rig.distance)
	await tap(KEY_V)
	await seconds(1.5)
	check("zoom.first_person_again", w.rig.first_person and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	await tap(KEY_V)
	await seconds(1.5)
	# A 12 km flight: chunks must keep up and memory must stay bounded.
	var most: int = 0
	var slowest: float = 0.0
	for i in 400:
		w.rig.focus += Vector3(30.0, 0, 6.0)
		var t: int = Time.get_ticks_usec()
		await frames(1)
		slowest = maxf(slowest, (Time.get_ticks_usec() - t) / 1000.0)
		most = maxi(most, w.chunks.chunks.size())
	await seconds(2.0)
	check("explore.bounded", most <= loaded * 2 and w.chunks.get_chunk(WorldGen.chunk_of(w.rig.focus)) != null, "%d chunks at most, slowest frame %.0f ms" % [most, slowest])
	await shot("explore_12km")
