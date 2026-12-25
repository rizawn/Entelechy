class_name SheetFlat
extends RefCounted
## Opens a sheet: modules become the parts inside them, single gates become real chips, nets become numbers.
## The solver, a board, a breadboard and the bill of materials all take what comes out of here, so that none of
## them can disagree with the drawing.
##
## flat: {parts: [{k, set, ...}], at: ["M1/R2" ...], on: [PackedInt32Array], nets: [names], ports: [{n, d, s, net}], gates, why}
##   nets 0 and 1 are "+" and "-";  gates: which drawn gate went into which chip, {"M1/U3": [part, unit]}

const DEEP: int = 8
const MOST: int = 400


static func of(s: Dictionary) -> Dictionary:
	var out: Dictionary = {"parts": [], "at": PackedStringArray(), "on": [], "nets": ["+", "-"], "ports": [], "gates": {}, "why": ""}
	var ids: Dictionary = {"+": 0, "-": 1}
	var loose: Dictionary = {} # chip -> gates of its kind that wait: [[units taken from], [pins on nets], path]
	_open(out, ids, loose, s, "", {}, 0)
	for chip: String in loose:
		_pack(out, chip, loose[chip])
	for q: Dictionary in s["ports"]:
		out["ports"].append({"n": q["n"], "d": q["d"], "s": q["s"], "net": _net(out, ids, q["n"])})
	if out["why"] == "" and (out["parts"] as Array).size() > MOST:
		out["why"] = "%d parts are too many: %d fit into one circuit" % [(out["parts"] as Array).size(), MOST]
	return out


static func _net(out: Dictionary, ids: Dictionary, name: String) -> int:
	if not ids.has(name):
		ids[name] = out["nets"].size()
		out["nets"].append(name)
	return ids[name]


## outer: net inside -> net outside, for the ports of a module.
static func _open(out: Dictionary, ids: Dictionary, loose: Dictionary, s: Dictionary, path: String, outer: Dictionary, deep: int) -> void:
	if out["why"] != "" or (out["parts"] as Array).size() > MOST:
		return
	for i in (s["parts"] as Array).size():
		var p: Dictionary = s["parts"][i]
		var kind: String = p["k"]
		var here: String = path + str(i + 1)
		var to: Callable = func(pin: String) -> String:
			var n: String = p["n"].get(pin, "")
			return "%s.%s" % [here, pin] if n == "" else n if n in ["+", "-"] else outer[n] if outer.has(n) else path + n
		if Sheet.is_module(kind):
			var id: String = kind.substr(2)
			var inner: Dictionary = Modules.sheet_of(id, int(p.get("rev", 0)), p.get("v", {}))
			if inner.is_empty():
				out["why"] = "%s is missing: %s" % [Modules.name_of(id), id]
				return
			if deep >= DEEP:
				out["why"] = "Modules inside of modules go %d deep, not more" % DEEP
				return
			var ends: Dictionary = {}
			for q: Dictionary in inner["ports"]:
				ends[q["n"]] = to.call(q["n"])
			_open(out, ids, loose, inner, here + "/", ends, deep + 1)
			if out["why"] != "":
				return
		elif Sheet.GATES.has(kind):
			var g: Dictionary = Sheet.GATES[kind]
			var on: Array = (g["pins"] as Array).map(func(pin: String) -> int: return _net(out, ids, to.call(pin)))
			loose.get_or_add(g["chip"], []).append([g["units"], on, here])
		else:
			var part: Dictionary = {"k": kind}
			for key: String in ["set", "text", "bits", "on"]:
				if p.has(key):
					part[key] = p[key]
			if kind == "microcontroller" and p.has("text"):
				part["cpu"] = ElExamples.compiled(p["text"])
			var on: PackedInt32Array = []
			var all: Array = ElParts.pins(kind)
			for k in all.size():
				on.append(_net(out, ids, "%s.%d" % [here, k] if all[k] == "NC" else to.call(all[k])))
			out["parts"].append(part)
			out["at"].append(here)
			out["on"].append(on)


## Puts waiting gates into chips. Inputs of a gate that is left over hang on minus, its output stays free.
static func _pack(out: Dictionary, chip: String, waiting: Array) -> void:
	var pins: Array = ElParts.pins(chip)
	var units: Dictionary = {} # first pin of a unit -> its pins, for all units of this chip
	for g: Dictionary in Sheet.GATES.values():
		if g["chip"] == chip:
			for u: Array in g["units"]:
				units[u[0]] = u
	while not waiting.is_empty():
		var free: Dictionary = units.duplicate()
		var on: PackedInt32Array = []
		on.resize(pins.size())
		on.fill(-1)
		on[pins.find("VCC")] = 0
		on[pins.find("GND")] = 1
		var rest: Array = []
		var inside: PackedStringArray = []
		for w: Array in waiting:
			var fits: Array = (w[0] as Array).filter(func(u: Array) -> bool: return free.has(u[0]))
			if fits.is_empty():
				rest.append(w)
				continue
			for k in (fits[0] as Array).size():
				on[pins.find(fits[0][k])] = w[1][k]
			free.erase(fits[0][0])
			inside.append(w[2])
			out["gates"][w[2]] = [out["parts"].size(), fits[0][0]]
		var into: Array = Chips.spec(chip)["in"].map(func(x: Array) -> String: return x[0])
		for k in pins.size():
			if on[k] < 0:
				if into.has(pins[k]):
					on[k] = 1
				else:
					on[k] = out["nets"].size()
					out["nets"].append("free %d.%s" % [out["parts"].size() + 1, pins[k]])
		out["parts"].append({"k": chip})
		out["at"].append(" ".join(inside))
		out["on"].append(on)
		waiting = rest


# ---------------------------------------------------------------- what follows from it

## {item: how many} of everything that is in it, modules opened and gates packed.
static func bill(flat: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for p: Dictionary in flat["parts"]:
		out[p["k"]] = int(out.get(p["k"], 0)) + 1
	return out


## The same circuit always has the same mark, wherever its parts stand and whatever its nets are called.
static func mark(s: Dictionary) -> String:
	var flat: Dictionary = of(s)
	if flat["why"] != "":
		return ""
	var number: Dictionary = {0: 0, 1: 1}
	var rows: PackedStringArray = []
	for q: Dictionary in flat["ports"]:
		number.get_or_add(q["net"], number.size())
		rows.append("%s %s %d %d" % [q["n"], q["d"], q["s"], number[q["net"]]])
	for i in (flat["parts"] as Array).size():
		var p: Dictionary = flat["parts"][i]
		var on: PackedStringArray = []
		for net: int in flat["on"][i]:
			on.append(str(number.get_or_add(net, number.size())))
		rows.append("%s %d %d %s %s %s" % [p["k"], int(p.get("set", 0)), int(p.get("bits", 0)), p.get("on", false), String(p.get("text", "")).sha256_text().left(8), " ".join(on)])
	return "\n".join(rows).sha256_text()


## A board design with these parts and nets, ports on their screws; the player or the router lays it out.
static func to_pcb(flat: Dictionary) -> Dictionary:
	var nets: Dictionary = {0: [[-1, 0]], 1: [[-1, 1]]}
	for q: Dictionary in flat["ports"]:
		if int(q["s"]) > 0:
			nets.get_or_add(q["net"], []).append([-1, 1 + int(q["s"])])
	var parts: Array = []
	for i in (flat["parts"] as Array).size():
		var p: Dictionary = (flat["parts"][i] as Dictionary).duplicate(true)
		p.erase("cpu")
		parts.append(p)
		var names: Array = ElParts.pins(p["k"])
		for k in names.size():
			if names[k] != "NC":
				nets.get_or_add(flat["on"][i][k], []).append([i, k])
	return {"parts": parts, "nets": nets.values().filter(func(x: Array) -> bool: return x.size() > 1), "w": Pcb.SIZES[1][0], "h": Pcb.SIZES[1][1], "layers": 2,
		"place": parts.map(func(_p: Dictionary) -> Array: return []), "tracks": [], "vias": []}


## The sheet on a breadboard, laid the way a player would; {} when it does not fit on `board`.
static func to_bread(flat: Dictionary, board: String) -> Dictionary:
	var word: Dictionary = {0: "+", 1: "-"}
	for q: Dictionary in flat["ports"]:
		if int(q["s"]) > 0 and not word.has(q["net"]):
			word[q["net"]] = str(q["s"])
	var count: Dictionary = {}
	for on: PackedInt32Array in flat["on"]:
		for n: int in on:
			count[n] = int(count.get(n, 0)) + 1
	var rows: Array = []
	for i in (flat["parts"] as Array).size():
		var names: PackedStringArray = []
		for n: int in flat["on"][i]:
			names.append(word[n] if word.has(n) else "." if count[n] < 2 else "n%d" % n)
		rows.append([flat["parts"][i]["k"], int(flat["parts"][i].get("set", 0)), " ".join(names)])
	var d: Dictionary = ElExamples.build(rows, board)
	for i in (d.get("parts", []) as Array).size():
		for key: String in ["text", "bits", "on", "cpu"]:
			if flat["parts"][i].has(key):
				d["parts"][i][key] = flat["parts"][i][key]
	return d
