class_name TestPage
extends DeskPage
## Trying a drawing: by hand, with a switch or a voltage at every input and its signals over time, and against its
## tests. A drawing that keeps the rules and passes all of its tests can be closed as a revision: what boards are
## made of. Everything here is paper: no part is used up.

const RATES: Array = [0.0, 1.0, 2.0, 5.0, 10.0, 20.0]
const SPEEDS: Array = [1.0, 0.2, 0.05]

var id: String = ""
var canvas: SheetCanvas = SheetCanvas.new()
var trace: TraceCanvas = TraceCanvas.new()
var bench: SheetBench = null
var found: Dictionary = {} # of SheetDesigns.examine
var chosen: int = -1 # test that is open

var _mark: String = "" # of the drawing `found` belongs to
var _todo: Array = [] # tests that still have to run
var _flat: Dictionary = {}
var _speed: int = 0
var _clock: Array = ["", 0] # port, which of RATES
var _down: Dictionary = {} # port -> seconds a pulse still lasts
var _phase: float = 0.0
var _live: Dictionary = {} # port -> its label
var _put: Dictionary = {} # port -> [volts or -1 for nothing]
var _name: LineEdit = null
var _text: LineEdit = null
var _pan: bool = false


func _init(s: GameSession) -> void:
	super(s, 330.0, 300.0)
	canvas.gui_input.connect(_on_canvas)
	canvas.resized.connect(canvas.fit)
	middle.add_child(canvas)
	middle.add_child(trace)
	_name = DeskPage.field("Name of the test", 48, func(t: String) -> void: _set_test("n", Designs.clean(t)))
	_text = DeskPage.field("What it asks", 1200, func(t: String) -> void: _set_test("x", t.strip_edges()))


func d() -> Dictionary:
	return session.designs.get(id, {}) if session.designs.get(id, {}).get("kind", "") == "sheet" else {}


func open(design: String) -> void:
	if design != id:
		found = {}
		chosen = -1
		_clock = ["", 0]
		_put = {}
	id = design
	_todo = []
	start()
	if not d().is_empty():
		canvas.show_sheet(d()["sheet"], true)
	refresh()


## A fresh board of the drawing, with the inputs as they were set.
func start() -> void:
	bench = null
	canvas.trial(null)
	if d().is_empty() or SheetRules.hard(SheetRules.of(d()["sheet"], id)) > 0:
		trace.begin([], 10.0)
		return
	bench = SheetBench.new(d()["sheet"])
	if bench.why != "":
		bench = null
		return
	var names: PackedStringArray = []
	for q: Dictionary in bench.flat["ports"]:
		names.append(q["n"])
		if q["d"] == "in":
			_apply(q["n"])
	trace.begin(names, bench.volts)
	canvas.trial(bench)


func _apply(port: String) -> void:
	var v: float = _put.get(port, 0.0)
	bench.put(port, maxf(v, 0.0), SheetBench.STRONG if v >= 0.0 else SheetBench.FREE)


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not _todo.is_empty():
		_next_test()
		return
	if bench == null:
		return
	var until: int = Time.get_ticks_usec() + 7000
	var left_: float = minf(get_process_delta_time(), 0.05) * float(SPEEDS[_speed])
	while left_ > 0.0 and Time.get_ticks_usec() < until:
		_step(trace.step)
		left_ -= trace.step
	canvas.queue_redraw()
	trace.queue_redraw()
	for port: String in _live:
		var l: int = bench.level(port)
		(_live[port] as Label).text = "%5.2f V" % bench.at(port)
		(_live[port] as Label).add_theme_color_override("font_color", UiKit.GOOD if l == 1 else UiKit.DIM if l == 0 else UiKit.WARN)


func _step(dt: float) -> void:
	if _clock[1] > 0 and _put.has(_clock[0]):
		var was: bool = _phase < 0.5
		_phase = fmod(_phase + dt * float(RATES[_clock[1]]), 1.0)
		if was != (_phase < 0.5):
			_put[_clock[0]] = bench.volts if _phase < 0.5 else 0.0
			_apply(_clock[0])
	for port: String in _down.keys():
		_down[port] -= dt
		if _down[port] <= 0.0:
			_down.erase(port)
			_put[port] = 0.0
			_apply(port)
	bench.run(dt)
	trace.take(bench)


## Sets an input of the trial: volts, or -1 for nothing at all.
func put(port: String, v: float) -> void:
	_put[port] = v
	if bench != null:
		_apply(port)
	worked.emit("switch")
	refresh()


func pulse(port: String) -> void:
	_put[port] = 10.0
	_down[port] = 0.05
	if bench != null:
		_apply(port)
	worked.emit("switch")


# ---------------------------------------------------------------- the tests

## Runs all of them, one in each picture, so that the game goes on.
func examine() -> void:
	found = {"rules": SheetRules.of(d()["sheet"], id), "tests": [], "ok": false}
	_mark = _now()
	if SheetRules.hard(found["rules"]) == 0:
		_flat = SheetFlat.of(d()["sheet"])
		_todo = (d()["tests"] as Array).duplicate()
	refresh()


func _now() -> String:
	return SheetFlat.mark(d()["sheet"]) + JSON.stringify(d()["tests"])


func _next_test() -> void:
	var t: Dictionary = _todo.pop_front()
	found["tests"].append({"n": t["n"]}.merged(SheetBench.check(d()["sheet"], t, _flat)))
	if _todo.is_empty():
		found["ok"] = (found["tests"] as Array).all(func(x: Dictionary) -> bool: return x["ok"])
		worked.emit("craft" if found["ok"] else "operate")
	refresh()


## Whether what was found still belongs to the drawing as it is.
func fresh_result() -> bool:
	return not found.is_empty() and _todo.is_empty() and _mark == _now()


func close_revision() -> void:
	var n: int = SheetDesigns.freeze(session, id, found) if fresh_result() else 0
	note = "Revision %d is closed: modules and boards can be made of it, and nothing changes it any more." % n if n > 0 else "Run the tests first" if not fresh_result() else "It cannot be closed: something fails, or %d revisions are in use" % SheetDesigns.REVS
	if n > 0:
		worked.emit("craft")
	refresh()


func add_test(kind: String = "steps") -> void:
	if (d()["tests"] as Array).size() >= 32:
		note = "32 tests are the most"
	else:
		d()["tests"].append({"n": "Test %d" % ((d()["tests"] as Array).size() + 1), "t": kind, "x": "", "v": 10.0})
		chosen = (d()["tests"] as Array).size() - 1
		session.dirty = true
	refresh()


## What the trial shows now becomes a test: its inputs, and what every output is.
func test_of_now() -> void:
	if bench == null:
		return
	var words: PackedStringArray = []
	var asks: PackedStringArray = []
	for q: Dictionary in bench.flat["ports"]:
		if q["d"] == "in":
			var v: float = _put.get(q["n"], 0.0)
			words.append("%s=%s" % [q["n"], "~" if v < 0.0 else "1" if v >= bench.volts else "0" if v == 0.0 else "%.2fV" % v])
		else:
			asks.append("%s?%s" % [q["n"], ["x", "0", "1"][bench.level(q["n"]) + 1]])
	add_test()
	_set_test("x", " ".join(words) + " wait=0.2 " + " ".join(asks))


func _set_test(k: String, v: Variant) -> void:
	if chosen >= 0 and chosen < (d()["tests"] as Array).size():
		d()["tests"][chosen][k] = v
		session.dirty = true
	refresh()


# ---------------------------------------------------------------- showing

func refresh() -> void:
	DeskPage.empty(left, [_name, _text])
	DeskPage.empty(side)
	_live.clear()
	canvas.visible = not d().is_empty()
	trace.visible = canvas.visible and bench != null
	if d().is_empty():
		DeskPage.say(left, "No drawing is open. Begin one under Blueprints.", 14)
		return
	DeskPage.head(left, "Tests of %s" % d()["name"])
	var tests: Array = d()["tests"]
	var good: bool = fresh_result()
	for i in tests.size():
		var r: Dictionary = found["tests"][i] if not found.is_empty() and i < (found["tests"] as Array).size() and _mark == _now() else {}
		DeskPage.entry(left, "%s  %s" % ["-" if r.is_empty() else "OK" if r["ok"] else "NO", tests[i]["n"]], i == chosen, func() -> void:
			chosen = -1 if chosen == i else i
			refresh(), UiKit.TEXT if r.is_empty() else UiKit.GOOD if r["ok"] else UiKit.BAD)
		if not r.is_empty() and not r["ok"]:
			DeskPage.say(left, r["why"], 12, UiKit.WARN)
	if tests.is_empty():
		DeskPage.say(left, "It has none yet. A drawing without a test cannot be closed: nobody would know what it is good for.", 13, UiKit.DIM)
	DeskPage.row(left, [["Run all tests" if _todo.is_empty() else "%d to go" % _todo.size(), examine], ["New steps", add_test], ["New table", add_test.bind("table")]])
	if chosen >= 0 and chosen < tests.size():
		_edit(tests[chosen])
	if not found.is_empty() and SheetRules.hard(found["rules"]) > 0:
		DeskPage.say(left, "The drawing breaks a rule: %s" % (found["rules"] as Array).filter(func(f: Dictionary) -> bool: return f["hard"])[0]["say"], 13, UiKit.BAD)
	var last: Dictionary = SheetDesigns.last(d())
	DeskPage.head(left, "Revisions")
	DeskPage.say(left, "None yet" if last.is_empty() else "Revision %d%s" % [last["n"], ": the drawing was changed since" if SheetDesigns.changed(d()) else ", the drawing as it is"], 13, UiKit.DIM)
	var close_: Button = InventoryPanel.small_button("Close as a revision", close_revision)
	close_.disabled = not good or not found["ok"]
	left.add_child(close_)
	if note != "":
		DeskPage.say(left, note, 14, UiKit.WARN)
	note = ""
	_trial()


func _edit(t: Dictionary) -> void:
	_name.text = t["n"]
	left.add_child(_name)
	_text.text = t["x"]
	left.add_child(_text)
	DeskPage.say(left, "Inputs = outputs for every row: S = A ^ B; C = A & B" if t["t"] == "table" else "X=1  X=0  X=2.5V  X=30%  X=~ sets.  X^ pulses.  wait=0.5 waits.  Y?1  Y?0  Y?>6V asks.", 11, UiKit.DIM)
	DeskPage.row(left, [["Table" if t["t"] == "table" else "Steps", func() -> void: _set_test("t", "steps" if t["t"] == "table" else "table")],
		["%.0f V" % t["v"], func() -> void: _set_test("v", {10.0: 12.0, 12.0: 5.0, 5.0: 8.0}.get(float(t["v"]), 10.0))],
		["Delete", func() -> void:
			d()["tests"].remove_at(chosen)
			chosen = -1
			session.dirty = true
			refresh()]])


func _trial() -> void:
	DeskPage.head(side, "Try it by hand")
	if bench == null:
		var why: Array = SheetRules.of(d()["sheet"], id).filter(func(f: Dictionary) -> bool: return f["hard"])
		DeskPage.say(side, "It cannot be switched on: %s" % (why[0]["say"] if not why.is_empty() else "it is empty"), 13, UiKit.WARN)
		return
	DeskPage.row(side, [["Switch it off and on", start], ["Speed %s" % ["1", "1/5", "1/20"][_speed], func() -> void:
		_speed = (_speed + 1) % SPEEDS.size()
		refresh()], ["Make a test of this", test_of_now]])
	for q: Dictionary in bench.flat["ports"]:
		var line: HBoxContainer = HBoxContainer.new()
		var l: Label = UiKit.label(q["n"], 13)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.clip_text = true
		line.add_child(l)
		var v: Label = UiKit.label("", 13)
		v.custom_minimum_size.x = 58.0
		_live[q["n"]] = v
		line.add_child(v)
		side.add_child(line)
		if q["d"] != "in":
			continue
		var now: float = _put.get(q["n"], 0.0)
		var on_clock: bool = _clock[0] == q["n"] and _clock[1] > 0
		DeskPage.row(side, [["0", put.bind(q["n"], 0.0), now == 0.0 and not on_clock], ["1", put.bind(q["n"], 10.0), now == 10.0 and not on_clock], ["~", put.bind(q["n"], -1.0), now < 0.0, "Nothing is connected"],
			["Pulse", pulse.bind(q["n"])], ["%.0f Hz" % RATES[_clock[1]] if on_clock else "Clock", func() -> void:
				_clock = [q["n"], (_clock[1] + 1) % RATES.size()] if _clock[0] == q["n"] else [q["n"], 1]
				_put[q["n"]] = 0.0
				refresh(), on_clock]])
		var s: HSlider = HSlider.new()
		s.max_value = 10.0
		s.step = 0.05
		s.value = maxf(now, 0.0)
		s.focus_mode = Control.FOCUS_NONE
		s.value_changed.connect(func(x: float) -> void:
			_put[q["n"]] = x
			_apply(q["n"]))
		side.add_child(s)


func _on_canvas(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if _pan:
			canvas.move(event.relative)
		canvas.point(event.position)
		canvas.queue_redraw()
	elif event is InputEventMouseButton:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if event.pressed:
				canvas.zoom(event.position, 1.12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12)
		elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed and canvas.part < 0 and canvas.part > -9000:
			var q: Dictionary = d()["sheet"]["ports"][-1 - canvas.part]
			if q["d"] == "in":
				put(q["n"], 0.0 if float(_put.get(q["n"], 0.0)) > 0.0 else 10.0) # a click turns an input over
		else:
			_pan = event.pressed
