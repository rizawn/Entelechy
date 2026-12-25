class_name TraceCanvas
extends Control
## The last seconds of the signals of a drawing, one line for each: height is the voltage between nothing and supply.

const KEEP: int = 500 # samples
const ROWS: int = 16

var names: PackedStringArray = []
var volts: float = 10.0
var step: float = 0.005 # s between samples

var _of: Array[PackedFloat32Array] = []
var _next: int = 0
var _full: bool = false


func _init() -> void:
	clip_contents = true
	custom_minimum_size.y = 170.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func begin(all: PackedStringArray, v: float) -> void:
	names = all.slice(0, ROWS)
	volts = v
	_of.clear()
	for n: String in names:
		var a: PackedFloat32Array = []
		a.resize(KEEP)
		_of.append(a)
	_next = 0
	_full = false
	queue_redraw()


func take(b: SheetBench) -> void:
	for i in names.size():
		_of[i][_next] = b.at(names[i])
	_next = (_next + 1) % KEEP
	_full = _full or _next == 0


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.PANEL_LO)
	if names.is_empty():
		return
	var font: Font = get_theme_default_font()
	var high: float = (size.y - 14.0) / names.size()
	var text: int = clampi(int(high * 0.7), 8, 13)
	var from: float = 118.0
	var many: int = KEEP if _full else _next
	for i in names.size():
		var base: float = 14.0 + high * (i + 1) - high * 0.14
		draw_string(font, Vector2(6, base - high * 0.16), names[i], HORIZONTAL_ALIGNMENT_LEFT, from - 12.0, text, UiKit.DIM)
		draw_line(Vector2(from, base + 1), Vector2(size.x, base + 1), Color(UiKit.EDGE, 0.5))
		if many < 2:
			continue
		var line: PackedVector2Array = []
		for k in many:
			var v: float = _of[i][(_next - many + k + KEEP) % KEEP]
			line.append(Vector2(lerpf(from, size.x, float(KEEP - many + k) / KEEP), base - clampf(v / volts, -0.1, 1.1) * high * 0.72))
		draw_polyline(line, UiKit.ACCENT, 1.4)
	draw_string(font, Vector2(size.x - 90, 12), "%.1f s wide" % (KEEP * step), HORIZONTAL_ALIGNMENT_RIGHT, 84, 11, UiKit.TEXT_OFF)
