class_name ScreenArt
extends Control
## What a screen draws and does not write: a bar, a curve, the columns of a list.

const COLOURS: Array = [Color("7fd08a"), Color("e6c26e"), Color("8fb8e8"), Color("ef9f86")]

var kind: String = "bar"
var lo: float = 0.0
var hi: float = 100.0
var rows: Array = [] # bar: one number;  plot: numbers;  trend: [[numbers], ...]


func _init(what: String) -> void:
	kind = what
	custom_minimum_size = Vector2(120.0, 22.0 if what == "bar" else 130.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func put(values: Array, from: float = 0.0, to: float = 0.0) -> void:
	rows = values
	lo = from
	hi = to
	queue_redraw()


func _draw() -> void:
	var all: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(all, UiKit.DIM, false, 1.0)
	if rows.is_empty():
		return
	match kind:
		"bar":
			draw_rect(Rect2(2.0, 2.0, (size.x - 4.0) * clampf((float(rows[0]) - lo) / maxf(hi - lo, 1.0), 0.0, 1.0), size.y - 4.0), COLOURS[0])
		"plot":
			var top: float = maxf(float(rows.max()), 1.0)
			var wide: float = size.x / rows.size()
			for k in rows.size():
				var h: float = (size.y - 18.0) * maxf(float(rows[k]), 0.0) / top
				draw_rect(Rect2(k * wide + 1.0, size.y - h, maxf(wide - 2.0, 1.0), h), COLOURS[2])
			draw_string(get_theme_default_font(), Vector2(6.0, 13.0), "up to %d" % int(top), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiKit.DIM)
		"trend":
			var some: Array = rows.filter(func(t: Array) -> bool: return t.size() > 1)
			if some.is_empty():
				return
			var low: float = some.map(func(t: Array) -> float: return t.min()).min()
			var high: float = maxf(some.map(func(t: Array) -> float: return t.max()).max(), low + 1.0)
			for k in rows.size():
				var line: PackedVector2Array = []
				for i in rows[k].size():
					line.append(Vector2(size.x * i / 119.0, size.y * (0.95 - 0.8 * (float(rows[k][i]) - low) / (high - low))))
				if line.size() > 1:
					draw_polyline(line, COLOURS[k % COLOURS.size()], 1.5)
			draw_string(get_theme_default_font(), Vector2(6.0, 13.0), "%d to %d" % [int(low), int(high)], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiKit.DIM)
