class_name LoadingScreen
extends Control
## Full-screen loading overlay with a real progress bar and a fade in/out.

var _bar: ProgressBar = null
var _text: Label = null
var _tween: Tween = null


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiKit.theme()
	var bg: ColorRect = ColorRect.new()
	bg.color = UiKit.BG.darkened(0.3)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var gear: MenuArt = MenuArt.make(MenuArt.Kind.GEAR, Vector2(420, 420))
	gear.speed = 0.5
	gear.modulate.a = 0.5
	gear.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	gear.offset_left = -300.0
	gear.offset_top = -300.0
	add_child(gear)
	var parts: Array = UiKit.centered_panel(480)
	var root: Control = parts[0]
	var vb: VBoxContainer = parts[1]
	add_child(root)
	vb.add_child(MenuArt.make(MenuArt.Kind.NAME, Vector2(MenuArt.name_width("ENTELECHY", 58.0), 58), "ENTELECHY"))
	vb.add_child(UiKit.title("Loading world"))
	_text = UiKit.label("", 14, UiKit.DIM)
	vb.add_child(_text)
	_bar = ProgressBar.new()
	_bar.min_value = 0.0
	_bar.max_value = 1.0
	_bar.step = 0.001
	_bar.show_percentage = true
	_bar.custom_minimum_size = Vector2(380, 22)
	vb.add_child(_bar)
	visible = false
	modulate.a = 0.0


func set_progress(p: float, text: String) -> void:
	_bar.value = clampf(p, 0.0, 1.0)
	_text.text = text


func fade_to(alpha: float, seconds: float) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if alpha > 0.0:
		visible = true
	if seconds <= 0.0 or DisplayServer.get_name() == "headless":
		modulate.a = alpha
		visible = alpha > 0.0
		return
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", alpha, seconds)
	if alpha <= 0.0:
		_tween.tween_callback(func() -> void: visible = false)
