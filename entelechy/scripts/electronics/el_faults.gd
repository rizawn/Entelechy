class_name ElFaults
extends RefCounted
## Says in plain words what is wrong with a board: from its wiring, and from what the last run showed.

const MOST: int = 8


## names: node -> what to call it. supply: [plus, minus] nodes of what feeds the board, or nothing.
static func of(c: ElCircuit, supply: PackedInt32Array = []) -> PackedStringArray:
	var out: PackedStringArray = []
	var on: Dictionary = {} # node -> [[part, pin]]
	for i in c.parts.size():
		for k in c.pins[i].size():
			on.get_or_add(c.pins[i][k], []).append([i, k])
	for t: Array in c.ties:
		for n: int in t[1]:
			on.get_or_add(n, []).append([-1, 0])
	if c.status > 0:
		out.append("The circuit: %s" % ElCircuit.STATUS[c.status])
	if supply.size() == 2 and supply[0] == supply[1]:
		out.append("Short circuit: plus and minus of the supply are joined")
	for i in c.tie_seen.size():
		if c.ties[i][0] == ElParts.SOURCE and float(c.ties[i][2][2] if (c.ties[i][2] as Array).size() > 2 else 0.0) > 0.0 and absf(c.tie_seen[i]["a"]) > 0.97 * float(c.ties[i][2][2]):
			out.append("The supply gives all it can, %.2f A: short circuit or too much on it" % absf(c.tie_seen[i]["a"]))
	for i in c.parts.size():
		if out.size() >= MOST:
			break
		var p: Dictionary = c.parts[i]
		var e: Dictionary = ElParts.of(p["k"])
		var name: String = "%s %d" % [e["name"], i + 1]
		if p.get("burnt", false):
			out.append("%s has burnt out: take it off" % name)
			continue
		if i < c.seen.size() and c.strain(i) > 1.02:
			out.append("%s is overloaded: %s" % [name, _why(c, i, e)])
		elif e["as"] == "chip":
			_chip(c, i, e, on, name, out)
		elif i < c.seen.size() and e["as"] == "led" and c.seen[i]["v"] < -1.5:
			out.append("%s is the wrong way round: current goes in at A" % name)
		var loose: PackedStringArray = []
		for k in c.pins[i].size():
			if (on[c.pins[i][k]] as Array).size() < 2 and not e["pins"][k] == "NC" and not e["as"] in ["chip", "leds", "dip", "sink", "relay", "bridge"]:
				loose.append(str(e["pins"][k]))
		if not loose.is_empty():
			out.append("%s: nothing is joined to %s" % [name, " and ".join(loose)])
	return out


static func _why(c: ElCircuit, i: int, e: Dictionary) -> String:
	var s: Dictionary = c.seen[i]
	if e["as"] == "c" and s["v"] < -1.0:
		return "its plus is on the minus side"
	if e["as"] == "chip":
		return "its supply is the wrong way round" if c.supply(i) < 0.0 else "%.1f V are too much for it" % c.supply(i)
	if e["as"] == "c":
		return "%.0f V across it, made for %.0f" % [s["rms"], e["v"]]
	if e.has("a") and s["peak"] > e["a"]:
		return "%s through it, made for %s" % [ElParts.figure(s["peak"], "A"), ElParts.figure(e["a"], "A")]
	return "it has to get rid of %s" % ElParts.figure(s["w"], "W")


static func _chip(c: ElCircuit, i: int, e: Dictionary, on: Dictionary, name: String, out: PackedStringArray) -> void:
	var names: Array = e["pins"]
	for pin: String in ["VCC", "GND"]:
		if (on[c.pins[i][names.find(pin)]] as Array).size() < 2:
			out.append("%s has no supply: nothing is joined to %s" % [name, pin])
			return
	if c.state.is_empty():
		return
	if c.supply(i) < Chips.LEAST:
		out.append("%s has only %.1f V, it needs %.0f" % [name, c.supply(i), Chips.LEAST])
		return
	var s: Dictionary = Chips.spec(e["chip"])
	var loose: PackedStringArray = []
	for x: Array in s["in"]:
		var pin: int = names.find(x[0])
		if (on[c.pins[i][pin]] as Array).size() < 2 and not loose.has(x[0]) and not x[0] == "SER" and (s["out"] as Array).all(func(y: Array) -> bool: return y[0] != x[0]):
			loose.append(x[0])
	if not loose.is_empty() and _used(c, i, on, loose, names):
		out.append("%s: input %s floats, tie it to plus or minus" % [name, ", ".join(loose.slice(0, 4))])
	for x: Array in s["out"]:
		var pin: int = names.find(x[0])
		if pin < 0 or not c.level(i, x[0]) in [0, 1]:
			continue
		for other: Array in on[c.pins[i][pin]]:
			if (other[0] > i or (other[0] == i and other[1] > pin)) and ElParts.of(c.parts[other[0]]["k"])["as"] == "chip":
				var against: int = c.level(other[0], ElParts.pins(c.parts[other[0]]["k"])[other[1]])
				var drives: bool = (Chips.spec(ElParts.of(c.parts[other[0]]["k"])["chip"])["out"] as Array).any(func(y: Array) -> bool: return y[0] == ElParts.pins(c.parts[other[0]]["k"])[other[1]])
				if drives and against in [0, 1] and against != c.level(i, x[0]):
					out.append("%s: %s and %s of %s drive the same line against each other" % [name, x[0], ElParts.pins(c.parts[other[0]]["k"])[other[1]], "it" if other[0] == i else "%s %d" % [ElParts.of(c.parts[other[0]]["k"])["name"], other[0] + 1]])
					return


## Of a chip with four gates only those in use need their inputs: an input counts when its output leads somewhere.
static func _used(c: ElCircuit, i: int, on: Dictionary, loose: PackedStringArray, names: Array) -> bool:
	var s: Dictionary = Chips.spec(ElParts.of(c.parts[i]["k"])["chip"])
	var reach: Dictionary = {} # wires that a floating input can reach
	for x: Array in s["in"]:
		if loose.has(x[0]):
			reach[x[1]] = true
	for _round in 12:
		var before: int = reach.size()
		for g: Array in s["gates"]:
			if (g[1] as Array).any(func(w: int) -> bool: return reach.has(w)):
				reach[g[2]] = true
		if reach.size() == before:
			break
	return (s["out"] as Array).any(func(y: Array) -> bool:
		var pin: int = names.find(y[0])
		return reach.has(y[1]) and pin >= 0 and (on[c.pins[i][pin]] as Array).size() > 1)
