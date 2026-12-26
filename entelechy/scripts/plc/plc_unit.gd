class_name PlcUnit
extends RefCounted
## The processor of a modular controller at work. Ten times a second, or slower with a very long program: a picture of
## all inputs, every rung once, then the outputs all at once. Without current or a good program, or when it was
## stopped, every output is off. A new program only gets in while it is stopped.
##
## building: text: the program;  paused: stopped by hand;  kept: what stays without current;  memory: it holds a
##   memory module;  was: the program before this one

const PER_STEP: int = 1500 # orders in a tenth of a second
const SHOWS: int = 80 # last alarms it remembers

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var core: PlcCore = null
var row: Dictionary = {"slots": [], "all": [], "why": ""}
var talk: PlcTalk = PlcTalk.new()
var log_: Array = [] # [[time, name, came], ...] of alarms

var _on: bool = false
var _wait: int = 0
var _rang: Dictionary = {}


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]
	load_(b.get("text", ""))
	setup()


func setup() -> void:
	row = PlcRack.row(plant.session, cell)


func load_(text: String) -> void:
	core = PlcCore.new(PlcText.read(text))
	core.reset(b.get("kept", {}))
	talk = PlcTalk.new()
	_rang = {}
	for f: String in core.prog.far:
		var x: Array = core.prog.far[f]
		if core.prog.nodes.has(x[0]):
			(talk.tells if x[3] else talk.asks).get_or_add(core.prog.nodes[x[0]], {})[x[1]] = 0
	for name: String in core.prog.nodes:
		talk.asks.get_or_add(core.prog.nodes[name], {})


## A new program. "" or why not.
func deploy(text: String) -> String:
	if arrange(text):
		return ""
	if not b.get("paused", false) and good():
		return "Stop it first: a program is not changed while machines run by it"
	var p: PlcText = PlcText.read(text)
	if not p.good():
		return "Line %d: %s" % p.faults[0]
	if b.get("text", "") != text:
		b["was"] = b.get("text", "")
	b["text"] = text
	b["kept"] = core.kept(false)
	load_(text)
	plant.session.dirty = true
	plant.session.count_stat("plc_loaded", 1)
	return ""


## A text whose orders and names are the same, as when only its screen was arranged: the machines run on.
func arrange(text: String) -> bool:
	var p: PlcText = PlcText.read(text)
	if not good() or not p.good() or p.code != core.prog.code or p.tags != core.prog.tags:
		return false
	b["text"] = text
	core.prog = p
	plant.session.dirty = true
	return true


func good() -> bool:
	return core.prog.good() and not core.prog.rungs.is_empty()


func fed() -> bool:
	return ElGadgets.supplied(plant.current.by_cell.get(cell))


func runs() -> bool:
	return _on and good() and not b.get("paused", false)


func step(_dt: float) -> void:
	var on: bool = fed()
	if on != _on:
		_on = on
		if on:
			core.reset(b.get("kept", {}))
			_rang = {}
	if not runs():
		_outputs(false)
		return
	_wait -= 1
	if _wait > 0:
		return
	_wait = scan_steps()
	_look()
	core.scan(_wait)
	_let_go()
	_alarms()
	b["kept"] = core.kept(b.get("memory", false))
	_outputs(true)
	plant.session.count_stat("plc_scans", 1)


func scan_steps() -> int:
	return 1 + core.prog.code.size() / 2 / PER_STEP


func one_scan() -> void:
	if _on and good():
		_look()
		core.scan(1)
		_let_go()


## A key on the glass is a press and not a switch: it is on for one round.
func _let_go() -> void:
	for name: String in core.prog.tags:
		if core.prog.tags[name]["k"] == "key" or name == "ACK":
			core.put(name, 0)


# ---------------------------------------------------------------- the picture of the inputs

func _look() -> void:
	for name: String in core.prog.tags:
		var t: Dictionary = core.prog.tags[name]
		if t["k"] == "in":
			var c: Variant = module(t["slot"])
			var p: CircuitNet.Part = plant.current.by_cell.get(c) if c != null and fits(t) == "" else null
			var on: bool = ElGadgets.supplied(p)
			match String(t["how"]):
				"":
					core.vals[t["i"]] = int(on and ElGadgets.level(p, int(t["ch"]) + 1) == 1)
				"analog":
					var v: float = ElGadgets.at(p, int(t["ch"]) + 1) if on else 0.0
					core.vals[t["ok"]] = int(v >= 0.5 and v <= 9.8)
					if core.vals[t["ok"]] == 1: # a cut wire is no zero: the last good reading stays
						core.vals[t["i"]] = clampi(roundi((v - 1.0) * 125.0), 0, 1000)
				"count":
					core.vals[t["ok"]] = int(on)
					if on:
						core.vals[t["i"]] = (plant.session.buildings[c].get("counts", [0, 0, 0, 0]) as Array)[int(t["ch"]) - 1]
		elif t["k"] == "node":
			core.vals[t["i"]] = int(talk.alive(core.prog.nodes[name]))
	for f: String in core.prog.far:
		var x: Array = core.prog.far[f]
		if x[3]:
			talk.tells[core.prog.nodes[x[0]]][x[1]] = core.vals[x[2]]
		else:
			core.vals[x[2]] = talk.get_(core.prog.nodes[x[0]], x[1])


## Inputs of the program that nothing speaks on: no wire on the screw, no signal between 1 and 9 V, a node that is silent.
func unheard() -> PackedStringArray:
	var out: PackedStringArray = []
	for name: String in core.prog.tags:
		var t: Dictionary = core.prog.tags[name]
		if t["k"] == "node" and core.vals[t["i"]] == 0:
			out.append("no answer from %s, address %d" % [name, core.prog.nodes[name]])
		elif t["k"] == "in" and t["how"] != "count" and fits(t) == "":
			var c: Vector2i = module(t["slot"])
			if not Ports.wired(plant.session.buildings, c, int(t["ch"]) + 1):
				out.append("nothing is wired to module %d channel %d, %s" % [t["slot"], t["ch"], name])
			elif t["how"] == "analog" and core.vals[t["ok"]] == 0:
				out.append("%s gives no signal at module %d channel %d" % [name, t["slot"], t["ch"]])
	return out


func module(slot: int) -> Variant:
	return row["slots"][slot - 1] if slot >= 1 and slot <= (row["slots"] as Array).size() else null


## Why a line "in" or "out" has no module that fits, "" when it has.
func fits(t: Dictionary) -> String:
	var c: Variant = module(t["slot"])
	if c == null:
		return "there is no module %d" % t["slot"]
	var m: Array = PlcRack.MODULES[plant.session.buildings[c]["kind"]]
	if not (PlcText.MODULE[t["sort"]] as Array).has(m[0]):
		return "module %d is a %s" % [t["slot"], BuildingDB.display_name(plant.session.buildings[c]["kind"]).to_lower()]
	return "" if t["ch"] >= 1 and t["ch"] <= int(m[1]) else "module %d has %d channels" % [t["slot"], m[1]]


func _outputs(on: bool) -> void:
	var says: Dictionary = {}
	if on:
		for name: String in core.prog.tags:
			var t: Dictionary = core.prog.tags[name]
			if t["k"] == "out" and fits(t) == "":
				var v: int = core.vals[t["i"]]
				(says.get_or_add(module(t["slot"]), {}) as Dictionary)[int(t["ch"])] = EraFour.GIVES * v if t["how"] == "" else clampf(v / 100.0, 0.0, 10.0) if t["how"] == "analog" else 1.0 + 8.0 * clampf(v / 1000.0, 0.0, 1.0)
	for c: Vector2i in row["slots"]:
		var m: Dictionary = plant.session.buildings.get(c, {})
		var p: CircuitNet.Part = plant.current.by_cell.get(c)
		if m.is_empty() or p == null:
			continue
		var has: Dictionary = says.get(c, {}) if ElGadgets.supplied(p) else {}
		match String(m["kind"]):
			"plc_outputs", "plc_analog_out":
				p.gives.resize(PlcRack.MODULES[m["kind"]][1])
				for k in p.gives.size():
					p.gives[k] = has.get(k + 1, 0.0)
			"plc_relays":
				var now: int = 0
				for k in 4:
					now |= int(float(has.get(k + 1, 0.0)) > 1.0) << k
				plant.boards.contacts(c, m, now, true)


func _alarms() -> void:
	for name: String in core.prog.tags:
		if core.prog.tags[name]["k"] == "alarm":
			var now: int = core.vals[core.prog.tags[name]["i"]]
			if now != int(_rang.get(name, 0)):
				_rang[name] = now
				log_.append([plant.session.stats.get("seconds", 0), name, now == 1])
				log_ = log_.slice(-SHOWS)


# ---------------------------------------------------------------- others on the cable

func tag(name: String) -> Variant:
	if name == "RUNS":
		return int(runs())
	return core.get_(name) if core.place(name) >= 0 else null


func put_tag(name: String, v: int) -> bool:
	if not runs() or not PlcTalk.may_write(core.prog, name):
		return false
	var t: Dictionary = core.prog.tags[name]
	core.put(name, clampi(v, t.get("lo", -PlcText.BIG), t.get("hi", PlcText.BIG)) if t["t"] == "n" else int(v != 0))
	return true


## What goes out: by its own cable, or by a network port in its row when only that one reaches the address.
func post() -> Array:
	if not runs():
		return []
	var ports: Array = (row["all"] as Array).filter(func(c: Vector2i) -> bool: return plant.boards.runs.get(c) is NetPort)
	var own: Array = []
	for m: Array in talk.post():
		var by: int = -1 if plant.boards.data.finds(cell, m[0]) else ports.find_custom(func(c: Vector2i) -> bool: return plant.boards.data.finds(c, m[0]))
		if by < 0:
			own.append(m)
		else:
			(plant.boards.runs[ports[by]].out as Array).append(m)
	return own


func hear(_from: int, _code: int) -> void:
	pass


func hear_frame(from: int, frame: Dictionary) -> void:
	if runs():
		talk.hear(from, frame, self)


func keep() -> void:
	if runs():
		b["kept"] = core.kept(b.get("memory", false))


## In words.
func state() -> String:
	if not fed():
		return "NO SUPPLY: put a controller supply beside it, in the same row"
	if not core.prog.good():
		return "PROGRAM WITH MISTAKES: line %d, %s" % core.prog.faults[0]
	if not good():
		return "NO PROGRAM: click it to write one"
	if b.get("paused", false):
		return "STOPPED BY HAND: every output is off"
	for name: String in core.prog.tags:
		if core.prog.tags[name].has("slot"):
			var why: String = fits(core.prog.tags[name])
			if why != "":
				return "WRONG MODULE for %s: %s" % [name, why]
	var none: PackedStringArray = unheard()
	if row["why"] == "" and not none.is_empty():
		return "SENSOR MISSING: %s. The program runs on without" % "; ".join(none)
	return row["why"] if row["why"] != "" else "RUNS: %d rungs, a round every %.1f s, %d modules" % [core.prog.rungs.size(), scan_steps() * 0.1, (row["slots"] as Array).size()]
