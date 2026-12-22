class_name InspectorGraph
extends Control
## Last 12 seconds of the inspected machine: speed and delivered torque, each on its own scale.

const H: float = 64.0

var sim: MechSim = null


func _init() -> void:
	custom_minimum_size = Vector2(0, H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.35))
	if sim == null or sim.history.is_empty():
		return
	var top: Vector2 = Vector2(1.0, 1.0)
	for s: Vector2 in sim.history:
		top = top.max(s.abs())
	var font: Font = get_theme_default_font()
	draw_string(font, Vector2(5, 12), "speed, max %.0f rpm" % top.x, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiKit.ACCENT)
	draw_string(font, Vector2(0, 12), "torque, max %.0f N·m" % top.y, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 5.0, 11, UiKit.GOOD)
	if sim.history.size() < 2:
		return
	var a: PackedVector2Array = []
	var b: PackedVector2Array = []
	for i in sim.history.size():
		var x: float = size.x * i / (MechSim.HISTORY - 1.0)
		a.append(Vector2(x, size.y - 3.0 - absf(sim.history[i].x) / top.x * (size.y - 22.0)))
		b.append(Vector2(x, size.y - 3.0 - absf(sim.history[i].y) / top.y * (size.y - 22.0)))
	draw_polyline(a, UiKit.ACCENT, 1.5)
	draw_polyline(b, UiKit.GOOD, 1.5)
