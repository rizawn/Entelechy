class_name RobotCore
extends RefCounted
## Works through a program of RobotText: goes to a place, takes a piece, carries it, puts it down. What it holds is
## its own from the moment it left one place until another has it. `cell` is the world around it, a RobotUnit in the
## works or a CellBench on paper; both answer the same questions:
##
##   wrong(name) "" or why that place is not what it should be     blocked(at, name) what stands in the way
##   sees(name, item) an item that can be taken or ""              take(name, item, n) how many it got
##   gives(name, item) whether it was put down                     reserve(key) release(key)
##   input(n)   tool(name, want, has) whether tools were changed   work(name) 0 waits, 1 works, 2 one is done
##   looks(name, item) -1 nothing there, 0 wrong, 1 right          energy(joules) whether there was so much
##   home() whether its home switch answers                        drops(item, n) pieces that fell

const DT: float = 0.1
const AT_ONCE: int = 64 # lines without a movement in one step
const GRIP: float = 0.3
const DARK: float = 0.5 # so long without current and it does not know any more where it is; one that has not been home yet has nothing to lose and only waits
const VACUUM: float = 2.0 # so long a vacuum lasts without current
const SLOW: float = 3.0 # so much slower it looks for home
## tool -> [kilograms, pieces at once]
const LIFTS: Dictionary = {"electric_gripper": [15.0, 1], "heavy_gripper": [120.0, 4], "vacuum_gripper": [10.0, 4], "camera_tool": [0.0, 0], "assembly_tool": [0.0, 0]}

var prog: RobotText = null
var core: PlcCore = null
var cell: Object = null
var s: Dictionary = {}
var one: bool = false # only the line it is at, then it stands

var _was: bool = false # RESET a step ago


func _init(p: RobotText, around: Object, state: Dictionary = {}) -> void:
	prog = p
	cell = around
	core = PlcCore.new(p)
	s = state if not state.is_empty() else fresh(p.arm)
	for name: String in s["n"]:
		core.put(name, int(s["n"][name]))


static func fresh(arm: String) -> Dictionary:
	return {"arm": arm, "go": true, "at": 0, "step": 0, "j": RobotArm.home(arm), "from": [], "to": [], "t": 0.0, "long": 0.0, "wait": 0.0, "tool": "", "held": "", "many": 0, "src": "", "key": "", "zones": [], "loops": [],
		"homed": false, "dark": 0.0, "fault": "", "out": 0, "pulse": 0, "good": false, "lost": false, "n": {}, "sum": 0}


func restart() -> void:
	_leave()
	for z: String in s["zones"]:
		cell.release(z)
	s.merge({"at": 0, "step": 0, "wait": 0.0, "zones": [], "loops": [], "fault": "", "out": 0, "pulse": 0, "go": true}, true)


## After a fault: on at RECOVER:, or from the beginning. What it holds it keeps, and where it stands it stands.
func reset() -> void:
	if s["fault"] == "":
		return
	restart()
	s["at"] = prog.labels.get("RECOVER", 0)


## Holds again what it held before the world was saved.
func again() -> void:
	s["at"] = mini(int(s["at"]), prog.ops.size() - 1)
	if s["key"] != "":
		if prog.places.has(s["key"]):
			cell.reserve(s["key"])
		else:
			s["key"] = ""
	s["zones"] = (s["zones"] as Array).filter(func(z: String) -> bool: return prog.zones.has(z))
	for z: String in s["zones"]:
		cell.reserve(z)


func fault(why: String) -> void:
	_leave()
	s["fault"] = why
	s["out"] = 0
	s["pulse"] = 0
	s["step"] = 0
	s["to"] = []


func _leave() -> void:
	if s["key"] != "":
		cell.release(s["key"])
		s["key"] = ""


func moving() -> bool:
	return not (s["to"] as Array).is_empty()


func busy() -> bool:
	return s["go"] and s["fault"] == "" and String(prog.ops[s["at"]][0]) != "stop"


## In words, for the page and the inspector.
func state() -> String:
	if s["fault"] != "":
		return "FAULT: %s" % s["fault"]
	if not s["go"]:
		return "STOPPED"
	if s["dark"] > 0.0:
		return "WAITING FOR POWER"
	var o: Array = prog.ops[s["at"]]
	return "DONE" if o[0] == "stop" else "%s%s" % [String(o[0]).to_upper(), " " + str(o[1]) if o.size() > 1 and o[1] is String else ""]


func step(power: bool) -> void:
	_inputs()
	if not power:
		s["dark"] = float(s["dark"]) + DT
		if s["dark"] >= VACUUM and s["held"] != "" and s["tool"] == "vacuum_gripper":
			cell.drops(s["held"], s["many"])
			s.merge({"held": "", "many": 0, "lost": true}, true)
		if s["dark"] >= DARK and s["fault"] == "":
			if s["homed"]:
				s["homed"] = false
				fault("the current was gone")
			elif String(prog.ops[s["at"]][0]) == "home": # half way home it begins to look for it again
				s["step"] = 0
				s["to"] = []
		_keep()
		return
	s["dark"] = 0.0
	if s["pulse"] != 0:
		s["wait_pulse"] = float(s.get("wait_pulse", 0.0)) + DT
		if s["wait_pulse"] >= 0.3:
			s["out"] = int(s["out"]) & ~int(s["pulse"])
			s["pulse"] = 0
	if s["fault"] != "" or not s["go"]:
		_keep()
		return
	if moving():
		_glide()
		_keep()
		return
	for _i in AT_ONCE:
		if not _do(prog.ops[s["at"]]) or s["fault"] != "" or one:
			break
	_keep()


func _inputs() -> void:
	for name: String in prog.tags:
		if prog.tags[name]["k"] == "input":
			core.put(name, int(cell.input(prog.tags[name]["ch"])))
	core.put("HOLDS", int(s["held"] != ""))
	core.put("GOOD", int(s["good"]))
	core.put("LOST", int(s["lost"]))
	core.put("HOMED", int(s["homed"]))
	var r: bool = core.get_("RESET") != 0
	if r and not _was:
		reset()
	_was = r


func _keep() -> void:
	for name: String in prog.tags:
		if prog.tags[name]["k"] == "num":
			s["n"][name] = core.get_(name)


# ---------------------------------------------------------------- moving

func _share() -> float:
	return RobotUnit.kilos(s["held"]) * int(s["many"]) / float(RobotArm.KINDS[prog.arm]["kg"]) if s["held"] != "" else 0.0


## What the tool would meet on its way from where it is to these joints, "" for nothing.
func in_the_way(j: Array, except: String = "") -> String:
	for i in range(1, 9):
		var what: String = cell.blocked(RobotArm.place(prog.arm, RobotArm.between(s["j"], j, i / 9.0)), except)
		if what != "":
			return what
	return ""


## Begins to go there. False when it cannot, with a fault.
func _to(j: Array, except: String, slower: float = 1.0) -> bool:
	var what: String = in_the_way(j, except)
	if what != "":
		fault("%s stands in the way" % what)
		return false
	s["from"] = (s["j"] as Array).duplicate()
	s["to"] = j
	s["t"] = 0.0
	s["long"] = maxf(RobotArm.seconds(prog.arm, s["j"], j, _share()) * slower, DT)
	return true


func _glide() -> void:
	var share: float = _share()
	if not cell.energy(float(RobotArm.KINDS[prog.arm]["watts"]) * (0.4 + 0.6 * share) * DT):
		return # without current it stays exactly where it is
	s["t"] = float(s["t"]) + DT
	var x: float = clampf(float(s["t"]) / float(s["long"]), 0.0, 1.0)
	s["j"] = RobotArm.between(s["from"], s["to"], smoothstep(0.0, 1.0, x))
	if x >= 1.0:
		s["j"] = s["to"]
		s["to"] = []


## Goes to a place and keeps others away from it. True when it is there.
func _reach(name: String) -> bool:
	if s["step"] == 0:
		if not s["homed"]:
			fault("it does not know where it is: the program has to go home first")
			return false
		var why: String = cell.wrong(name)
		if why != "":
			fault(why)
			return false
		if s["key"] != name and not cell.reserve(name):
			return false # another arm is there
		s["key"] = name
		var r: Dictionary = RobotArm.solve(prog.arm, prog.spot(name), cell.tilt(name))
		if r.has("why"):
			fault("%s: %s" % [name, r["why"]])
			return false
		if not _to(r["j"], name):
			return false
		s["step"] = 1
		return false
	return true


func _done() -> bool:
	s["step"] = 0
	s["wait"] = 0.0
	s["at"] = int(s["at"]) + 1
	return true


## Whether the time of this line is up; then it is somewhere else already.
func _late(o: Array, from: int, what: String) -> bool:
	s["wait"] = float(s["wait"]) + DT
	if int(o[from]) == 0 or float(s["wait"]) * 10.0 < float(o[from]) - 0.01:
		return false
	_leave()
	if int(o[from + 1]) < 0:
		fault(what)
	else:
		s["step"] = 0
		s["wait"] = 0.0
		s["at"] = o[from + 1]
	return true


# ---------------------------------------------------------------- one line

## True when the next line may follow at once.
func _do(o: Array) -> bool:
	match String(o[0]):
		"stop":
			return false
		"use":
			if s["tool"] != o[1]:
				fault("it needs the %s at its flange" % ItemDB.item_name(o[1]).to_lower())
				return false
		"home":
			if s["step"] == 0:
				if not cell.home():
					return not _late([0, 100, -1], 1, "its home switch does not answer") and false
				if _to(RobotArm.home(prog.arm), "", 1.0 if s["homed"] else SLOW):
					s["step"] = 1
				return false
			s["homed"] = true
			_leave()
			return _done()
		"move", "line":
			if s["step"] == 0:
				if not s["homed"]:
					fault("it does not know where it is: the program has to go home first")
					return false
				var p: Array = prog.points[o[1]]
				var r: Dictionary = RobotArm.solve(prog.arm, p[0], p[1], p[2])
				var from: Vector3 = RobotArm.place(prog.arm, s["j"])
				if o[0] == "line":
					for i in range(1, 8):
						var mid: Dictionary = RobotArm.solve(prog.arm, from.lerp(p[0], i / 8.0), p[1], p[2])
						if mid.has("why"):
							fault("a straight line to %s: %s" % [o[1], mid["why"]])
							return false
				if _to(r["j"], ""):
					if o[0] == "line":
						s["long"] = maxf(s["long"], from.distance_to(p[0]) / RobotArm.LINE)
					s["step"] = 1
				return false
			_leave()
			return _done()
		"pick":
			return _pick(o)
		"put", "back":
			return _put(o)
		"wait":
			if core.ask(o[1]) != 0:
				return _done()
			_late(o, 2, "it waited too long")
			return false
		"pause":
			s["wait"] = float(s["wait"]) + DT
			return _done() if float(s["wait"]) * 10.0 >= float(o[1]) - 0.01 else false
		"on":
			s["out"] = int(s["out"]) | 1 << int(o[1]) - 1
		"off":
			s["out"] = int(s["out"]) & ~(1 << int(o[1]) - 1)
		"pulse":
			s["out"] = int(s["out"]) | 1 << int(o[1]) - 1
			s["pulse"] = int(s["pulse"]) | 1 << int(o[1]) - 1
			s["wait_pulse"] = 0.0
		"set":
			core.vals[o[1]] = core.ask(o[2])
		"repeat":
			if int(o[1]) <= 0:
				s["at"] = o[2]
				return true
			(s["loops"] as Array).append([int(s["at"]), int(o[1])])
		"next":
			var loops: Array = s["loops"]
			while not loops.is_empty() and int(loops[-1][0]) != int(o[1]): # one that was left with "go"
				loops.pop_back()
			if not loops.is_empty():
				loops[-1][1] = int(loops[-1][1]) - 1
				if int(loops[-1][1]) > 0:
					s["at"] = int(o[1]) + 1
					return true
				loops.pop_back()
		"if":
			if core.ask(o[1]) == 0:
				s["at"] = o[2]
				return true
		"go":
			s["at"] = o[1]
			return true
		"claim":
			if not (s["zones"] as Array).has(o[1]):
				if not cell.reserve(o[1]):
					return false
				(s["zones"] as Array).append(o[1])
		"free":
			(s["zones"] as Array).erase(o[1])
			cell.release(o[1])
		"change":
			if s["held"] != "":
				fault("it cannot change its tool while it holds something")
				return false
			if s["tool"] == o[1]:
				return _done()
			if not _reach(o[2]):
				return false
			s["wait"] = float(s["wait"]) + DT
			if s["wait"] < 1.0:
				return false
			if not cell.tool(o[2], o[1], s["tool"]):
				fault("%s holds no %s" % [o[2], ItemDB.item_name(o[1]).to_lower()])
				return false
			s["tool"] = o[1]
			_leave()
			return _done()
		"work":
			if s["tool"] != "assembly_tool":
				fault("it needs an assembly tool for that")
				return false
			if not _reach(o[1]):
				return false
			if not cell.energy(20.0):
				return false
			match int(cell.work(o[1])):
				2:
					_leave()
					return _done()
				0:
					_late(o, 2, "%s has not everything it needs" % o[1])
			return false
		"look":
			if s["tool"] != "camera_tool":
				fault("it needs a camera for that")
				return false
			if not _reach(o[1]):
				return false
			s["wait"] = float(s["wait"]) + DT
			if s["wait"] < 0.5:
				return false
			var seen: int = cell.looks(o[1], o[2])
			s["good"] = seen == 1
			core.put("GOOD", int(seen == 1))
			_leave()
			return _done()
		"fail":
			fault(o[1])
			return false
	return _done()


func _pick(o: Array) -> bool:
	if s["held"] != "":
		fault("it holds something already")
		return false
	if not LIFTS.has(s["tool"]) or int(LIFTS[s["tool"]][1]) == 0:
		fault("it has no tool that can take something")
		return false
	if s["step"] == 0 and s["homed"] and cell.wrong(o[1]) == "" and cell.sees(o[1], o[2]) == "": # it stays away until there is something
		_late(o, 4, "nothing came to %s" % o[1])
		return false
	if not _reach(o[1]):
		return false
	if s["step"] == 1:
		s["step"] = 2
		s["wait"] = 0.0
	s["wait"] = float(s["wait"]) + DT
	if float(s["wait"]) < GRIP:
		return false
	var id: String = cell.sees(o[1], o[2])
	if id == "": # somebody was quicker
		_leave()
		s["step"] = 0
		return false
	var each: float = RobotUnit.kilos(id)
	var lift: float = minf(float(RobotArm.KINDS[prog.arm]["kg"]), float(LIFTS[s["tool"]][0]))
	if each > lift:
		fault("%s is too heavy: %.0f kg, it lifts %.0f" % [ItemDB.item_name(id), each, lift])
		return false
	var n: int = cell.take(o[1], id, mini(mini(int(o[3]), int(LIFTS[s["tool"]][1])), floori(lift / each)))
	s.merge({"held": id, "many": n, "src": o[1], "lost": false}, true)
	core.put("HOLDS", 1)
	_leave()
	return _done()


func _put(o: Array) -> bool:
	if s["held"] == "":
		return _done() if o[0] == "back" else _fault_false("it has nothing to put down")
	var name: String = s["src"] if o[0] == "back" else o[1]
	if not prog.places.has(name):
		return _fault_false("nobody knows where it came from")
	if not _reach(name):
		return false
	if s["step"] == 1:
		s["step"] = 2
		s["wait"] = 0.0
	if s["step"] == 2:
		s["wait"] = float(s["wait"]) + DT
		if float(s["wait"]) < GRIP:
			return false
		s["step"] = 3
		s["wait"] = 0.0
	while int(s["many"]) > 0 and cell.gives(name, s["held"]):
		s["many"] = int(s["many"]) - 1
		s["sum"] = int(s["sum"]) + 1
	if int(s["many"]) > 0:
		if o[0] == "put":
			_late(o, 2, "%s has no room or no use for %s" % [name, ItemDB.item_name(s["held"]).to_lower()])
		return false
	s["held"] = ""
	core.put("HOLDS", 0)
	_leave()
	return _done()


func _fault_false(why: String) -> bool:
	fault(why)
	return false
