class_name PlcText
extends RefCounted
## The language of the modular controller: one line is one rung. It is read into trees, which the ladder is drawn
## from, and those into a flat list of small orders that PlcCore works through. Nothing here can reach outside.
##
##   in START 1.1                 out PUMP 3.1            slot and channel of a module
##   in LEVEL 2.1 analog          out SPEED 4.1 signal    0 to 100% of 1 to 9 V;  out "analog": 0 to 10 V
##   in PIECES 5.1 count          node MILL 7             another controller on the data cable: MILL.READY
##   bit X    num N    num N = 5    keep num TOTAL        keep: stays when the current is gone, with a memory module
##   key GO "Start"   switch AUTO "Automatic"   set TARGET 0..1000 = 500 "Level"   show LEVEL "Tank"   lamp RUN "Runs"
##   PUMP = (START | PUMP) & !STOP         a coil; every coil has one rung
##   N = LEVEL / 10 if rise(TICK)          a number, only when
##   RUN set if A        RUN reset if B
##   T on 5s if A        T off 2s if A     T pulse 3s if A      T is the contact, T.time what has passed
##   C up if A to 10 reset if R            C.n counts;  "down" counts from there to nothing
##   alarm HIGH if LEVEL > 90% "Too full"  HIGH.new until ACK;  ACK is the key on the panel
##   sequence MIX if GO stop if HALT reset if CLEAR
##   step FILL do VALVE, LAMP then STIR when LEVEL > 80% fail after 20s
##   list STOCK 8    keep list NEXT 4 = 1 2 3    numbers in a row, from place 1:  STOCK[N] = 5 if A    N = STOCK[3]
##   STOCK add X if A (first free place)   STOCK shift X if A (in front, the rest moves on)   STOCK drop if A (the
##   first goes)   STOCK drop N if A   STOCK clear if A     find(STOCK, 5) find(ITEM, X, STATE, 0) count(STOCK, 0)
##   sum(STOCK) most(STOCK) least(STOCK)     item IRON iron_plate    the number a kind of thing goes by on a cable
##   page "Water"   bar LEVEL 0..1000 "Tank"   trend A, B "words" (of one unit)   plot PAST "words"   show X "words" in "%"
## A program that begins with PROGRAM is structured text, see StText.
## "at 3 2 4 1" behind the words of anything a screen shows: it stands there on the glass, column and row, so wide and
## so high, of 12 columns and 10 rows (see ScreenEdit). Without it one stands below the other.
## Numbers: 50% is 500, 5s is 50 (tenths). valid(X) tells whether a reading or node can be trusted.
## Known without saying: FIRST, MATH, SECOND, SCAN, ACK.

enum {PUSH, LOAD, AND, OR, NOT, LT, LE, GT, GE, EQ, NE, ADD, SUB, MUL, DIV, MOD, NEG, MIN, MAX, ABS, RISE, FALL, STORE, SET, RESET, TON, TOF, TP, CTU, CTD, SKIP, SEQ, NEXT, LATE, ALARM, STORE_BIT, AT, FIND, BOTH, COUNT, SUM, MOST, LEAST, INTO, ADDS, SHIFT, DROP, CLEAR}

const LINES: int = 400
const TEXT_MAX: int = 24000
const ORDERS: int = 6000
const TAGS: int = 300
const BIG: int = 2147483647
const LONG: int = 256 # places of a list
const CELLS: int = 4000 # values of a program
const WIDE: int = 65536 # a list is given to the processor as its place and WIDE times its length
const MODULE: Dictionary = {"in": ["inputs"], "out": ["outputs", "relays"], "in analog": ["analog_in"], "out analog": ["analog_out"], "out signal": ["analog_out"], "in count": ["counter"]}
const OWN: Dictionary = {"FIRST": "b", "MATH": "b", "SECOND": "b", "SCAN": "n", "ACK": "b"}
const ALARM_LONG: int = 120 # letters
const KEYWORDS: PackedStringArray = ["in", "out", "bit", "num", "keep", "node", "list", "item", "page", "bar", "trend", "plot", "add", "shift", "drop", "clear", "key", "switch", "set", "show", "lamp", "alarm", "sequence", "step", "if", "on", "off", "pulse", "up", "down", "to", "reset", "do", "then", "when", "fail", "after", "stop", "and", "or", "not", "mod", "end"]

var tags: Dictionary = {} # name -> {k, t, i, ...}: kind, "b" or "n", place among the values
var rungs: Array = [] # [{line, k, name, tree ...}] in the order they are worked
var faults: Array = [] # [[line, text], ...]
var code: PackedInt64Array = PackedInt64Array()
var size: int = 0 # values it needs
var screen: Array = [] # [[kind, name, words], ...] of the panel, in order
var nodes: Dictionary = {} # name -> address
var far: Dictionary = {} # "MILL.READY" -> [node, tag, place, written here?]

var _line: int = 0
var _w: Array = [] # words of the line
var _at: int = 0
var _written: Dictionary = {}
var _seqs: Array = []
var _does: Dictionary = {} # what steps switch on -> [places of the steps]
static var _lexer: RegEx = null
static var _codes: Dictionary = {}


static func read(text: String) -> PlcText:
	var p: PlcText = PlcText.new()
	p._read(text)
	return p


func good() -> bool:
	return faults.is_empty()


func _read(text: String) -> void:
	for name: String in OWN:
		_tag(name, "own", OWN[name])
	if text.length() > TEXT_MAX:
		_bad("the program is too long")
		return
	var rows: PackedStringArray = text.split("\n")
	if rows.size() > LINES:
		_bad("more than %d lines" % LINES)
		return
	if StText.is_it(text):
		StText.new(self).read(text)
		_all_read()
		return
	var later: Array = []
	for n in rows.size(): # names first: a rung may ask for a coil further down
		_line = n + 1
		_w = _words(rows[n])
		_at = 0
		if _w.is_empty():
			continue
		if not _declares():
			later.append([_line, _w])
			_foresee()
	for x: Array in later:
		_line = x[0]
		_w = x[1]
		_at = 0
		var had: int = faults.size()
		_rung()
		if faults.size() == had and _at < _w.size():
			_bad("nothing is expected after \"%s\"" % _w[_at - 1])
	_end_of_sequences()
	for name: String in _does:
		if _written.has(name):
			_line = _written[name]
			_bad("%s is switched by a step and by a rung" % name)
	_all_read()


func _all_read() -> void:
	if tags.size() > TAGS:
		_bad("more than %d names" % TAGS)
	if size > CELLS:
		_bad("more than %d values" % CELLS)
	if good():
		_build()
		if code.size() > ORDERS * 2:
			_bad("the program is too long for the processor")


func _bad(why: String) -> void:
	if faults.size() < 40 and (faults.is_empty() or faults[-1][0] != _line):
		faults.append([_line, why])


static func _words(row: String) -> Array:
	if _lexer == null:
		_lexer = RegEx.create_from_string("\"[^\"]*\"|//.*|[A-Za-z_][A-Za-z0-9_]*(?:\\.[A-Za-z0-9_]+)?|\\d+\\.\\.\\d+|\\d+(?:\\.\\d+)?(?:min|ms|s|%)?|<=|>=|==|!=|[-+*/<>()!&|=,\\[\\]]|\\S")
	var out: Array = []
	for m: RegExMatch in _lexer.search_all(row):
		if m.get_string().begins_with("//"):
			break
		out.append(m.get_string())
	return out


# ---------------------------------------------------------------- names

func _tag(name: String, kind: String, type: String, more: Dictionary = {}) -> Dictionary:
	if KEYWORDS.has(name) or not RegEx.create_from_string("^[A-Za-z_][A-Za-z0-9_]{0,23}(\\.[A-Za-z0-9_]+)?$").search(name):
		_bad("%s cannot be a name" % name)
	elif tags.has(name):
		_bad("%s is there twice" % name)
	var t: Dictionary = {"k": kind, "t": type, "i": size, "line": _line}
	t.merge(more, true)
	size += 1
	tags[name] = t
	return t


func _more() -> bool:
	return _at < _w.size()


func _is(word: String) -> bool:
	if _more() and _w[_at] == word:
		_at += 1
		return true
	return false


func _name() -> String:
	if _more() and String(_w[_at]).is_valid_ascii_identifier() and not KEYWORDS.has(_w[_at]):
		_at += 1
		return _w[_at - 1]
	_bad("a name is missing")
	return ""


func _text() -> String:
	if _more() and String(_w[_at]).begins_with("\""):
		_at += 1
		return String(_w[_at - 1]).trim_prefix("\"").trim_suffix("\"").left(40)
	return ""


## A line that only makes a name known. False when it is a rung.
func _declares() -> bool:
	var word: String = _w[0]
	_at = 1
	var had: int = screen.size()
	match word:
		"in", "out":
			var name: String = _name()
			var place: PackedStringArray = String(_w[_at]).split(".") if _more() else PackedStringArray()
			_at += 1
			var how: String = _w[_at] if _more() else ""
			_at += int(how != "")
			var sort: String = word + (" " + how if how != "" else "")
			if place.size() != 2 or not place[0].is_valid_int() or not place[1].is_valid_int() or not MODULE.has(sort):
				_bad("write it like: %s %s 1.1%s" % [word, name if name != "" else "NAME", "" if how == "" else " analog"])
				return true
			var t: Dictionary = _tag(name, word, "b" if how == "" else "n", {"slot": place[0].to_int(), "ch": place[1].to_int(), "how": how, "sort": sort})
			for other: String in tags:
				if other != name and tags[other].get("slot", 0) == t["slot"] and tags[other].get("ch", 0) == t["ch"]:
					_bad("%s has that channel already" % other)
			if word == "in" and how != "":
				t["ok"] = _tag(name + ".ok", "ok", "b")["i"]
		"keep", "bit", "num":
			var keep: bool = word == "keep"
			var type: String = word
			if keep:
				type = _w[_at] if _more() else ""
				_at += 1
				if type == "list":
					_list(true)
					return true
			if not type in ["bit", "num"]:
				_bad("write it like: keep num TOTAL")
				return true
			var name: String = _name()
			var start: int = 0
			if _is("="):
				start = _number()
			if name != "":
				_tag(name, "var", "b" if type == "bit" else "n", {"keep": keep, "init": start})
		"list":
			_list(false)
			return true
		"item":
			var name: String = _name()
			var id: String = _w[_at] if _more() else ""
			_at += 1
			if not ItemDB.is_item(id):
				_bad("there is no thing %s" % id)
			_tag(name, "item", "n", {"init": code_of(id), "id": id})
		"page":
			screen.append(["page", "", _text(), {}])
		"plot":
			screen.append(["plot", _name(), _text(), {"line": _line}])
		"bar":
			screen.append(["bar", _w[_at] if _more() else "", "", {"line": _line}])
			_at += 1
			var range_: PackedStringArray = String(_w[_at]).split("..") if _more() else PackedStringArray()
			_at += 1
			if range_.size() != 2 or not range_[0].is_valid_int() or not range_[1].is_valid_int() or range_[0].to_int() >= range_[1].to_int():
				_bad("write it like: bar LEVEL 0..1000 \"words\"")
				return true
			screen[-1][2] = _text()
			screen[-1][3].merge({"lo": range_[0].to_int(), "hi": range_[1].to_int()})
		"trend":
			screen.append(["trend", _w[_at] if _more() else "", "", {"line": _line}])
			_at += 1
			if _is(","):
				screen[-1][3]["with"] = _w[_at] if _more() else ""
				_at += 1
			screen[-1][2] = _text()
		"node":
			var name: String = _name()
			var a: int = _number()
			if a < 1 or a > DataNet.ADDRESSES:
				_bad("an address is 1 to %d" % DataNet.ADDRESSES)
			nodes[name] = a
			_tag(name, "node", "b")
		"key", "switch":
			var name: String = _name()
			if name != "":
				_tag(name, word, "b", {"init": 0})
				screen.append([word, name, _text(), {"line": _line}])
		"set":
			var name: String = _name()
			var range_: PackedStringArray = String(_w[_at]).split("..") if _more() else PackedStringArray()
			_at += 1
			if range_.size() != 2 or not range_[0].is_valid_int() or not range_[1].is_valid_int() or range_[0].to_int() >= range_[1].to_int():
				_bad("write it like: set %s 0..1000 = 500 \"words\"" % name)
				return true
			var start: int = _number() if _is("=") else range_[0].to_int()
			_tag(name, "set", "n", {"lo": range_[0].to_int(), "hi": range_[1].to_int(), "init": clampi(start, range_[0].to_int(), range_[1].to_int())})
			screen.append(["set", name, _text(), {"line": _line}])
		"show", "lamp":
			screen.append([word, _w[_at] if _more() else "", ""])
			_at += 1
			screen[-1][2] = _text()
			screen[-1].append({"line": _line})
			if _is("in"):
				screen[-1][3]["unit"] = _text()
		_:
			return false
	if screen.size() > had and screen[-1][0] != "page" and _is("at"):
		screen[-1][3]["at"] = _spot()
	if _more():
		_bad("nothing is expected after \"%s\"" % _w[_at - 1])
	return true


## Column, row, width and height on the glass.
func _spot() -> Rect2i:
	var r: Rect2i = Rect2i(_number(), _number(), _number(), _number())
	if not Rect2i(1, 1, ScreenEdit.WIDE, ScreenEdit.HIGH).encloses(r) or r.size.x < 1 or r.size.y < 1:
		_bad("the glass has %d columns and %d rows: at COLUMN ROW WIDTH HEIGHT" % [ScreenEdit.WIDE, ScreenEdit.HIGH])
	return r


## list NAME 8 = 1 2 3: the rest begins with nothing.
func _list(keep: bool) -> void:
	var name: String = _name()
	var n: int = _number()
	if n < 1 or n > LONG:
		_bad("a list has 1 to %d places" % LONG)
		return
	var start: Array = []
	if _is("="):
		while _more() and start.size() < n:
			start.append(_number())
	if _more():
		_bad("nothing is expected after \"%s\"" % _w[_at - 1])
	if name != "":
		_tag(name, "list", "l", {"keep": keep, "n": n, "start": start})
		size += n - 1


## The number a kind of thing goes by: the same in every works, never 0.
static func code_of(id: String) -> int:
	var h: int = 2166136261
	for c: int in id.to_utf8_buffer():
		h = ((h ^ c) * 16777619) & 0xffffffff
	return (h & 0x3fffffff) | 1


## And back, "" for a number that means nothing.
static func item_of(code_: int) -> String:
	if _codes.is_empty():
		for id: String in ItemDB.ids():
			_codes[code_of(id)] = id
	return _codes.get(code_, "")


func _number() -> int:
	var minus: bool = _is("-")
	if not _more():
		_bad("a number is missing")
		return 0
	var x: Variant = value(_w[_at])
	_at += 1
	if x == null:
		_bad("%s is no number" % _w[_at - 1])
		return 0
	return -int(x) if minus else int(x)


## 5s is 50 tenths, 50% is 500.
static func value(word: String) -> Variant:
	for u: Array in [["min", 600.0], ["ms", 0.01], ["s", 10.0], ["%", 10.0]]:
		if word.ends_with(u[0]) and word.trim_suffix(u[0]).is_valid_float():
			return roundi(word.trim_suffix(u[0]).to_float() * u[1])
	return clampi(word.to_int(), -BIG, BIG) if word.is_valid_int() else null


## Timers, counters, alarms, sequences and steps bring names along.
func _foresee() -> void:
	var name: String = _w[0]
	var next: String = _w[1] if _w.size() > 1 else ""
	match next:
		"on", "off", "pulse":
			_tag(name, "timer", "b")
			_tag(name + ".time", "part", "n")
			size += 1
			return
		"up", "down":
			_tag(name, "counter", "b", {"down": next == "down"})
			_tag(name + ".n", "part", "n")
			size += 1
			return
	if name == "alarm" and next != "":
		_tag(next, "alarm", "b")
		_tag(next + ".new", "part", "b")
		size += 1
		var quoted: Array = _w.filter(func(w: String) -> bool: return w.begins_with("\""))
		var says: String = String(quoted[-1]).trim_prefix("\"").trim_suffix("\"") if not quoted.is_empty() else next
		if says.length() > ALARM_LONG:
			_bad("the text of an alarm has at most %d letters, this has %d" % [ALARM_LONG, says.length()])
		screen.append(["alarm", next, says.left(ALARM_LONG), {"line": _line}])
	elif name == "sequence" and next != "":
		_tag(next, "sequence", "n")
		_tag(next + ".time", "part", "n")
		_tag(next + ".fault", "part", "b")
	elif name == "step" and next != "":
		_tag(next, "step", "b")


# ---------------------------------------------------------------- rungs

func _rung() -> void:
	match String(_w[0]):
		"alarm":
			_at = 2
			var e: Dictionary = _when("if")
			rungs.append({"line": _line, "k": "alarm", "name": _w[1] if _w.size() > 1 else "", "if": e, "says": String(_w[_at]).trim_prefix("\"").trim_suffix("\"") if _more() else ""})
			_text()
			if _is("at"):
				rungs[-1]["at"] = _spot()
				for x: Array in screen:
					if x[0] == "alarm" and x[1] == rungs[-1]["name"]:
						x[3]["at"] = rungs[-1]["at"]
			return
		"sequence":
			_at = 2
			var q: Dictionary = {"line": _line, "k": "sequence", "name": _w[1] if _w.size() > 1 else "", "if": _when("if"), "steps": []}
			if _is("stop"):
				q["stop"] = _when("if")
			if _is("reset"):
				q["reset"] = _when("if")
			rungs.append(q)
			_seqs.append(q)
			return
		"step":
			_step()
			return
	var name: String = _w[0]
	_at = 1
	if name.contains(".") and nodes.has(name.get_slice(".", 0)):
		_far(name, true)
	if not tags.has(name):
		_bad("nobody knows %s" % name)
		return
	var t: Dictionary = tags[name]
	if t["t"] == "l":
		_of_list(name, t)
		return
	var word: String = _w[1] if _w.size() > 1 else ""
	_at = 2
	match word:
		"=":
			if not t["k"] in ["out", "var", "far"]:
				_bad("%s cannot be written" % name)
				return
			var e: Dictionary = _or()
			var cond: Dictionary = _when("if") if _more() and _w[_at] == "if" else {}
			if not e.is_empty() and not e["t"] in [t["t"], ""]:
				_bad("%s is %s, but what is given is %s" % [name, _kind_word(t["t"]), _kind_word(e["t"])])
			if t["t"] == "b" and cond.is_empty() or t["k"] == "far":
				if _written.has(name):
					_bad("%s has a rung already, in line %d: use set and reset, or join them with |" % [name, _written[name]])
				_written[name] = _line
			rungs.append({"line": _line, "k": "coil" if t["t"] == "b" else "move", "name": name, "of": e, "if": cond})
		"set", "reset":
			if not t["k"] in ["out", "var"] or t["t"] != "b":
				_bad("%s cannot be set" % name)
			if _written.has(name):
				_bad("%s has a coil already, in line %d" % [name, _written[name]])
			rungs.append({"line": _line, "k": word, "name": name, "if": _when("if")})
		"on", "off", "pulse":
			var long: Dictionary = _sum()
			rungs.append({"line": _line, "k": word, "name": name, "long": long, "if": _when("if")})
		"up", "down":
			var e: Dictionary = _when("if")
			if not _is("to"):
				_bad("say how far: ... to 10")
			var most: Dictionary = _sum()
			var r: Dictionary = {}
			if _is("reset"):
				r = _when("if")
			rungs.append({"line": _line, "k": word, "name": name, "if": e, "most": most, "reset": r})
		_:
			_bad("after %s comes = or set, reset, on, off, pulse, up, down" % name)


func _of_list(name: String, t: Dictionary) -> void:
	var r: Dictionary = {"line": _line, "k": "", "name": name, "if": {}}
	if _is("["):
		r["at"] = _num(_sum())
		if not _is("]") or not _is("="):
			_bad("write it like: %s[N] = 5 if A" % name)
			return
		r["k"] = "put"
		r["of"] = _num(_sum())
	elif _is("add") or _is("shift"):
		r["k"] = _w[_at - 1]
		r["of"] = _num(_sum())
	elif _is("drop") or _is("clear"):
		r["k"] = _w[_at - 1]
		if r["k"] == "drop" and _more() and _w[_at] != "if":
			r["at"] = _num(_sum())
	else:
		_bad("after a list comes [N] = or add, shift, drop, clear")
		return
	if _more() or r["k"] != "put":
		r["if"] = _when("if")
	r["span"] = int(t["i"]) + WIDE * int(t["n"])
	rungs.append(r)


func _step() -> void:
	if _seqs.is_empty():
		_bad("a step needs a sequence before it")
		return
	var s: Dictionary = {"line": _line, "name": _w[1] if _w.size() > 1 else "", "do": [], "then": "", "after": {}, "when": {}}
	_at = 2
	if _is("do"):
		while true:
			var x: String = _name()
			if x == "":
				return
			if not tags.has(x) or tags[x]["t"] != "b" or not tags[x]["k"] in ["out", "var"]:
				_bad("%s cannot be switched by a step" % x)
			s["do"].append(x)
			(_does.get_or_add(x, []) as Array).append(s["name"])
			if not _is(","):
				break
	if _is("then"):
		s["then"] = _w[_at] if _more() else ""
		_at += 1
		s["when"] = _when("when")
	if _is("fail"):
		if not _is("after"):
			_bad("write it like: fail after 20s")
		s["after"] = _sum()
	_seqs[-1]["steps"].append(s)


func _end_of_sequences() -> void:
	for q: Dictionary in _seqs:
		_line = q["line"]
		if q["steps"].is_empty():
			_bad("a sequence needs steps")
		for s: Dictionary in q["steps"]:
			_line = s["line"]
			if s["then"] != "" and s["then"] != "end" and not q["steps"].any(func(o: Dictionary) -> bool: return o["name"] == s["then"]):
				_bad("%s has no step %s" % [q["name"], s["then"]])
	var units: Dictionary = {}
	for x: Array in screen:
		if x.size() > 3 and x[3].has("unit"):
			units[x[1]] = x[3]["unit"]
	for x: Array in screen:
		_line = x[3].get("line", _line) if x.size() > 3 else _line
		if x[0] == "page":
			continue
		if x[0] == "trend" and x[3].has("with"):
			if not tags.has(x[3]["with"]) or tags[x[3]["with"]]["t"] != "n":
				_bad("nobody knows a number %s" % x[3]["with"])
			elif units.get(x[1], "") != units.get(x[3]["with"], ""):
				_bad("%s is in \"%s\" and %s in \"%s\": such two have no common scale" % [x[1], units.get(x[1], ""), x[3]["with"], units.get(x[3]["with"], "")])
		if not tags.has(x[1]) and String(x[1]).contains("."):
			_far(x[1], false)
		if not tags.has(x[1]):
			_bad("nobody knows %s" % x[1])
		elif (tags[x[1]]["t"] == "l") != (x[0] == "plot"):
			_bad("a list is shown with plot, all else is not")


## "if ..." or "when ...": a yes or no.
func _when(word: String) -> Dictionary:
	if not _is(word):
		_bad("\"%s\" is missing" % word)
		return {}
	return _yes(_or())


func _yes(e: Dictionary) -> Dictionary:
	if not e.is_empty() and not e["t"] in ["b", ""]:
		_bad("a yes or no is needed here, not a number")
	return e


func _num(e: Dictionary) -> Dictionary:
	if not e.is_empty() and not e["t"] in ["n", ""]:
		_bad("a number is needed here, not a yes or no")
	return e


static func _kind_word(t: String) -> String:
	return "a number" if t == "n" else "a yes or no"


func _or() -> Dictionary:
	var a: Dictionary = _and()
	while _is("|") or _is("or"):
		a = {"op": OR, "t": "b", "a": _yes(a), "b": _yes(_and())}
	return a


func _and() -> Dictionary:
	var a: Dictionary = _not()
	while _is("&") or _is("and"):
		a = {"op": AND, "t": "b", "a": _yes(a), "b": _yes(_not())}
	return a


func _not() -> Dictionary:
	if _is("!") or _is("not"):
		return {"op": NOT, "t": "b", "a": _yes(_not())}
	var a: Dictionary = _sum()
	for x: Array in [["<", LT], ["<=", LE], [">", GT], [">=", GE], ["==", EQ], ["!=", NE]]:
		if _is(x[0]):
			return {"op": x[1], "t": "b", "a": _num(a), "b": _num(_sum())}
	return a


func _sum() -> Dictionary:
	var a: Dictionary = _times()
	while _more() and _w[_at] in ["+", "-"]:
		_at += 1
		a = {"op": ADD if _w[_at - 1] == "+" else SUB, "t": "n", "a": _num(a), "b": _num(_times())}
	return a


func _times() -> Dictionary:
	var a: Dictionary = _one()
	while _more() and _w[_at] in ["*", "/", "mod"]:
		_at += 1
		a = {"op": {"*": MUL, "/": DIV, "mod": MOD}[_w[_at - 1]], "t": "n", "a": _num(a), "b": _num(_one())}
	return a


func _one() -> Dictionary:
	if not _more():
		_bad("something is missing at the end")
		return {}
	var w: String = _w[_at]
	_at += 1
	if w == "(":
		var e: Dictionary = _or()
		if not _is(")"):
			_bad("a ) is missing")
		return e
	if w in ["TRUE", "FALSE"] and not tags.has(w):
		return {"op": PUSH, "t": "b", "x": int(w == "TRUE"), "w": w}
	if w == "?":
		_bad("something is still open here: choose what decides")
		return {"op": LOAD, "t": "", "x": 0, "w": "?"}
	if w == "-":
		return {"op": NEG, "t": "n", "a": _num(_one())}
	var x: Variant = value(w)
	if x != null:
		return {"op": PUSH, "t": "n", "x": int(x), "w": w}
	if w in ["find", "count", "sum", "most", "least"] and _is("("):
		return _over(w)
	if w in ["rise", "fall", "valid", "min", "max", "abs"] and _is("("):
		var e: Dictionary = {}
		if w == "valid":
			e = _valid()
		elif w in ["rise", "fall"]:
			e = {"op": RISE if w == "rise" else FALL, "t": "b", "a": _yes(_or()), "x": size}
			size += 1
		elif w == "abs":
			e = {"op": ABS, "t": "n", "a": _num(_sum())}
		else:
			var a: Dictionary = _num(_sum())
			if not _is(","):
				_bad("%s needs two numbers" % w)
			e = {"op": MIN if w == "min" else MAX, "t": "n", "a": a, "b": _num(_sum())}
		if not _is(")"):
			_bad("a ) is missing")
		return e
	if w.contains(".") and nodes.has(w.get_slice(".", 0)):
		_far(w, false)
	if not tags.has(w) or tags[w]["k"] == "node":
		_bad("nobody knows %s" % w)
		return {}
	if tags[w]["t"] == "l":
		if not _is("["):
			_bad("%s is a list: write %s[1] for its first place" % [w, w])
			return {}
		var e: Dictionary = {"op": AT, "t": "n", "a": _num(_sum()), "x": int(tags[w]["i"]) + WIDE * int(tags[w]["n"]), "w": w}
		if not _is("]"):
			_bad("a ] is missing")
		return e
	return {"op": LOAD, "t": tags[w]["t"], "x": tags[w]["i"], "w": w}


## What is asked of a whole list: find(L, 5), find(L, 5, M, 0), count(L, 5), sum(L), most(L), least(L).
func _over(what: String) -> Dictionary:
	var l: Dictionary = _list_here()
	if l.is_empty():
		return {}
	var span: int = int(l["i"]) + WIDE * int(l["n"])
	var out: Dictionary = {"op": {"find": FIND, "count": COUNT, "sum": SUM, "most": MOST, "least": LEAST}[what], "t": "n", "x": span, "w": "%s(%s" % [what, _w[_at - 1]]}
	if what in ["find", "count"]:
		if not _is(","):
			_bad("%s needs a list and a number" % what)
		out["a"] = _num(_sum())
		if what == "find" and _is(","):
			var m: Dictionary = _list_here()
			if m.is_empty() or m["n"] != l["n"]:
				_bad("both lists have to be of one length")
				return {}
			if not _is(","):
				_bad("find needs a number for the second list too")
			out.merge({"op": BOTH, "with": m["name"], "b": _num(_sum()), "x": span + WIDE * WIDE * int(m["i"])}, true)
	if not _is(")"):
		_bad("a ) is missing")
	return out


func _list_here() -> Dictionary:
	var name: String = _name()
	if not tags.has(name) or tags[name]["t"] != "l":
		_bad("%s is no list" % name)
		return {}
	return tags[name].merged({"name": name})


## valid(LEVEL), valid(MILL): whether what it tells is fresh and can be.
func _valid() -> Dictionary:
	var name: String = _name()
	if nodes.has(name):
		return {"op": LOAD, "t": "b", "x": tags[name]["i"], "w": name + " answers"}
	if not tags.has(name) or not tags[name].has("ok"):
		_bad("only an analog input, a counter or a node can be valid or not")
		return {}
	return {"op": LOAD, "t": "b", "x": tags[name]["ok"], "w": name + " is valid"}


## A name at another controller. Yes and no are written in capitals only; N_ in front of it makes it a number.
func _far(w: String, write: bool) -> void:
	var tag: String = w.get_slice(".", 1)
	if not tags.has(w):
		var t: Dictionary = _tag(w, "far", "n" if tag.begins_with("N_") else "b")
		far[w] = [w.get_slice(".", 0), tag, t["i"], write]
	elif write:
		far[w][3] = true


# ---------------------------------------------------------------- orders

func _build() -> void:
	for r: Dictionary in rungs:
		var t: Dictionary = tags.get(r["name"], {})
		match r["k"]:
			"coil", "move":
				if not (r["if"] as Dictionary).is_empty():
					_tree(r["if"])
					code.append_array([SKIP, 0])
					var from: int = code.size()
					_tree(r["of"])
					code.append_array([STORE, t["i"]])
					code[from - 1] = code.size()
				else:
					_tree(r["of"])
					code.append_array([STORE, t["i"]])
			"set", "reset":
				_tree(r["if"])
				code.append_array([SET if r["k"] == "set" else RESET, t["i"]])
			"on", "off", "pulse":
				_tree(r["if"])
				_tree(r["long"])
				code.append_array([{"on": TON, "off": TOF, "pulse": TP}[r["k"]], t["i"]])
			"up", "down":
				_tree(r["if"])
				_tree(r["most"])
				if (r["reset"] as Dictionary).is_empty():
					code.append_array([PUSH, 0])
				else:
					_tree(r["reset"])
				code.append_array([CTU if r["k"] == "up" else CTD, t["i"]])
			"alarm":
				_tree(r["if"])
				code.append_array([ALARM, t["i"]])
			"sequence":
				_sequence(r)
			"put", "add", "shift", "drop", "clear":
				var from: int = 0
				if not (r["if"] as Dictionary).is_empty():
					_tree(r["if"])
					code.append_array([SKIP, 0])
					from = code.size()
				if r.has("of"):
					_tree(r["of"])
				if r.has("at"):
					_tree(r["at"])
				elif r["k"] == "drop":
					code.append_array([PUSH, 1])
				code.append_array([{"put": INTO, "add": ADDS, "shift": SHIFT, "drop": DROP, "clear": CLEAR}[r["k"]], r["span"]])
				if from > 0:
					code[from - 1] = code.size()
	for name: String in _does:
		code.append_array([PUSH, 0])
		for step: String in _does[name]:
			code.append_array([LOAD, tags[step]["i"], OR, 0])
		code.append_array([STORE, tags[name]["i"]])


## State 0 is rest, 1 the first step. At most one step on in a scan.
func _sequence(q: Dictionary) -> void:
	var i: int = tags[q["name"]]["i"]
	for k: String in ["if", "stop", "reset"]:
		if q.has(k) and not (q[k] as Dictionary).is_empty():
			_tree(q[k])
		else:
			code.append_array([PUSH, 0])
	code.append_array([SEQ, i])
	var steps: Array = q["steps"]
	for n in steps.size():
		var s: Dictionary = steps[n]
		if not (s["when"] as Dictionary).is_empty():
			_tree(s["when"])
			code.append_array([PUSH, n + 1, PUSH, 0 if s["then"] == "end" else steps.find_custom(func(o: Dictionary) -> bool: return o["name"] == s["then"]) + 1, NEXT, i])
		if not (s["after"] as Dictionary).is_empty():
			_tree(s["after"])
			code.append_array([PUSH, n + 1, LATE, i])
	for n in steps.size():
		code.append_array([LOAD, i, PUSH, n + 1, EQ, 0, STORE_BIT, tags[steps[n]["name"]]["i"]])


func _tree(e: Dictionary) -> void:
	if e.has("a"):
		_tree(e["a"])
	if e.has("b"):
		_tree(e["b"])
	code.append_array([e["op"], int(e.get("x", 0))])


## What a tree reads like, short: for a contact of the ladder.
static func word(e: Dictionary) -> String:
	match int(e.get("op", -1)):
		PUSH, LOAD:
			return e["w"]
		NOT:
			return "not " + word(e["a"])
		RISE:
			return word(e["a"]) + " rises"
		FALL:
			return word(e["a"]) + " falls"
		NEG:
			return "-" + word(e["a"])
		ABS:
			return "abs(%s)" % word(e["a"])
		AT:
			return "%s[%s]" % [e["w"], word(e["a"])]
		SUM, MOST, LEAST:
			return e["w"] + ")"
		FIND, COUNT, BOTH:
			return "%s, %s)" % [e["w"], word(e["a"])]
	if not e.has("b"):
		return "?"
	return "%s %s %s" % [word(e["a"]), {AND: "&", OR: "|", LT: "<", LE: "<=", GT: ">", GE: ">=", EQ: "=", NE: "is not", ADD: "+", SUB: "-", MUL: "x", DIV: "/", MOD: "mod", MIN: "min", MAX: "max"}[int(e["op"])], word(e["b"])]


## Modules it needs: slot -> [kind, highest channel].
func modules() -> Dictionary:
	var out: Dictionary = {}
	for name: String in tags:
		var t: Dictionary = tags[name]
		if t.has("slot"):
			var had: Array = out.get(t["slot"], [t["sort"], 0])
			out[t["slot"]] = [had[0], maxi(had[1], t["ch"])]
	return out
