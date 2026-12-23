extends Node
## Helpers for tests/smoke_run.gd: pointer stand-in (camera rays), wall-clock waits,
## focus-loss guard, layout overlap check, screenshots and the JSON report.

const ROW: PackedStringArray = ["crank", "shaft", "gears", "shaft", "crusher"]
const ITEMS: PackedStringArray = ["wood", "stone", "ore", "crushed_ore", "crank", "shaft", "gears", "load", "crusher"]

var shots_dir: String = "user://smoke"
var report_path: String = ""
var app: Main = null
var checks: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var notes: PackedStringArray = []
var facts: Dictionary = {}
var auto_resumes: int = 0
var row_cells: Array[Vector2i] = []

var _expect_paused: bool = false
var _aim_on: bool = false
var _aim_center: bool = false
var _aim_point: Vector3 = Vector3.ZERO
var _drive_cell: Variant = null


func _esc() -> void:
	for pressed: bool in [true, false]:
		var ev: InputEventKey = InputEventKey.new()
		ev.keycode = KEY_ESCAPE
		ev.physical_keycode = KEY_ESCAPE
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await _frames(3)


func _find_row() -> Array[Vector2i]:
	var w: WorldView = app.world
	var c0: Vector2i = BuildManager.cell_of(w.rig.focus)
	for strict: bool in [true, false]:
		for r in 16:
			for dz in range(-r, r + 1):
				for dx in range(-r, r + 1):
					if maxi(absi(dx), absi(dz)) != r:
						continue
					var s: Vector2i = c0 + Vector2i(dx, dz)
					if _row_ok(s, strict):
						var out: Array[Vector2i] = []
						for i in ROW.size():
							out.append(s + Vector2i(i, 0))
						return out
	return []


func _row_ok(s: Vector2i, strict: bool) -> bool:
	var w: WorldView = app.world
	var h: float = w.chunks.gen.cell_height(s)
	for i in ROW.size():
		var c: Vector2i = s + Vector2i(i, 0)
		if not bool(w.build.check_place(ROW[i], c, 0)["ok"]) or absf(w.chunks.gen.cell_height(c) - h) > 0.001:
			return false
		if strict:
			for dz: int in [-2, -1, 1, 2]:
				if w.chunks.blocks_cell(c + Vector2i(0, dz)):
					return false
	return true


func _craft_button(kind: String) -> Button:
	var idx: int = Array(ItemDB.placeables()).filter(func(k: String) -> bool: return Quests.unlocked(app.session, k)).find(kind)
	var btns: Array[Button] = []
	for n: Node in app.hud.inventory_panel().find_children("*", "Button", true, false):
		if (n as Button).text == "Craft" and not n.is_queued_for_deletion():
			btns.append(n as Button)
	return btns[idx] if idx >= 0 and idx < btns.size() else null


func _aim(point: Vector3) -> void:
	_aim_point = point
	_aim_on = true
	_apply_aim()


func _apply_aim() -> void:
	if app.world == null:
		return
	if _aim_center:
		var r: Dictionary = app.world.rig.pick_ray(Vector2.ZERO) # first person: screen centre
		app.world.interaction.pick(r["origin"], r["dir"])
	elif _aim_on:
		var o: Vector3 = app.world.rig.camera.global_position
		app.world.interaction.pick(o, (_aim_point - o).normalized())


## Aim the engineering camera ray at a machine; true when the pick lands on that cell.
func _aim_building(cell: Vector2i) -> bool:
	var w: WorldView = app.world
	for hgt: float in [1.1, 0.8, 0.5, 0.25]:
		_aim(w.build.model_position(cell) + Vector3(0, hgt, 0))
		if String(w.interaction.hover.get("type", "")) == "building" and w.interaction.hover.get("cell") == cell:
			return true
	return false


func _pivot_angles() -> Dictionary:
	var out: Dictionary = {}
	for cell: Vector2i in row_cells:
		if app.world.build.nodes.has(cell):
			for p: Node in app.world.build.nodes[cell].find_children("Pivot_*", "Node3D", true, false):
				out["%s/%s" % [str(cell), p.name]] = (p as Node3D).rotation.x
	return out


func _state_digest() -> Dictionary:
	var s: GameSession = app.session
	var inv: Dictionary = {}
	for id: String in ITEMS:
		inv[id] = s.inventory.count(id)
	var b: Dictionary = {}
	for cell: Vector2i in s.buildings:
		b[str(cell)] = "%s/%d" % [s.buildings[cell]["kind"], int(s.buildings[cell]["rot"])]
	var cr: Dictionary = {}
	for cell: Vector2i in s.crushers:
		cr[str(cell)] = "hopper %d output %d" % [int(s.crushers[cell]["in"].get("ore", 0)), int(s.crushers[cell]["out"].get("crushed_ore", 0))]
	return {"seed": s.world_seed, "mode": s.mode, "inventory": inv, "buildings": b, "crushers": cr}


func _crushing_pct(txt: String) -> int:
	var re: RegEx = RegEx.create_from_string("Current piece: (\\d+)%")
	var m: RegExMatch = re.search(txt)
	return int(m.get_string(1)) if m != null else -1


func _layout_check(name_: String) -> void:
	var rects: Dictionary = app.hud.layout_rects()
	var view: Rect2 = Rect2(Vector2.ZERO, app.hud.view_size()).grow(0.5)
	var bad: PackedStringArray = []
	var keys: Array = rects.keys()
	for i in keys.size():
		var a: Rect2 = rects[keys[i]]
		if not view.encloses(a):
			bad.append("%s outside view" % keys[i])
		for j in range(i + 1, keys.size()):
			var b: Rect2 = rects[keys[j]]
			if a.intersects(b) and a.intersection(b).get_area() > 1.0:
				bad.append("%s overlaps %s" % [keys[i], keys[j]])
	var detail: String = "window %s view %s panels %s%s" % [str(get_window().size), str(app.hud.view_size()), ",".join(PackedStringArray(keys)),
		" (debug hidden: no room)" if app.hud.debug_suppressed else ""]
	check(name_, bad.is_empty() and rects.has("status") and rects.has("bottom"), detail + ("" if bad.is_empty() else " | " + "; ".join(bad)))


func _seconds(sec: float) -> void:
	var t_end: int = Time.get_ticks_msec() + int(sec * 1000.0)
	while Time.get_ticks_msec() < t_end:
		await _frames(1)


func _wait_switch() -> void:
	var guard: int = 0
	while app.world.rig.is_switching() and guard < 2000:
		await _frames(1)
		guard += 1
	await _frames(5)


## Waits n frames. Re-aims every frame (the pointer stand-in) and undoes an unexpected
## auto-pause from a window focus loss so an unattended run does not stall.
func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame
		if app.state == Main.State.PAUSED and not _expect_paused:
			app.resume()
			auto_resumes += 1
			if _drive_cell != null:
				var keep: Vector3 = _aim_point
				var keep_on: bool = _aim_on
				_aim_building(_drive_cell)
				app.world.interaction.primary_press()
				_aim_point = keep
				_aim_on = keep_on
		if app.state == Main.State.PLAYING:
			_apply_aim()


func _shot(name_: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = shots_dir.path_join(name_ + ".png")
	var err: Error = img.save_png(path)
	var seen: Dictionary = {}
	for y in 90:
		for x in 160:
			var c: Color = img.get_pixel(int((x + 0.5) * img.get_width() / 160.0), int((y + 0.5) * img.get_height() / 90.0))
			seen[(c.r8 >> 4) << 8 | (c.g8 >> 4) << 4 | (c.b8 >> 4)] = true
	shots.append({"name": name_, "path": ProjectSettings.globalize_path(path), "size": [img.get_width(), img.get_height()], "distinct_samples": seen.size()})
	check("shot.%s" % name_, err == OK and seen.size() >= 8, "%dx%d, %d distinct samples" % [img.get_width(), img.get_height(), seen.size()])


func check(name_: String, ok: bool, detail: String) -> void:
	checks.append({"name": name_, "ok": ok, "detail": detail})
	print("SMOKE CHECK %s %s  %s" % ["PASS" if ok else "FAIL", name_, detail])


func _finish(precondition_failed: bool) -> void:
	var failed: Array = checks.filter(func(c: Dictionary) -> bool: return not bool(c["ok"]))
	var code: int = 2 if precondition_failed else (1 if failed.size() > 0 else 0)
	var report: Dictionary = {"result": "PASS" if code == 0 else "FAIL", "exit_code": code,
		"passed": checks.size() - failed.size(), "total": checks.size(), "auto_resumes": auto_resumes,
		"godot": Engine.get_version_info()["string"], "facts": facts, "notes": notes, "shots": shots, "checks": checks}
	var f: FileAccess = FileAccess.open(report_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
	print("SMOKE: report ", ProjectSettings.globalize_path(report_path))
	print("SMOKE RESULT %s %d/%d (auto-resumes after focus loss: %d)" % [report["result"], checks.size() - failed.size(), checks.size(), auto_resumes])
	get_tree().quit(code)
