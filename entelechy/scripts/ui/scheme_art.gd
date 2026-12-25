class_name SchemeArt
extends RefCounted
## Symbols of components with two or three pins, in cells of the drawing. The transform is set by whoever draws.


## Between (0, 0) and (6, 0).
static func two(on: CanvasItem, e: Dictionary, p: Dictionary, c: Color, w: float, live: ElCircuit, i: int) -> void:
	var l: Callable = func(a: float, b: float, x: float, y: float) -> void: on.draw_line(Vector2(a, b), Vector2(x, y), c, w)
	var ends: Callable = func(a: float, b: float) -> void:
		l.call(0.0, 0.0, a, 0.0)
		l.call(b, 0.0, 6.0, 0.0)
	match e["as"]:
		"r", "ntc", "ldr":
			ends.call(1.2, 4.8)
			on.draw_rect(Rect2(1.2, -0.7, 3.6, 1.4), c, false, w)
			if e["sign"] in ["variable", "thermistor"]:
				l.call(1.6, 1.3, 4.4, -1.3)
			if e["as"] == "ldr":
				for k in 2:
					l.call(2.0 + k, -2.0, 2.8 + k, -1.0)
		"c":
			ends.call(2.6, 3.4)
			l.call(2.6, -1.1, 2.6, 1.1)
			l.call(3.4, -1.1, 3.4, 1.1)
			if e.get("polar", false):
				l.call(1.6, -1.2, 1.6, -0.5)
				l.call(1.25, -0.85, 1.95, -0.85)
		"l":
			ends.call(1.0, 5.0)
			for k in 4:
				on.draw_arc(Vector2(1.5 + k, 0), 0.5, PI, TAU, 8, c, w)
		"d", "led", "pd":
			ends.call(2.0, 4.0)
			on.draw_colored_polygon(PackedVector2Array([Vector2(2, -1.0), Vector2(2, 1.0), Vector2(4, 0)]), _glow(e, p, c, live, i))
			l.call(4.0, -1.0, 4.0, 1.0)
			if e["sign"] == "zener":
				l.call(4.0, -1.0, 4.5, -1.2)
				l.call(4.0, 1.0, 3.5, 1.2)
			if e["as"] != "d":
				var out: float = 1.0 if e["as"] == "led" else -1.0
				for k in 2:
					l.call(2.6 + k, -1.3, 3.3 + k, -2.2)
					l.call(3.3 + k if out > 0.0 else 2.6 + k, -2.2 if out > 0.0 else -1.3, (3.0 if out > 0.0 else 3.0) + k, -2.1 if out > 0.0 else -1.4)
		_:
			_old(on, e, p, c, w, l, ends)


static func _glow(e: Dictionary, p: Dictionary, c: Color, live: ElCircuit, i: int) -> Color:
	if e["as"] != "led" or live == null or i < 0 or i >= live.seen.size() or live.seen[i]["v"] < 0.5:
		return c if e["as"] != "led" else Color(c, 0.35)
	return Color(c, 0.35).lerp(ElParts.COLOURS[clampi(int(p.get("set", 0)), 0, 2)][1], clampf(sqrt(live.seen[i]["a"] / 0.015), 0.0, 1.0))


static func _old(on: CanvasItem, e: Dictionary, p: Dictionary, c: Color, w: float, l: Callable, ends: Callable) -> void:
	match String(e["el"]["type"]):
		"battery":
			ends.call(2.6, 3.4)
			l.call(2.6, -1.2, 2.6, 1.2)
			on.draw_line(Vector2(3.4, -0.6), Vector2(3.4, 0.6), c, w * 2.2)
		"contact":
			ends.call(1.6, 4.4)
			var shut: bool = p.get("on", e["el"].get("rest", false)) or float(p.get("push", 0.0)) > 0.0
			l.call(1.6, 0.0, 4.4, 0.0 if shut else -1.2)
			on.draw_circle(Vector2(1.6, 0), 0.22, c)
			on.draw_circle(Vector2(4.4, 0), 0.22, c)
		"dc_motor":
			ends.call(1.6, 4.4)
			on.draw_arc(Vector2(3, 0), 1.4, 0.0, TAU, 20, c, w)
			for k: Array in [[2.4, 0.6, 2.4, -0.6], [2.4, -0.6, 3.0, 0.1], [3.0, 0.1, 3.6, -0.6], [3.6, -0.6, 3.6, 0.6]]:
				l.call(k[0], k[1], k[2], k[3])
		_:
			ends.call(1.6, 4.4)
			on.draw_arc(Vector2(3, 0), 1.4, 0.0, TAU, 20, c, w)
			l.call(2.0, -1.0, 4.0, 1.0)
			l.call(2.0, 1.0, 4.0, -1.0)


static func three(on: CanvasItem, e: Dictionary, c: Color, w: float) -> void:
	var l: Callable = func(a: float, b: float, x: float, y: float) -> void: on.draw_line(Vector2(a, b), Vector2(x, y), c, w)
	match e["as"]:
		"pot":
			l.call(0.0, 0.0, 1.2, 0.0)
			l.call(4.8, 0.0, 6.0, 0.0)
			on.draw_rect(Rect2(1.2, -0.7, 3.6, 1.4), c, false, w)
			l.call(3.0, 3.0, 3.0, 0.8)
			l.call(3.0, 0.8, 2.5, 1.5)
			l.call(3.0, 0.8, 3.5, 1.5)
		"reg", "module":
			var r: Rect2 = Rect2(1, -2, 6, 5) if e["as"] == "reg" else Rect2(1, -3, 6, 6)
			on.draw_rect(r, Color("232b2f"))
			on.draw_rect(r, c, false, w)
			l.call(0.0, 0.0, 1.0, 0.0)
			l.call(4.0, 3.0, 4.0, 4.0)
			if e["as"] == "reg":
				l.call(7.0, 0.0, 8.0, 0.0)
			else:
				l.call(4.0, -4.0, 4.0, -3.0)
				l.call(2.6, 1.4, 5.0, -0.4)
				on.draw_circle(Vector2(2.6, 1.4), 0.25, c)
				on.draw_circle(Vector2(5.4, 1.4), 0.25, c)
		"npn", "pnp":
			var n: bool = e["as"] == "npn"
			l.call(0.0, 0.0, 2.0, 0.0)
			on.draw_line(Vector2(2, -1.7), Vector2(2, 1.7), c, w * 2.0)
			l.call(2.0, -0.8, 4.0, -2.6)
			l.call(4.0, -2.6, 4.0, -4.0)
			l.call(2.0, 0.8, 4.0, 2.6)
			l.call(4.0, 2.6, 4.0, 4.0)
			_arrow(on, Vector2(2.4, 1.16) if not n else Vector2(3.8, 2.42), Vector2(-1, -0.9) if not n else Vector2(1, 0.9), c)
		"nmos", "pmos":
			l.call(0.0, 0.0, 1.8, 0.0)
			l.call(1.8, -1.6, 1.8, 1.6)
			on.draw_line(Vector2(2.4, -2.0), Vector2(2.4, 2.0), c, w * 2.0)
			l.call(2.4, -1.5, 4.0, -1.5)
			l.call(4.0, -1.5, 4.0, -4.0)
			l.call(2.4, 1.5, 4.0, 1.5)
			l.call(4.0, 1.5, 4.0, 4.0)
			_arrow(on, Vector2(3.7, 1.5) if e["as"] == "nmos" else Vector2(2.7, 1.5), Vector2(1 if e["as"] == "nmos" else -1, 0), c)
		"amp":
			on.draw_polyline(PackedVector2Array([Vector2(1, -2.2), Vector2(11, 1), Vector2(1, 4.2), Vector2(1, -2.2)]), c, w)
			l.call(0.0, 0.0, 1.0, 0.0)
			l.call(0.0, 2.0, 1.0, 2.0)
			l.call(11.0, 1.0, 12.0, 0.0)
			l.call(6.0, -3.0, 6.0, -0.6)
			l.call(6.0, 5.0, 6.0, 2.6)
			l.call(1.6, 0.0, 2.6, 0.0)
			l.call(1.6, 2.0, 2.6, 2.0)
			l.call(2.1, -0.5, 2.1, 0.5) # IN+ is the upper one


static func _arrow(on: CanvasItem, tip: Vector2, way: Vector2, c: Color) -> void:
	var d: Vector2 = way.normalized()
	on.draw_colored_polygon(PackedVector2Array([tip, tip - d * 1.0 + d.orthogonal() * 0.5, tip - d * 1.0 - d.orthogonal() * 0.5]), c)
