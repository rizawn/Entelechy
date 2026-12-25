class_name CncCore
extends RefCounted
## A machine tool at work: takes stock, does its job step by step and gives a part, or a bad one. Host as in FluidCore:
## many(place, item), take, put, spare; and energy(J) -> bool.
##
## It takes START, STOP, RESET, GUARD (its door), CLAMPED (what holds the piece says so; -1: its own jaws do),
## and gives READY, RUN, DONE, ALARM, SPIN, CLAMP, TOOL, STEP, ERR (hundredths of a millimetre), PASS, REJECT.

const RATE: Dictionary = {"steel": 2.0, "bronze": 3.5, "polymer": 7.0} # cm3 a second
const J: Dictionary = {"steel": 2700.0, "bronze": 1500.0, "polymer": 500.0} # J for a cm3
const WEAR: Dictionary = {"steel": 4.0e-4, "bronze": 1.5e-4, "polymer": 0.4e-4} # of a tool, for a cm3
const DRY: float = 3.0 # a dry edge lasts a third
const FLUID_CM3: float = 400.0 # one can of cutting fluid
const PRINT: float = 0.6 # cm3 a second
const COOLS: float = 30.0 # s a printed part stays on its plate without current
const ALARMS: PackedStringArray = ["", "NO MATERIAL", "NOT CLAMPED", "TOOL MISSING", "TOOL BROKEN", "OUT OF TOLERANCE", "CURRENT WAS GONE", "NO ROOM", "DOOR OPEN"]

var prog: CncText = null
var item: String = "" # what a good one is called
var host: Object = null
var wear: float = 1.0 # a rule of the world
var tools: Dictionary = {} # number -> wear 0 to 1. One that is not here is missing
var s: Dictionary = {}
var takes: Dictionary = {"START": 0, "STOP": 0, "GUARD": 1, "CLAMPED": -1}
var err_set: float = 0.0 # mm that somebody moved its zero, for tests


func _init(p: CncText, h: Object) -> void:
	prog = p
	item = JobBook.item_of(p)
	host = h
	for n: int in p.tools:
		tools[n] = 0.0
	s = {"at": -1, "left": 0.0, "long": 0.0, "piece": {}, "alarm": 0, "hold": false, "done": 0, "good": 0, "bad": 0, "err": 0.0, "cool": FLUID_CM3, "off": 0.0, "made": "", "pulse": 0, "chips": 0.0, "kj": 0.0, "pass": 0, "reject": 0}


func running() -> bool:
	return int(s["at"]) >= 0 and int(s["alarm"]) == 0 and not s["hold"]


## Hundredths that its measures are off now: a worn edge cuts too little.
func error() -> float:
	var worst: float = 0.0
	for op: Array in prog.ops:
		if op[0] == "tool":
			worst = maxf(worst, float(tools.get(op[1], 0.0)))
	return worst * 0.2 + err_set


func step(dt: float = 0.1) -> void:
	s["pulse"] = maxi(int(s["pulse"]) - 1, 0)
	var power: bool = host.energy(30.0 if not running() else 300.0 * dt)
	if not power:
		s["off"] = float(s["off"]) + dt
		if running() and prog.on in ["lathe", "mill"]:
			_alarm(6) # a spindle that stops in the cut leaves a mark
		return
	if int(s["at"]) >= 0 and prog.on == "printer" and float(s["off"]) > COOLS:
		_alarm(6)
	s["off"] = 0.0
	if int(s["alarm"]) > 0:
		return
	if takes["STOP"] == 1:
		s["hold"] = int(s["at"]) >= 0
	elif takes["START"] == 1 and s["hold"]:
		s["hold"] = false
	if s["hold"]:
		return
	if int(s["at"]) < 0:
		if takes["START"] == 1 and s["made"] == "":
			_begin()
		elif s["made"] != "":
			_away()
		return
	var op: Array = prog.ops[s["at"]]
	if takes["GUARD"] == 0 and prog.on != "gauge":
		_alarm(8)
		return
	if s["piece"].get("held", false) and takes["CLAMPED"] == 0:
		if op[0] == "clamp" and float(s["left"]) > 0.0: # it waits a little for the jaws
			s["left"] = float(s["left"]) - dt
			if s["left"] <= 0.0:
				_alarm(2)
		elif op[0] != "release":
			_alarm(2)
		return
	if op[0] == "clamp" and takes["CLAMPED"] == 1:
		s["left"] = 0.0
	if float(s["left"]) > 0.0:
		var share: float = minf(dt, s["left"]) / maxf(s["long"], 0.01)
		if not host.energy(float(s.get("j", 0.0)) * share):
			return
		s["kj"] = float(s["kj"]) + float(s.get("j", 0.0)) * share / 1000.0
		s["left"] = float(s["left"]) - dt
		var t: int = s["piece"].get("tool", 0)
		if tools.has(t) and s.get("cm3", 0.0) > 0.0:
			var cm3: float = float(s["cm3"]) * share
			tools[t] = float(tools[t]) + cm3 * wear * WEAR[prog.stock["of"]] * (DRY if float(s["cool"]) <= 0.0 else 1.0)
			s["cool"] = maxf(float(s["cool"]) - cm3, 0.0)
			s["chips"] = float(s["chips"]) + cm3
			if float(tools[t]) >= 1.0:
				tools.erase(t)
				_alarm(4)
		if float(s["left"]) > 0.0:
			return
	if op[0] == "probe":
		s["err"] = error()
		if prog.differs(s["piece"], error()) != "" and prog.differs(s["piece"], 0.0) == "":
			_alarm(5)
			return
	_next()


func _begin() -> void:
	var need: Dictionary = prog.needs()
	if prog.on == "gauge":
		var id: String = host.look(prog.from)
		if id == "" or not host.take(prog.from, id):
			return
		s["was"] = id
	else:
		if prog.tools.keys().any(func(n: int) -> bool: return not tools.has(n)): # before a piece is spoiled
			_alarm(3)
			return
		if need.keys().any(func(id: String) -> bool: return host.many(prog.from, id) < int(need[id])):
			_alarm(1)
			return
		for id: String in need:
			for _i in int(need[id]):
				host.take(prog.from, id)
	s["piece"] = prog.fresh()
	s["at"] = -1
	_next()


func _next() -> void:
	s["at"] = int(s["at"]) + 1
	if int(s["at"]) >= prog.ops.size():
		_finish()
		return
	var op: Array = prog.ops[s["at"]]
	s["j"] = 0.0
	s["cm3"] = 0.0
	match String(op[0]):
		"tool":
			if not tools.has(op[1]):
				_alarm(3)
				return
			s["long"] = 0.1 if s["piece"]["tool"] == op[1] else 2.0
		"clamp":
			s["long"] = 1.0 if takes["CLAMPED"] < 0 else 4.0
		"release":
			s["long"] = 1.0
		"probe", "check":
			s["long"] = 2.0
		"print":
			s["long"] = prog.printed() / PRINT
			s["j"] = prog.printed() * 1200.0
	if String(op[0]) in ["tool", "clamp", "release", "probe", "check", "print"]:
		prog.cut(s["piece"], op)
	else:
		if not tools.has(s["piece"]["tool"]):
			_alarm(3)
			return
		prog.cut(s["piece"], op)
		s["cm3"] = s["piece"]["cm3"]
		s["long"] = maxf(float(s["cm3"]) / RATE[prog.stock["of"]], 0.5)
		s["j"] = float(s["cm3"]) * J[prog.stock["of"]]
	s["left"] = s["long"]


func _finish() -> void:
	s["at"] = -1
	s["err"] = error()
	if prog.on == "gauge":
		var good: bool = s["was"] == item and absf(err_set) <= prog.tol
		s["made"] = s["was"]
		s["fine"] = good
		s["pass"] = int(good)
		s["reject"] = int(not good)
	else:
		s["fine"] = prog.differs(s["piece"], error()) == ""
		s["made"] = item if s["fine"] else "misfit_part"
	s["piece"] = {}
	_away()


## Puts what is done where it belongs; without room it keeps it.
func _away() -> void:
	var place: String = prog.to if s["fine"] or prog.on != "gauge" else prog.bad
	if not host.put(place, s["made"]):
		_alarm(7) if int(s["alarm"]) == 0 else null
		return
	s["done"] = int(s["done"]) + 1
	s["good" if s["fine"] else "bad"] = int(s["good" if s["fine"] else "bad"]) + 1
	s["made"] = ""
	s["pulse"] = 3


func _alarm(n: int) -> void:
	s["alarm"] = n


## Clears an alarm. A piece that was being cut is lost: nobody finds the place again.
func reset() -> void:
	if int(s["at"]) >= 0:
		if prog.on == "gauge":
			host.put(prog.bad, s["was"])
		else:
			host.put(prog.bad, "misfit_part")
			s["bad"] = int(s["bad"]) + 1
	s.merge({"at": -1, "left": 0.0, "piece": {}, "alarm": 0, "hold": false, "off": 0.0}, true)


## Kilograms are not needed: chips of steel by the piece, 200 cm3 each. How many can be swept out now.
func sweep() -> int:
	if prog.stock.get("of", "") != "steel" or float(s["chips"]) < 200.0:
		return 0
	s["chips"] = float(s["chips"]) - 200.0
	return 1


func progress() -> float:
	return clampf((int(s["at"]) + 1.0 - float(s["left"]) / maxf(float(s["long"]), 0.01)) / prog.ops.size(), 0.0, 1.0) if int(s["at"]) >= 0 else 0.0


# ---------------------------------------------------------------- orders and readings

const TAGS: Array = ["START", "STOP", "RESET", "GUARD", "CLAMPED", "READY", "RUN", "DONE", "ALARM", "SPIN", "CLAMP", "TOOL", "STEP", "ERR", "PASS", "REJECT", "GOOD", "BAD", "KJ", "COOL", "POWER", "T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8"]


func tell(tag: String, v: float) -> String:
	if takes.has(tag):
		takes[tag] = int(v)
	elif tag == "RESET":
		if v != 0.0 and int(s["alarm"]) > 0:
			reset()
	elif tag == "COOL":
		s["cool"] = v
	elif tag == "ZERO": # hundredths that its zero was moved
		err_set = v / 100.0
	elif tag.begins_with("T") and tag.substr(1).is_valid_int(): # wear of a tool in thousandths, -1: taken out
		if v < 0.0:
			tools.erase(tag.substr(1).to_int())
		else:
			tools[tag.substr(1).to_int()] = v / 1000.0
	else:
		return "it takes no %s" % tag
	return ""


func read_(tag: String) -> Variant:
	var op: Array = prog.ops[s["at"]] if int(s["at"]) >= 0 else [""]
	match tag:
		"READY":
			return int(int(s["at"]) < 0 and int(s["alarm"]) == 0 and s["made"] == "")
		"RUN":
			return int(running())
		"DONE":
			return int(int(s["pulse"]) > 0)
		"ALARM":
			return s["alarm"]
		"SPIN":
			return int(running() and not String(op[0]) in ["tool", "clamp", "release", "probe", "check", "print", ""])
		"CLAMP":
			return int(s["piece"].get("held", false))
		"TOOL":
			return s["piece"].get("tool", 0)
		"STEP":
			return int(s["at"]) + 1
		"ERR":
			return roundi(float(s["err"]) * 100.0)
		"PASS", "REJECT":
			return s[tag.to_lower()]
		"GOOD", "BAD":
			return s[tag.to_lower()]
		"KJ":
			return s["kj"]
		"COOL":
			return s["cool"]
	if tag.begins_with("T") and tag.substr(1).is_valid_int():
		return float(tools.get(tag.substr(1).to_int(), -0.001)) * 1000.0
	return null


func state() -> String:
	if int(s["alarm"]) > 0:
		return "ALARM: %s" % ALARMS[s["alarm"]]
	if s["hold"]:
		return "HELD at step %d" % (int(s["at"]) + 1)
	if int(s["at"]) < 0:
		return "READY: it waits for START"
	return "STEP %d of %d: %s" % [int(s["at"]) + 1, prog.ops.size(), "change to tool %d" % prog.ops[s["at"]][1] if prog.ops[s["at"]][0] == "tool" else prog.ops[s["at"]][0]]


# ---------------------------------------------------------------- saving

func kept() -> Dictionary:
	return {"s": s.duplicate(true), "tools": tools.keys().map(func(n: int) -> Array: return [n, tools[n]])}


func again(v: Variant) -> bool:
	if not v is Dictionary or not v.get("s") is Dictionary or not v.get("tools") is Array:
		return false
	for k: String in s:
		if not v["s"].has(k) or v["s"][k] is Dictionary != s[k] is Dictionary or v["s"][k] is String != s[k] is String:
			return false
	var got: Dictionary = (v["s"] as Dictionary).duplicate(true)
	for k: String in ["at", "alarm", "done", "good", "bad", "pulse", "pass", "reject"]:
		if GameSession._int_in(got[k], -1, 1 << 30) == null:
			return false
		got[k] = int(got[k])
	for k: String in ["left", "long", "err", "cool", "off", "chips", "kj", "j", "cm3"]:
		if got.has(k) and not GameSession._number(got[k], 1.0e9):
			return false
	if got["at"] >= prog.ops.size() or got["alarm"] >= ALARMS.size() or got["at"] >= 0 and not (got["piece"] as Dictionary).has_all(prog.fresh().keys()):
		return false
	if not (got["piece"] as Dictionary).is_empty():
		got["piece"]["tool"] = int(got["piece"]["tool"])
	if got["made"] != "" and not ItemDB.is_item(got["made"]) and got["made"] != "part":
		return false
	s = got
	tools.clear()
	for t: Variant in v["tools"]:
		if t is Array and t.size() == 2 and GameSession._int_in(t[0], 1, CncText.PLACES) != null and GameSession._number(t[1], 1.0):
			tools[int(t[0])] = float(t[1])
	return true
