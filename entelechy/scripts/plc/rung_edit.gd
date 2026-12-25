class_name RungEdit
extends RefCounted
## Changes a program of PlcText rung by rung, as the ladder and the block picture do. The text stays the program: a
## rung is read into its tree, the tree is changed at one place, and that one line is written anew with its comment.
## A place is [line, part, way]: part is "if", "of", "reset", "long" or "most" of the rung, way the turns "a" and "b"
## down its tree. An open place is written "?": such a program can be drawn and kept, but not loaded.

const HOLE: Dictionary = {"op": PlcText.LOAD, "t": "", "x": 0, "w": "?"}
const RAW: int = -1 # words just typed in
const SIGN: Dictionary = {PlcText.AND: "&", PlcText.OR: "|", PlcText.LT: "<", PlcText.LE: "<=", PlcText.GT: ">", PlcText.GE: ">=", PlcText.EQ: "==", PlcText.NE: "!=", PlcText.ADD: "+", PlcText.SUB: "-", PlcText.MUL: "*", PlcText.DIV: "/", PlcText.MOD: "mod"}
const COMPARES: Array = [PlcText.LT, PlcText.LE, PlcText.GT, PlcText.GE, PlcText.EQ, PlcText.NE]


# ---------------------------------------------------------------- a tree as words

static func words(e: Dictionary) -> String:
	if e.is_empty():
		return "?"
	var op: int = e["op"]
	match op:
		RAW:
			return "(%s)" % e["w"]
		PlcText.PUSH:
			return e.get("w", str(e["x"]))
		PlcText.LOAD:
			var w: String = e["w"]
			return "valid(%s)" % w.get_slice(" ", 0) if w.contains(" ") else w
		PlcText.NOT:
			return "!" + _in(e["a"], 4)
		PlcText.NEG:
			return "-" + _in(e["a"], 7)
		PlcText.RISE, PlcText.FALL, PlcText.ABS:
			return "%s(%s)" % [{PlcText.RISE: "rise", PlcText.FALL: "fall", PlcText.ABS: "abs"}[op], words(e["a"])]
		PlcText.MIN, PlcText.MAX:
			return "%s(%s, %s)" % ["min" if op == PlcText.MIN else "max", words(e["a"]), words(e["b"])]
		PlcText.AT:
			return "%s[%s]" % [e["w"], words(e["a"])]
		PlcText.SUM, PlcText.MOST, PlcText.LEAST:
			return e["w"] + ")"
		PlcText.FIND, PlcText.COUNT:
			return "%s, %s)" % [e["w"], words(e["a"])]
		PlcText.BOTH:
			return "%s, %s, %s, %s)" % [e["w"], words(e["a"]), e["with"], words(e["b"])]
	return "%s %s %s" % [_in(e["a"], _rank(op)), SIGN[op], _in(e["b"], _rank(op) + 1)]


## How tightly a sign binds: what binds less is put in brackets.
static func _rank(op: int) -> int:
	if op == PlcText.OR:
		return 1
	if op == PlcText.AND:
		return 2
	if op == PlcText.NOT:
		return 3
	if op in COMPARES:
		return 4
	if op in [PlcText.ADD, PlcText.SUB]:
		return 5
	return 6 if op in [PlcText.MUL, PlcText.DIV, PlcText.MOD] else 8


static func _in(e: Dictionary, least: int) -> String:
	return words(e) if e.is_empty() or _rank(int(e["op"])) >= least else "(%s)" % words(e)


## A rung as its line, without the comment. "" for one that is not drawn here (sequences, steps, lists).
static func line_of(r: Dictionary) -> String:
	var when: String = "" if (r.get("if", {}) as Dictionary).is_empty() else " if " + words(r["if"])
	match String(r["k"]):
		"coil", "move":
			return "%s = %s%s" % [r["name"], words(r["of"]), when]
		"set", "reset":
			return "%s %s if %s" % [r["name"], r["k"], words(r["if"])]
		"on", "off", "pulse":
			return "%s %s %s if %s" % [r["name"], r["k"], words(r["long"]), words(r["if"])]
		"up", "down":
			return "%s %s if %s to %s%s" % [r["name"], r["k"], words(r["if"]), words(r["most"]), "" if (r["reset"] as Dictionary).is_empty() else " reset if " + words(r["reset"])]
		"alarm":
			return "alarm %s if %s%s" % [r["name"], words(r["if"]), ("" if r.get("says", "") == "" else " \"%s\"" % r["says"]) + ("" if not r.has("at") else ScreenEdit.words(r["at"]))]
	return ""


# ---------------------------------------------------------------- places in it

static func parts(r: Dictionary) -> Array:
	var out: Array = {"coil": ["of", "if"], "move": ["of", "if"], "on": ["if", "long"], "off": ["if", "long"], "pulse": ["if", "long"], "up": ["if", "reset", "most"], "down": ["if", "reset", "most"]}.get(r["k"], ["if"])
	return out.filter(func(k: String) -> bool: return r.get(k) is Dictionary and not (r[k] as Dictionary).is_empty())


static func rung_at(p: PlcText, line: int) -> Dictionary:
	for r: Dictionary in p.rungs:
		if int(r["line"]) == line and line_of(r) != "":
			return r
	return {}


static func at(r: Dictionary, part: String, way: Array) -> Dictionary:
	var e: Dictionary = r.get(part, {})
	for w: String in way:
		e = e.get(w, {})
	return e


## The program with this rung written anew.
static func write(text: String, r: Dictionary) -> String:
	var rows: PackedStringArray = text.split("\n")
	var n: int = int(r["line"]) - 1
	var old: String = rows[n]
	var words_: String = old
	var cut: int = _comment_at(old)
	var tail: String = ""
	if cut >= 0:
		words_ = old.left(cut)
		tail = old.substr(words_.strip_edges(false, true).length())
	rows[n] = old.left(old.length() - old.strip_edges(true, false).length()) + line_of(r) + tail
	return "\n".join(rows)


static func _comment_at(row: String) -> int:
	var quoted: bool = false
	for i in row.length():
		if row[i] == "\"":
			quoted = not quoted
		elif not quoted and row.substr(i, 2) == "//":
			return i
	return -1


## Puts another tree at a place. An empty one takes the place out: what stood beside it moves up.
static func swap(text: String, place: Array, e: Dictionary) -> String:
	var r: Dictionary = rung_at(PlcText.read(text), place[0]).duplicate(true)
	if r.is_empty():
		return text
	var way: Array = place[2]
	if e.is_empty():
		if way.is_empty():
			e = HOLE if place[1] != "reset" and not (place[1] == "if" and r["k"] in ["coil", "move"]) else {}
		else:
			var up: Dictionary = at(r, place[1], way.slice(0, -1))
			if up.has("b"):
				e = up["b" if way[-1] == "a" else "a"]
				if e.get("t") == up["t"]:
					way = way.slice(0, -1)
				else: # one side of a comparison: it stays open
					e = HOLE
			else:
				return swap(text, [place[0], place[1], way.slice(0, -1)], {})
	if way.is_empty():
		r[place[1]] = e
	else:
		at(r, place[1], way.slice(0, -1))[way[-1]] = e
	return write(text, r)


# ---------------------------------------------------------------- what the buttons do

static func leaf(name: String) -> Dictionary:
	return {"op": PlcText.LOAD, "t": "b", "x": 0, "w": name} if PlcText.value(name) == null else {"op": PlcText.PUSH, "t": "n", "x": 0, "w": name}


static func join(op: int, a: Dictionary, b: Dictionary) -> Dictionary:
	return {"op": op, "t": "b" if op in [PlcText.AND, PlcText.OR] or op in COMPARES else "n", "a": a, "b": b}


## Another one in line behind the place, or beside it as a branch.
static func add(text: String, place: Array, branch: bool, e: Dictionary = HOLE) -> String:
	var had: Dictionary = at(rung_at(PlcText.read(text), place[0]), place[1], place[2])
	return text if had.is_empty() else swap(text, place, join(PlcText.OR if branch else PlcText.AND, had, e))


## Words typed in at a place. Gives the text and "", or the old text and what is wrong.
static func type_in(text: String, place: Array, typed: String) -> Array:
	typed = " ".join(PlcText._words(typed))
	if typed.contains("?") or typed == "":
		return [text, "write what decides here"]
	var out: String = swap(text, place, {"op": RAW, "t": "", "w": typed})
	var p: PlcText = PlcText.read(out)
	for f: Array in p.faults:
		if f[0] == place[0] and not String(f[1]).contains("still open"):
			return [text, f[1]]
	var r: Dictionary = rung_at(p, place[0])
	return [text, "this cannot stand here"] if r.is_empty() else [write(text, r), ""]


## Turns a contact over: open or closed at rest.
static func turn(text: String, place: Array) -> String:
	var had: Dictionary = at(rung_at(PlcText.read(text), place[0]), place[1], place[2])
	if had.is_empty() or had["t"] != "b":
		return text
	return swap(text, place, had["a"] if int(had["op"]) == PlcText.NOT else {"op": PlcText.NOT, "t": "b", "a": had})


## A new last rung, with everything open that is still to be chosen. Gives the text and its line.
static func fresh(text: String, kind: String, name: String) -> Array:
	var row: String = {"coil": "%s = ?", "set": "%s set if ?", "reset": "%s reset if ?", "on": "%s on 1s if ?", "off": "%s off 1s if ?", "pulse": "%s pulse 1s if ?", "up": "%s up if ? to 10", "down": "%s down if ? to 10", "alarm": "alarm %s if ? \"%s\"", "move": "%s = 0"}[kind]
	var body: String = text.strip_edges(false, true)
	return ["%s%s\n" % [body + "\n" if body != "" else "", row % ([name, name.capitalize()] if kind == "alarm" else [name])], (body.count("\n") + 2) if body != "" else 1]


## Another kind of end for a rung: what decides over it stays.
static func change(text: String, line: int, kind: String, name: String) -> String:
	var r: Dictionary = rung_at(PlcText.read(text), line).duplicate(true)
	if r.is_empty():
		return text
	var cond: Dictionary = r["of"] if r["k"] == "coil" and (r["if"] as Dictionary).is_empty() else r["if"]
	r.merge({"name": name, "k": kind, "if": cond, "reset": r.get("reset", {}), "long": r.get("long", {"op": PlcText.PUSH, "x": 10, "w": "1s"}), "most": r.get("most", {"op": PlcText.PUSH, "x": 10, "w": "10"}), "says": r.get("says", "")}, true)
	if kind == "coil":
		r.merge({"of": cond, "if": {}}, true)
	return write(text, r)


static func remove(text: String, line: int) -> String:
	var rows: PackedStringArray = text.split("\n")
	rows.remove_at(line - 1)
	return "\n".join(rows)


## Changes places with the rung above or below: the order of the rungs is the order they are worked in.
static func move(text: String, line: int, by: int) -> Array:
	var lines: Array = PlcText.read(text).rungs.map(func(r: Dictionary) -> int: return r["line"])
	var to: int = lines.find(line) + by
	if to < 0 or to >= lines.size():
		return [text, line]
	var rows: PackedStringArray = text.split("\n")
	var row: String = rows[line - 1]
	rows[line - 1] = rows[lines[to] - 1]
	rows[lines[to] - 1] = row
	return ["\n".join(rows), lines[to]]


## A new name, below the last one of its sort of line. Gives the text or a reason in the second place.
static func declare(text: String, row: String) -> Array:
	var rows: PackedStringArray = text.split("\n")
	var last: int = 0
	for i in rows.size():
		if not PlcText._words(rows[i]).is_empty() and String(PlcText._words(rows[i])[0]) in ["in", "out", "bit", "num", "keep", "node", "key", "switch", "set", "list", "item"]:
			last = i + 1
	rows.insert(last, row)
	var out: String = "\n".join(rows)
	var bad: Array = PlcText.read(out).faults.filter(func(f: Array) -> bool: return f[0] == last + 1)
	return [out, ""] if bad.is_empty() else [text, bad[0][1]]


## Names that fit a place: yes and no, or numbers.
static func names(p: PlcText, type: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for n: String in p.tags:
		if p.tags[n]["t"] == type and p.tags[n]["k"] != "node" and not n.ends_with(".ok"):
			out.append(n)
	return out


## Those that no rung has yet, but for the kinds that share one.
static func free_ends(p: PlcText, kind: String) -> PackedStringArray:
	var had: Dictionary = {}
	for r: Dictionary in p.rungs:
		if r["k"] == "coil" or r["k"] in ["set", "reset"] and kind == "coil":
			had[r["name"]] = true
	return PackedStringArray(Array(ends(p, kind)).filter(func(n: String) -> bool: return not had.has(n)))


## Names a rung can end in.
static func ends(p: PlcText, kind: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for n: String in p.tags:
		var t: Dictionary = p.tags[n]
		if t["k"] in ["out", "var"] + (["far"] if kind in ["coil", "move"] else []) and t["t"] == ("n" if kind == "move" else "b"):
			out.append(n)
	return out
