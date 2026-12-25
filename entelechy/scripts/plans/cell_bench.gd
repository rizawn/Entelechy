class_name CellBench
extends RefCounted
## A working cell on paper: controllers, robots, places with things in them and machines with their real recipes, all
## wired. Everything runs by the same rules as in the works; only nothing is used up and nothing costs current.
##
## A plan of one robot is its program. A plan of a cell has more than one unit:
##   unit LINE plc [address] | robot | machine recipe_id | store [room]     then its program, up to the next unit
##   wire LINE.START ARM.READY        a signal from one to another. A machine gives RUN, INPUT, SPACE, DONE and takes
##                                    ENABLE and STOP; a store gives ANY and FULL
## Robots know places by name, so two that write FEEDER mean the same one.
##
## Tests: LINE.GO=1  LINE.GO^  wait=5  LINE.PUMP?1  FEEDER=copper_plate*3  BENCH?copper_plate*2  BENCH?0  BENCH.room=2
##   ARM?done|fault|works  ARM.HELD?copper_plate  ARM.tool=vacuum_gripper  ARM.power=0  ARM.reset^  ARM.home=0  ARM.lost?1
##   PRESS.halt=1  STORE.is=belt (another kind of thing stands there)  ARM.stop^  save (everything is written and read)

const TOKENS: int = 400
const LONGEST: float = 3600.0

var why: String = ""
var plcs: Dictionary = {} # name -> PlcCore
var robots: Dictionary = {} # name -> RobotCore
var stores: Dictionary = {} # name -> {items, room, is}
var machines: Dictionary = {} # name -> {e: entry of Processing, halt, runs, pulse, due}
var wires: Array = [] # [from, tag, to, tag]
var time: float = 0.0
var texts: Dictionary = {}

var _hands: Dictionary = {} # name of a robot -> Hands
var _taken: Dictionary = {} # place or zone -> robot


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

	func energy(_j: float) -> bool:
		return power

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
	if sort != "cell":
		return {"units": [["ARM" if sort == "robot" else "PLC", sort, "", 0, text]], "wires": [], "faults": []}
	var out: Dictionary = {"units": [], "wires": [], "faults": []}
	var rows: PackedStringArray = text.split("\n")
	for n in rows.size():
		var w: PackedStringArray = rows[n].get_slice("//", 0).strip_edges().split(" ", false)
		if w.size() > 2 and w[0] == "unit":
			if not w[2] in ["plc", "robot", "machine", "store"] or not w[1].is_valid_ascii_identifier() or out["units"].any(func(u: Array) -> bool: return u[0] == w[1]):
				out["faults"].append([n + 1, "write it like: unit LINE plc, robot, machine or store; every name once"])
			out["units"].append([w[1], w[2], " ".join(w.slice(3)), n + 1, ""])
		elif w.size() == 3 and w[0] == "wire" and w[1].contains(".") and w[2].contains("."):
			out["wires"].append([w[1].get_slice(".", 0), w[1].substr(w[1].find(".") + 1), w[2].get_slice(".", 0), w[2].substr(w[2].find(".") + 1), n + 1])
		elif not w.is_empty():
			if out["units"].is_empty() or not out["units"][-1][1] in ["plc", "robot"]:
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
	var has: Dictionary = {}
	for u: Array in all["units"]:
		var found: Array = []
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
	for u: Array in all["units"]:
		match String(u[1]):
			"plc":
				var core: PlcCore = PlcCore.new(PlcText.read(u[4]))
				plcs[u[0]] = core
				texts[u[0]] = [String(u[2]).to_int()]
				for name: String in core.prog.tags:
					if core.prog.tags[name]["k"] == "ok" or core.prog.tags[name]["k"] == "node":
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


static func entry(recipe: String) -> Dictionary:
	var state: PackedInt64Array = PackedInt64Array()
	state.resize(GameSession.CRUSHER_STATE_SIZE)
	return {"state": state, "recipe": recipe, "done": 0, "in": {}, "out": {}, "host": {"water": 1.0e6}}


func kind_at(place: String) -> String:
	return RecipeDB.RECIPES[machines[place]["e"]["recipe"]]["at"] if machines.has(place) else stores.get(place, {}).get("is", "")


# ---------------------------------------------------------------- running

func signal_of(unit: String, tag: String) -> int:
	if plcs.has(unit):
		return plcs[unit].get_(tag)
	if robots.has(unit):
		var t: Dictionary = robots[unit].prog.tags[tag]
		return int(robots[unit].s["out"]) >> int(t["ch"]) - 1 & 1 if t["k"] == "output" else robots[unit].core.get_(tag)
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
	for name: String in plcs:
		_talk(name)
		plcs[name].scan(1)
	for name: String in machines:
		_machine(name)
	for name: String in robots:
		robots[name].step(_hands[name].power)


## What a controller asks of another by its address goes there and comes back.
func _talk(name: String) -> void:
	var p: PlcText = plcs[name].prog
	for f: String in p.far:
		var x: Array = p.far[f]
		var to: String = ""
		for other: String in texts:
			if texts[other][0] == p.nodes[x[0]] and other != name:
				to = other
		plcs[name].put(x[0], int(to != "" and plcs[name].get_(x[0]) != 0) if to == "" else 1)
		if to == "" or not plcs[to].prog.tags.has(x[1]):
			continue
		if x[3]:
			if PlcTalk.may_write(plcs[to].prog, x[1]):
				plcs[to].put(x[1], plcs[name].vals[x[2]])
		else:
			plcs[name].vals[x[2]] = plcs[to].get_(x[1])


func _machine(name: String) -> void:
	var m: Dictionary = machines[name]
	var told: Dictionary = {}
	for w: Array in wires:
		if w[2] == name:
			told[w[3]] = signal_of(w[0], w[1])
	m["e"]["host"]["halt"] = m["halt"] or told.get("ENABLE", 1) == 0 or told.get("STOP", 0) == 1
	m["pulse"] = int(m["pulse"]) - 1
	var by_robot: bool = RecipeDB.RECIPES[m["e"]["recipe"]]["at"] == "assembly_station"
	m["runs"] = Processing.can_work(m["e"]) and not by_robot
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
	if tag == "" and not robots.has(unit) and not stores.has(unit) and not machines.has(unit) and not _is_place(unit): # one unit needs no name in front
		tag = unit
		unit = robots.keys()[0] if not robots.is_empty() else plcs.keys()[0]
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
		if not ItemDB.is_item(x.get_slice("*", 0)):
			return "there is no thing %s" % x.get_slice("*", 0)
		box[x.get_slice("*", 0)] = maxi(x.get_slice("*", 1).to_int(), 1) if x.contains("*") else 1
	return ""


func asked(unit: String, tag: String, word: String) -> String:
	if plcs.has(unit):
		return PlcBench._asked(plcs[unit], tag, word) if plcs[unit].prog.tags.has(tag) else "nobody knows %s" % tag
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
	var box: Dictionary = machines[unit]["e"]["out" if tag != "in" else "in"] if machines.has(unit) else (stores.get(unit, {}) as Dictionary).get("items", {})
	if word.begins_with(">") or word.is_valid_int():
		var least: int = word.trim_prefix(">").to_int()
		return "" if (many(box) > least if word.begins_with(">") else many(box) == least) else "%s holds %d, it should be %s" % [unit, many(box), word]
	var want: Dictionary = {}
	var bad: String = _fill(want, word)
	if bad != "":
		return bad
	return "" if want.keys().all(func(id: String) -> bool: return int(box.get(id, 0)) == int(want[id])) else "%s holds %s, it should be %s" % [unit, ItemDB.cost_text(box) if not box.is_empty() else "nothing", word]


## As if the world was saved here and read again.
func _save() -> String:
	for name: String in robots:
		var old: RobotCore = robots[name]
		var state: Dictionary = RobotUnit.read_state(JSON.parse_string(JSON.stringify(old.s)), old.prog.arm)
		if state.is_empty():
			return "the state of %s cannot be read again" % name
		robots[name] = RobotCore.new(old.prog, _hands[name], state)
		_taken.clear()
	for name: String in robots:
		robots[name].again()
	return ""
