class_name SheetEdit
extends RefCounted
## What can be done to a drawing, and undone. No window is needed for it; SheetPage only decides when.

const STEPS: int = 60

var d: Dictionary = {} # the design whose draft is open
var back: Array = [] # drawings as they were
var forth: Array = []
var kept: Dictionary = {} # copied parts: {parts, ports}


func open(design: Dictionary) -> void:
	if not is_same(d, design):
		back.clear()
		forth.clear()
	d = design


func s() -> Dictionary:
	return d["sheet"]


## To be called before anything is changed.
func mark() -> void:
	back.append(s().duplicate(true))
	if back.size() > STEPS:
		back.pop_front()
	forth.clear()


## A mark that turned out to be for nothing.
func unmark() -> void:
	back.pop_back()


func undo() -> bool:
	return _go(back, forth)


func redo() -> bool:
	return _go(forth, back)


func _go(from: Array, to: Array) -> bool:
	if from.is_empty():
		return false
	to.append(s().duplicate(true))
	d["sheet"] = from.pop_back()
	return true


# ---------------------------------------------------------------- parts and ports

## A part as it comes out of the palette: usual value, supply on its supply pins.
static func fresh(kind: String, v: Dictionary = {}) -> Dictionary:
	var p: Dictionary = {"k": kind, "x": 0, "y": 0, "r": 0, "n": {}}
	if Sheet.is_module(kind):
		var id: String = kind.substr(2)
		p["v"] = Modules.values(id, v)
		p["rev"] = 0 if Modules.official(id) else int(SheetDesigns.last(Designs.sheet_design(id)).get("n", 0))
	elif not Sheet.GATES.has(kind):
		if ElParts.of(kind).has("sets"):
			p["set"] = int(ElParts.USUAL.get(kind, 0))
		for pin: String in Sheet.pins(p):
			if SheetText.FEEDS.has(pin):
				p["n"][pin] = SheetText.FEEDS[pin]
	return p


func add(p: Dictionary) -> int:
	if (s()["parts"] as Array).size() >= Sheet.PARTS_MAX:
		return -1
	mark()
	s()["parts"].append(p.duplicate(true))
	return (s()["parts"] as Array).size() - 1


func add_port(dir: String, x: int, y: int) -> int:
	if (s()["ports"] as Array).size() >= Sheet.PORTS_MAX:
		return -1
	mark()
	var used: Array = (s()["ports"] as Array).map(func(q: Dictionary) -> int: return q["s"])
	var screw: int = range(1, 13).filter(func(k: int) -> bool: return not used.has(k)).front() if used.filter(func(k: int) -> bool: return k > 0).size() < 12 else 0
	var names: Dictionary = Sheet.nets(s())
	var word: String = ""
	for k in 1000:
		word = "%s%s" % [{"in": "IN", "out": "OUT", "io": "IO"}[dir], "" if k == 0 else str(k + 1)]
		if not names.has(word):
			break
	s()["ports"].append({"n": word, "d": dir, "s": screw, "x": x, "y": y})
	return (s()["ports"] as Array).size() - 1


## Takes away what is chosen: numbers of parts, -1 - i for ports.
func remove(chosen: Array) -> void:
	mark()
	var parts: Array = chosen.filter(func(i: int) -> bool: return i >= 0)
	var ports: Array = chosen.filter(func(i: int) -> bool: return i < 0).map(func(i: int) -> int: return -1 - i)
	for list: Array in [parts, ports]:
		list.sort()
		list.reverse()
	for i: int in ports: # its net keeps living under another name when parts hang on it
		var net: String = s()["ports"][i]["n"]
		s()["ports"].remove_at(i)
		Sheet.rename_net(s(), net, Sheet.new_net(s()))
	for i: int in parts:
		s()["parts"].remove_at(i)


func shift(chosen: Array, by: Vector2i) -> void:
	for i: int in chosen:
		var o: Dictionary = s()["parts"][i] if i >= 0 else s()["ports"][-1 - i]
		o["x"] = clampi(int(o["x"]) + by.x, -Sheet.WIDE, Sheet.WIDE)
		o["y"] = clampi(int(o["y"]) + by.y, -Sheet.WIDE, Sheet.WIDE)


func turn(chosen: Array) -> void:
	mark()
	for i: int in chosen:
		if i >= 0:
			s()["parts"][i]["r"] = (int(s()["parts"][i]["r"]) + 1) % 4


func copy(chosen: Array) -> void:
	kept = {"parts": chosen.filter(func(i: int) -> bool: return i >= 0).map(func(i: int) -> Dictionary: return s()["parts"][i].duplicate(true))}


## Puts the copied parts down again; lines between them are kept under new names, lines to others are not.
func paste(by: Vector2i) -> Array:
	if (kept.get("parts", []) as Array).is_empty() or (s()["parts"] as Array).size() + (kept["parts"] as Array).size() > Sheet.PARTS_MAX:
		return []
	mark()
	var count: Dictionary = {}
	for p: Dictionary in kept["parts"]:
		for net: String in p["n"].values():
			count[net] = int(count.get(net, 0)) + 1
	var to: Dictionary = {"+": "+", "-": "-"}
	var out: Array = []
	for p: Dictionary in kept["parts"]:
		var q: Dictionary = p.duplicate(true)
		q["x"] = clampi(int(q["x"]) + by.x, -Sheet.WIDE, Sheet.WIDE)
		q["y"] = clampi(int(q["y"]) + by.y, -Sheet.WIDE, Sheet.WIDE)
		for pin: String in p["n"]:
			var net: String = p["n"][pin]
			if not to.has(net) and count[net] > 1:
				to[net] = Sheet.new_net({"parts": s()["parts"] + [{"n": to}], "ports": s()["ports"]})
			if to.has(net):
				q["n"][pin] = to[net]
			else:
				q["n"].erase(pin)
		s()["parts"].append(q)
		out.append((s()["parts"] as Array).size() - 1)
	return out


# ---------------------------------------------------------------- nets

func join(a: Array, b: Array) -> String:
	mark()
	var why: String = Sheet.join(s(), a, b)
	if why != "":
		unmark()
	return why


## Hangs one pin on the supply, or on a net by name.
func hang(end: Array, net: String) -> String:
	if end[0] < 0:
		return "The input or output has the net of its own name"
	var name: String = Sheet.clean(net)
	mark()
	if name == "":
		s()["parts"][end[0]]["n"].erase(end[1])
	else:
		s()["parts"][end[0]]["n"][end[1]] = name
	return ""


func rename(old: String, to: String) -> String:
	var name: String = Sheet.clean(to)
	if name == "" or name in ["+", "-"]:
		return "That cannot be a name"
	if name == old:
		return ""
	if Sheet.nets(s()).has(name):
		return "There is a net %s already" % name
	if old in ["+", "-"]:
		return "The supply keeps its name"
	mark()
	var q: Dictionary = Sheet.port(s(), old)
	if not q.is_empty():
		q["n"] = name
	Sheet.rename_net(s(), old, name)
	return ""


func set_value(i: int, key: String, x: Variant) -> void:
	mark()
	s()["parts"][i][key] = x


func set_port(i: int, key: String, x: Variant) -> void:
	mark()
	s()["ports"][i][key] = x


func arrange() -> void:
	mark()
	SheetLayout.arrange(s())


## Opens a module where it stands: its parts come onto the sheet. "" or why not.
func unfold(i: int) -> String:
	var p: Dictionary = s()["parts"][i]
	if not Sheet.is_module(p["k"]):
		return "Only a module can be opened"
	var inner: Dictionary = Modules.sheet_of((p["k"] as String).substr(2), int(p.get("rev", 0)), p.get("v", {}))
	if inner.is_empty():
		return "It is missing"
	if (s()["parts"] as Array).size() + (inner["parts"] as Array).size() > Sheet.PARTS_MAX:
		return "Its parts do not fit on this sheet"
	mark()
	var to: Dictionary = {"+": "+", "-": "-"}
	for q: Dictionary in inner["ports"]:
		to[q["n"]] = p["n"].get(q["n"], "")
	s()["parts"].remove_at(i)
	for r: Dictionary in inner["parts"]:
		var q: Dictionary = r.duplicate(true)
		q["x"] = clampi(int(q["x"]) + int(p["x"]), -Sheet.WIDE, Sheet.WIDE)
		q["y"] = clampi(int(q["y"]) + int(p["y"]), -Sheet.WIDE, Sheet.WIDE)
		for pin: String in r["n"]:
			var net: String = r["n"][pin]
			if to.get(net, "") == "":
				to[net] = Sheet.new_net({"parts": s()["parts"] + [q, {"n": to}], "ports": s()["ports"]})
			q["n"][pin] = to[net]
		s()["parts"].append(q)
	return ""


## Every gate drawn singly as NAND gates that do the same. How many were replaced.
func to_nand() -> int:
	var ways: Dictionary = {"g:not": "nand A A Y", "g:and": "nand A B x\nnand x x Y", "g:or": "nand A A a\nnand B B b\nnand a b Y", "g:nor": "nand A A a\nnand B B b\nnand a b x\nnand x x Y",
		"g:xor": "nand A B m\nnand A m a\nnand B m b\nnand a b Y", "g:xnor": "nand A B m\nnand A m a\nnand B m b\nnand a b x\nnand x x Y"}
	var found: Array = (s()["parts"] as Array).filter(func(p: Dictionary) -> bool: return ways.has(p["k"]))
	if found.is_empty():
		return 0
	mark()
	for p: Dictionary in found:
		(s()["parts"] as Array).erase(p)
		var to: Dictionary = {}
		for pin: String in ["A", "B", "Y"]:
			to[pin] = p["n"].get(pin, "")
		var k: int = 0
		for r: Dictionary in SheetText.read(ways[p["k"]])["sheet"]["parts"]:
			for pin: String in r["n"]:
				var net: String = r["n"][pin]
				if not to.has(net):
					to[net] = Sheet.new_net({"parts": s()["parts"] + [r, {"n": to}], "ports": s()["ports"]})
				r["n"][pin] = to[net]
			r["x"] = int(p["x"]) + (k / 2) * 8
			r["y"] = int(p["y"]) + (k % 2) * 5
			k += 1
			s()["parts"].append(r)
	return found.size()
