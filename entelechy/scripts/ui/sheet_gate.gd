class_name SheetGate
extends RefCounted
## Symbols of single gates in a box of 6 by 4 steps: inputs on the left, output at (6, 2). The transform is set by
## whoever draws.


static func draw(on: CanvasItem, kind: String, c: Color, w: float) -> void:
	var l: Callable = func(a: float, b: float, x: float, y: float) -> void: on.draw_line(Vector2(a, b), Vector2(x, y), c, w)
	var fill: Color = Color("222a2c")
	var bubble: bool = kind in ["g:not", "g:schmitt", "g:nand", "g:nor", "g:xnor"]
	var end: float = 4.6 if bubble else 5.2
	match kind:
		"g:not", "g:schmitt", "g:tri":
			var body: PackedVector2Array = [Vector2(1.2, 0.4), Vector2(end, 2.0), Vector2(1.2, 3.6)]
			on.draw_colored_polygon(body, fill)
			on.draw_polyline(body + PackedVector2Array([body[0]]), c, w)
			if kind == "g:tri":
				l.call(0.0, 1.0, 1.2, 1.0)
				l.call(0.0, 3.0, 0.0, 3.8) # the enable goes in from below
				l.call(0.0, 3.8, 2.4, 3.8)
				l.call(2.4, 3.8, 2.4, 3.1)
			else:
				l.call(0.0, 2.0, 1.2, 2.0)
			if kind == "g:schmitt":
				on.draw_polyline(PackedVector2Array([Vector2(1.6, 2.4), Vector2(2.4, 2.4), Vector2(2.4, 1.6), Vector2(3.1, 1.6)]), c, w * 0.8)
				l.call(2.0, 2.4, 2.0, 1.6)
				l.call(2.0, 1.6, 2.4, 1.6)
		"g:and", "g:nand":
			var body: PackedVector2Array = [Vector2(1.2, 0.2), Vector2(end - 1.8, 0.2)]
			for k in 9:
				var t: float = -PI * 0.5 + PI * k / 8.0
				body.append(Vector2(end - 1.8 + 1.8 * cos(t), 2.0 + 1.8 * sin(t)))
			body.append(Vector2(1.2, 3.8))
			on.draw_colored_polygon(body, fill)
			on.draw_polyline(body + PackedVector2Array([body[0]]), c, w)
			l.call(0.0, 1.0, 1.2, 1.0)
			l.call(0.0, 3.0, 1.2, 3.0)
		_:
			var body: PackedVector2Array = []
			for k in 7: # the hollow back, then over the nose
				var t: float = k / 6.0
				body.append(Vector2(1.0 + 2.6 * t * (1.0 - t), 3.8 - 3.6 * t))
			for k in range(1, 8):
				var t: float = k / 7.0
				body.append(Vector2(1.0 + (end - 1.0) * (1.0 - pow(1.0 - t, 1.6)), 0.2 + 1.8 * t * t))
			for k in range(1, 7):
				var t: float = 1.0 - k / 7.0
				body.append(Vector2(1.0 + (end - 1.0) * (1.0 - pow(1.0 - t, 1.6)), 3.8 - 1.8 * t * t))
			on.draw_colored_polygon(body, fill)
			on.draw_polyline(body + PackedVector2Array([body[0]]), c, w)
			l.call(0.0, 1.0, 1.4, 1.0)
			l.call(0.0, 3.0, 1.4, 3.0)
			if kind in ["g:xor", "g:xnor"]:
				var back: PackedVector2Array = []
				for k in 7:
					var t: float = k / 6.0
					back.append(Vector2(0.4 + 2.6 * t * (1.0 - t), 3.8 - 3.6 * t))
				on.draw_polyline(back, c, w)
	if bubble:
		on.draw_circle(Vector2(end + 0.35, 2.0), 0.35, fill)
		on.draw_arc(Vector2(end + 0.35, 2.0), 0.35, 0.0, TAU, 12, c, w)
	l.call(end + (0.7 if bubble else 0.0), 2.0, 6.0, 2.0)
