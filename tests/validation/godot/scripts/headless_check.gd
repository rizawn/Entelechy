extends SceneTree
## Headless fallback check (GUT is not installed). Run with:
##   Godot_console.exe --headless --path <this dir> -s res://scripts/headless_check.gd
## Exit code 0 only if all checks pass.

var _failures: int = 0
var _frames: int = 0
var _body: RigidBody3D
var _root3d: Node3D


func _check(check_name: String, ok: bool, detail: String) -> void:
	print("HEADLESS %s %s | %s" % ["PASS" if ok else "FAIL", check_name, detail])
	if not ok:
		_failures += 1


func _initialize() -> void:
	# Headless reports the configured renderer; it does not prove Forward+ runs.
	var ds: String = DisplayServer.get_name()
	_check("display_server_is_headless", ds == "headless", "display_server=%s configured_method=%s" % [ds, RenderingServer.get_current_rendering_method()])
	_check("physics_setting", str(ProjectSettings.get_setting("physics/3d/physics_engine")) == "Jolt Physics", str(ProjectSettings.get_setting("physics/3d/physics_engine")))
	_check("jolt_settings_registered", ProjectSettings.has_setting("physics/jolt_physics_3d/simulation/velocity_steps"), "velocity_steps")
	_check("input_action_defined", InputMap.has_action("val_act"), "val_act")
	_root3d = Node3D.new()
	_body = RigidBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	_body.add_child(shape)
	_root3d.add_child(_body)
	_body.position = Vector3(0.0, 10.0, 0.0)
	root.add_child(_root3d)


func _physics_process(_delta: float) -> bool:
	_frames += 1
	if _frames < 30:
		return false
	var fell: float = 10.0 - _body.global_position.y
	_check("jolt_body_falls_headless", fell > 0.5, "fell=%.3f m after %d physics frames" % [fell, _frames])
	print("HEADLESS RESULT failures=%d" % _failures)
	quit(0 if _failures == 0 else 1)
	return true
