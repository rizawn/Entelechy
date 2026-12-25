class_name ElGadgets
extends RefCounted
## Devices that live on the 10 V of a housing and join its board to the plant: machine interface, item reader, route
## gate, operator panel, signal tower, signal terminal, governor drive. Each takes signals at some posts and gives them at others, a
## step after it saw what it tells. None of them makes a machine work that has no power, material or room: they can
## only hold it.
##
## building: mode: AUTO, HAND or OFF (interface);  picks: three items (reader);  keys, springs: one bit for each key
##   (panel);  halt: held now, not saved;  asked: speed a governor drive asks of an engine, not saved

const AUTO: int = 0
const HAND: int = 1
const OFF: int = 2
const MODES: PackedStringArray = ["automatic", "by hand", "off"]
const LOW: float = 3.0 # volts: below is a no, above HIGH a yes, between is nothing one may act on
const HIGH: float = 6.0
const OHM: float = 100.0 # behind what it gives
const TAKES: float = 1.0e5 # what a signal it takes hangs on
const PRESS: int = 5 # steps a key that springs back stays down
const STUCK: int = 50 # steps a machine may stand with everything it needs before that is called a fault
const FEELS: Dictionary = {"interface": "a machine, a belt or an arm", "governor": "a steam engine or turbine that has a governor", "reader": "a belt or route gate"}

var plant: PlantSim = null
var cells: Array[Vector2i] = []
var halted: Dictionary = {} # machines that are held now
var governed: Dictionary = {} # engines that are told a speed now

var _of: Dictionary = {} # cell -> what is remembered from step to step


func _init(p: PlantSim) -> void:
	plant = p


func refresh(all: Array) -> void:
	cells.clear()
	for c: Vector2i in all:
		if BuildingDB.INFO[plant.session.buildings[c]["kind"]].has("gadget"):
			cells.append(c)
	cells.sort()
	for c: Vector2i in _of.keys():
		if not cells.has(c):
			_of.erase(c)


static func supplied(p: CircuitNet.Part) -> bool:
	return p != null and p.volts > ElSensors.LEAST_V


## The machine at its back, or any other beside it that fits.
static func target(s: GameSession, cell: Vector2i, b: Dictionary) -> Variant:
	var what: String = BuildingDB.INFO[b["kind"]]["gadget"]
	for turn: int in [2, 1, 3, 0]:
		var n: Vector2i = cell + BuildingDB.dir_of(int(b["rot"]) + turn)
		n = s.covers.get(n, n)
		if not s.buildings.has(n):
			continue
		var kind: String = s.buildings[n]["kind"]
		if what == "governor":
			if BuildingDB.INFO[kind].has("govern"):
				return n
			continue
		if BuildingDB.MOVERS.has(kind) or what == "interface" and (BuildingDB.is_station(kind) or is_arm(kind)):
			return n
	return null


static func is_arm(kind: String) -> bool:
	return BuildingDB.like(kind) == "steam_inserter"


## Before the power network is worked out: acts on what stood at its posts and decides what it gives next.
func step() -> void:
	var hold: Dictionary = {}
	var told: Dictionary = {}
	for c: Vector2i in cells:
		var b: Dictionary = plant.session.buildings.get(c, {})
		var p: CircuitNet.Part = plant.current.by_cell.get(c)
		if b.is_empty():
			continue
		var on: bool = supplied(p)
		var x: Dictionary = _of.get_or_add(c, {})
		match String(BuildingDB.INFO[b["kind"]]["gadget"]):
			"interface":
				_interface(c, b, p, on, x, hold)
			"reader":
				_give(p, on, _reads(c, b))
			"gate":
				_gate(c, b, p, on)
			"panel":
				if int(x.get("down", 0)) > 0:
					x["down"] -= 1
					if x["down"] == 0:
						b["keys"] = int(b.get("keys", 0)) & ~int(b.get("springs", 0))
				_give(p, on, range(4).map(func(k: int) -> bool: return int(b.get("keys", 0)) >> k & 1 == 1))
				b["lit"] = _bits(p, on, 6, 4)
			"tower":
				b["lit"] = _bits(p, on, 2, 4)
			"governor":
				_governor(c, b, p, on, x, told)
			"counter":
				var sums: Array = b.get_or_add("counts", [0, 0, 0, 0])
				for k in 4 if on else 0:
					var l: int = level(p, k + 2)
					if l == 1 and x.get(k, 1) == 0:
						sums[k] = (int(sums[k]) + 1) % 65536
						plant.session.dirty = true
					if l >= 0:
						x[k] = l
			"zone":
				_give(p, on, [plant.boards.reserved.has("zone %d" % int(b.get("zone", 1)))])
	for c: Vector2i in halted:
		if not hold.has(c) and plant.session.buildings.has(c):
			plant.session.buildings[c].erase("halt")
	for c: Vector2i in hold:
		plant.session.buildings[c]["halt"] = true
	halted = hold
	for c: Vector2i in governed:
		if not told.has(c) and plant.session.buildings.has(c):
			plant.session.buildings[c].erase("asked")
	for c: Vector2i in told:
		plant.session.buildings[c]["asked"] = told[c]
	governed = told


## Volts at a post against its minus, as the network had them last.
static func at(p: CircuitNet.Part, post: int) -> float:
	return p.told[post] if p != null and post < p.told.size() else 0.0


## 1, 0, or -1 for what is neither. A post nobody leads to is a no.
static func level(p: CircuitNet.Part, post: int) -> int:
	var v: float = at(p, post)
	return 1 if v > HIGH else 0 if v < LOW else -1


static func _bits(p: CircuitNet.Part, on: bool, from: int, many: int) -> int:
	var out: int = 0
	for k in many if on else 0:
		out |= int(at(p, from + k) > HIGH) << k
	return out


static func _give(p: CircuitNet.Part, on: bool, says: Array) -> void:
	if p == null:
		return
	p.gives.resize(says.size())
	for k in says.size():
		p.gives[k] = EraFour.GIVES if on and says[k] else 0.0


# ---------------------------------------------------------------- machine interface

func _interface(c: Vector2i, b: Dictionary, p: CircuitNet.Part, on: bool, x: Dictionary, hold: Dictionary) -> void:
	var to: Variant = target(plant.session, c, b)
	if to == null:
		_give(p, false, [false, false, false, false, false])
		return
	var may: bool = allows(b, p)
	if not may:
		hold[to] = true
	if x.has("may") and x["may"] != may:
		plant.session.count_stat("interface_switched", 1)
		if is_arm(plant.session.buildings[to]["kind"]) and int(b.get("mode", AUTO)) == AUTO:
			plant.session.count_stat("arm_switched", 1)
		if not may and int(b.get("mode", AUTO)) == AUTO and int(x.get("batch", 0)) > 0:
			plant.session.count_stat("batches", 1)
		x["batch"] = 0
	x["may"] = may
	var s: Dictionary = state_of(plant, to)
	var sum: int = s["sum"]
	if not x.has("sum") or sum < int(x["sum"]):
		x["sum"] = sum
	x["batch"] = int(x.get("batch", 0)) + sum - int(x["sum"])
	x["due"] = mini(int(x.get("due", 0)) + sum - int(x["sum"]), 99)
	x["sum"] = sum
	x["pulse"] = int(x.get("pulse", 0)) - 1 # a tenth of a second high, a tenth low, so that each piece can be counted
	if x["pulse"] < -1 and int(x["due"]) > 0:
		x["due"] -= 1
		x["pulse"] = 1
	x["idle"] = 0 if s["runs"] or not s["ready"] or hold.has(to) else mini(int(x.get("idle", 0)) + 1, STUCK)
	_give(p, on, [s["runs"], s["broken"] or int(x["idle"]) >= STUCK, s["input"], s["space"], x["pulse"] > 0])


## Whether the machine may work. OFF beats all; by hand nothing holds it; a board must say ENABLE and not STOP, and
## without current or with a level that is neither it says neither.
static func allows(b: Dictionary, p: CircuitNet.Part) -> bool:
	match int(b.get("mode", AUTO)):
		HAND:
			return true
		OFF:
			return false
	return supplied(p) and level(p, 2) == 1 and level(p, 3) == 0


## {runs, broken, input, space, ready, sum} of a machine or belt.
static func state_of(plant_: PlantSim, c: Vector2i) -> Dictionary:
	var s: GameSession = plant_.session
	var b: Dictionary = s.buildings[c]
	if BuildingDB.MOVERS.has(b["kind"]):
		var items: Array = Logistics.items_of(b)
		var moves: bool = plant_.sim.logistics.speed_now(c) > 0
		return {"runs": moves, "broken": b.get("tripped", false), "input": not items.is_empty(), "space": ahead_free(plant_, c), "ready": false, "sum": int(b.get("sum_out", 0))}
	if is_arm(b["kind"]):
		var idle: bool = int(b.get("phase", Arms.WAIT)) == Arms.WAIT
		var power: bool = float(b.get(Arms.store_of(b), 0.0)) >= 100.0
		return {"runs": not idle and power, "broken": false, "input": plant_.sim.logistics.arms.sees(c, b), "space": int(b.get("phase", Arms.WAIT)) != Arms.PLACE, "ready": false, "sum": int(b.get("sum_out", 0))}
	var e: Dictionary = s.crusher_entry(c)
	var mark: Array = [e["done"], (e["state"] as PackedInt64Array)[1], snappedf(float(e.get("joule", 0.0)), 1.0)]
	var runs: bool = e.has("mark") and e["mark"] != mark or float(plant_.seen.get(c, {}).get("burn", 0.0)) > 0.0 and Processing.can_work(e)
	e["mark"] = mark
	if runs:
		e["ran"] = 3
	elif int(e.get("ran", 0)) > 0:
		e["ran"] -= 1
		runs = true
	return {"runs": runs and not b.get("halt", false), "broken": b.get("tripped", false) or e.get("spent", false), "input": Processing.has_inputs(e) and Processing.has_water(e), "space": Processing.has_room(e),
		"ready": Processing.can_work(e), "sum": int(e.get("sum", 0))}


## Whether the piece in front of a belt or gate could go on.
static func ahead_free(plant_: PlantSim, c: Vector2i) -> bool:
	var b: Dictionary = plant_.session.buildings[c]
	var items: Array = Logistics.items_of(b)
	if items.is_empty():
		return true
	return plant_.sim.logistics.outs(c, b, items[0][0]).any(func(n: Vector2i) -> bool: return plant_.sim.logistics.has_place(n, items[0][0], c))


# ---------------------------------------------------------------- item reader and route gate

## VALID, CLASS0, CLASS1, MOVE, SPACE of what is behind it.
func _reads(c: Vector2i, b: Dictionary) -> Array:
	var to: Variant = target(plant.session, c, b)
	if to == null:
		return [false, false, false, false, false]
	var it: String = seen(plant.session, to)
	var n: int = class_of(b, it)
	return [it != "", n & 1 == 1, n & 2 == 2, plant.sim.logistics.speed_now(to) > 0, ahead_free(plant, to)]


## The piece that lies in front of it: on a belt one past the middle, in a gate the one that waits.
static func seen(s: GameSession, c: Vector2i) -> String:
	var items: Array = Logistics.items_of(s.buildings[c])
	if items.is_empty() or int(items[0][1]) < (Logistics.FULL if s.buildings[c]["kind"] == "route_gate" else Logistics.FULL / 2):
		return ""
	return items[0][0]


## 1 to 3: which of its three things it is; 0 any other.
static func class_of(b: Dictionary, id: String) -> int:
	return (b.get("picks", ["", "", ""]) as Array).find(id) + 1 if id != "" else 0


func _gate(c: Vector2i, b: Dictionary, p: CircuitNet.Part, on: bool) -> void:
	var told: Array = [level(p, 2), level(p, 3)]
	b["route"] = 0 if not on or told.has(-1) else int(told[0]) + 2 * int(told[1])
	var items: Array = Logistics.items_of(b)
	_give(p, on, range(1, 4).map(func(way: int) -> bool:
		var n: Vector2i = gate_out(c, b, way)
		return plant.session.buildings.has(plant.session.covers.get(n, n)) and (items.is_empty() or plant.sim.logistics.has_place(n, items[0][0], c))))


## Cell behind way 1 left, 2 ahead or 3 right.
static func gate_out(c: Vector2i, b: Dictionary, way: int) -> Vector2i:
	return c + BuildingDB.dir_of(int(b["rot"]) + [3, 0, 1][way - 1])


# ---------------------------------------------------------------- governor drive

## Speed that is asked for, rpm: 1 V none, 9 V the highest the engine has a governor for. 0 for a signal that is no
## signal. Two drives at one engine: the lower one counts.
static func asks(p: CircuitNet.Part, on: bool, kind: String) -> float:
	var v: float = at(p, 2)
	return 0.0 if not on or v < 0.5 or v > 9.8 else clampf((v - 1.0) / 8.0, 0.0, 1.0) * top_speed(kind)


static func top_speed(kind: String) -> float:
	return float((BuildingDB.INFO[kind]["govern"] as Array).max())


func _governor(c: Vector2i, b: Dictionary, p: CircuitNet.Part, on: bool, x: Dictionary, told: Dictionary) -> void:
	var to: Variant = target(plant.session, c, b)
	if to == null:
		_give(p, false, [false])
		return
	var e: Dictionary = plant.session.buildings[to]
	var rpm: float = asks(p, on, e["kind"])
	told[to] = minf(rpm, told.get(to, INF))
	_give(p, on, [PlantSim.pressure(e) > 0.05 and e.get("on", true)])
	if rpm > 1.0 and absf(absf(plant.sim.rpm_of(to)) / rpm - 1.0) < 0.05: # held: ten steps are a second
		x["held"] = int(x.get("held", 0)) + 1
		if x["held"] >= 10:
			x["held"] = 0
			plant.session.count_stat("governed", 1)
	else:
		x["held"] = 0


# ---------------------------------------------------------------- operator panel

func press(c: Vector2i, key: int) -> void:
	var b: Dictionary = plant.session.buildings[c]
	if int(b.get("springs", 0)) >> key & 1:
		b["keys"] = int(b.get("keys", 0)) | 1 << key
		_of.get_or_add(c, {})["down"] = PRESS
	else:
		b["keys"] = int(b.get("keys", 0)) ^ 1 << key
	plant.session.dirty = true


# ---------------------------------------------------------------- in words

static func text(plant_: PlantSim, c: Vector2i, b: Dictionary) -> String:
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	var p: CircuitNet.Part = plant_.current.by_cell.get(c)
	var on: bool = supplied(p)
	var supply: String = "" if on else "NOT CONNECTED: it wants 10 V at + and - from a housing or rack. " if p == null or absf(p.volts) < 0.5 else "NO SUPPLY: %.1f V between + and -, it needs %.0f. " % [p.volts, ElSensors.LEAST_V]
	match String(info["gadget"]):
		"interface":
			var to: Variant = target(plant_.session, c, b)
			if to == null:
				return "FEELS NOTHING: put its back against %s" % FEELS["interface"]
			var name: String = BuildingDB.display_name(plant_.session.buildings[to]["kind"]).to_lower()
			match int(b.get("mode", AUTO)):
				HAND:
					return "BY HAND: the %s works as if nothing were wired to it" % name
				OFF:
					return "OFF: the %s is held by the key on this interface" % name
			var said: String = "STOP is high" if level(p, 3) == 1 else "ENABLE is low" if level(p, 2) == 0 else "a level is neither high nor low" if -1 in [level(p, 2), level(p, 3)] else ""
			return "%sAUTOMATIC: %s" % [supply, "the board lets the %s work" % name if allows(b, p) else "the %s is held%s" % [name, ", " + said if on else ""]]
		"reader":
			var to: Variant = target(plant_.session, c, b)
			if to == null:
				return "FEELS NOTHING: put its back against %s" % FEELS["reader"]
			var it: String = seen(plant_.session, to)
			return supply + ("Nothing in front of it" if it == "" else "%s, class %d" % [ItemDB.item_name(it), class_of(b, it)])
		"gate":
			var way: int = b.get("route", 0)
			return supply + ("Holds what comes: ROUTE is 0" if way == 0 else "Sends to the %s" % ["left", "front", "right"][way - 1])
		"panel":
			var down: Array = range(4).filter(func(k: int) -> bool: return int(b.get("keys", 0)) >> k & 1 == 1).map(func(k: int) -> String: return str(k + 1))
			return "%sKeys down: %s" % [supply, ", ".join(down) if not down.is_empty() else "none"]
		"governor":
			var to: Variant = target(plant_.session, c, b)
			if to == null:
				return "FEELS NOTHING: put its back against %s" % FEELS["governor"]
			var e: Dictionary = plant_.session.buildings[to]
			var rpm: float = asks(p, on, e["kind"])
			var said: String = "ASKS %.0f rpm, the %s turns at %.0f" % [rpm, BuildingDB.display_name(e["kind"]).to_lower(), absf(plant_.sim.rpm_of(to))] if rpm > 0.0 else "CLOSES THE STEAM: %s" % ("SPEED is 1 V or less" if at(p, 2) >= 0.5 else "nothing comes to SPEED")
			return supply + (said if on else "CLOSES THE STEAM")
		"tower":
			var lit: Array = range(4).filter(func(k: int) -> bool: return int(b.get("lit", 0)) >> k & 1 == 1).map(func(k: int) -> String: return ["green", "yellow", "red", "horn"][k])
			return supply + ("Dark" if lit.is_empty() else "Shows %s" % ", ".join(lit))
		"counter":
			return supply + "Counted %s" % ", ".join((b.get("counts", [0, 0, 0, 0]) as Array).map(func(n: int) -> String: return str(n)))
		"zone":
			var who: Variant = plant_.boards.reserved.get("zone %d" % int(b.get("zone", 1)))
			return supply + "ZONE %d: %s" % [int(b.get("zone", 1)), "free" if who == null else "a robot is in it"]
		"plc", "screen", "net":
			var run: Object = plant_.boards.runs.get(c)
			if run != null:
				return run.state()
			var cpu: Array = plant_.boards.runs.keys().filter(func(n: Vector2i) -> bool: return plant_.boards.runs[n] is PlcUnit and (plant_.boards.runs[n].row["all"] as Array).has(c))
			if cpu.is_empty():
				return "IN NO ROW: it belongs to the right of a controller processor, side by side and turned the same way"
			var slot: int = (plant_.boards.runs[cpu[0]].row["slots"] as Array).find(c)
			return supply + ("MODULE %d of its controller" % (slot + 1) if slot >= 0 else "IN THE ROW of its controller")
	return "Joins what is led to the same screw"


## What stands at each signal post, for the inspector and the logic probe.
static func posts(p: CircuitNet.Part) -> PackedStringArray:
	var out: PackedStringArray = []
	if p.el.has("relays"):
		for k in int(p.el["relays"]):
			out.append("K%d %s" % [k + 1, "closed" if int(p.b.get("rel", 0)) >> k & 1 else "open"])
		return out
	if p.kind in ["plc_analog_in", "plc_analog_out"]:
		for k in range(2, p.told.size()):
			out.append("%s %.2f V" % [p.el["posts"][k], p.told[k]])
		return out
	for k in range(2, (p.el["posts"] as Array).size()):
		if p.el["posts"][k] == "SPEED":
			out.append("SPEED %.1f V" % at(p, k))
			continue
		var l: int = level(p, k)
		out.append("%s %s" % [p.el["posts"][k], "high" if l == 1 else "low" if l == 0 else "between, %.1f V" % at(p, k)])
	return out


# ---------------------------------------------------------------- save

const KEYS: PackedStringArray = ["mode", "picks", "keys", "springs", "counts", "zone"]


static func read(e: Dictionary, b: Dictionary) -> String:
	var what: String = BuildingDB.INFO[b["kind"]]["gadget"]
	for k: Array in [["mode", "interface", 2], ["keys", "panel", 15], ["springs", "panel", 15]]:
		if e.has(k[0]):
			var n: Variant = GameSession._int_in(e[k[0]], 0, k[2])
			if n == null or what != k[1]:
				return "invalid setting of a device"
			b[k[0]] = n
	if e.has("zone"):
		b["zone"] = GameSession._int_in(e["zone"], 1, 99)
		if b["zone"] == null or what != "zone":
			return "invalid number of a zone"
	if e.has("counts"):
		if what != "counter" or not e["counts"] is Array or (e["counts"] as Array).size() != 4 or not (e["counts"] as Array).all(func(n: Variant) -> bool: return GameSession._int_in(n, 0, 65535) != null):
			return "invalid counters"
		b["counts"] = (e["counts"] as Array).map(func(n: Variant) -> int: return int(n))
	if e.has("picks"):
		if what != "reader" or not e["picks"] is Array or (e["picks"] as Array).size() != 3:
			return "invalid setting of an item reader"
		b["picks"] = (e["picks"] as Array).map(func(id: Variant) -> String: return id if id is String and ItemDB.is_item(id) else "")
	return ""
