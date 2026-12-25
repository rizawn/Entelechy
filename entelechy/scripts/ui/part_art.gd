class_name PartArt
extends RefCounted
## Electronic components seen from above, for breadboards and circuit boards. One unit is the distance of two holes;
## everything is drawn from lines and simple shapes, so that a board stays sharp at every size and costs no pictures.

const BANDS: Array = [Color("161616"), Color("6b3f1d"), Color("c5281c"), Color("e0721a"), Color("e5c71d"), Color("3b8a37"), Color("2a56b0"), Color("8a4aa8"), Color("8b8b8b"), Color("f2f0ea")]
const LEAD: Color = Color("b9bcc0")
const BLACK: Color = Color("1c1d20")
const INK: Color = Color("dcd9d0")
## Strokes of a figure: from, to, in its own box of 1 by 2.
const STROKES: Dictionary = {"a": [Vector2(0.12, 0), Vector2(0.88, 0)], "b": [Vector2(1, 0.1), Vector2(1, 0.9)], "c": [Vector2(1, 1.1), Vector2(1, 1.9)], "d": [Vector2(0.12, 2), Vector2(0.88, 2)],
	"e": [Vector2(0, 1.1), Vector2(0, 1.9)], "f": [Vector2(0, 0.1), Vector2(0, 0.9)], "g": [Vector2(0.12, 1), Vector2(0.88, 1)]}

var ci: CanvasItem = null
var o: Vector2 = Vector2.ZERO
var u: float = 12.0
var font: Font = null


func _init(on: CanvasItem, origin: Vector2, unit: float) -> void:
	ci = on
	o = origin
	u = unit
	font = UiKit.theme().default_font if UiKit.theme().default_font != null else ThemeDB.fallback_font


func at(v: Vector2) -> Vector2:
	return o + v * u


func line(a: Vector2, b: Vector2, c: Color, w: float) -> void:
	ci.draw_line(at(a), at(b), c, maxf(w * u, 1.0), true)


func disc(c: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(at(c), r * u, col, true, -1.0, true)


func box(c: Vector2, size: Vector2, turn: float, col: Color) -> void:
	var p: PackedVector2Array = []
	for k: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		p.append(at(c + (k * size).rotated(turn)))
	ci.draw_colored_polygon(p, col)


## A box with a light upper edge and a dark lower one.
func body(c: Vector2, size: Vector2, turn: float, col: Color) -> void:
	box(c + Vector2(0.08, 0.1), size, turn, Color(0, 0, 0, 0.28))
	box(c, size, turn, col)
	box(c - Vector2(0, size.y * 0.36).rotated(turn), Vector2(size.x, size.y * 0.14), turn, col.lightened(0.16))


func text(c: Vector2, s: String, size: float, col: Color, turn: float = 0.0) -> void:
	var px: int = roundi(size * u)
	if px < 5 or s == "":
		return
	var w: Vector2 = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	ci.draw_set_transform(at(c), turn)
	ci.draw_string(font, Vector2(-w.x * 0.5, px * 0.36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)
	ci.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- one component

## legs: where its pins are; c and i: the running circuit and its place in it, or null.
func part(p: Dictionary, legs: PackedVector2Array, c: ElCircuit = null, i: int = -1) -> void:
	var e: Dictionary = ElParts.of(p["k"])
	if c != null and (i >= c.seen.size() or c.state.is_empty()):
		c = null
	if legs.size() == 2:
		_two(p, e, legs[0], legs[1], absf(c.seen[i]["a"]) if c != null else 0.0, float(c.seen[i]["v"]) if c != null else 0.0)
	elif legs.size() == 3:
		_three(p, e, legs)
	elif legs.size() > 3:
		_many(p, e, legs, c, i)
	if p.get("burnt", false):
		var m: Vector2 = Vector2.ZERO
		for v: Vector2 in legs:
			m += v / legs.size()
		disc(m, 0.75, Color(0.05, 0.04, 0.03, 0.75))
		line(m - Vector2(0.6, 0.6), m + Vector2(0.6, 0.6), UiKit.BAD, 0.16)
		line(m - Vector2(-0.6, 0.6), m + Vector2(-0.6, 0.6), UiKit.BAD, 0.16)


func _two(p: Dictionary, e: Dictionary, a: Vector2, b: Vector2, amps: float, volts: float) -> void:
	var m: Vector2 = (a + b) * 0.5
	var far: float = a.distance_to(b)
	var turn: float = (b - a).angle()
	var dir: Vector2 = (b - a).normalized()
	var fit: Callable = func(w: float) -> float: return minf(w, maxf(far - 0.5, 0.7))
	line(a, b, LEAD, 0.14)
	match e["as"]:
		"r":
			var kind: String = p["k"]
			if kind == "trimmer_resistor":
				body(m, Vector2(1.3, 1.3), turn, Color("2b63a8"))
				disc(m, 0.42, Color("d9d5c8"))
				line(m - Vector2(0.3, 0).rotated(0.8), m + Vector2(0.3, 0).rotated(0.8), BLACK, 0.12)
				return
			var w: float = fit.call(3.6 if kind == "power_resistor" else 2.3)
			body(m, Vector2(w, 1.1 if kind == "power_resistor" else 0.78), turn, Color("ece8dc") if kind == "power_resistor" else Color("3f78a8") if kind == "precision_resistor" else Color("cdae7c"))
			if kind == "power_resistor":
				text(m, ElParts.label(kind, p.get("set", 0)), 0.62, BLACK, upright(turn))
				return
			var n: float = float(e["sets"][clampi(int(p.get("set", 0)), 0, (e["sets"] as Array).size() - 1)])
			var ten: int = floori(log(n) / log(10.0) + 1e-9) - 1
			var lead_: int = roundi(n / pow(10.0, ten))
			var rings: Array = [BANDS[lead_ / 10 % 10], BANDS[lead_ % 10], BANDS[ten] if ten >= 0 else Color("c9a227"), Color("c9a227") if kind == "carbon_resistor" else Color("6b3f1d")]
			for k in 4:
				box(m + dir * w * (-0.33 + 0.2 * k + (0.06 if k == 3 else 0.0)), Vector2(0.2, 0.78), turn, rings[k])
		"ntc":
			disc(m, 0.62, Color("26282b"))
			text(m, "T", 0.7, INK)
		"ldr":
			disc(m, 0.75, Color("c9b98e"))
			for k in 3:
				line(m + Vector2(-0.45, -0.3 + 0.3 * k), m + Vector2(0.45, -0.3 + 0.3 * k), Color("8a3a22"), 0.1)
		"c":
			match p["k"]:
				"ceramic_capacitor":
					box(m, Vector2(fit.call(1.3), 0.5), turn, Color("d98a2b"))
				"film_capacitor":
					body(m, Vector2(fit.call(1.9), 0.95), turn, Color("a8382c"))
				_:
					var r: float = 1.5 if p["k"] == "reservoir_capacitor" else 0.85
					disc(m + Vector2(0.08, 0.1), r, Color(0, 0, 0, 0.3))
					disc(m, r, Color("20325c"))
					disc(m, r * 0.78, Color("a9adb3"))
					line(m - Vector2(r * 0.5, 0), m + Vector2(r * 0.5, 0), Color("7d8187"), 0.08)
					line(m - Vector2(0, r * 0.5), m + Vector2(0, r * 0.5), Color("7d8187"), 0.08)
					ci.draw_arc(at(m), r * 0.89 * u, turn - 0.6, turn + 0.6, 10, INK, r * 0.2 * u) # the minus side
					text(a - dir * 0.02 - Vector2(0, 0.75), "+", 0.8, INK)
			if p["k"] in ["film_capacitor"]:
				text(m, ElParts.label(p["k"], p.get("set", 0)), 0.45, INK, upright(turn))
		"l":
			var w: float = fit.call(3.0 if p["k"] == "power_inductor" else 1.9)
			body(m, Vector2(w, 1.0), turn, Color("3a3c40"))
			for k in 6:
				box(m + dir * w * (-0.38 + 0.152 * k), Vector2(0.16, 1.06), turn, Color("c0763a"))
		"d", "pd":
			var big: bool = p["k"] in ["power_diode", "rectifier_diode"]
			var w: float = fit.call(2.2 if big else 1.6)
			body(m, Vector2(w, 0.95 if big else 0.6), turn, Color("b9642e") if p["k"] in ["signal_diode", "zener_diode"] else Color(0.6, 0.75, 0.8) if e["as"] == "pd" else BLACK)
			box(m + dir * w * 0.32, Vector2(0.24, 0.95 if big else 0.6), turn, BLACK if p["k"] in ["signal_diode", "zener_diode"] else INK)
		"led":
			var hue: Color = ElParts.COLOURS[clampi(int(p.get("set", 0)), 0, 2)][1]
			var glow: float = clampf(sqrt(amps / 0.015), 0.0, 1.2) if volts > 0.5 else 0.0
			if glow > 0.03:
				for k in 4:
					disc(m, 0.9 + 0.55 * k, Color(hue, 0.16 * minf(glow, 1.0)))
			disc(m, 0.72, hue.darkened(0.45).lerp(hue.lightened(0.35), minf(glow, 1.0)))
			disc(m - Vector2(0.2, 0.22), 0.18, Color(1, 1, 1, 0.45))
			line(m + dir * 0.66 - Vector2(0, 0.42).rotated(turn), m + dir * 0.66 + Vector2(0, 0.42).rotated(turn), hue.darkened(0.6), 0.12) # flat at K
		_:
			_old(p, e, m, turn, amps, fit.call(2.6))


static func upright(turn: float) -> float:
	return turn if absf(turn) <= PI * 0.5 + 0.01 else turn - PI


## Components of Era III that stand on a breadboard too.
func _old(p: Dictionary, e: Dictionary, m: Vector2, turn: float, amps: float, w: float) -> void:
	match String(e["el"]["type"]):
		"battery":
			body(m, Vector2(w, 1.5), turn, Color("7a4b1e"))
			text(m, "+     -", 0.8, INK, turn)
		"dc_motor":
			disc(m, 1.25, Color("8d9298"))
			disc(m, 0.95, Color("5b6067"))
			var way: float = Time.get_ticks_msec() * 0.01 * float(p.get("speed", 0.0)) if absf(float(p.get("speed", 0.0))) > 0.02 else 0.4
			line(m - Vector2(0.8, 0).rotated(way), m + Vector2(0.8, 0).rotated(way), INK, 0.16)
		"contact":
			var on: bool = p.get("on", e["el"].get("rest", false)) or float(p.get("push", 0.0)) > 0.0
			body(m, Vector2(w, 1.3), turn, Color("45484d"))
			if String(e["el"].get("drive", "")) == "push":
				disc(m, 0.45, Color("b3372a") if not on else Color("e2604f"))
			else:
				box(m, Vector2(w * 0.55, 0.42), turn, BLACK)
				box(m + Vector2(w * (0.14 if on else -0.14), 0).rotated(turn), Vector2(w * 0.22, 0.5), turn, LEAD)
		_:
			var lit: bool = e["sign"] in ["lamp", "indicator"]
			if lit:
				var glow: float = clampf(amps / maxf(float(e["el"].get("w", 1.0)) / float(e["el"].get("v", 12.0)), 0.001), 0.0, 1.0)
				for k in 3:
					disc(m, 0.9 + 0.5 * k, Color(1.0, 0.8, 0.4, 0.2 * glow))
				disc(m, 0.75, Color("5a4a30").lerp(Color("ffe2a0"), glow))
			else:
				body(m, Vector2(w, 1.05), turn, Color("6d5a3f"))
				text(m, String(e["name"]).left(9), 0.42, INK, upright(turn))


func _three(p: Dictionary, e: Dictionary, legs: PackedVector2Array) -> void:
	var m: Vector2 = legs[1]
	for v: Vector2 in legs:
		disc(v, 0.16, LEAD)
	match e["as"]:
		"pot":
			body(m - Vector2(0, 0.7), Vector2(2.9, 2.2), 0.0, Color("2b63a8"))
			disc(m - Vector2(0, 0.7), 0.85, Color("d9d5c8"))
			var turn: float = -2.4 + 4.8 * ElParts.value(p["k"], p)
			line(m - Vector2(0, 0.7), m - Vector2(0, 0.7) + Vector2(0, -0.75).rotated(turn), BLACK, 0.16)
		"module":
			body(m - Vector2(0, 1.1), Vector2(3.4, 2.9), 0.0, Color("2b5ea0"))
			text(m - Vector2(0, 1.1), "RELAY", 0.62, INK)
			disc(m + Vector2(1.3, -2.1), 0.2, Color("ff5a3c") if p.get("in", false) else Color("4a1f18"))
		_:
			if p["k"] in ["voltage_regulator", "power_transistor", "power_mosfet"]:
				body(m - Vector2(0, 0.45), Vector2(3.0, 1.0), 0.0, BLACK)
				box(m - Vector2(0, 1.0), Vector2(3.0, 0.3), 0.0, Color("9ea2a8"))
			else:
				var r: PackedVector2Array = []
				for k in 13:
					r.append(at(m - Vector2(0, 0.1) + Vector2(1.15, 0).rotated(PI + PI * k / 12.0)))
				r.append(at(m + Vector2(1.0, 0.45)))
				r.append(at(m + Vector2(-1.0, 0.45)))
				ci.draw_colored_polygon(r, BLACK)
			text(m - Vector2(0, 0.35), {"npn": "NPN", "pnp": "PNP", "nmos": "N", "pmos": "P", "reg": ElParts.label(p["k"], p.get("set", 0))}.get(e["as"], ""), 0.55, INK)
	for k in 3:
		text(legs[k] + Vector2(0, 0.62), String(e["pins"][k]).left(3), 0.42, Color(0.1, 0.1, 0.1, 0.8))


func _many(p: Dictionary, e: Dictionary, legs: PackedVector2Array, c: ElCircuit, i: int) -> void:
	var r: Rect2 = Rect2(legs[0], Vector2.ZERO)
	for v: Vector2 in legs:
		r = r.expand(v)
	var m: Vector2 = r.get_center()
	for v: Vector2 in legs:
		var lies: bool = absf(v.y - m.y) > absf(v.x - m.x) or r.size.x > r.size.y
		line(v, Vector2(v.x, lerpf(v.y, m.y, 0.4)) if lies else Vector2(lerpf(v.x, m.x, 0.4), v.y), LEAD, 0.26)
	var tall: bool = r.size.y > r.size.x and absf(legs[0].x - legs[1].x) < 0.1 # turned round by a quarter on a circuit board
	var size: Vector2 = Vector2(r.size.x + 0.9, r.size.y - 0.7) if not tall else Vector2(r.size.x - 0.7, r.size.y + 0.9)
	var colour: Color = Color("2b5ea0") if e["as"] == "relay" else Color("a33a2c") if e["as"] == "dip" else Color("d8d3c5") if e["as"] == "trafo" else BLACK
	body(m, size, 0.0, colour)
	var first: Vector2 = (legs[0] - m) * 0.74
	match e["as"]:
		"dip":
			for k in 4:
				var x: Vector2 = (legs[k] + legs[7 - k]) * 0.5
				var on: bool = int(p.get("bits", 0)) >> k & 1 == 1
				var up: Vector2 = (legs[7 - k] - legs[k]).normalized()
				box(x, Vector2(0.5, 1.1), up.angle() + PI * 0.5, BLACK)
				box(x + up * (0.28 if on else -0.28), Vector2(0.44, 0.44), 0.0, INK)
			return
		"leds":
			if e["sign"] == "digit":
				var lit: Dictionary = {}
				for k in legs.size():
					if e["pins"][k] != "GND" and c != null and c.pin_volts(i, k) - c.pin_volts(i, 4) > 2.0:
						lit[e["pins"][k]] = true
				figure(m, 0.95, lit.keys())
			else:
				for k in 8:
					var pin: int = (e["pins"] as Array).find(str(k + 1))
					var on: bool = c != null and c.pin_volts(i, pin) - c.pin_volts(i, 4) > 2.0
					var spot: Vector2 = m + Vector2((k - 3.5) * size.x / 8.6, 0.0)
					if on:
						disc(spot, 0.5, Color(1, 0.3, 0.2, 0.3))
					disc(spot, 0.24, Color("ff5a3c") if on else Color("4a1f18"))
			return
		"trafo":
			for k in 5:
				line(m + Vector2(-0.5 + 0.25 * k, -size.y * 0.32), m + Vector2(-0.5 + 0.25 * k, size.y * 0.32), Color("b0672c"), 0.18)
	match p["k"]:
		"binary_display":
			var v: int = 0
			for k in 8:
				v |= int(c != null and c.level(i, "D%d" % k) == 1) << k
			var alive: bool = c != null and c.supply(i) >= Chips.LEAST
			for k in 2:
				figure(m + Vector2(-0.85 + 1.7 * k, 0), 0.8, String(Chips.DIGITS[v >> (4 - 4 * k) & 15]).split("") if alive else [])
			return
		"character_display":
			box(m, size * Vector2(0.92, 0.72), 0.0, Color("6f8f3a") if c != null and c.supply(i) >= Chips.LEAST else Color("3f4a2c"))
			var rows: PackedStringArray = String(c.texts.get(i, "") if c != null else "").split("\n")
			for k in mini(rows.size(), 2):
				ci.draw_string(font, at(m + Vector2(-size.x * 0.43, -0.1 + 0.75 * k)), rows[k], HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.88 * u, maxi(roundi(0.72 * u), 1), BLACK)
			return
		"pulse_button":
			disc(m, 0.55, Color("e2604f") if float(p.get("push", 0.0)) > 0.0 else Color("b3372a"))
			return
	var notch: Vector2 = m + (Vector2(signf(first.x) * size.x * 0.5, 0) if not tall else Vector2(0, signf(first.y) * size.y * 0.5))
	disc(notch, 0.24, colour.lightened(0.18))
	disc(m + first * Vector2(0.96, 0.62), 0.11, INK)
	text(m, short(p["k"]), 0.62 if size.x > 3.2 or tall else 0.5, INK, PI * 0.5 if tall else 0.0)
	if p["k"] in ["clock_module", "crystal_clock"]:
		text(m + Vector2(0, 0.62), ElParts.label(p["k"], p.get("set", 0)), 0.42, INK)


## What is printed on a housing.
static func short(kind: String) -> String:
	var n: String = ElParts.of(kind).get("name", kind)
	for cut: String in [" chip", "Converter", ", analog to digital", ", digital to analog", " 12 V", ", four ways", " distributor"]:
		n = n.replace(cut, "")
	return {"ic_adc": "A to D", "ic_dac": "D to A", "microcontroller": "E8-M", "operational_amplifier": "OP AMP", "ic_display_decoder": "7-SEG", "board_transformer": ""}.get(kind, n.to_upper().left(14))


## A seven-stroke figure in its middle, `half` its width. lit: the letters of its strokes.
func figure(m: Vector2, half: float, lit: Array) -> void:
	for k: String in STROKES:
		var on: bool = lit.has(k)
		line(m + (STROKES[k][0] - Vector2(0.5, 1.0)) * half * 1.1, m + (STROKES[k][1] - Vector2(0.5, 1.0)) * half * 1.1, Color("ff4a34") if on else Color(0.32, 0.13, 0.1), 0.2)
