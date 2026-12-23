class_name PauseMenu
extends Control
## In-game pause menu. Emits intents only; Main performs them.

signal resume_pressed
signal save_pressed
signal settings_pressed
signal quit_to_menu_pressed
signal exit_pressed

const QUIT_TEXT: String = "Quit to main menu"
const EXIT_TEXT: String = "Exit game"
const ARMED_TEXT: String = "Unsaved! Click again to confirm"

var controls: ControlsPanel = null
var _status: Label = null
var _quit: Button = null
var _exit: Button = null
var _dirty: bool = false
var _armed: String = ""


func _init() -> void:
	var parts: Array = UiKit.centered_panel(320)
	var root: Control = parts[0]
	var vb: VBoxContainer = parts[1]
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiKit.theme()
	add_child(root)
	UiKit.dim_background(self, 0.55)
	vb.add_child(UiKit.label("Paused", 28, UiKit.ACCENT))
	var resume: Button = UiKit.button("Resume")
	resume.pressed.connect(func() -> void: resume_pressed.emit())
	vb.add_child(resume)
	var save: Button = UiKit.button("Save game")
	save.pressed.connect(func() -> void: save_pressed.emit())
	vb.add_child(save)
	var settings: Button = UiKit.button("Settings")
	settings.pressed.connect(func() -> void: settings_pressed.emit())
	vb.add_child(settings)
	var controls_btn: Button = UiKit.button("Controls")
	controls_btn.pressed.connect(open_controls)
	vb.add_child(controls_btn)
	_quit = UiKit.button(QUIT_TEXT)
	_quit.pressed.connect(func() -> void: _confirm("quit", quit_to_menu_pressed))
	vb.add_child(_quit)
	_exit = UiKit.button(EXIT_TEXT)
	_exit.pressed.connect(func() -> void: _confirm("exit", exit_pressed))
	vb.add_child(_exit)
	_status = UiKit.label("", 14, UiKit.DIM)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD
	vb.add_child(_status)
	var ver: Label = UiKit.label(UiKit.version_text(), 12, UiKit.TEXT_OFF)
	vb.add_child(ver)
	controls = ControlsPanel.new()
	add_child(controls)
	controls.closed.connect(func() -> void: controls_btn.grab_focus())
	visibility_changed.connect(func() -> void:
		if visible and resume.is_inside_tree():
			resume.grab_focus()
		elif not visible:
			controls.close())


## Called every time the menu opens.
func open(dirty: bool) -> void:
	_dirty = dirty
	_disarm()
	_status.text = "Unsaved changes" if dirty else "All changes are saved"
	_status.add_theme_color_override("font_color", UiKit.ACCENT if dirty else UiKit.DIM)
	visible = true


## After a successful save there is nothing left to lose, so a pending
## "Unsaved! Click again to confirm" button text must not survive.
func set_status(text: String, good: bool) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", UiKit.GOOD if good else UiKit.BAD)
	if good:
		_dirty = false
		_disarm()


func open_controls() -> void:
	controls.open()


func status_text() -> String:
	return _status.text


## The real Quit button (tests press it to go through the confirm logic).
func quit_button() -> Button:
	return _quit


func quit_text() -> String:
	return _quit.text


func exit_text() -> String:
	return _exit.text


func _disarm() -> void:
	_armed = ""
	_quit.text = QUIT_TEXT
	_exit.text = EXIT_TEXT


func exit_armed() -> bool:
	return visible and _armed == "exit"


func arm_exit() -> void:
	_confirm("exit", exit_pressed)


func _confirm(which: String, sig: Signal) -> void:
	if _dirty and _armed != which:
		_disarm()
		_armed = which
		var btn: Button = _quit if which == "quit" else _exit
		btn.text = ARMED_TEXT
		return
	sig.emit()
