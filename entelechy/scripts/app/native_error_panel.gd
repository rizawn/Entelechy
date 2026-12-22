class_name NativeErrorPanel
extends Control
## Blocking technical error shown when the native mechanics module cannot be used.
## Deliberately plain (default theme): it must work even when other UI resources fail.

signal closed

var title_label: Label = Label.new()
var body_label: Label = Label.new()
var detail_label: Label = Label.new()


func _init() -> void:
	name = "NativeErrorPanel"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	title_label.text = "Mechanics module unavailable"
	title_label.add_theme_font_size_override("font_size", 22)
	box.add_child(title_label)
	for l: Label in [body_label, detail_label]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(l)
	var ok: Button = Button.new()
	ok.text = "OK"
	ok.pressed.connect(func() -> void:
		visible = false
		closed.emit())
	box.add_child(ok)
	visible = false


func show_problem(problem: String) -> void:
	body_label.text = "Entelechy needs its native mechanics module (MechanicalBridge) to run machines. " \
		+ "Engineering gameplay is disabled and no substitute simulation is used.\n\n" + problem
	detail_label.text = "Check that bin/mechanical_bridge.dll and mechanical_bridge.gdextension sit next to the game, " \
		+ "then restart. Diagnostics were written to the log:\n" + ProjectSettings.globalize_path(AppLog.log_path)
	visible = true
