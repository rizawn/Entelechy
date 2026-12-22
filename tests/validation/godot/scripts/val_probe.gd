extends Node3D
## Validation probe (VAL-A). Prints machine-readable PROBE lines and quits
## with exit code 0 only when every check passes.

var _body: RigidBody3D
var _start_y: float = 10.0
var _frames: int = 0
var _failures: int = 0
var _lines: PackedStringArray = PackedStringArray()
var _done: bool = false


func _emit(line: String) -> void:
	# stderr is unbuffered, stdout is block-buffered when piped (MCP loses it).
	printerr(line)
	_lines.append(line)


func _check(check_name: String, ok: bool, detail: String) -> void:
	_emit("PROBE %s %s | %s" % ["PASS" if ok else "FAIL", check_name, detail])
	if not ok:
		_failures += 1


func _ready() -> void:
	# --- Renderer: setting vs. what is actually running -------------------
	var method_setting: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method"))
	var method_actual: String = RenderingServer.get_current_rendering_method()
	var driver_actual: String = RenderingServer.get_current_rendering_driver_name()
	_emit("PROBE INFO engine=%s adapter=%s" % [Engine.get_version_info().get("string", "?"), RenderingServer.get_video_adapter_name()])
	_check("renderer_setting", method_setting == "forward_plus", method_setting)
	_check("renderer_actual_forward_plus", method_actual == "forward_plus", "%s driver=%s" % [method_actual, driver_actual])

	# --- Physics: setting + Jolt-only settings + real simulation ----------
	var engine_setting: String = str(ProjectSettings.get_setting("physics/3d/physics_engine"))
	_check("physics_setting", engine_setting == "Jolt Physics", engine_setting)
	_check("jolt_settings_registered", ProjectSettings.has_setting("physics/jolt_physics_3d/simulation/velocity_steps"), "physics/jolt_physics_3d/simulation/velocity_steps")

	_body = RigidBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	_body.add_child(shape)
	add_child(_body)
	_body.global_position = Vector3(0.0, _start_y, 0.0)

	# --- Input: action from project.godot driven by a real key event ------
	_check("input_action_defined", InputMap.has_action("val_act"), "val_act")
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_SPACE
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	_check("input_action_pressed", Input.is_action_pressed("val_act"), "KEY_SPACE -> val_act")
	var ev_up := InputEventKey.new()
	ev_up.physical_keycode = KEY_SPACE
	ev_up.pressed = false
	Input.parse_input_event(ev_up)
	Input.flush_buffered_events()
	_check("input_action_released", not Input.is_action_pressed("val_act"), "release")


func _physics_process(_delta: float) -> void:
	if _done:
		return
	_frames += 1
	if _frames < 30:
		return
	_done = true
	var fell: float = _start_y - _body.global_position.y
	_check("jolt_body_falls", fell > 0.5, "fell=%.3f m in %d physics frames" % [fell, _frames])
	_emit("PROBE RESULT failures=%d" % _failures)
	var f: FileAccess = FileAccess.open("res://probe_result.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(_lines) + "\n")
		f.close()
	# Keep the process alive briefly so the MCP can poll the output.
	await get_tree().create_timer(4.0).timeout
	get_tree().quit(0 if _failures == 0 else 1)
