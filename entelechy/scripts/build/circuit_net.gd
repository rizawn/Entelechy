class_name CircuitNet
extends RefCounted
## Who is wired to whom. Each part has posts, each cable joins posts core by core, and what lies between
## the posts of a part is a branch (EraThree says which). Circuits, below it, works them ten times a second.

const CONTACT_OHM: float = 0.001
const VOLTMETER_OHM: float = 1.0e5
const ROLLING: int = 1000 # index of what moves on rails
const SYNC_HZ: float = 2.2 # how close a second alternator has to be to join: as far as a governor lets it wander

enum {JOINT, LOAD, COIL, CAPACITOR, DC_MOTOR, MOTOR, MOTOR3, DYNAMO, ALTERNATOR, ALTERNATOR3, STEAM, BATTERY, CONTACT, TRAFO, TRAFO3, METER, CHARGER, DRAW, SENSOR, HOUSING, DRIVE, GADGET}
const TYPES: Dictionary = {"joint": JOINT, "load": LOAD, "coil": COIL, "capacitor": CAPACITOR, "dc_motor": DC_MOTOR, "motor": MOTOR, "motor3": MOTOR3, "dynamo": DYNAMO,
	"alternator": ALTERNATOR, "alternator3": ALTERNATOR3, "steam": STEAM, "battery": BATTERY, "contact": CONTACT, "trafo": TRAFO, "trafo3": TRAFO3, "meter": METER, "charger": CHARGER, "draw": DRAW,
	"sensor": SENSOR, "housing": HOUSING, "drive": DRIVE, "gadget": GADGET} # the last four: see ElPorts
const SOURCES: Array = [DYNAMO, ALTERNATOR, ALTERNATOR3, STEAM, BATTERY, CHARGER, HOUSING, DRIVE]
const TWO_SIDED: Array = [CHARGER, HOUSING, DRIVE] # they take from one line and give to another
const NEEDS_AC: Array = [MOTOR, MOTOR3, TRAFO, TRAFO3, CHARGER]
const NEEDS_DC: Array = [DC_MOTOR, BATTERY]
const EMACH: Dictionary = {DC_MOTOR: 0, MOTOR: 1, MOTOR3: 1, DYNAMO: 2, ALTERNATOR: 3, ALTERNATOR3: 3} # emach_kind


class Part extends RefCounted:
	var cell: Vector2i
	var index: int = -1 # on a board, -1 for a machine
	var kind: String
	var b: Dictionary # its state: the building, or its entry on the board
	var el: Dictionary
	var type: int
	var node: int = 0 # its first post
	var first: int = 0 # its first branch
	var trafo: int = 0
	var zone: Zone = Zone.new() # until the next step sorts it in
	var feed: Zone = null
	var left_out: bool = false
	var lame: bool = false # a three-phase motor without its third wire
	var fault: String = ""
	var volts: float = 0.0 # signed for direct current
	var amps: float = 0.0
	var watts: float = 0.0 # what it takes, or gives
	var va: float = 0.0
	var lag: float = 0.0 # radians the current runs ahead of the volts, for the waveform
	var want: float = 0.0
	var cap: float = 0.0
	var omega: float = 0.0
	var hz: float = 0.0 # an alternator makes
	var debt: float = 0.0 # joules a motor's shaft took before the wire gave them
	var line: Vector2 = Vector2.ZERO # torque at rest and its fall per rad/s, for the shaft
	var posts: Array[ElPost] = [] # signal posts of a housing
	var told: PackedFloat64Array = [] # volts at the posts of a gadget, against minus
	var gives: PackedFloat64Array = [] # volts it sets at those it drives
	var ask: float = 0.0 # share of full a motor drive is told to give, below 0 backwards


class Wire extends RefCounted:
	var link: Variant = null # the cable's entry in its machine, null inside a board
	var first: int = 0
	var cores: int = 0
	var open: bool = false # a collector that touches nothing
	var ohm: float = 0.0
	var rated: float = 0.0
	var volts: float = 0.0
	var a: Part
	var b: Part


## All that hangs together by wire and through transformers.
class Zone extends RefCounted:
	var ac: bool = false
	var hz: float = 0.0
	var main: Part = null # the alternator that sets the frequency
	var sources: Array[Part] = []
	var fault: String = ""


var plant: PlantSim = null
var parts: Array[Part] = []
var by_cell: Dictionary = {} # cell -> Part, or for a board its own strip
var on_board: Dictionary = {} # cell -> [Part]
var status: int = 0

var _wires: Array[Wire] = []
var _nodes: int = 0
var _alternators: int = 0
var _a: PackedInt32Array = PackedInt32Array()
var _b: PackedInt32Array = PackedInt32Array()
var _w: PackedFloat64Array = PackedFloat64Array()
var _t: PackedFloat64Array = PackedFloat64Array()
var _r: PackedFloat64Array = PackedFloat64Array()
var _stale: bool = true
var _loose: Dictionary = {} # Part of a locomotive -> [Wire of its collector, Wire of its wheels]
var _was: Dictionary = {} # [cell, index] -> Part before a refresh
var _runs: int = 0
var _tied: Dictionary = {} # cell -> posts in use, see tied()


func _init(p: PlantSim) -> void:
	plant = p


## Whether cables that end on it pass current on. Only the older switches and fuses cut all of theirs.
static func conducts(b: Dictionary) -> bool:
	return not EraThree.el_of(b["kind"]).get("hub", false) or (b.get("on", true) and not b.get("tripped", false))


# ---------------------------------------------------------------- what is connected

## Call when buildings, cables or boards changed.
func refresh(cells: Array) -> void:
	_was.clear()
	for p: Part in parts:
		_was[[p.cell, p.index]] = p
	parts.clear()
	_r.clear()
	by_cell.clear()
	on_board.clear()
	_wires.clear()
	_loose.clear()
	_tied.clear()
	_nodes = 0
	_alternators = 0
	_a.clear()
	_b.clear()
	_w = PackedFloat64Array([0.0])
	_t.clear()
	var held: Dictionary = {}
	for c: Vector2i in cells:
		var b: Dictionary = plant.session.buildings[c]
		if BuildingDB.INFO[b["kind"]].has("wire"):
			for l: Dictionary in b.get("links", []):
				if EraThree.CABLES.has(l["item"]):
					held[c] = true
					held[l["to"]] = true
	var rows: Array = PlcRack.rows(plant.session, cells)
	for row: Array in rows:
		for c: Vector2i in row:
			held[c] = true
	for c: Vector2i in cells:
		var b: Dictionary = plant.session.buildings[c]
		if BuildingDB.INFO[b["kind"]].has("wire") and (held.has(c) or b.has("board")):
			by_cell[c] = _add(c, -1, b["kind"], b)
			if b.has("board"):
				_add_board(c, b["board"])
	for c: Vector2i in held:
		for l: Dictionary in plant.session.buildings[c].get("links", []):
			if EraThree.CABLES.has(l["item"]):
				_add_cable(by_cell[c], by_cell[l["to"]], l)
	for row: Array in rows: # the modules of a controller hang together by their backplane
		for c: Vector2i in row.slice(1):
			for i in 2:
				join(by_cell[row[0]], i, by_cell[c], PlcRack.plus(by_cell[c].kind) + i, 0.02)
	plant.trains.wire(self)
	_w[0] = _nodes
	_stale = true


static func kind_type(kind: String) -> int:
	return TYPES[EraThree.el_of(kind)["type"]]


func _add(c: Vector2i, index: int, kind: String, b: Dictionary) -> Part:
	var p: Part = _was.get([c, index])
	if p == null or p.kind != kind or not is_same(p.b, b):
		p = Part.new() # else it goes on where it was: a relay must not drop because somebody builds next door
		if kind_type(kind) != DC_MOTOR: # nor because a saved world is opened; the way a motor turned is not in this number
			p.volts = float(b.get("volts", EraThree.el_of(kind).get("v", 0.0) if b.get("in", false) else 0.0)) # boards saved before 0.6.0 do not tell
	p.cell = c
	p.index = index
	p.kind = kind
	p.b = b
	p.el = EraThree.el_of(kind)
	p.type = kind_type(kind)
	p.node = _nodes
	p.first = _a.size()
	p.trafo = _t.size() / 7
	_nodes += (p.el["posts"] as Array).size()
	var ohm: float = 1.0
	match p.type:
		LOAD, DRAW:
			ohm = float(p.el["ohm"]) if p.el.has("ohm") else float(p.el["v"]) * float(p.el["v"]) / float(p.el["w"])
			_branch(p.node, p.node + 1, ohm)
		COIL:
			_branch(p.node, p.node + 1, float(p.el["ohm"]))
		CAPACITOR, DC_MOTOR, MOTOR, DYNAMO, ALTERNATOR, STEAM, BATTERY:
			_branch(p.node, p.node + 1, float(p.el.get("ohm", 1.0)))
		MOTOR3, ALTERNATOR3:
			for i in 3:
				_branch(p.node + i, _nodes, 1.0)
			_nodes += 1
		CHARGER:
			_branch(p.node, p.node + 1, 1.0)
			_branch(p.node + 2, p.node + 3, 1.0)
		CONTACT:
			if p.el.has("coil"):
				_branch(p.node + int(p.el["coil"][0]), p.node + int(p.el["coil"][1]), float(p.el["v"]) * float(p.el["v"]) / float(p.el["w"]))
			if p.el.has("reset"):
				_branch(p.node + int(p.el["reset"][0]), p.node + int(p.el["reset"][1]), float(p.el["v"]) * float(p.el["v"]) / float(p.el["w"]))
			for x: Array in p.el.get("through", []):
				_branch(p.node + int(x[0]), p.node + int(x[1]), CONTACT_OHM)
			for x: Array in p.el.get("poles", []):
				for i in [1, 2]:
					if int(x[i]) >= 0:
						_branch(p.node + int(x[0]), p.node + int(x[i]), CONTACT_OHM)
		TRAFO, TRAFO3:
			var va: float = float(p.el["va"]) / (3.0 if p.type == TRAFO3 else 1.0)
			var v2: float = float(p.el["v"])
			var v1: float = float(p.el["from"])
			for x: Array in ([[0, 1, 2, 3]] if p.type == TRAFO else [[0, 1, 3, 4], [1, 2, 4, 5], [2, 0, 5, 3]]):
				_t.append_array([p.node + x[0], p.node + x[1], p.node + x[2], p.node + x[3], v2 / v1, 0.015 * v2 * v2 / va, 0.04 * v2 * v2 / va])
				# iron: 0.4 % of its rating as heat, 3 % to magnetise it
				_branch(p.node + x[0], p.node + x[1], v1 * v1 / va * 0.004 / 0.000916, v1 * v1 / va * 0.03 / 0.000916)
		METER:
			if p.el.has("across"):
				_branch(p.node + int(p.el["across"][0]), p.node + int(p.el["across"][1]), VOLTMETER_OHM)
			for x: Array in p.el.get("series", []):
				_branch(p.node + int(x[0]), p.node + int(x[1]), CONTACT_OHM)
		SENSOR, HOUSING, DRIVE, GADGET:
			ElPorts.lay(self, p)
	_alternators += int(p.type in [ALTERNATOR, ALTERNATOR3])
	parts.append(p)
	return p


func _branch(a: int, b: int, r: float, x: float = 0.0) -> void:
	_a.append(a)
	_b.append(b)
	_w.append_array([a, b, maxf(r, 1.0e-4), x, 0.0, 0.0, -1.0, -1.0])


func _add_board(c: Vector2i, board: Dictionary) -> void:
	var list: Array[Part] = []
	for i in (board["parts"] as Array).size():
		var entry: Dictionary = board["parts"][i]
		list.append(_add(c, i, entry["kind"], entry))
	on_board[c] = list
	for x: Array in board["wires"]:
		var w: Wire = Wire.new()
		w.a = by_cell[c] if int(x[0]) < 0 else list[x[0]]
		w.b = by_cell[c] if int(x[2]) < 0 else list[x[2]]
		w.first = _a.size()
		w.cores = 1
		w.ohm = 0.002
		_branch(w.a.node + int(x[1]), w.b.node + int(x[3]), w.ohm)
		_wires.append(w)


func _add_cable(a: Part, b: Part, l: Dictionary) -> void:
	var spec: Dictionary = EraThree.CABLES[l["item"]]
	var ends: Array = [EraThree.posts_of(a.kind, int(l.get("a", 0)), spec["cores"]), EraThree.posts_of(b.kind, int(l.get("b", 0)), spec["cores"])]
	var w: Wire = Wire.new()
	w.link = l
	w.a = a
	w.b = b
	w.first = _a.size()
	w.cores = mini((ends[0] as Array).size(), (ends[1] as Array).size())
	w.ohm = float(spec["ohm"]) * int(l["n"])
	w.rated = spec["amps"]
	w.volts = spec["volts"]
	for i in w.cores:
		_branch(a.node + int(ends[0][i]), b.node + int(ends[1][i]), w.ohm)
	_wires.append(w)


## A locomotive: its motor, and two wires that end wherever it is.
func add_rolling(n: int, kind: String, b: Dictionary) -> Part:
	var p: Part = _add(Vector2i(ROLLING, n), ROLLING, kind, b)
	_loose[p] = [join(p, 0, p, 0), join(p, 1, p, 1)]
	for w: Wire in _loose[p]:
		w.open = true
	return p


## One wire between two posts.
func join(a: Part, post_a: int, b: Part, post_b: int, ohm: float = 0.01) -> Wire:
	var w: Wire = Wire.new()
	w.a = a
	w.b = b
	w.first = _a.size()
	w.cores = 1
	w.ohm = ohm
	_branch(a.node + post_a, b.node + post_b, ohm)
	_wires.append(w)
	return w


## What a locomotive's collector (0) or its wheels (1) touch now, null for nothing.
func touch(p: Part, which: int, to: Part, post: int, ohm: float) -> void:
	var w: Wire = _loose[p][which]
	var node: int = (to.node + post) if to != null else p.node + which
	if w.open != (to == null) or _b[w.first] != node:
		w.open = to == null
		w.b = to if to != null else p
		_b[w.first] = node
		_stale = true
	w.ohm = ohm
	_w[1 + w.first * 8 + 2] = ohm


## The posts of a machine that a cable ends on: {post: true}.
func tied(cell: Vector2i) -> Dictionary:
	var p: Part = by_cell.get(cell)
	if p == null:
		return {}
	if not _tied.has(cell):
		var on: Dictionary = {}
		for w: Wire in _wires:
			for i in w.cores:
				if w.a == p:
					on[_a[w.first + i] - p.node] = true
				if w.b == p:
					on[_b[w.first + i] - p.node] = true
		_tied[cell] = on
	return _tied[cell]


## Opens or closes one branch.
func _close(i: int, yes: bool) -> void:
	_w[1 + i * 8] = _a[i]
	_w[2 + i * 8] = _b[i] if yes else _a[i]


## Contacts, blown cables and what stays off; then who hangs together, and which current is on it.
func _settle_contacts() -> void:
	_stale = false
	for p: Part in parts:
		p.left_out = p.index < 0 and BuildingDB.INFO[p.kind].get("earth", false) and not _earthed(p.cell)
		p.fault = "NOT EARTHED: drive an earth rod into the ground within 4 m" if p.left_out else ""
		_lay(p)
	for w: Wire in _wires:
		var yes: bool = (not w.open and (w.a.index >= 0 or w.a.b.get("on", true)) and (w.b.index >= 0 or w.b.b.get("on", true))) if w.link == null else (not (w.link as Dictionary).get("burnt", false) and conducts(w.a.b) and conducts(w.b.b))
		for i in w.cores:
			_close(w.first + i, yes)
	for i in _a.size():
		_w[5 + i * 8] = 0.0
		_w[6 + i * 8] = 0.0
	_r = SimBridge.plant_step(4, _w, _t)
	if _r.is_empty():
		return
	var up: Dictionary = {} # islands that a transformer joins
	for i in _t.size() / 7:
		if _t[i * 7] != _t[i * 7 + 1]:
			var x: int = _top(up, _island(int(_t[i * 7])))
			var y: int = _top(up, _island(int(_t[i * 7 + 2])))
			if x != y:
				up[maxi(x, y)] = mini(x, y)
	var zones: Dictionary = {}
	for p: Part in parts:
		var id: int = _top(up, _island(p.node + (2 if TWO_SIDED.has(p.type) else 0)))
		if not zones.has(id):
			zones[id] = Zone.new()
		p.zone = zones[id]
		if SOURCES.has(p.type):
			p.zone.sources.append(p)
	for p: Part in parts: # a charger takes from another zone than it gives to
		p.feed = zones.get(_top(up, _island(p.node)), p.zone) if TWO_SIDED.has(p.type) else p.zone
	for z: Zone in zones.values():
		_judge(z)
	for p: Part in parts:
		var source: bool = SOURCES.has(p.type)
		if p.left_out or (source and p.zone.fault != "") or (NEEDS_AC.has(p.type) and not p.feed.ac and not p.feed.sources.is_empty()) or (NEEDS_DC.has(p.type) and p.zone.ac):
			p.left_out = true
			_lay(p)


static func _top(up: Dictionary, i: int) -> int:
	while up.has(i):
		i = up[i]
	return i


func _island(node: int) -> int:
	return int(_r[3 + node * 3])


## An earth rod within 4 m.
func _earthed(c: Vector2i) -> bool:
	return plant.session.buildings.keys().any(func(n: Vector2i) -> bool: return plant.session.buildings[n]["kind"] == "grounding_rod" and maxi(absi(n.x - c.x), absi(n.y - c.y)) <= 4)


## Direct and alternating current do not mix, and a second alternator has to be in step.
func _judge(z: Zone) -> void:
	var dc: bool = false
	for p: Part in z.sources:
		if p.type in [ALTERNATOR, ALTERNATOR3]:
			z.ac = true
			if p.hz == 0.0: # not driven yet, as after loading: its speed tells, or every motor on the line would start from rest
				p.hz = 50.0 * absf(plant.sim.rpm_of(p.cell)) / float(p.el["rpm"])
			if p.hz > 5.0 and (z.main == null or float(p.el["w"]) > float(z.main.el["w"])):
				z.main = p
		else:
			dc = true
	if z.ac and dc:
		if z.sources.all(func(p: Part) -> bool: return p.type in [ALTERNATOR, ALTERNATOR3, BATTERY]):
			return # the batteries stay off by themselves
		z.fault = "MIXED CURRENT: direct and alternating sources hang on one line. Separate them"
		return
	if z.main == null:
		return
	z.hz = z.main.hz
	for p: Part in z.sources:
		if p != z.main and p.type in [ALTERNATOR, ALTERNATOR3] and absf(p.hz - z.hz) > SYNC_HZ:
			p.left_out = true
			p.fault = "OUT OF STEP: %.1f Hz against %.1f Hz on the line. Bring both to one speed" % [p.hz, z.hz]


## Which branches of a part are closed now.
func _lay(p: Part) -> void:
	var on: bool = not p.left_out and not (p.b.get("tripped", false) and p.type != CONTACT)
	if p.type >= SENSOR:
		ElPorts.close(self, p, on)
		return
	if p.type != CONTACT:
		var next: int = p.first + (3 if p.type in [MOTOR3, ALTERNATOR3, TRAFO3] else 2 if p.type == CHARGER else 1)
		if p.type == METER:
			next = p.first + int(p.el.has("across")) + (p.el.get("series", []) as Array).size()
		for i in range(p.first, next if p.type != JOINT else p.first):
			_close(i, on)
		if p.type in [TRAFO, TRAFO3]:
			for i in (1 if p.type == TRAFO else 3):
				var x: Array = [0, 1, 2, 3] if p.type == TRAFO else [[0, 1, 3, 4], [1, 2, 4, 5], [2, 0, 5, 3]][i]
				for k in 4:
					_t[(p.trafo + i) * 7 + k] = p.node + int(x[k if on else k - k % 2])
		return
	var i: int = p.first + int(p.el.has("coil")) + int(p.el.has("reset")) + (p.el.get("through", []) as Array).size()
	var picked: bool = p.b.get("in", false)
	for x: Array in p.el.get("poles", []):
		if int(x[1]) >= 0:
			_close(i, picked)
			i += 1
		if int(x[2]) >= 0:
			_close(i, not picked)
			i += 1


## Impedance of r + jx with a reactance beside it.
static func _beside(z: Vector2, xm: float) -> Vector2:
	if xm <= 0.0:
		return z
	var top: Vector2 = Vector2(-z.y * xm, z.x * xm)
	var low: Vector2 = Vector2(z.x, z.y + xm)
	return Vector2(top.x * low.x + top.y * low.y, top.y * low.x - top.x * low.y) / low.length_squared()


## Torque at rest and its fall per rad/s of a motor's shaft.
func line_of(c: Vector2i) -> Vector2:
	var p: Part = by_cell.get(c)
	return p.line if p != null else Vector2.ZERO


## {cap, wanted, given, used, volts, hz, ac, fault, source, over} of everything joined to this machine.
## over: more is asked for than there is, and it shows. A motor asks for what stands on its plate also while it turns
## freely, so the sum alone says nothing.
func island(cell: Vector2i) -> Dictionary:
	var out: Dictionary = {"cap": 0.0, "wanted": 0.0, "given": 0.0, "used": 0.0, "fault": "", "source": "", "hz": 0.0, "ac": false, "sources": 0, "loads": 0}
	var own: Part = by_cell.get(cell)
	if own == null or own.zone == null:
		return out
	out["fault"] = own.zone.fault if own.zone.fault != "" else own.fault
	out["ac"] = own.zone.ac
	out["hz"] = own.zone.hz
	for p: Part in parts:
		if TWO_SIDED.has(p.type) and p.feed == own.zone and p.feed != p.zone:
			out["wanted"] += p.want
			out["used"] += p.watts
			out["loads"] += 1
		if p.zone != own.zone:
			continue
		if SOURCES.has(p.type):
			out["cap"] += p.cap
			out["given"] += maxf(-p.watts, 0.0) if p.type == BATTERY else p.va if TWO_SIDED.has(p.type) else p.watts
			out["source"] = p.kind if out["source"] == "" or p.type != BATTERY else out["source"]
			out["sources"] += 1
		elif p.type in [LOAD, DRAW, DC_MOTOR, MOTOR, MOTOR3, SENSOR, GADGET]:
			out["wanted"] += p.want
			out["used"] += p.watts
			out["loads"] += 1
	out["over"] = float(out["wanted"]) > float(out["cap"]) + 1.0 and (float(out["given"]) > 0.9 * float(out["cap"]) or absf(own.volts) < 0.6 * float(own.el.get("v", 0.0)))
	return out
