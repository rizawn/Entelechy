class_name ElHouse
extends RefCounted
## A breadboard or a finished board while it works, on an electronics workbench or in a housing. Its supply comes
## out of the store that the power network fills (ElPorts), its screws are the signal posts of the machine.
##
## building: bread: a Bread design, or made: item of a finished board with live: its parts
##   rack: up to four finished boards, see ElRack
##   lab: {volts, amps, on, in: [what each signal screw gets], hz, peak, shape}   only on a workbench
##   rel: contacts that are closed, one bit each;  core: what the circuit remembers, for the save

const WATCH: int = 0 # what a signal screw of a workbench gets
const LOWER: int = 1
const UPPER: int = 2
const WAVE: int = 3
const MODES: PackedStringArray = ["watch", "low", "high", "generator"]
const SHAPES: PackedStringArray = ["sine", "square"]
const LAB: Dictionary = {"volts": 9.0, "amps": 0.5, "on": false, "in": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "hz": 10.0, "peak": 1.0, "shape": 0}
const BOARD_A: float = 3.0
const SAMPLES: int = 200 # of each probe in a tenth of a second
const KEEP: int = 20000

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var c: ElCircuit = ElCircuit.new()
var bench: bool = false
var strip: PackedInt32Array = []
var modules: PackedInt32Array = [] # relay boards, their contacts are K1 to K4
var brains: Dictionary = {} # microcontroller -> whether a serial interface hangs on it
var said: Dictionary = {} # microcontroller -> what it wrote on its terminal
var budget: int = 3000
var probes: PackedInt32Array = [] # nodes an instrument is clipped to, see listen()
var traces: Array[PackedFloat32Array] = [] # what they showed, SAMPLES for each step, the last KEEP

var _tie_of: Dictionary = {} # signal post -> tie
var _dark: float = 9.0
var _still: int = 0 # steps in which nothing changed
var _asked: Array = [] # what went into the last step


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]
	bench = b["kind"] == "electronics_workbench"
	setup()
	c.restore(b.get("core", ""))
	if not c.state.is_empty():
		_dark = 0.0


static func lab_of(building: Dictionary) -> Dictionary:
	return LAB.merged(building.get("lab", {}), true)


## Parts, nodes of their pins and of the screws: {parts, pins, strip, count}, {} without a board.
static func layout(building: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if building.has("bread"):
		out = Bread.nets(building["bread"], ElExamples.SCREWS.size())
		out["parts"] = building["bread"]["parts"]
	elif building.has("made"):
		var d: Dictionary = Designs.of(building["made"])
		if d.is_empty():
			return {}
		out = Pcb.nodes(d["pcb"])
		out["parts"] = building["live"]
		out["cool"] = _cool(d["pcb"])
	elif building.has("rack"):
		out = ElRack.layout(building["rack"])
	return out


static func _cool(pcb: Dictionary) -> PackedFloat32Array:
	var out: PackedFloat32Array = []
	out.resize((pcb["parts"] as Array).size())
	out.fill(Pcb.stuff_of(pcb)["cool"])
	return out


## Call when the board, its parts or the cables changed.
func setup() -> void:
	var n: Dictionary = layout(b)
	if n.is_empty():
		n = {"parts": [], "pins": [], "strip": PackedInt32Array(range(ElExamples.SCREWS.size())), "count": ElExamples.SCREWS.size()}
	strip = n["strip"]
	var ties: Array = [[ElParts.SOURCE, [strip[0], strip[1]], [0.0, 0.05, 1.0, 0.0, 0.0]]]
	if bench:
		ties.append([ElParts.SOURCE, [strip[14], strip[15]], [0.0, 0.5, 0.0, 16.97, 50.0]])
		ties.append([ElParts.SOURCE, [strip[16], strip[1]], [0.0, 50.0, 0.0, 1.0, 10.0]])
	var tied: Dictionary = plant.current.tied(cell)
	_tie_of.clear()
	for i in 12:
		if (bench or tied.has(EraFour.FIRST_SIGNAL + i)) and strip[2 + i] != strip[1]:
			_tie_of[i] = ties.size()
			ties.append([ElParts.SOURCE, [strip[2 + i], strip[1]], [0.0, 1.0e7, 0.0, 0.0, 0.0]])
	c.setup(n["parts"], n["pins"], ties, n["count"])
	c.cool = n.get("cool", PackedFloat32Array())
	modules = []
	brains = {}
	for i in (n["parts"] as Array).size():
		match n["parts"][i]["k"]:
			"relay_board":
				modules.append(i)
			"microcontroller":
				var line: int = n["pins"][i][ElParts.pins("microcontroller").find("SER")]
				brains[i] = range((n["parts"] as Array).size()).any(func(j: int) -> bool: return n["parts"][j]["k"] == "serial_interface" and n["pins"][j][0] == line)
	_still = 0


## Whether its supply is there.
func fed() -> bool:
	return float(b.get("heat", 0.0)) > 0.02 and not b.get("tripped", false) and (not bench or lab_of(b)["on"])


func step(dt: float) -> void:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	var alive: bool = fed() or (bench and lab_of(b)["on"])
	_dark = 0.0 if alive else _dark + dt
	if _dark > 0.5: # everything has run empty
		if not c.state.is_empty() or int(b.get("rel", 0)) != 0:
			go_dark(p)
		return
	var ask: Array = _feed(p)
	var felt: Array = [ask, plant.boards.light(cell) if bench else 0.0, snappedf(plant.boards.warmth(cell), 0.1)]
	if _still >= 5 and felt == _asked and probes.is_empty():
		_book(dt) # it takes what it took before
		return
	_asked = felt
	var before: PackedFloat64Array = c.state
	for t in ask.size():
		c.tie(t, ask[t])
	c.env["light"] = felt[1]
	c.env["temp"] = felt[2]
	c.run(dt, budget, 0 if probes.is_empty() else SAMPLES, probes)
	_record()
	_book(dt)
	if p != null:
		for i: int in _tie_of:
			if i < p.posts.size() and plant.current.tied(cell).has(EraFour.FIRST_SIGNAL + i):
				p.posts[i].after_board(c.tie_seen[_tie_of[i]]["v"], c.tie_seen[_tie_of[i]]["a"])
	_switch()
	for i: int in c.processors:
		for code: int in (c.processors[i] as Processor).take(Processor.SCREEN):
			said[i] = ElCircuit.scroll(said.get(i, ""), code, 32, 12)
	_still = _still + 1 if _rests(before) else 0


## Volts and ohms at every tie: supply, transformer, generator, signals.
func _feed(p: CircuitNet.Part) -> Array:
	var lab: Dictionary = lab_of(b)
	var tools: Array = b.get("tools", [])
	var watts: float = float(b.get("heat", 0.0)) / ElPorts.STEP
	var on: bool = watts > 0.2 and not b.get("tripped", false)
	var out: Array = []
	if bench:
		var v: float = lab["volts"] if on and lab["on"] and tools.has("lab_supply") else 0.0
		out.append([v, 0.05 if v > 0.0 else 1.0e6, minf(lab["amps"], watts / maxf(v, 1.0)) if v > 0.0 else 0.0])
		out.append([0.0, 0.5, 0.0, 16.97 if on and lab["on"] else 0.0, 50.0])
		var gen: bool = on and lab["on"] and tools.has("function_generator")
		out.append([0.0, 50.0, 0.0, lab["peak"] if gen else 0.0, lab["hz"] * (-1.0 if int(lab["shape"]) == 1 else 1.0)])
	else:
		out.append([EraFour.GIVES if on else 0.0, 0.05, clampf(watts / EraFour.GIVES, 0.001, BOARD_A * (EraFive.RACK if b.has("rack") else 1))])
	var tied: Dictionary = plant.current.tied(cell) if p != null else {}
	for i: int in _tie_of:
		if p != null and i < p.posts.size() and tied.has(EraFour.FIRST_SIGNAL + i):
			out.append([snappedf(p.posts[i].board_e, 1.0e-4), p.posts[i].board_r])
			continue
		var gets: int = lab["in"][i] if bench and on else WATCH
		out.append([lab["volts"], 100.0] if gets == UPPER else [0.0, 100.0] if gets == LOWER else [0.0, 1.0e7])
	return out


## What the board used comes out of the store.
func _book(dt: float) -> void:
	var used: float = 0.0
	for t in (3 if bench else 1):
		used += maxf(-float(c.tie_seen[t]["w"]), 0.0) if t < c.tie_seen.size() else 0.0
	b["heat"] = maxf(float(b.get("heat", 0.0)) - used * dt * (1.3 if bench else 1.0), 0.0)
	b["took"] = used


func _switch() -> void:
	var now: int = 0
	for k in mini(modules.size(), int(EraThree.el_of(b["kind"]).get("relays", 0))):
		now |= int(c.parts[modules[k]].get("in", false)) << k
	plant.boards.contacts(cell, b, now, not c.processors.is_empty())


## Whether the circuit stands still, so that it need not be worked out again until something reaches it.
func _rests(before: PackedFloat64Array) -> bool:
	if c.restless or c._a[4] > 0.0 or before.size() != c.state.size() or c.status != 0 or (bench and lab_of(b)["on"]):
		return false
	if c.parts.any(func(p: Dictionary) -> bool: return p.has("hot") or float(p.get("push", 0.0)) > 0.0): # it is getting too hot, or a button is on its way back
		return false
	for i in range(1, before.size()):
		if absf(before[i] - c.state[i]) > 1.0e-5:
			return false
	return true


func go_dark(p: CircuitNet.Part) -> void:
	c.state = []
	for i: int in c.processors:
		(c.processors[i] as Processor).reset()
	said.clear()
	c.texts.clear()
	c.seen.clear()
	for k in traces.size():
		traces[k] = PackedFloat32Array()
	b["took"] = 0.0
	for part: Dictionary in c.parts:
		part.erase("in")
	plant.boards.contacts(cell, b, 0, not c.processors.is_empty())
	if p != null:
		for x: ElPost in p.posts:
			x.let_go()
	_still = 0
	_asked = []


## Volts of a signal screw against minus.
func screw(i: int) -> float:
	return c.volts(strip[i]) - c.volts(strip[1])


func wake() -> void:
	_still = 0


func keep() -> void:
	var core: String = c.keep()
	if core != "":
		b["core"] = core
	else:
		b.erase("core")


## Clips instruments to these nodes; the same ones again change nothing.
func listen(nodes: PackedInt32Array) -> void:
	if nodes == probes:
		return
	probes = nodes
	traces.clear()
	for _i in nodes.size():
		traces.append(PackedFloat32Array())


func _record() -> void:
	var n: int = probes.size()
	if n == 0 or c.trace.is_empty():
		return
	var zero: float = c.volts(strip[1])
	for k in n:
		var line: PackedFloat32Array = traces[k]
		for i in range(k, c.trace.size(), n):
			line.append(c.trace[i] - zero)
		traces[k] = line.slice(-KEEP) if line.size() > KEEP else line


# ---------------------------------------------------------------- data cable, see DataNet

func post() -> Array:
	var out: Array = []
	for i: int in brains:
		if c.processors.has(i):
			var says: Array = (c.processors[i] as Processor).post()
			if brains[i]:
				out.append_array(says)
	return out


func hear(_from: int, code: int) -> void:
	for i: int in brains:
		if brains[i] and c.processors.has(i):
			(c.processors[i] as Processor).hear(Processor.HEARS, code)
