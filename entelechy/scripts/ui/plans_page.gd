class_name PlansPage
extends DeskPage
## The library of plans: official ones and the player's own, of every sort (see PlanBook and Plans). A plan is written
## here, tried on its bench, and closed as a revision once its tests pass. At a machine that can use it, it is taken
## over there.

signal taken(text: String) # into the machine one stands at
signal placed(plan: Dictionary) # a whole works, to be built

const SLICE: int = 9000 # microseconds a frame for the trial of a whole works

var chosen: String = ""
var values: Dictionary = {}
var only: String = "" # sort the machine one stands at can use, "" at a desk

var _tier: int = 0
var _find: LineEdit = null
var _name: LineEdit = null
var _code: CodeEdit = CodeEdit.new()
var _test: CodeEdit = CodeEdit.new()
var _view: PartView = PartView.new()
var _seen: bool = false # the drawing stands where the text is
var _unit: String = "" # the machine tool whose job is shown
var _said: Label = UiKit.label("", 13)
var _found: Dictionary = {} # what examine() said last
var _at_test: int = -1
var _sure: String = ""
var _bench: SiteBench = null # the whole works that is being tried
var _closing: bool = false # a revision is to be closed when it passes
var _state: Label = null


func _init(s: GameSession) -> void:
	super(s, 280.0, 340.0)
	_find = LineEdit.new()
	_find.placeholder_text = "Find by name, use or device"
	_find.text_changed.connect(func(_t: String) -> void: fill())
	_find.text_submitted.connect(func(_t: String) -> void: _find.release_focus())
	_name = DeskPage.field("Name", 32, func(t: String) -> void:
		d()["name"] = Designs.clean(t)
		session.dirty = true
		refresh())
	for c: CodeEdit in [_code, _test]:
		c.gutters_draw_line_numbers = c == _code
		c.add_theme_font_size_override("font_size", 14)
		c.syntax_highlighter = UnitPage.colours()
		c.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_code.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_test.custom_minimum_size.y = 84.0
	_code.text_changed.connect(func() -> void: _write("text", _code.text.left(Plans.TEXT)))
	_test.text_changed.connect(func() -> void:
		if not official() and _at_test >= 0 and _at_test < d()["tests"].size():
			var x: String = _test.text.replace("\n", " ").left(8000)
			if x != d()["tests"][_at_test]["x"]:
				_stop()
				_found = {}
			d()["tests"][_at_test]["x"] = x
			session.dirty = true)
	middle.add_child(_code)
	middle.add_child(_view)
	middle.add_child(_test)
	middle.add_child(BenchView._wrapped(_said))


func official() -> bool:
	return PlanBook.has(chosen)


func d() -> Dictionary:
	return session.designs.get(chosen, {})


func sort() -> String:
	return PlanBook.of(chosen)["sort"] if official() else d().get("sort", "")


func text() -> String:
	return PlanBook.text(chosen, values) if official() else d().get("text", "")


func tests() -> Array:
	return PlanBook.tests(chosen, values) if official() else d().get("tests", [])


func typing() -> bool:
	return _code.has_focus() or _test.has_focus() or super()


func _write(k: String, v: Variant) -> void:
	if not official() and not d().is_empty():
		if sort() == "site" and d()[k] != v:
			_stop()
			_found = {}
		d()[k] = v
		session.dirty = true


func open(id: String) -> void:
	_stop()
	chosen = id if PlanBook.has(id) or session.designs.get(id, {}).get("kind", "") == "plan" else ""
	values = PlanBook.values(chosen, {}) if official() else {}
	_found = {}
	_sure = ""
	_at_test = -1
	_view._step = 0
	_show_text()
	refresh()


func _show_text() -> void:
	_code.text = text()
	_code.clear_undo_history()
	_code.editable = not official()
	_mark([])


func _mark(bad: Array) -> void:
	for l in _code.get_line_count():
		_code.set_line_background_color(l, Color(0, 0, 0, 0))
	for f: Array in bad:
		if int(f[0]) >= 1 and int(f[0]) <= _code.get_line_count():
			_code.set_line_background_color(int(f[0]) - 1, Color(0.6, 0.15, 0.1, 0.35))


# ---------------------------------------------------------------- the list

func fits(sort_: String) -> bool:
	return only == "" or sort_ == only


func fill() -> void:
	DeskPage.empty(left, [_find])
	left.add_child(_find)
	var words: PackedStringArray = _find.text.to_lower().split(" ", false)
	var tiers: Array = PlanBook.TIERS.keys().filter(func(t: int) -> bool: return PlanBook.all().values().any(func(e: Dictionary) -> bool: return e["tier"] == t and fits(e["sort"])))
	if tiers.size() > 1:
		DeskPage.row(left, ([0] + tiers).map(func(t: int) -> Array: return ["All" if t == 0 else str(t), func() -> void:
			_tier = t
			fill(), t == _tier, "Every part" if t == 0 else PlanBook.TIERS[t]]))
	DeskPage.head(left, "Yours")
	DeskPage.row(left, Plans.SORTS.keys().filter(fits).map(func(x: String) -> Array: return ["New: %s" % String(Plans.SORTS[x]).to_lower(), begin.bind(x)]))
	for id: String in session.designs:
		var e: Dictionary = session.designs[id]
		if e["kind"] == "plan" and fits(e["sort"]) and Array(words).all(func(w: String) -> bool: return (String(e["name"]) + " " + Plans.SORTS[e["sort"]]).to_lower().contains(w)):
			DeskPage.entry(left, "%s%s" % [e["name"], "  (draft)" if Plans.changed(e) else ""], id == chosen, open.bind(id))
	for t: int in tiers:
		if _tier in [0, t]:
			var ids: Array = PlanBook.all().keys().filter(func(id: String) -> bool: return PlanBook.of(id)["tier"] == t and fits(PlanBook.of(id)["sort"]) and Array(words).all(func(w: String) -> bool: return PlanBook.words(id).contains(w)))
			if not ids.is_empty():
				DeskPage.head(left, PlanBook.TIERS[t])
			for id: String in ids:
				DeskPage.entry(left, "%s  %s" % [id.substr(3), PlanBook.of(id)["name"]], id == chosen, open.bind(id), UiKit.TEXT if PlanBook.unlocked(session, id) else UiKit.TEXT_OFF)


# ---------------------------------------------------------------- doing

func begin(sort_: String) -> void:
	_got(Designs.add(session, Plans.fresh(sort_, "Plan %d" % (session.designs.size() + 1), Plans.FIRST.get(sort_, ""))))


func copy() -> void:
	if official() and not PlanBook.unlocked(session, chosen):
		note = "This works has not got that far"
		refresh()
	elif official():
		_got(Plans.from_official(session, chosen, values))
	else:
		var e: Dictionary = d().duplicate(true)
		e.merge({"name": Designs.clean(String(e["name"]).left(26) + " copy"), "revs": [], "next": 1}, true)
		_got(Designs.add(session, e))


func _got(id: String) -> void:
	note = "The library has room for %d designs" % Designs.MOST if id == "" else ""
	worked.emit("craft" if id != "" else "operate")
	if id == "":
		refresh()
	else:
		open(id)


func examine() -> void:
	if sort() == "site":
		_try_site()
		return
	_found = Plans.examine(sort(), text(), tests())
	_mark(_found["faults"])
	if not _found["faults"].is_empty():
		note = "Line %d: %s" % _found["faults"][0]
	elif tests().is_empty():
		note = "It has no test yet: without one nobody knows whether it does what it should"
	worked.emit("switch" if _found["ok"] else "operate")
	refresh()


func freeze() -> void:
	if sort() == "site":
		if not _found.get("ok", false):
			_try_site()
			_closing = _bench != null
			return
	else:
		examine()
	if _found["ok"]:
		var n: int = Plans.freeze(session, chosen, _found)
		note = "Revision %d: it passed its tests and never changes again." % n if n > 0 else "What was made after the last revision is still in use. Use it up, or bring the text into a new plan"
		worked.emit("craft")
	refresh()


## A whole works takes minutes to try, so it is done a little in every frame.
func _try_site() -> void:
	_stop()
	_found = {"faults": SiteText.read(text()).faults, "tests": [], "ok": false}
	_mark(_found["faults"])
	if _found["faults"].is_empty() and not tests().is_empty():
		_next_site()
		return
	note = "It has no test yet: without one nobody knows whether it does what it should" if tests().is_empty() else "Line %d: %s" % _found["faults"][0]
	refresh()


func _next_site() -> void:
	var n: int = _found["tests"].size()
	if n < tests().size():
		_bench = SiteBench.new(text(), session)
		_bench.begin(tests()[n]["x"])
	else:
		_found["ok"] = (_found["tests"] as Array).all(func(t: Dictionary) -> bool: return t["ok"])
		worked.emit("switch" if _found["ok"] else "operate")
		if _closing and _found["ok"]:
			_closing = false
			freeze()
			return
		_closing = false
	refresh()


func _stop() -> void:
	_closing = false
	if _bench != null:
		_bench.close()
		_bench = null


func _process(_delta: float) -> void:
	if _bench == null:
		return
	if not is_visible_in_tree():
		_stop()
		return
	if _bench.why != "" or _bench.work(SLICE):
		var closing: bool = _closing
		_found["tests"].append({"n": tests()[_found["tests"].size()]["n"]}.merged(_bench.found()))
		_stop()
		_closing = closing
		_next_site()
	elif _state != null:
		_state.text = "Trying test %d of %d: %d seconds of its work so far" % [_found["tests"].size() + 1, tests().size(), int(_bench.time)]


func _exit_tree() -> void:
	_stop()


func take_designs(all: Array) -> void:
	_stop()
	for x: Array in all:
		if (Plans.from_official(session, x[0], x[1]) if PlanBook.has(x[0]) else SheetDesigns.from_official(session, x[0], x[1])) == "":
			note = "The library has room for %d designs" % Designs.MOST
	worked.emit("craft")
	refresh()


func remove() -> void:
	if _sure != chosen:
		_sure = chosen
		note = "Click again: the plan and its revisions are gone then"
	elif Designs.remove(session, chosen):
		chosen = ""
	else:
		note = "Something is made after it: it stays"
	refresh()


func set_value(name: String, by: int) -> void:
	var p: Array = PlanBook.of(chosen)["params"][name]
	var v: Dictionary = values.duplicate()
	v[name] = wrapi(int(v[name]) + by, p[1], int(p[2]) + 1)
	v = PlanBook.values(chosen, v)
	var why: String = PlanBook.rule(chosen, v)
	note = why
	if why == "":
		_stop()
		values = v
		_found = {}
		_show_text()
	worked.emit("switch")
	refresh()


# ---------------------------------------------------------------- the right side

func refresh() -> void:
	if chosen != "" and not PlanBook.has(chosen) and not session.designs.has(chosen):
		chosen = ""
	fill()
	DeskPage.empty(side, [_name])
	_view.visible = chosen != "" and _seen and sort() in ["part", "job"]
	_code.visible = chosen != "" and not _view.visible
	if _view.visible:
		_draw_part()
	_test.visible = chosen != "" and _at_test >= 0 and _at_test < tests().size()
	_said.text = ""
	if chosen == "":
		DeskPage.say(side, "Plans are texts that a controller, a robot or a machine tool works by. Look at an official one, take a copy, change it, try it. Trying costs nothing.", 13, UiKit.DIM)
	else:
		_facts()
	if note != "":
		DeskPage.say(side, note, 14, UiKit.WARN)
	note = ""


## The jobs of a plan: name -> CncText. Blank lines keep the numbers of the lines.
static func jobs(text_: String) -> Dictionary:
	var out: Dictionary = {}
	var rows: PackedStringArray = text_.split("\n")
	var name: String = ""
	var on: String = ""
	var from: int = 0
	for i in rows.size() + 1:
		var w: PackedStringArray = rows[i].get_slice("//", 0).strip_edges().split(" ", false) if i < rows.size() else PackedStringArray(["unit"])
		if not w.is_empty() and w[0] == "unit" or w.size() > 1 and w[0] in ["wire", "place"] and w[1] != "":
			if name != "" and on in ["lathe", "mill", "printer"]:
				out[name] = CncText.read("\n".repeat(from) + "\n".join(rows.slice(from, i)), on)
			name = w[1] if w.size() > 2 else ""
			on = w[2] if w.size() > 2 else ""
			from = i + 1
	return out


func _draw_part() -> void:
	if sort() == "part":
		_view.show_parts(text())
		return
	var all: Dictionary = jobs(text())
	if not all.has(_unit):
		_unit = all.keys()[0] if not all.is_empty() else ""
	if all.size() > 1:
		DeskPage.row(side, all.keys().map(func(n: String) -> Array: return [n, func() -> void:
			_unit = n
			refresh(), n == _unit]))
	if _unit != "":
		_view.show_job(all[_unit])


func _facts() -> void:
	var e: Dictionary = PlanBook.of(chosen) if official() else {}
	if official():
		DeskPage.say(side, "%s  %s" % [chosen, e["name"]], 16, UiKit.ACCENT)
		DeskPage.say(side, e["purpose"], 14)
		if not PlanBook.unlocked(session, chosen):
			DeskPage.say(side, "Comes with: %s." % ", ".join(PlanBook.lacks(session, chosen).map(ItemDB.item_name)) if e["sort"] == "site" else "It belongs to a later stage of the works: %s" % Quests.place_name(LateEras.stage_of(e["tier"])), 13, UiKit.WARN)
		DeskPage.say(side, "Good for: %s." % "; ".join(e["use"]), 12, UiKit.DIM)
		DeskPage.say(side, "Limits: %s" % e["limits"], 12, UiKit.DIM)
		DeskPage.say(side, "Works with: %s." % ", ".join((e["with"] as Array).map(ItemDB.item_name)), 12, UiKit.DIM)
		for name: String in e.get("params", {}):
			DeskPage.row(side, [["<", set_value.bind(name, -1)], ["%s: %s" % [e["params"][name][3], PlanBook.setting(chosen, name, values[name])], set_value.bind(name, 1)], [">", set_value.bind(name, 1)]])
	else:
		_name.text = d()["name"]
		side.add_child(_name)
		if d()["of"] != "":
			DeskPage.say(side, "Began as %s, %s" % [d()["of"], PlanBook.of(d()["of"])["name"]], 12, UiKit.DIM)
		var last: Dictionary = Plans.last(d())
		DeskPage.say(side, "Revision %d%s" % [last["n"], ", changed since" if Plans.changed(d()) else ""] if not last.is_empty() else "A draft: no revision yet", 12, UiKit.DIM)
	DeskPage.row(side, [["Take a copy to work on" if official() else "Copy", copy], ["Try it", examine]] + ([["The text" if _seen else "The drawing" if sort() == "part" else "The way of the tool", func() -> void:
		_seen = not _seen
		refresh()]] if sort() in ["part", "job"] else []) + ([] if official() else [["Close a revision", freeze], ["Delete", remove]]))
	if only != "" and sort() == only:
		DeskPage.row(side, [["Take it over into this machine", func() -> void:
			if official() and not PlanBook.unlocked(session, chosen):
				note = "This works has not got that far"
				refresh()
			else:
				taken.emit(text())]])
	if sort() == "site":
		_site()
	DeskPage.head(side, "Tests")
	var said: Array = _found.get("tests", [])
	for i in tests().size():
		var t: Dictionary = tests()[i]
		var r: Dictionary = said[i] if i < said.size() else {}
		DeskPage.entry(side, "%s%s" % ["" if r.is_empty() else "+ " if r["ok"] else "- ", t["n"]], i == _at_test, func() -> void:
			_at_test = i if _at_test != i else -1
			refresh(), UiKit.TEXT if r.is_empty() else UiKit.GOOD if r["ok"] else UiKit.BAD)
		if not r.is_empty() and not r["ok"]:
			DeskPage.say(side, r["why"], 12, UiKit.WARN)
	if not official():
		DeskPage.row(side, [["Another test", func() -> void:
			if d()["tests"].size() < Plans.TESTS:
				d()["tests"].append({"n": "Test %d" % (d()["tests"].size() + 1), "x": ""})
				_at_test = d()["tests"].size() - 1
				session.dirty = true
			refresh()]] + ([["Drop this one", func() -> void:
			d()["tests"].remove_at(_at_test)
			_at_test = -1
			session.dirty = true
			refresh()]] if _at_test >= 0 else []))
		_revisions()
	if _test.visible:
		_test.text = tests()[_at_test]["x"]
		_test.editable = not official()
		_said.text = "A test is read from left to right: NAME=1 sets, NAME^ presses, wait=5 lets five seconds pass, NAME?1 asks."


## What a whole works needs before it stands: ground, machines, boards.
func _site() -> void:
	_state = null
	if _bench != null:
		_state = DeskPage.say(side, "", 13, UiKit.ACCENT)
	var t: SiteText = SiteText.read(text())
	var plan: Dictionary = t.plan(PlanBook.of(chosen)["name"] if official() else d()["name"])
	if plan.is_empty():
		DeskPage.say(side, "It cannot be built yet: try it, and it says why.", 13, UiKit.WARN)
		return
	DeskPage.head(side, "Building it")
	DeskPage.say(side, "%d by %d cells, %d pieces%s." % [plan["w"], plan["d"], (plan["pieces"] as Array).size(), {"flat": "", "river": ", on the bank of a river", "lake": ", on the shore of a lake"}[t.ground]], 13)
	DeskPage.say(side, "Takes %s." % ItemDB.cost_text(Blueprints.cost(plan)), 12, UiKit.DIM)
	var lack: Dictionary = Blueprints.missing(session, plan)
	if not lack.is_empty():
		DeskPage.say(side, "Not in your bag: %s." % ItemDB.cost_text(lack), 12, UiKit.WARN)
	var undone: Array = t.undone(session)
	if not undone.is_empty():
		DeskPage.say(side, "Made with designs of your own library that are not finished: %s. Without them those machines stand there without an order." % ", ".join(undone.map(func(x: Array) -> String: return (PlanBook if PlanBook.has(x[0]) else BlueprintBook).of(x[0])["name"])), 12, UiKit.WARN)
		DeskPage.row(side, [["Take them into the library", take_designs.bind(undone)]])
	DeskPage.row(side, [["Build it", func() -> void: placed.emit(plan)]])


func _revisions() -> void:
	for r: Dictionary in d()["revs"]:
		DeskPage.row(side, [["Back to revision %d" % r["n"], func() -> void:
			d()["text"] = r["text"]
			d()["tests"] = (r["tests"] as Array).duplicate(true)
			session.dirty = true
			_show_text()
			refresh()]])
