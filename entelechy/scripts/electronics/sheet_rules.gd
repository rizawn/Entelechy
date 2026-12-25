class_name SheetRules
extends RefCounted
## What is wrong with a drawn circuit before anybody asks whether it does its work: pins without a net, outputs
## against each other, no supply, modules that are missing. Then a second of current shows what would burn.
## It is no test: a circuit without a fault here may still do something else than was meant.
##
## finding: {hard, say, part, net}   hard: no revision can be made of it;  part: number on the sheet or -1

const MOST: int = 40
const HALF: Array = ["dip", "leds", "sink", "relay", "bridge", "module"] # parts of which one may use a half



static func of(s: Dictionary, self_id: String = "") -> Array:
	var out: Array = []
	if (s["parts"] as Array).is_empty():
		_say(out, true, "The sheet is empty")
		return out
	_modules(out, s, self_id)
	_ports(out, s)
	if out.any(func(f: Dictionary) -> bool: return f["hard"]):
		return out # what is inside of them cannot be asked
	_pins(out, s)
	_drivers(out, s)
	if not out.any(func(f: Dictionary) -> bool: return f["hard"]):
		_current(out, s)
	return out


static func hard(all: Array) -> int:
	return all.filter(func(f: Dictionary) -> bool: return f["hard"]).size()


static func _say(out: Array, is_hard: bool, say: String, part: int = -1, net: String = "") -> void:
	if out.size() < MOST:
		out.append({"hard": is_hard, "say": say, "part": part, "net": net})


static func title(s: Dictionary, i: int) -> String:
	return "%s %d" % [Sheet.name_of(s["parts"][i]), i + 1]


static func _modules(out: Array, s: Dictionary, self_id: String) -> void:
	for i in (s["parts"] as Array).size():
		var p: Dictionary = s["parts"][i]
		if not Sheet.is_module(p["k"]):
			continue
		var id: String = (p["k"] as String).substr(2)
		if Modules.sheet_of(id, int(p.get("rev", 0)), p.get("v", {})).is_empty():
			_say(out, true, "%s: revision %d of it is not in this world" % [title(s, i), int(p.get("rev", 0))] if not Modules.official(id) else "%s is missing" % title(s, i), i)
			continue
		if Modules.official(id) and BlueprintBook.rule(id, p.get("v", {})) != "":
			_say(out, true, "%s: %s" % [title(s, i), BlueprintBook.rule(id, p.get("v", {}))], i)
		var pins: PackedStringArray = Sheet.pins(p)
		for pin: String in p["n"]:
			if not pins.has(pin):
				_say(out, true, "%s has no pin %s any more: take the line off" % [title(s, i), pin], i, p["n"][pin])
	var way: Array = Modules.circle(s, self_id)
	if not way.is_empty():
		_say(out, true, "It contains itself: %s" % " in ".join(way.map(func(id: String) -> String: return Modules.name_of(id))))


static func _ports(out: Array, s: Dictionary) -> void:
	var on: Dictionary = Sheet.nets(s)
	var screws: Dictionary = {}
	for q: Dictionary in s["ports"]:
		if int(q["s"]) > 0 and screws.has(q["s"]):
			_say(out, true, "%s and %s both want screw %d" % [screws[q["s"]], q["n"], q["s"]], -1, q["n"])
		screws[q["s"]] = q["n"]
		if (on[q["n"]] as Array).size() < 2:
			_say(out, q["d"] == "out", "Nothing is joined to %s" % q["n"], -1, q["n"])
	if (s["ports"] as Array).is_empty():
		_say(out, false, "It has no input and no output: nothing can be tested or joined to it")


static func _pins(out: Array, s: Dictionary) -> void:
	var on: Dictionary = Sheet.nets(s)
	for i in (s["parts"] as Array).size():
		var p: Dictionary = s["parts"][i]
		var module: bool = Sheet.is_module(p["k"])
		var e: Dictionary = {} if module or Sheet.GATES.has(p["k"]) else ElParts.of(p["k"])
		var loose: PackedStringArray = []
		var floats: PackedStringArray = []
		for pin: String in Sheet.pins(p):
			var net: String = p["n"].get(pin, "")
			var alone: bool = net == "" or (on[net] as Array).size() < 2 and not net in ["+", "-"]
			if SheetText.FEEDS.has(pin) and not module:
				if net == "":
					_say(out, true, "%s has no supply: %s is free" % [title(s, i), pin], i)
				elif net == ("-" if SheetText.FEEDS[pin] == "+" else "+"):
					_say(out, true, "%s: %s stands on %s, that is the wrong way round" % [title(s, i), pin, net], i, net)
			elif alone and Sheet.way(p, pin) == "in":
				floats.append(pin)
			elif alone and Sheet.way(p, pin) == "" and not e.is_empty() and not HALF.has(e.get("as", "")) and e.get("as", "") != "chip":
				loose.append(pin)
		if not floats.is_empty():
			var used: bool = module or _matters(p, floats, on)
			if used:
				_say(out, not module, "%s: input %s floats. Join it to a signal, + or -" % [title(s, i), ", ".join(floats)], i)
		if not loose.is_empty():
			_say(out, Sheet.pins(p).size() < 3, "%s: nothing is joined to %s" % [title(s, i), " and ".join(loose)], i)


## A chip with four gates needs only the inputs of those whose output leads somewhere.
static func _matters(p: Dictionary, floats: PackedStringArray, on: Dictionary) -> bool:
	if Sheet.GATES.has(p["k"]):
		return true
	var e: Dictionary = ElParts.of(p["k"])
	var c: Dictionary = Chips.spec(e["chip"])
	var reach: Dictionary = {}
	for x: Array in c["in"]:
		if floats.has(x[0]) and x[0] != "SER":
			reach[x[1]] = true
	for _round in 12:
		var before: int = reach.size()
		for g: Array in c["gates"]:
			if (g[1] as Array).any(func(w: int) -> bool: return reach.has(w)):
				reach[g[2]] = true
		if reach.size() == before:
			break
	return (c["out"] as Array).any(func(y: Array) -> bool:
		var net: String = p["n"].get(y[0], "")
		return reach.has(y[1]) and net != "" and (on[net] as Array).size() > 1)


static func _drivers(out: Array, s: Dictionary) -> void:
	var on: Dictionary = Sheet.nets(s)
	var fed: Array = [false, false]
	for net: String in on:
		var strong: PackedStringArray = []
		var weak: int = 0
		var listens: Array = []
		var passive: bool = net in ["+", "-"]
		for end: Array in on[net]:
			if end[0] < 0:
				var d: String = s["ports"][end[1]]["d"]
				if d == "in":
					strong.append("the input %s" % net)
				passive = passive or d == "io"
				continue
			match Sheet.way(s["parts"][end[0]], end[1]):
				"out": strong.append("%s of %s" % [end[1], title(s, end[0])])
				"tri": weak += 1
				"in": listens.append(end)
				_: passive = true
		if net == "+" or net == "-":
			fed[0 if net == "+" else 1] = true
			if not strong.is_empty():
				_say(out, true, "%s stands on %s of the supply" % [strong[0], net], -1, net)
		elif strong.size() > 1 or not strong.is_empty() and weak > 0:
			_say(out, true, "%s and %s drive %s against each other" % [strong[0], strong[1] if strong.size() > 1 else "a three-state output", net], -1, net)
		elif strong.is_empty() and weak == 0 and not passive:
			for end: Array in listens.slice(0, 1):
				_say(out, not Sheet.is_module(s["parts"][end[0]]["k"]), "Nothing drives %s: %s of %s floats" % [net, end[1], title(s, end[0])], end[0], net)
			var q: Dictionary = Sheet.port(s, net)
			if not q.is_empty() and q["d"] == "out":
				_say(out, true, "Nothing drives the output %s" % net, -1, net)
	var own: bool = (s["parts"] as Array).any(func(p: Dictionary) -> bool: return Sheet.is_module(p["k"]) or Sheet.GATES.has(p["k"])) # they bring their supply with them
	var contacts: bool = (s["ports"] as Array).any(func(q: Dictionary) -> bool: return q["d"] == "io")
	for k in 2:
		if not fed[k] and not own:
			_say(out, not contacts, "Nothing stands on %s: %s" % [["+", "-"][k], ["there is no supply", "no current finds its way back"][k]], -1, ["+", "-"][k])


## Half a second with every input low and half a second with every input high.
static func _current(out: Array, s: Dictionary) -> void:
	var b: SheetBench = SheetBench.new(s)
	if b.why != "":
		_say(out, true, b.why)
		return
	var told: Dictionary = {}
	for high: float in [0.0, b.volts]:
		for q: Dictionary in s["ports"]:
			if q["d"] == "in":
				b.put(q["n"], high)
		b.run(0.5)
		if b.c.status > 0:
			_say(out, true, "The solver finds %s" % ElCircuit.STATUS[clampi(b.c.status, 0, 5)])
			return
		if absf(b.c.tie_seen[0]["a"]) > 2.9 and not told.has("short"):
			told["short"] = true
			_say(out, true, "It draws %.1f A, all a housing can give: a short circuit or far too much load" % absf(b.c.tie_seen[0]["a"]))
		for i in b.c.parts.size():
			var at: String = b.flat["at"][i]
			var p: Dictionary = b.c.parts[i]
			if told.has(at) or not (p.get("burnt", false) or i < b.c.seen.size() and b.c.strain(i) > 1.02):
				continue
			told[at] = true
			var drawn: int = at.get_slice(" ", 0).get_slice("/", 0).to_int() - 1
			_say(out, true, "%s takes too much with %s: %s" % [title(s, drawn) + (" (%s inside)" % ElParts.of(p["k"])["name"] if at.contains("/") else ""), "all inputs high" if high > 0.0 else "all inputs low", ElFaults._why(b.c, i, ElParts.of(p["k"]))], drawn)
