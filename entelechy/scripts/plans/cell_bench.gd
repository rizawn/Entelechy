class_name CellBench
extends RefCounted
## A working cell on paper: controllers, robots, places with things in them and machines with their real recipes, all
## wired. Everything runs by the same rules as in the works; only nothing is used up and nothing costs current.
##
## A plan of one robot is its program. A plan of a cell has more than one unit:
##   unit LINE plc [address] | robot | machine recipe_id | store [room]     then its program, up to the next unit
##   wire LINE.START ARM.READY        a signal from one to another. A machine gives RUN, INPUT, SPACE, DONE and takes
##                                    ENABLE and STOP; a store gives ANY and FULL
##   unit IO bus 7                     a fieldbus node at address 7: IO.IN1=70%  IO.IN1=~  IO.OUT1?1
##   unit CRANE crane 8 12 1=INBOX 2=OUTBOX    a crane at address 8 with 12 places; 1 and 2 are the stores of those names
##   unit AGV fleet 9 2 1-2 2-3:20 3=DOCK 1=CHARGE    two vehicles, lanes between stops with their metres, stores and
##                                     chargers at stops
##   unit PORT port 10 STATION         a railway platform with the store STATION: PORT.TRAIN=1  PORT.wagon=iron_ore*9
##   unit L lathe                      a machine tool and its job, written as in CncText: L.START=1  L.ALARM?0  L.T1=900
##   unit D drive                      a motor and what it turns, written as in DriveCore: D.M=1  D.RPM?120~5
##   In a machine: wire STAND.IN1 C.GO   wire C.BUSY STAND.OUT1      what is wired outside
##   unit H oil 50                      a circuit with a tank of 50 litres, unit A air without one, written as in
##                                     FluidText: H.PUMP=1  H.CYL.MM?>300  H.P?120~5  H.LOST?0
## Controllers with an address talk over a cable as slow as the real one. LINE.net=0 cuts one off, LINE.lose=3 loses
## the next three frames for it.
## Robots know places by name, so two that write FEEDER mean the same one.
##
## Tests: LINE.GO=1  LINE.GO^  wait=5  LINE.PUMP?1  FEEDER=copper_plate*3  BENCH?copper_plate*2  BENCH?0  BENCH.room=2
##   ARM?done|fault|works  ARM.HELD?copper_plate  ARM.tool=vacuum_gripper  ARM.power=0  ARM.reset^  ARM.home=0  ARM.lost?1
##   PRESS.halt=1  STORE.is=belt (another kind of thing stands there)  ARM.stop^  save (everything is written and read)

const TOKENS: int = 400
const LONGEST: float = 3600.0
const MANY: PackedStringArray = ["cell", "net", "fluid", "job", "machine"] # sorts of plans that are made of units
const KINDS: PackedStringArray = ["plc", "robot", "machine", "store", "bus", "crane", "fleet", "port", "oil", "air", "lathe", "mill", "printer", "gauge", "drive"]
const CNC: PackedStringArray = ["lathe", "mill", "printer", "gauge"]
const WRITTEN: PackedStringArray = ["plc", "robot", "oil", "air", "lathe", "mill", "printer", "gauge", "drive"]
## The stand a machine of one's own is built on: four signals in, four out. It is there without being written.
const STAND: Array = ["IN1", "IN2", "IN3", "IN4", "OUT1", "OUT2", "OUT3", "OUT4"] # those with lines of their own

var why: String = ""
var plcs: Dictionary = {} # name -> PlcCore
var robots: Dictionary = {} # name -> RobotCore
var stores: Dictionary = {} # name -> {items, room, is}
var machines: Dictionary = {} # name -> {e: entry of Processing, halt, runs, pulse, due}
var wires: Array = [] # [from, tag, to, tag]
var time: float = 0.0
var peers: Dictionary = {} # name -> Peer
var yards: Dictionary = {} # name -> Yard
var fluids: Dictionary = {} # name -> FluidCore
var cncs: Dictionary = {} # name -> CncCore
var drives: Dictionary = {} # name -> DriveCore
var stand: Dictionary = {} # what lies at the posts of the stand
var supply: bool = true # whether there is current; what it took lies in used
var used: float = 0.0 # J since somebody last looked

var _hands: Dictionary = {} # name of a robot -> Hands
var _taken: Dictionary = {} # place or zone -> robot
var _units: Array = []
var _dark: Dictionary = {} # controllers without current


## Whoever has an address on the cable of the bench.
class Peer extends RefCounted:
	var bench: WeakRef = null
	var name: String = ""
	var a: int = 0
	var of: Object = null # a node, crane or fleet that knows its own tags; null for a controller
	var talk: PlcTalk = PlcTalk.new()
	var net: bool = true
	var lose: int = 0

	func core() -> PlcCore:
		return bench.get_ref().plcs[name]

	func tag(t: String) -> Variant:
		return of.tag(t) if of != null else 1 if t == "RUNS" else core().get_(t) if core().prog.tags.has(t) else null

	func put_tag(t: String, v: int) -> bool:
		if of != null:
			return of.put_tag(t, v)
		if not PlcTalk.may_write(core().prog, t):
			return false
		var k: Dictionary = core().prog.tags[t]
		core().put(t, clampi(v, k.get("lo", -PlcText.BIG), k.get("hi", PlcText.BIG)) if k["t"] == "n" else int(v != 0))
		return true


## The racks, lanes or rails that a crane, a fleet or a platform has on the bench.
class Yard extends RefCounted:
	var bench: WeakRef = null
	var n: int = 0
	var at: Dictionary = {} # place or stop -> name of a store
	var bins: Dictionary = {} # place -> {id: n}
	var lanes: Dictionary = {} # [a, b] -> metres
	var shut: Array = []
	var chargers: Dictionary = {}
	var power: bool = true
	var wagon: Dictionary = {}
	var train: int = 0
	var core: Object = null

	func box(place: int) -> Dictionary:
		return bench.get_ref().stores.get_or_add(at[place], {"items": {}, "room": 40, "is": ""})["items"] if at.has(place) else bins.get_or_add(place, {})

	func places() -> int:
		return n

	func is_rack(place: int) -> bool:
		return not at.has(place)

	func look(place: int) -> Array:
		if place < 1 or place > n:
			return []
		var b: Dictionary = box(place)
		return [b.keys()[0] if not b.is_empty() else "", CellBench.many(b), (int(bench.get_ref().stores[at[place]]["room"]) if at.has(place) else WarehouseUnit.BIN) - CellBench.many(b)]

	func take(place: int, many: int) -> Variant: # a crane takes a lot, a vehicle asks for a kind and gets one
		var b: Dictionary = box(place)
		if core is FleetCore:
			for id: String in b.keys():
				if many == 0 or PlcText.code_of(id) == many:
					Processing._change(b, id, -1)
					return id
			return ""
		if b.is_empty():
			return []
		var id: String = b.keys()[0]
		var got: int = mini(many, int(b[id]))
		Processing._change(b, id, -got)
		return [id, got]

	func give(place: int, id: String, many: int = 1) -> Variant:
		if core is FleetCore and not at.has(place):
			return false
		var b: Dictionary = box(place)
		if not at.has(place) and not b.is_empty() and not b.has(id):
			return 0
		var went: int = clampi(look(place)[2] if core is CraneCore else int(bench.get_ref().stores[at[place]]["room"]) - CellBench.many(b), 0, many)
		if went > 0:
			Processing._change(b, id, went)
		return went > 0 if core is FleetCore else went

	func energy(_j: float) -> bool:
		return power

	func open(_cell: Vector2i) -> bool:
		return true

	func way(v: Dictionary, b: int) -> Array:
		var a: int = v["stop"]
		var key: Array = [mini(a, b), maxi(a, b)]
		if not lanes.has(key) or shut.has(key):
			return []
		var out: Array = range(1, int(lanes[key])).map(func(k: int) -> Vector2i: return Vector2i(key[0] * 1000 + key[1], k))
		if a > b:
			out.reverse()
		return out + [Vector2i(b, -1)]

	func charge(stop: int, kj: float) -> float:
		return kj if chargers.has(stop) and power else 0.0

	func now() -> Dictionary:
		var b: Dictionary = box(1)
		return {"train": train, "cargo": CellBench.many(wagon) * train, "room": (200 - CellBench.many(wagon)) * train, "stock": CellBench.many(b), "free": int(bench.get_ref().stores[at[1]]["room"]) - CellBench.many(b), "item": PlcText.code_of(wagon.keys()[0]) if not wagon.is_empty() and train == 1 else 0}

	func told(_hold: int, _go: int, _mode: int) -> void:
		pass

	## A wagon at the platform: ten pieces a second, and it leaves when it is let go or has nothing left to do.
	func rail() -> void:
		if train == 0:
			return
		var from: Dictionary = wagon if core.mode == 1 else box(1)
		var to: Dictionary = box(1) if core.mode == 1 else wagon
		var x: Dictionary = now()
		var can: bool = not from.is_empty() and int(x["free"] if core.mode == 1 else x["room"]) > 0
		if can:
			var id: String = from.keys()[0]
			Processing._change(from, id, -1)
			Processing._change(to, id, 1)
		if core.hold == 0 and (core.go == 1 or not can):
			train = 0


## The places a circuit of oil or air reaches.
class Shelves extends RefCounted:
	var bench: WeakRef = null
	var fell: Dictionary = {}
	var power: bool = true

	func energy(j: float) -> bool:
		var b: CellBench = bench.get_ref()
		if power and b.supply:
			b.used += j
		return power and b.supply

	func s(place: String) -> Dictionary:
		return bench.get_ref().stores.get_or_add(place, {"items": {}, "room": 40, "is": ""})

	func look(place: String) -> String:
		var all: Array = s(place)["items"].keys()
		return all[0] if not all.is_empty() else ""

	func many(place: String, id: String) -> int:
		return int(s(place)["items"].get(id, 0))

	func spare(place: String) -> int:
		return int(s(place)["room"]) - CellBench.many(s(place)["items"])

	func room(place: String) -> bool:
		return spare(place) > 0

	func take(place: String, id: String) -> bool:
		if many(place, id) == 0:
			return false
		Processing._change(s(place)["items"], id, -1)
		return true

	func put(place: String, id: String) -> bool:
		if not room(place):
			return false
		Processing._change(s(place)["items"], id, 1)
		return true

	func drops(id: String) -> void:
		fell[id] = int(fell.get(id, 0)) + 1


## What a robot of the cell can touch.
class Hands extends RefCounted:
	var bench: WeakRef = null
	var name: String = ""
	var power: bool = true
	var switch_: bool = true
	var fell: Dictionary = {}

	func c() -> CellBench:
		return bench.get_ref()

	func wrong(place: String) -> String:
		var is_: String = c().kind_at(place)
		var want: String = c().robots[name].prog.places[place][0]
		return "" if is_ == "" or RobotUnit.is_a(is_, want) else "at %s stands a %s, not a %s" % [place, is_, want]

	func tilt(place: String) -> float:
		return 90.0 if c().robots[name].prog.places[place][0] == "machine" or RobotUnit.from_side(c().robots[name].prog.places[place][0]) else 0.0

	func blocked(_at: Vector3, _name: String) -> String:
		return ""

	func box(place: String) -> Dictionary:
		if c().machines.has(place):
			return c().machines[place]["e"]["out"]
		return c().stores.get_or_add(place, {"items": {}, "room": 40, "is": ""})["items"]

	func sees(place: String, item: String) -> String:
		var b: Dictionary = box(place)
		if item != "any":
			return item if int(b.get(item, 0)) > 0 else ""
		var all: Array = b.keys()
		all.sort()
		return all[0] if not all.is_empty() else ""

	func take(place: String, item: String, n: int) -> int:
		var got: int = mini(n, int(box(place).get(item, 0)))
		Processing._change(box(place), item, -got)
		return got

	func gives(place: String, item: String) -> bool:
		if c().machines.has(place):
			var e: Dictionary = c().machines[place]["e"]
			return Processing.put(e, item, 1, Processing.feed_limit(e, item)) == 1
		var b: Dictionary = box(place)
		if CellBench.many(b) >= int(c().stores[place]["room"]):
			return false
		Processing._change(b, item, 1)
		return true

	func reserve(key: String) -> bool:
		if c()._taken.get(key, name) != name:
			return false
		c()._taken[key] = name
		return true

	func release(key: String) -> void:
		if c()._taken.get(key, "") == name:
			c()._taken.erase(key)

	func input(n: int) -> int:
		for w: Array in c().wires:
			if w[2] == name and c().robots[name].prog.tags.get(w[3], {}).get("ch", 0) == n:
				return c().signal_of(w[0], w[1])
		return c()._by_hand.get(name, {}).get(n, 0)

	func tool(place: String, want: String, has: String) -> bool:
		if int(box(place).get(want, 0)) == 0:
			return false
		Processing._change(box(place), want, -1)
		if has != "":
			Processing._change(box(place), has, 1)
		return true

	func work(place: String) -> int:
		if not c().machines.has(place):
			return 0
		var m: Dictionary = c().machines[place]
		if not Processing.can_work(m["e"]):
			return 0
		return 2 if Processing.step(CellBench._nobody(), m["e"], 120.0, 6) > 0 else 1

	func looks(place: String, item: String) -> int:
		var b: Dictionary = box(place)
		return -1 if b.is_empty() else int(b.size() == 1 and b.has(item) and RobotUnit.sound(item))

	func energy(j: float) -> bool:
		if power and c().supply:
			c().used += j
		return power and c().supply

	func home() -> bool:
		return switch_

	func drops(item: String, n: int) -> void:
		fell[item] = int(fell.get(item, 0)) + n


var _by_hand: Dictionary = {} # robot -> {input: level}
static var _none: GameSession = null


static func _nobody() -> GameSession:
	if _none == null:
		_none = GameSession.new()
	return _none


static func many(box: Dictionary) -> int:
	var n: int = 0
	for id: String in box:
		n += int(box[id])
	return n


# ---------------------------------------------------------------- reading

## [[name, kind, extra, first line, text], ...] and the wires of a plan, or one unit for a plain program.
static func split(sort: String, text: String) -> Dictionary:
	if not sort in MANY:
		return {"units": [["ARM" if sort == "robot" else "PLC", sort, "", 0, text]], "wires": [], "faults": []}
	var out: Dictionary = {"units": [], "wires": [], "faults": []}
	var rows: PackedStringArray = text.split("\n")
	for n in rows.size():
		var w: PackedStringArray = rows[n].get_slice("//", 0).strip_edges().split(" ", false)
		if w.size() > 2 and w[0] == "unit":
			if not w[2] in KINDS or not w[1].is_valid_ascii_identifier() or out["units"].any(func(u: Array) -> bool: return u[0] == w[1]):
				out["faults"].append([n + 1, "write it like: unit LINE plc; every name once, and one of: %s" % ", ".join(KINDS)])
			out["units"].append([w[1], w[2], " ".join(w.slice(3)), n + 1, ""])
		elif w.size() == 3 and w[0] == "wire" and w[1].contains(".") and w[2].contains("."):
			out["wires"].append([w[1].get_slice(".", 0), w[1].substr(w[1].find(".") + 1), w[2].get_slice(".", 0), w[2].substr(w[2].find(".") + 1), n + 1])
		elif not w.is_empty():
			if out["units"].is_empty() or not out["units"][-1][1] in WRITTEN:
				out["faults"].append([n + 1, "this belongs to no program"])
				continue
			out["units"][-1][4] += "\n".repeat(n - int(out["units"][-1][3]) - String(out["units"][-1][4]).count("\n")) + rows[n]
	if out["units"].is_empty():
		out["faults"].append([1, "it has no unit"])
	return out


## Mistakes of a plan: [[line, words], ...].
static func faults(sort: String, text: String) -> Array:
	var all: Dictionary = split(sort, text)
	var out: Array = all["faults"]
	var has: Dictionary = {"STAND": STAND} if sort == "machine" else {}
	for u: Array in all["units"]:
		var found: Array = []
		if sort == "machine" and not MachineBill.refuses(u).is_empty():
			out.append([int(u[3]), MachineBill.refuses(u)[1]])
		match String(u[1]):
			"plc":
				var p: PlcText = PlcText.read(u[4])
				found = p.faults
				has[u[0]] = p
			"robot":
				var r: RobotText = RobotText.read_robot(u[4])
				found = r.faults
				has[u[0]] = r
			"machine":
				if not RecipeDB.RECIPES.has(u[2]):
					found = [[0, "nobody can make %s" % u[2]]]
				has[u[0]] = ["RUN", "INPUT", "SPACE", "DONE", "ENABLE", "STOP"]
			"store":
				has[u[0]] = ["ANY", "FULL"]
			"oil", "air":
				var fl: Dictionary = FluidText.read(u[4], u[1] == "air")
				found = fl["faults"]
				has[u[0]] = FluidCore.tags_of(fl["rows"])
			"lathe", "mill", "printer", "gauge":
				found = CncText.read(u[4], u[1]).faults
				has[u[0]] = CncCore.TAGS
			"drive":
				found = DriveCore.read(u[4]).faults
				has[u[0]] = DriveCore.TAGS
			_:
				if String(u[2]).get_slice(" ", 0).to_int() < 1:
					found = [[0, "it needs an address: unit %s %s 7" % [u[0], u[1]]]]
		for f: Array in found:
			out.append([int(f[0]) + int(u[3]), f[1]])
	for w: Array in all["wires"]:
		for i: int in [0, 2]:
			if not has.has(w[i]) or not (has[w[i]].has(w[i + 1]) if has[w[i]] is Array else has[w[i]].tags.has(w[i + 1])):
				out.append([w[4], "%s has no %s" % [w[i], w[i + 1]]])
	out.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
	return out


func _init(sort: String, text: String) -> void:
	var bad: Array = faults(sort, text)
	if not bad.is_empty():
		why = "line %d: %s" % bad[0]
		return
	var all: Dictionary = split(sort, text)
	wires = all["wires"]
	_units = all["units"]
	if sort == "machine":
		for t: String in STAND:
			stand[t] = 0
	for u: Array in all["units"]:
		match String(u[1]):
			"drive":
				var sh: Shelves = Shelves.new()
				sh.bench = weakref(self)
				drives[u[0]] = DriveCore.read(u[4])
				drives[u[0]].host = sh
				for place: String in [drives[u[0]].from, drives[u[0]].to] if drives[u[0]].end == "belt" else []:
					stores.get_or_add(place, {"items": {}, "room": 40, "is": ""})
			"plc":
				var core: PlcCore = PlcCore.new(PlcText.read(u[4]))
				plcs[u[0]] = core
				_peer(u[0], String(u[2]).to_int(), null)
				for f: String in core.prog.far:
					var x: Array = core.prog.far[f]
					(peers[u[0]].talk.tells if x[3] else peers[u[0]].talk.asks).get_or_add(core.prog.nodes.get(x[0], 0), {})[x[1]] = 0
				for name: String in core.prog.nodes:
					peers[u[0]].talk.asks.get_or_add(core.prog.nodes[name], {})
				for name: String in core.prog.tags:
					if core.prog.tags[name]["k"] == "ok":
						core.put(name, 1)
			"robot":
				var h: Hands = Hands.new()
				h.bench = weakref(self)
				h.name = u[0]
				_hands[u[0]] = h
				robots[u[0]] = RobotCore.new(RobotText.read_robot(u[4]), h)
				robots[u[0]].s["tool"] = robots[u[0]].prog.tool_
			"machine":
				machines[u[0]] = {"e": entry(u[2]), "halt": false, "runs": false, "pulse": 0, "sum": 0}
			"store":
				stores[u[0]] = {"items": {}, "room": maxi(String(u[2]).to_int(), 1) if u[2] != "" else 40, "is": ""}
			"oil", "air":
				var sh: Shelves = Shelves.new()
				sh.bench = weakref(self)
				fluids[u[0]] = FluidCore.written(u[4], u[1] == "air", maxf(String(u[2]).to_float(), 10.0) if u[2] != "" else 50.0)
				fluids[u[0]].host = sh
				for t: Dictionary in fluids[u[0]].things.values():
					for place: String in t.get("places", []):
						if not RecipeDB.RECIPES.has(place):
							stores.get_or_add(place, {"items": {}, "room": 40, "is": ""})
			"lathe", "mill", "printer", "gauge":
				var sh: Shelves = Shelves.new()
				sh.bench = weakref(self)
				cncs[u[0]] = CncCore.new(CncText.read(u[4], u[1]), sh)
				for place: String in [cncs[u[0]].prog.from, cncs[u[0]].prog.to, cncs[u[0]].prog.bad]:
					stores.get_or_add(place, {"items": {}, "room": 40, "is": ""})
			"bus":
				_peer(u[0], String(u[2]).to_int(), BusCore.new())
				peers[u[0]].of.id = peers.size()
			_:
				_yard(u)


func _peer(name: String, a: int, of: Object) -> void:
	var p: Peer = Peer.new()
	p.bench = weakref(self)
	p.name = name
	p.a = a
	p.of = of
	peers[name] = p


func _yard(u: Array) -> void:
	var w: PackedStringArray = String(u[2]).split(" ", false)
	var y: Yard = Yard.new()
	y.bench = weakref(self)
	for x: String in w.slice(1):
		if x.contains("="):
			if x.get_slice("=", 1) == "CHARGE":
				y.chargers[x.to_int()] = true
			else:
				y.at[x.get_slice("=", 0).to_int()] = x.get_slice("=", 1)
				stores.get_or_add(x.get_slice("=", 1), {"items": {}, "room": 40, "is": ""})
		elif x.contains("-"):
			var a: int = x.get_slice("-", 0).to_int()
			var b: int = x.get_slice("-", 1).get_slice(":", 0).to_int()
			y.lanes[[mini(a, b), maxi(a, b)]] = maxi(x.get_slice(":", 1).to_int(), 1) if x.contains(":") else 5
		elif x.is_valid_int():
			y.n = x.to_int()
		else:
			y.at[1] = x
			stores.get_or_add(x, {"items": {}, "room": 40, "is": ""})
	match String(u[1]):
		"crane":
			y.core = CraneCore.new(y)
		"fleet":
			y.core = FleetCore.new()
			for k in y.n:
				y.core.all.append(FleetCore.fresh(k + 1, Vector2i(k + 1, -1)))
			y.core.host = y
		"port":
			y.core = PortCore.new()
			y.core.host = y
			if not y.at.has(1):
				y.at[1] = u[0] + "_STORE"
				stores[u[0] + "_STORE"] = {"items": {}, "room": 40, "is": ""}
	yards[u[0]] = y
	_peer(u[0], w[0].to_int() if not w.is_empty() else 0, y.core)


static func entry(recipe: String) -> Dictionary:
	var state: PackedInt64Array = PackedInt64Array()
	state.resize(GameSession.CRUSHER_STATE_SIZE)
	return {"state": state, "recipe": recipe, "done": 0, "in": {}, "out": {}, "host": {"water": 1.0e6}}


func kind_at(place: String) -> String:
	return RecipeDB.RECIPES[machines[place]["e"]["recipe"]]["at"] if machines.has(place) else stores.get(place, {}).get("is", "")


# ---------------------------------------------------------------- running

func signal_of(unit: String, tag: String) -> int:
	if _dark.has(unit) or not supply and plcs.has(unit):
		return 0
	if plcs.has(unit):
		return plcs[unit].get_(tag)
	if robots.has(unit):
		var t: Dictionary = robots[unit].prog.tags[tag]
		return int(robots[unit].s["out"]) >> int(t["ch"]) - 1 & 1 if t["k"] == "output" else robots[unit].core.get_(tag)
	if fluids.has(unit):
		var v: Variant = fluids[unit].read_(tag)
		return int(v) if v != null else 0
	if cncs.has(unit) or drives.has(unit):
		var v: Variant = (cncs[unit] if cncs.has(unit) else drives[unit]).read_(tag)
		return int(v) if v != null else 0
	if stand.has(tag) and unit == "STAND":
		return stand[tag]
	if stores.has(unit):
		return int(many(stores[unit]["items"]) > 0) if tag == "ANY" else int(many(stores[unit]["items"]) >= int(stores[unit]["room"]))
	var m: Dictionary = machines[unit]
	match tag:
		"RUN":
			return int(m["runs"])
		"INPUT":
			return int(Processing.has_inputs(m["e"]))
		"SPACE":
			return int(Processing.has_room(m["e"]))
	return int(m["pulse"] > 0)


func step() -> void:
	time += 0.1
	for w: Array in wires:
		if plcs.has(w[2]):
			plcs[w[2]].put(w[3], signal_of(w[0], w[1]))
		elif fluids.has(w[2]):
			fluids[w[2]].tell(w[3], signal_of(w[0], w[1]))
		elif cncs.has(w[2]):
			cncs[w[2]].tell(w[3], signal_of(w[0], w[1]))
		elif drives.has(w[2]):
			drives[w[2]].tell(w[3], signal_of(w[0], w[1]))
		elif w[2] == "STAND":
			stand[w[3]] = int(signal_of(w[0], w[1]) != 0)
	for name: String in fluids:
		_pumps(fluids[name])
		fluids[name].step()
	for name: String in drives:
		drives[name].step()
	for name: String in cncs:
		cncs[name].step()
	_talk()
	for name: String in plcs:
		if not _dark.has(name) and supply:
			plcs[name].scan(1)
			used += 0.5
	for name: String in peers:
		if peers[name].of is BusCore:
			peers[name].of.step()
	for name: String in yards:
		if yards[name].core is PortCore:
			yards[name].rail()
		else:
			if yards[name].core is CraneCore:
				yards[name].core.powered = yards[name].power
			yards[name].core.step()
	for name: String in machines:
		_machine(name)
	for name: String in robots:
		robots[name].step(_hands[name].power and supply)
		used += 60.0 if supply and robots[name].moving() else 0.0


## What a controller asks of others goes out over the cable and comes back a little later.
func _talk() -> void:
	for name: String in plcs:
		var p: Peer = peers[name]
		var core: PlcCore = plcs[name]
		for n: String in core.prog.nodes:
			core.put(n, int(p.talk.alive(core.prog.nodes[n])))
		for f: String in core.prog.far:
			var x: Array = core.prog.far[f]
			var a: int = core.prog.nodes[x[0]]
			if x[3]:
				p.talk.tells[a][x[1]] = core.vals[x[2]]
			elif (p.talk.known.get(a, {}) as Dictionary).has(x[1]):
				core.vals[x[2]] = p.talk.get_(a, x[1])
	var mail: Array = []
	for name: String in peers:
		for m: Array in peers[name].talk.post():
			if peers[name].net and peers[name].a > 0:
				mail.append([peers[name].a, m[0], m[1]])
	var all: Array = peers.values()
	if int(time * 10.0) % 2 == 1: # nobody is always first
		all.reverse()
	for m: Array in mail:
		for p: Peer in all:
			if p.net and p.a == m[1]:
				if p.lose > 0:
					p.lose -= 1
				else:
					p.talk.hear(m[0], m[2], p)


## A pump without current stands, whatever it was told.
func _pumps(f: FluidCore) -> void:
	for name: String in f.things:
		var t: Dictionary = f.things[name]
		if t["k"] in ["pump", "compressor"]:
			f.rows[t["row"]][11] = float(t["share"]) * float(t.get("on", 0)) if supply else 0.0
			used += maxf(float(f.read_(name + ".KW")), 0.0) * 100.0
		elif t["k"] == "cooler" and supply:
			used += 25.0


func _machine(name: String) -> void:
	var m: Dictionary = machines[name]
	var told: Dictionary = {}
	for w: Array in wires:
		if w[2] == name:
			told[w[3]] = signal_of(w[0], w[1])
	m["e"]["host"]["halt"] = m["halt"] or told.get("ENABLE", 1) == 0 or told.get("STOP", 0) == 1
	m["pulse"] = int(m["pulse"]) - 1
	var by_robot: bool = RecipeDB.RECIPES[m["e"]["recipe"]]["at"] == "assembly_station"
	m["runs"] = Processing.can_work(m["e"]) and not by_robot and supply
	used += (240.0 if RecipeDB.RECIPES[m["e"]["recipe"]].has("heat") else 60.0) if m["runs"] else 0.0
	if m["runs"]:
		if RecipeDB.RECIPES[m["e"]["recipe"]].has("heat"):
			m["e"]["joule"] = float(m["e"].get("joule", 0.0)) + 240.0
			if m["e"]["joule"] >= float(RecipeDB.RECIPES[m["e"]["recipe"]]["heat"]):
				m["e"]["joule"] = 0.0
				Processing.finish(m["e"])
		else:
			Processing.step(_nobody(), m["e"], 120.0, 6)
	var sum: int = m["e"].get("sum", 0)
	if sum > int(m["sum"]) and m["pulse"] < -1:
		m["sum"] = int(m["sum"]) + 1
		m["pulse"] = 2


# ---------------------------------------------------------------- tests

static func check(sort: String, text: String, x: String) -> Dictionary:
	var b: CellBench = CellBench.new(sort, text)
	if b.why != "":
		return {"ok": false, "why": b.why, "rows": 0}
	var rows: int = 0
	var words: PackedStringArray = x.split(" ", false)
	if words.size() > TOKENS:
		return {"ok": false, "why": "the test is too long", "rows": 0}
	b.step()
	for n in words.size():
		var bad: String = b.token(words[n])
		rows += int(words[n].contains("?"))
		if bad != "":
			return {"ok": false, "why": bad, "rows": rows, "at": n}
	return {"ok": rows > 0, "why": "" if rows > 0 else "the test asks for nothing", "rows": rows}


func token(w: String) -> String:
	if w.begins_with("wait="):
		var long: float = w.substr(5).to_float()
		if time + long > LONGEST:
			return "the test takes too long"
		for _i in roundi(long * 10.0):
			step()
		return ""
	if w == "save":
		return _save()
	var sign_: String = "^" if w.contains("^") else "?" if w.contains("?") else "="
	var name: String = w.get_slice(sign_, 0)
	var word: String = w.substr(name.length() + 1)
	var unit: String = name.get_slice(".", 0)
	var tag: String = name.substr(unit.length() + 1) if name.contains(".") else ""
	if tag == "" and not fluids.has(unit) and not cncs.has(unit) and not drives.has(unit) and unit != "STAND" and not yards.has(unit) and not robots.has(unit) and not stores.has(unit) and not machines.has(unit) and not _is_place(unit): # one unit needs no name in front
		tag = unit
		if robots.is_empty() and plcs.is_empty():
			return "there is no %s here" % unit
		unit = robots.keys()[0] if not robots.is_empty() else plcs.keys()[0]
	elif not plcs.is_empty() and not fluids.has(unit) and not cncs.has(unit) and not drives.has(unit) and unit != "STAND" and not peers.has(unit) and not robots.has(unit) and not stores.has(unit) and not machines.has(unit) and not _is_place(unit): # the place of a list, like BOOK.2
		tag = name
		unit = plcs.keys()[0]
	if sign_ == "^":
		for _i in maxi(word.to_int(), 1):
			var bad: String = put(unit, tag, "1")
			if bad != "":
				return bad
			step()
			step()
			put(unit, tag, "0")
			step()
		return ""
	if sign_ == "=":
		var bad: String = put(unit, tag, word)
		step()
		step()
		return bad
	return asked(unit, tag, word)


func _is_place(name: String) -> bool:
	return robots.values().any(func(r: RobotCore) -> bool: return r.prog.places.has(name))


func put(unit: String, tag: String, word: String) -> String:
	if peers.has(unit) and tag in ["net", "lose"]:
		peers[unit].net = word != "0" if tag == "net" else peers[unit].net
		peers[unit].lose = word.to_int() if tag == "lose" else peers[unit].lose
		return ""
	if fluids.has(unit):
		var n: Variant = PlcText.value(word) if word.contains("%") else word.to_float() if word.is_valid_float() else null
		return fluids[unit].tell(tag, float(n)) if n != null else "%s is no number" % word
	if unit == "STAND" and stand.has(tag):
		stand[tag] = int(word != "0")
		return ""
	if unit == "STAND" and tag == "power":
		supply = word != "0"
		return ""
	if drives.has(unit):
		return drives[unit].tell(tag, word.to_float()) if word.is_valid_float() else "%s is no number" % word
	if cncs.has(unit):
		if tag == "POWER":
			(cncs[unit].host as Shelves).power = word != "0"
			return ""
		return cncs[unit].tell(tag, word.to_float()) if word.is_valid_float() else "%s is no number" % word
	if yards.has(unit) or peers.has(unit) and peers[unit].of != null:
		return _put_yard(unit, tag, word)
	if plcs.has(unit) and tag == "power": # without current it forgets and drops everything
		if word == "0":
			_dark[unit] = true
			plcs[unit].reset(plcs[unit].kept(true))
		else:
			_dark.erase(unit)
		return ""
	if plcs.has(unit):
		return PlcBench._put(plcs[unit], tag, word)
	if robots.has(unit):
		var r: RobotCore = robots[unit]
		match tag:
			"power":
				_hands[unit].power = word != "0"
			"home":
				_hands[unit].switch_ = word != "0"
			"tool":
				r.s["tool"] = word if word != "0" else ""
			"reset":
				if word == "1":
					r.reset()
			"stop":
				if word == "1":
					r.s["go"] = not r.s["go"]
			_:
				var t: Dictionary = r.prog.tags.get(tag, {})
				if t.get("k", "") == "input":
					_by_hand.get_or_add(unit, {})[int(t["ch"])] = int(word != "0")
				elif t.get("k", "") == "num":
					r.core.put(tag, word.to_int())
				else:
					return "%s takes no %s" % [unit, tag]
		return ""
	if machines.has(unit):
		if tag == "halt":
			machines[unit]["halt"] = word != "0"
			return ""
		var box: Dictionary = machines[unit]["e"]["in" if tag != "out" else "out"]
		return _fill(box, word)
	var s: Dictionary = stores.get_or_add(unit, {"items": {}, "room": 40, "is": ""})
	match tag:
		"room":
			s["room"] = word.to_int()
		"is":
			s["is"] = word
		_:
			return _fill(s["items"], word)
	return ""


static func _fill(box: Dictionary, word: String) -> String:
	box.clear()
	if word == "0":
		return ""
	for x: String in word.split("+"):
		if not ItemDB.is_item(x.get_slice("*", 0)) and x.get_slice("*", 0) != "part": # one of somebody's own
			return "there is no thing %s" % x.get_slice("*", 0)
		box[x.get_slice("*", 0)] = maxi(x.get_slice("*", 1).to_int(), 1) if x.contains("*") else 1
	return ""


func _put_yard(unit: String, tag: String, word: String) -> String:
	if peers[unit].of is BusCore:
		var k: int = BusCore._way(tag, "IN")
		if k < 0:
			return "%s takes no %s" % [unit, tag]
		var bus: BusCore = peers[unit].of
		bus.feel(k, 0.0 if word == "~" else 10.0 if word == "1" else 1.0 + int(PlcText.value(word)) / 125.0)
		return ""
	var y: Yard = yards[unit]
	match tag:
		"power":
			y.power = word != "0"
		"TRAIN":
			y.train = word.to_int()
		"wagon":
			return _fill(y.wagon, word)
		"block": # a lane that nobody can use, like 1-2, or 0 for none
			y.shut = [] if word == "0" else [[mini(word.get_slice("-", 0).to_int(), word.get_slice("-", 1).to_int()), maxi(word.get_slice("-", 0).to_int(), word.get_slice("-", 1).to_int())]]
		_:
			if tag.begins_with("batt") and y.core is FleetCore:
				y.core.all[tag.substr(4).to_int() - 1]["kj"] = FleetCore.FULL * int(PlcText.value(word)) / 1000.0
			elif tag.begins_with("deck") and y.core is FleetCore:
				return _fill(y.core.all[tag.substr(4).to_int() - 1]["items"], word)
			elif tag.is_valid_int() and tag.to_int() >= 1 and tag.to_int() <= y.n and y.core is CraneCore:
				return _fill(y.box(tag.to_int()), word)
			else:
				return "%s takes no %s" % [unit, tag]
	return ""


func asked(unit: String, tag: String, word: String) -> String:
	if fluids.has(unit):
		var v: Variant = fluids[unit].read_(tag) if tag != "FELL" else many((fluids[unit].host as Shelves).fell)
		if v == null:
			return "nobody knows %s" % tag
		return "" if PartCore.near(float(v), word) else "%s of %s is %s, it should be %s" % [tag, unit, String.num(v, 3), word]
	if unit == "STAND" and stand.has(tag):
		return "" if PartCore.near(stand[tag], word) else "%s of the stand is %d, it should be %s" % [tag, stand[tag], word]
	if drives.has(unit):
		var v: Variant = drives[unit].read_(tag)
		return "nobody knows %s" % tag if v == null else "" if PartCore.near(float(v), word) else "%s of %s is %s, it should be %s" % [tag, unit, String.num(v, 3), word]
	if cncs.has(unit):
		var v: Variant = cncs[unit].read_(tag)
		if v == null:
			return "nobody knows %s" % tag
		return "" if PartCore.near(float(v), word) else "%s of %s is %s, it should be %s (%s)" % [tag, unit, String.num(v, 3), word, cncs[unit].state()]
	if peers.has(unit) and peers[unit].of != null:
		var v: Variant = peers[unit].of.tag(tag)
		if v != null:
			var want: int = PlcText.code_of(word) if ItemDB.is_item(word) else int(PlcText.value(word.trim_prefix("<").trim_prefix(">"))) if PlcText.value(word.trim_prefix("<").trim_prefix(">")) != null else -1
			return "" if (int(v) < want if word.begins_with("<") else int(v) > want if word.begins_with(">") else int(v) == want) else "%s of %s is %d, it should be %s%s" % [tag, unit, v, word, " (%s)" % yards[unit].core.state() if yards.has(unit) and yards[unit].core is CraneCore else ""]
	if plcs.has(unit):
		return PlcBench._asked(plcs[unit], tag, word) if plcs[unit].place(tag) >= 0 else "nobody knows %s" % tag
	if robots.has(unit):
		var r: RobotCore = robots[unit]
		var got: String = ""
		match tag:
			"":
				got = "fault" if r.s["fault"] != "" else "done" if String(r.prog.ops[r.s["at"]][0]) == "stop" else "works"
				return "" if got == word else "%s: %s, it should be %s" % [unit, r.state(), word]
			"HELD":
				got = r.s["held"] if r.s["held"] != "" else "0"
			"TOOL":
				got = r.s["tool"]
			"lost":
				got = str(many(_hands[unit].fell))
			_:
				if not r.prog.tags.has(tag):
					return "nobody knows %s" % tag
				got = str(signal_of(unit, tag))
		return "" if got == word else "%s of %s is %s, it should be %s (%s)" % [tag, unit, got, word, r.state()]
	var box: Dictionary = (yards[unit].wagon if tag == "wagon" else yards[unit].core.all[tag.substr(4).to_int() - 1]["items"] if tag.begins_with("deck") else yards[unit].box(tag.to_int())) if yards.has(unit) else machines[unit]["e"]["out" if tag != "in" else "in"] if machines.has(unit) else (stores.get(unit, {}) as Dictionary).get("items", {})
	if word.begins_with(">") or word.begins_with("<") or word.is_valid_int():
		return "" if PartCore.near(many(box), word) else "%s holds %d, it should be %s" % [unit, many(box), word]
	var want: Dictionary = {}
	var bad: String = _fill(want, word)
	if bad != "":
		return bad
	return "" if want.keys().all(func(id: String) -> bool: return int(box.get(id, 0)) == int(want[id])) else "%s holds %s, it should be %s" % [unit, ItemDB.cost_text(box) if not box.is_empty() else "nothing", word]


## As if the world was saved here and read again.
func _save() -> String:
	var ins: Dictionary = {} # what is wired to a controller comes again by itself, not what a test holds down
	for name: String in plcs:
		for t: String in plcs[name].prog.tags:
			if plcs[name].prog.tags[t]["k"] in ["in", "ok"]:
				ins[[name, t]] = plcs[name].get_(t)
	var takes: Dictionary = {}
	for name: String in cncs:
		takes[name] = cncs[name].takes
	var bad: String = again(JSON.parse_string(JSON.stringify(kept())))
	for k: Array in ins:
		plcs[k[0]].put(k[1], ins[k])
	for name: String in takes:
		cncs[name].takes = takes[name]
	return bad


## Everything that has to be known to go on later.
func kept() -> Dictionary:
	var out: Dictionary = {"plc": {}, "robot": {}, "fluid": {}, "cnc": {}, "drive": {}, "yard": {}, "store": {}, "machine": {}, "stand": stand.duplicate()}
	for name: String in plcs:
		out["plc"][name] = plcs[name].kept(true)
	for name: String in robots:
		out["robot"][name] = robots[name].s
	for name: String in fluids:
		out["fluid"][name] = fluids[name].state()
	for name: String in cncs:
		out["cnc"][name] = cncs[name].kept()
	for name: String in drives:
		out["drive"][name] = drives[name].s
	for name: String in yards:
		var core: Object = yards[name].core
		out["yard"][name] = core.s if core is CraneCore else core.all.map(func(v: Dictionary) -> Dictionary: return FleetCore.write(v)) if core is FleetCore else {}
	for name: String in stores:
		out["store"][name] = stores[name]["items"].duplicate()
	for name: String in machines:
		var e: Dictionary = machines[name]["e"]
		out["machine"][name] = {"in": e["in"].duplicate(), "out": e["out"].duplicate(), "done": e["done"], "joule": e.get("joule", 0.0), "sum": e.get("sum", 0)}
	return out


## Takes such a state, out of a file, back. "" or what cannot be read.
func again(v: Variant) -> String:
	if not v is Dictionary or not (v as Dictionary).has_all(["plc", "robot", "fluid", "cnc", "drive", "yard", "store", "machine"]):
		return "the state cannot be read again"
	for name: String in robots:
		var old: RobotCore = robots[name]
		var state: Dictionary = RobotUnit.read_state(v["robot"].get(name), old.prog.arm)
		if state.is_empty():
			return "the state of %s cannot be read again" % name
		robots[name] = RobotCore.new(old.prog, _hands[name], state)
		_taken.clear()
	for name: String in robots:
		robots[name].again()
	for name: String in fluids:
		var old: FluidCore = fluids[name]
		var u: Array = _units.filter(func(x: Array) -> bool: return x[0] == name)[0]
		var fresh: FluidCore = FluidCore.written(u[4], old.air, old.room * 1000.0)
		if not fresh.again(v["fluid"].get(name)):
			return "the circuit %s cannot be read again" % name
		fresh.host = old.host
		fluids[name] = fresh
	for name: String in cncs:
		var fresh: CncCore = CncCore.new(cncs[name].prog, cncs[name].host)
		if not fresh.again(v["cnc"].get(name)):
			return "the machine %s cannot be read again" % name
		cncs[name] = fresh
	for name: String in drives:
		if not drives[name].again(v["drive"].get(name)):
			return "the drive %s cannot be read again" % name
	for name: String in yards:
		var core: Object = yards[name].core
		if core is CraneCore:
			var state: Dictionary = CraneCore.read_state(v["yard"].get(name))
			if state.is_empty():
				return "the state of %s cannot be read again" % name
			core.s = state.merged(CraneCore.new(null).s)
		elif core is FleetCore:
			if not v["yard"].get(name) is Array or (v["yard"][name] as Array).size() != core.all.size():
				return "the vehicles of %s cannot be read again" % name
			core.all = (v["yard"][name] as Array).map(func(x: Variant) -> Dictionary: return FleetCore.read(x))
			if core.all.any(func(x: Dictionary) -> bool: return x.is_empty()):
				return "the vehicles of %s cannot be read again" % name
	for name: String in plcs: # a memory module holds what is to be kept
		plcs[name].reset(v["plc"].get(name))
	for box: String in v["store"]:
		if stores.has(box):
			var bad: String = _box(stores[box]["items"], v["store"][box])
			if bad != "":
				return bad
	for name: String in machines:
		var m: Variant = v["machine"].get(name)
		if not m is Dictionary:
			return "the machine %s cannot be read again" % name
		var e: Dictionary = machines[name]["e"]
		for box: String in ["in", "out"]:
			var bad: String = _box(e[box], m.get(box))
			if bad != "":
				return bad
		e["done"] = maxi(int(m.get("done", 0)), 0)
		e["joule"] = maxf(float(m.get("joule", 0.0)), 0.0)
		e["sum"] = maxi(int(m.get("sum", 0)), 0)
		machines[name]["sum"] = e["sum"]
	for t: String in stand:
		stand[t] = int(v.get("stand", {}).get(t, 0) != 0)
	return ""


static func _box(box: Dictionary, v: Variant) -> String:
	if not v is Dictionary:
		return "a store cannot be read again"
	box.clear()
	for id: Variant in v:
		if not id is String or not ItemDB.is_item(id) and id != "part" or GameSession._int_in(v[id], 1, 100000) == null:
			return "a store cannot be read again"
		box[id] = int(v[id])
	return ""
