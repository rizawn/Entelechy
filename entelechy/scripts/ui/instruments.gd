class_name Instruments
extends VBoxContainer
## The lower strip of the electronics workbench: what stands on the bench as an instrument, one at a time. All of
## them hang on the same eight probes. They show what the circuit did, never what it should do.

const HUES: Array = [Color("ffd24a"), Color("59d3e8"), Color("ff8ad8"), Color("8fe06a"), Color("ffa05a"), Color("a8a4ff"), Color("f2f0ea"), Color("ff6f61")]
const TIMES: Array = [0.001, 0.002, 0.005, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1.0]
const RANGES: Array = [0.0, 0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0]
const NAMES: Dictionary = {"oscilloscope": "Oscilloscope", "logic_analyzer": "Logic analyzer", "digital_multimeter": "Multimeter", "frequency_counter": "Counter", "component_tester": "Tester"}

var page: BenchPage = null
var which: String = ""
var time: int = 4
var span: int = 0
var held: bool = false
var table: Array = []
var sides: Dictionary = {}

var _tabs: HBoxContainer = HBoxContainer.new()
var _knobs: HBoxContainer = HBoxContainer.new()
var _screen: Control = Control.new()
var _text: Label = UiKit.label("", 13)
var _frozen: Array[PackedFloat32Array] = []
var _ohms: String = ""


func _init(p: BenchPage) -> void:
	page = p
	add_theme_constant_override("separation", 3)
	add_child(_tabs)
	_tabs.add_theme_constant_override("separation", 4)
	_screen.custom_minimum_size.y = 132.0
	_screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen.clip_contents = true
	_screen.draw.connect(_plot)
	add_child(_screen)
	add_child(_text)
	_text.clip_text = true


func refresh() -> void:
	InventoryPanel.clear(_tabs)
	var own: Array = (page.b().get("tools", []) as Array).filter(func(id: String) -> bool: return NAMES.has(id))
	if not own.has(which):
		which = own[0] if not own.is_empty() else ""
	visible = which != ""
	if not visible:
		return
	for id: String in own:
		var t: Button = InventoryPanel.small_button(BenchSide.SHORT[id], func() -> void:
			which = id
			refresh())
		t.toggle_mode = true
		t.button_pressed = id == which
		_tabs.add_child(t)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.add_child(gap)
	match which:
		"oscilloscope":
			_knob("<", func() -> void: time = maxi(time - 1, 0), "Faster")
			_tabs.add_child(UiKit.label("%s a square" % ElParts.figure(TIMES[time], "s"), 13, UiKit.DIM))
			_knob(">", func() -> void: time = mini(time + 1, TIMES.size() - 1), "Slower")
			_knob("%s" % ("height: auto" if RANGES[span] == 0.0 else "%s a square" % ElParts.figure(RANGES[span], "V")), func() -> void: span = (span + 1) % RANGES.size(), "Volts of one square")
			_knob("Let go" if held else "Hold", _hold, "Keeps the picture")
		"logic_analyzer":
			_knob("<", func() -> void: time = maxi(time - 1, 0), "Faster")
			_tabs.add_child(UiKit.label("%s a square" % ElParts.figure(TIMES[time], "s"), 13, UiKit.DIM))
			_knob(">", func() -> void: time = mini(time + 1, TIMES.size() - 1), "Slower")
			_knob("Let go" if held else "Hold", _hold, "Keeps the picture")
		"digital_multimeter":
			_knob("Measure ohms", _measure, "Switches the board off for a moment and sends a little current from probe 1 to probe 2")
		"component_tester":
			_knob("Try all inputs", _try, "Puts every combination on the signal screws that lead in, and writes down what comes out")
	_screen.queue_redraw()


func _knob(text: String, does: Callable, tip: String) -> void:
	var k: Button = InventoryPanel.small_button(text, func() -> void:
		does.call()
		refresh())
	k.tooltip_text = tip
	_tabs.add_child(k)


func _hold() -> void:
	held = not held
	_frozen = page.house().traces.duplicate() if held and page.house() != null else ([] as Array[PackedFloat32Array])


## One line for each probe that is clipped on now; a held picture may be older than the probes.
func _lines() -> Array[PackedFloat32Array]:
	var all: Array[PackedFloat32Array] = _frozen if held else page.house().traces if page.house() != null else ([] as Array[PackedFloat32Array])
	return all.slice(0, page.order.size())


func show_now() -> void:
	if not visible:
		return
	_screen.queue_redraw()
	_text.text = _said()


# ---------------------------------------------------------------- numbers

## Mean, lowest and highest of the newest n samples.
static func sums(line: PackedFloat32Array, n: int) -> Vector3:
	var from: int = maxi(line.size() - n, 0)
	if line.is_empty():
		return Vector3.ZERO
	var out: Vector3 = Vector3(0, INF, -INF)
	for i in range(from, line.size()):
		out = Vector3(out.x + line[i] / (line.size() - from), minf(out.y, line[i]), maxf(out.z, line[i]))
	return out


## Swings in a second, 0 when it does not swing. Needs two rises through the middle.
static func hertz(line: PackedFloat32Array) -> float:
	var s: Vector3 = sums(line, line.size())
	if s.z - s.y < 0.02:
		return 0.0
	var up: float = lerpf(s.y, s.z, 0.6)
	var down: float = lerpf(s.y, s.z, 0.4)
	var low: bool = false
	var first: int = -1
	var last: int = 0
	var n: int = 0
	for i in line.size():
		if line[i] < down:
			low = true
		elif low and line[i] > up:
			low = false
			if first < 0:
				first = i
			else:
				n += 1
			last = i
	return n * ElHouse.SAMPLES / ElPorts.STEP / (last - first) if n > 0 else 0.0


func _said() -> String:
	var lines: Array[PackedFloat32Array] = _lines()
	if page.on_nodes().is_empty() and which != "component_tester":
		return "Clip a probe to the board: press 1 to 8 over a hole. The same key again takes it off."
	if page.house() == null or not page.alive():
		return "Nothing is switched on" if which != "digital_multimeter" or _ohms == "" else _ohms
	if lines.is_empty() and which != "component_tester":
		return "The probes have seen nothing yet"
	var out: PackedStringArray = []
	match which:
		"oscilloscope":
			for k in mini(lines.size(), 4):
				var s: Vector3 = sums(lines[k], ElHouse.SAMPLES * 4)
				out.append("%d: %.2f V, from %.2f to %.2f" % [page.order[k] + 1, s.x, s.y, s.z])
		"logic_analyzer":
			var x: int = 0
			for k in lines.size():
				x |= int(not lines[k].is_empty() and lines[k][-1] > page.half()) << k
			out.append("Probes %s to %s as one number: %s = %d = 0x%X" % [page.order[0] + 1, page.order[-1] + 1, String.num_int64(x, 2).pad_zeros(lines.size()), x, x])
		"digital_multimeter":
			var a: Vector3 = sums(lines[0], ElHouse.SAMPLES * 2)
			var b_: Vector3 = sums(lines[1], ElHouse.SAMPLES * 2) if lines.size() > 1 else Vector3.ZERO
			out.append("%.3f V from probe %d to %s" % [a.x - b_.x, page.order[0] + 1, "probe %d" % (page.order[1] + 1) if lines.size() > 1 else "minus"])
			if page.chosen >= 0 and page.chosen < page.house().c.seen.size():
				var s: Dictionary = page.house().c.seen[page.chosen]
				out.append("%s: %s, %s" % [ElParts.of(page.parts()[page.chosen]["k"])["name"], ElParts.figure(s["a"], "A"), ElParts.figure(s["w"], "W")])
			if _ohms != "":
				out.append(_ohms)
		"frequency_counter":
			for k in mini(lines.size(), 4):
				var f: float = hertz(lines[k])
				out.append("%d: %s" % [page.order[k] + 1, "%.2f Hz, once in %s" % [f, ElParts.figure(1.0 / f, "s")] if f > 0.0 else "does not swing"])
		"component_tester":
			return "How hard each part has to work. Over 100 % it burns out sooner or later."
	return "    ".join(out)


func _measure() -> void:
	var n: PackedInt32Array = page.on_nodes()
	if n.size() < 2:
		_ohms = "Two probes are needed"
		return
	var h: ElHouse = page.house()
	var r: float = ElProof.ohms(page.parts(), h.c.pins, page.net["count"], n[0], n[1])
	_ohms = "Nothing leads from probe %d to %d" % [page.order[0] + 1, page.order[1] + 1] if r == INF else "%s between them" % ElParts.figure(r, "Ω")


func _try() -> void:
	var bread: Dictionary = page.b().get("bread", {})
	table = []
	sides = ElProof.sides(bread) if not bread.is_empty() else {"in": [], "out": []}
	if not (sides["in"] as Array).is_empty() and not (sides["out"] as Array).is_empty() and (sides["in"] as Array).size() <= 6:
		table = ElProof.table(bread, sides["in"], sides["out"])


# ---------------------------------------------------------------- the screen

func _plot() -> void:
	var s: Vector2 = _screen.size
	_screen.draw_rect(Rect2(Vector2.ZERO, s), Color("0d1716"))
	var font: Font = get_theme_default_font()
	match which:
		"oscilloscope":
			_scope(s, font)
		"logic_analyzer":
			_levels(s, font)
		"digital_multimeter", "frequency_counter":
			var big: String = _said().get_slice("    ", 0)
			var tall: int = 30 if font.get_string_size(big, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x <= s.x - 40.0 else 16 # a reading is large, a sentence has to fit
			_screen.draw_multiline_string(font, Vector2(20, s.y * 0.5 if tall == 16 else s.y * 0.58), big, HORIZONTAL_ALIGNMENT_LEFT, s.x - 40.0, tall, 3, Color("9fe6b0"))
		"component_tester":
			_strain(s, font)


func _grid(s: Vector2) -> void:
	for i in range(1, 10):
		_screen.draw_line(Vector2(s.x * i / 10.0, 0), Vector2(s.x * i / 10.0, s.y), Color(0.3, 0.45, 0.4, 0.3))


## First sample to draw: the newest rise of the first line, so that a repeating picture stands still.
static func begin(line: PackedFloat32Array, n: int) -> int:
	var last: int = line.size() - n
	if last <= 0:
		return 0
	var m: Vector3 = sums(line, n * 2)
	var mid: float = (m.y + m.z) * 0.5
	if m.z - m.y > 0.02:
		for i in range(last, maxi(last - n, 1), -1):
			if line[i] >= mid and line[i - 1] < mid:
				return i
	return last


func _scope(s: Vector2, font: Font) -> void:
	_grid(s)
	for i in range(1, 8):
		_screen.draw_line(Vector2(0, s.y * i / 8.0), Vector2(s.x, s.y * i / 8.0), Color(0.3, 0.45, 0.4, 0.3))
	var lines: Array[PackedFloat32Array] = _lines()
	if lines.is_empty() or lines[0].is_empty():
		return
	var n: int = maxi(int(TIMES[time] * 10.0 * ElHouse.SAMPLES / ElPorts.STEP), 4)
	var from: int = begin(lines[0], n)
	var low: float = 0.0
	var high: float = 0.1
	for k in mini(lines.size(), 4):
		var m: Vector3 = sums(lines[k], n * 2)
		low = minf(low, m.y)
		high = maxf(high, m.z)
	var each: float = RANGES[span]
	if each == 0.0:
		for r: float in RANGES.slice(1) + [20.0, 50.0]:
			each = r
			if (high - low) <= r * 7.0:
				break
	var zero: float = s.y * (1.0 - (0.5 + roundf(-low / each)) / 8.0) if RANGES[span] == 0.0 else s.y * 0.5
	_screen.draw_line(Vector2(0, zero), Vector2(s.x, zero), Color(0.5, 0.7, 0.6, 0.7))
	for k in mini(lines.size(), 4):
		var line: PackedVector2Array = []
		var by: int = maxi(n / 700, 1)
		for i in range(0, n, by):
			if from + i < lines[k].size():
				line.append(Vector2(s.x * i / n, zero - lines[k][from + i] / each * s.y / 8.0))
		if line.size() > 1:
			_screen.draw_polyline(line, HUES[page.order[k]], 2.0, true)
	_screen.draw_string(font, Vector2(6, 15), "%s a square" % ElParts.figure(each, "V"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiKit.DIM)


func _levels(s: Vector2, font: Font) -> void:
	_grid(s)
	var lines: Array[PackedFloat32Array] = _lines()
	var n: int = maxi(int(TIMES[time] * 10.0 * ElHouse.SAMPLES / ElPorts.STEP), 4)
	for k in lines.size():
		var top: float = s.y * k / lines.size() + 3.0
		var tall: float = s.y / lines.size() - 6.0
		var from: int = maxi(lines[k].size() - n, 0)
		var line: PackedVector2Array = []
		var was: bool = false
		var by: int = maxi(n / 900, 1)
		for i in range(0, mini(n, lines[k].size()), by):
			var on: bool = lines[k][from + i] > page.half()
			var x: float = s.x * i / n
			if i > 0 and on != was:
				line.append(Vector2(x, top + (0.0 if was else tall)))
			if i == 0 or on != was or i + by >= mini(n, lines[k].size()):
				line.append(Vector2(x, top + (0.0 if on else tall)))
			was = on
		if line.size() > 1:
			_screen.draw_polyline(line, HUES[page.order[k]], 2.0)
		_screen.draw_string(font, Vector2(4, top + tall * 0.5 + 5.0), str(page.order[k] + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, HUES[page.order[k]])


func _strain(s: Vector2, font: Font) -> void:
	if not table.is_empty():
		_table(s, font)
		return
	var h: ElHouse = page.house()
	if h == null or not page.alive():
		return
	var all: Array = []
	for i in mini(h.c.seen.size(), h.c.parts.size()):
		all.append([h.c.strain(i), i])
	all.sort_custom(func(a: Array, b_: Array) -> bool: return a[0] > b_[0])
	for k in mini(all.size(), 12):
		var at: Vector2 = Vector2(10 + (k / 6) * s.x * 0.5, 6 + (k % 6) * (s.y - 8.0) / 6.0)
		var share: float = all[k][0]
		_screen.draw_rect(Rect2(at + Vector2(210, 3), Vector2(minf(share, 1.2) * 150.0, 12)), UiKit.BAD if share > 1.0 else UiKit.WARN if share > 0.7 else UiKit.GOOD)
		_screen.draw_string(font, at + Vector2(0, 14), "%s %d" % [ElParts.of(h.c.parts[all[k][1]]["k"])["name"], int(all[k][1]) + 1], HORIZONTAL_ALIGNMENT_LEFT, 200, 13, UiKit.TEXT)
		_screen.draw_string(font, at + Vector2(400, 14), "%d %%" % roundi(share * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.TEXT)


func _table(s: Vector2, font: Font) -> void:
	var rows: int = maxi(int(s.y / 15.0) - 1, 1)
	var wide: float = 16.0 * ((sides["in"] as Array).size() + (sides["out"] as Array).size()) + 34.0
	for x in ceili(float(table.size()) / rows):
		var at: float = 12.0 + x * wide
		for k in (sides["in"] as Array).size():
			_screen.draw_string(font, Vector2(at + 16 * k, 13), str(sides["in"][k]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiKit.ACCENT)
		for k in (sides["out"] as Array).size():
			_screen.draw_string(font, Vector2(at + 16 * ((sides["in"] as Array).size() + k) + 10, 13), str(sides["out"][k]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("59d3e8"))
		for r in rows:
			var i: int = x * rows + r
			if i >= table.size():
				break
			for k in (sides["in"] as Array).size():
				_screen.draw_string(font, Vector2(at + 16 * k, 28 + 15 * r), str(int(table[i][0]) >> k & 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.DIM)
			for k in (table[i][1] as Array).size():
				var v: int = table[i][1][k]
				_screen.draw_string(font, Vector2(at + 16 * ((sides["in"] as Array).size() + k) + 10, 28 + 15 * r), "?" if v < 0 else str(v), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.BAD if v < 0 else UiKit.TEXT)
