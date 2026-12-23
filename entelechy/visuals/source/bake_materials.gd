extends SceneTree
## Writes visuals/materials/ent_*.tres from material_library.gd.
##   godot --headless --path . -s res://visuals/source/bake_materials.gd [-- name ...]

func _initialize() -> void:
	var lib: GDScript = load("res://visuals/material_library.gd")
	for n: String in (OS.get_cmdline_user_args() if not OS.get_cmdline_user_args().is_empty() else lib.NAMES):
		var err: Error = ResourceSaver.save(lib.build(n), "res://visuals/materials/%s.tres" % n)
		print(n, " ", error_string(err))
	quit()
