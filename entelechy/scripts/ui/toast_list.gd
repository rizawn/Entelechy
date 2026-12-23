class_name ToastList
extends VBoxContainer
## Short messages in the top right corner; each disappears by itself.

const SECONDS: float = 3.2
const MAX_COUNT: int = 5
const MAX_W: float = 380.0

var _times: Array[float] = []
var _clock: float = 0.0
var _w: float = MAX_W


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 4)


func push(text: String, level: int) -> void:
	var last: Label = get_child(-1) as Label if get_child_count() > 0 else null
	if last != null and last.get_meta("text") == text: # the same again: count instead of stacking
		last.set_meta("times", int(last.get_meta("times")) + 1)
		last.text = "%s  x%d" % [text, last.get_meta("times")]
		_times[-1] = _clock + SECONDS
		_fit(last)
		return
	var color: Color = UiKit.GOOD if level == 1 else (UiKit.BAD if level == 2 else UiKit.TEXT)
	var l: Label = UiKit.label(text, 16, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.size_flags_horizontal = Control.SIZE_SHRINK_END
	l.add_theme_stylebox_override("normal", UiKit.box(UiKit.SHADE, Color(0, 0, 0, 0), 3, 6))
	l.set_meta("text", text)
	l.set_meta("times", 1)
	add_child(l)
	_times.append(_clock + SECONDS)
	while get_child_count() > MAX_COUNT:
		_drop_first()
	_fit(l)


func _process(delta: float) -> void:
	_clock += delta
	while not _times.is_empty() and _times[0] <= _clock:
		_drop_first()


func _drop_first() -> void:
	var old: Node = get_child(0)
	remove_child(old)
	old.queue_free()
	_times.pop_front()


func _fit(l: Label) -> void:
	var font: Font = l.get_theme_font("font")
	var w: float = font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 16.0
	if w > _w:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.custom_minimum_size = Vector2(_w, 0)
		l.size_flags_horizontal = Control.SIZE_FILL
	else:
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.custom_minimum_size = Vector2.ZERO
		l.size_flags_horizontal = Control.SIZE_SHRINK_END


## Hides the oldest messages that would run below `limit`, and all of them when there is no
## room beside the open panels (Hud.toast_log still has them).
func arrange(right: float, w: float, top: float, limit: float) -> void:
	_w = w
	var kids: Array[Node] = get_children()
	for l: Node in kids:
		_fit(l as Label)
	var bottom: float = top
	var keep_from: int = kids.size()
	for i in range(kids.size() - 1, -1, -1):
		var h: float = (kids[i] as Control).get_combined_minimum_size().y + 4.0
		if bottom + h > limit or _w < 120.0:
			break
		bottom += h
		keep_from = i
	for i in kids.size():
		(kids[i] as Control).visible = i >= keep_from
	size = Vector2.ZERO
	var m: Vector2 = get_combined_minimum_size()
	size = Vector2(minf(maxf(m.x, 1.0), maxf(_w, 1.0)), m.y if keep_from < kids.size() else 0.0)
	position = Vector2(right - size.x, top)


func shown_rect() -> Rect2:
	var out: Rect2 = Rect2()
	for t: Node in get_children():
		var c: Control = t as Control
		if c.is_visible_in_tree():
			out = c.get_global_rect() if not out.has_area() else out.merge(c.get_global_rect())
	return out
