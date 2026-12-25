class_name RobotText
extends PlcText
## The language of the robots: one line, one deed. What is asked in it is written like a rung of PlcText.
##
##   arm scara                        which kind of robot it is written for
##   use electric_gripper             the tool it has to begin with
##   place FEEDER crate 1 2           what stands 1 ahead and 2 to the right of the robot; a kind, or: any, belt, machine
##   point ABOVE 1.2 0 1.1 turn 90    metres ahead, right and up;  tilt 90: the tool points ahead
##   zone MIDDLE 3                    the zone marker with this number
##   input READY 1    output DONE 1   its posts;  num JOB [= 1]   a number, also for others on the data cable
##   HERE:                            a place in the program;  RECOVER: is where it goes on after a fault
##   home    move ABOVE    line ABOVE
##   pick FEEDER copper_plate [x 4] [for 10s else NONE]     put BENCH [for 10s else FULL]     back (to where it came from)
##   wait READY & JOB > 0 [for 20s else LATE]     pause 2s
##   on DONE   off DONE   pulse DONE   set JOB = JOB + 1
##   repeat 5 ... end    if GOOD ... else ... end    go HERE    stop
##   claim MIDDLE   free MIDDLE    change vacuum_gripper at RACK    work STATION    look BENCH copper_plate
##   fail "words"
## Known without saying: HOLDS, GOOD, LOST (a piece fell), HOMED, NONE_LEFT.

const TOOLS: PackedStringArray = ["electric_gripper", "heavy_gripper", "vacuum_gripper", "camera_tool", "assembly_tool"]
const POSTS: int = 6
const DEEP: int = 8
const WORDS: PackedStringArray = ["arm", "use", "place", "point", "zone", "input", "output", "num", "home", "move", "line", "pick", "put", "back", "wait", "pause", "on", "off", "pulse", "set", "repeat", "end", "if", "else", "go", "stop", "claim", "free", "change", "work", "look", "fail"]

var arm: String = ""
var tool_: String = ""
var places: Dictionary = {} # name -> [kind, Vector2i]
var points: Dictionary = {} # name -> [Vector3, tilt, turn]
var zones: Dictionary = {}
var ops: Array = [] # [[word, ...], ...]
var lines: PackedInt32Array = []
var labels: Dictionary = {}

var _nest: Array = []


static func read_robot(text: String) -> RobotText:
	var p: RobotText = RobotText.new()
	p._read(text)
	return p


func _read(text: String) -> void:
	for name: String in ["MATH", "HOLDS", "GOOD", "LOST", "HOMED"]:
		_tag(name, "own", "b")
	if text.length() > TEXT_MAX or text.split("\n").size() > LINES:
		_bad("the program is too long")
		return
	var rows: PackedStringArray = text.split("\n")
	for n in rows.size():
		_line = n + 1
		_w = _words(rows[n])
		_at = 1
		if _w.is_empty():
			continue
		if _w.size() == 2 and _w[1] == ":":
			if labels.has(_w[0]) or not String(_w[0]).is_valid_ascii_identifier():
				_bad("%s cannot be the name of a place in the program" % _w[0])
			labels[_w[0]] = ops.size()
			continue
		_statement(String(_w[0]))
		if _more() and (faults.is_empty() or faults[-1][0] != _line):
			_bad("nothing is expected after \"%s\"" % _w[_at - 1])
	_line = rows.size()
	if not _nest.is_empty():
		_line = _nest[-1][2]
		_bad("its end is missing")
	if arm == "":
		_bad("say which robot it is for: arm %s" % RobotArm.KINDS.keys()[0])
	_op(["stop"])
	for i in ops.size(): # names become numbers
		_line = lines[i]
		for k in ops[i].size():
			if ops[i][k] is String and String(ops[i][k]).begins_with(">"):
				var to: String = String(ops[i][k]).substr(1)
				if to != "" and not labels.has(to):
					_bad("there is no %s:" % to)
				ops[i][k] = labels.get(to, -1)
	if arm != "":
		_reach()


func _op(o: Array) -> void:
	ops.append(o)
	lines.append(_line)


## What cannot be reached is said when it is written, not when the arm gets there.
func _reach() -> void:
	for name: String in points:
		_line = points[name][3]
		var r: Dictionary = RobotArm.solve(arm, points[name][0], points[name][1], points[name][2])
		if r.has("why"):
			_bad("%s: %s" % [name, r["why"]])
	for name: String in places:
		_line = places[name][2]
		var r: Dictionary = RobotArm.solve(arm, spot(name), 90.0 if RobotUnit.from_side(places[name][0]) else 0.0)
		if r.has("why"):
			_bad("%s: %s" % [name, r["why"]])


## Where the tool goes at a place.
func spot(name: String) -> Vector3:
	var c: Vector2i = places[name][1]
	return Vector3(c.x, c.y, 0.9)


func _statement(word: String) -> void:
	match word:
		"arm":
			arm = _word()
			if not RobotArm.KINDS.has(arm):
				_bad("there is no %s, there are %s" % [arm, ", ".join(RobotArm.KINDS.keys())])
				arm = ""
		"use":
			tool_ = _tool()
			_op(["use", tool_])
		"place":
			var name: String = _new_name()
			var kind: String = _word()
			if kind != "any" and kind != "belt" and kind != "machine" and not BuildingDB.INFO.has(kind):
				_bad("nobody builds a %s; write its kind, any, belt or machine" % kind)
			places[name] = [kind, Vector2i(_number(), _number()), _line]
		"point":
			var name: String = _new_name()
			var at: Vector3 = Vector3(_metres(), _metres(), _metres())
			var turns: Array = [0.0, 0.0]
			while _is("turn") or _is("tilt"):
				var w: String = _w[_at - 1]
				turns[int(w == "turn")] = _metres()
			points[name] = [at, turns[0], turns[1], _line]
		"zone":
			var name: String = _new_name()
			zones[name] = _number()
		"input", "output":
			var name: String = _name()
			var n: int = _number()
			if n < 1 or n > POSTS:
				_bad("it has %d of them" % POSTS)
			_tag(name, word, "b", {"ch": n})
		"num":
			var name: String = _name()
			_tag(name, "num", "n", {"init": _number() if _is("=") else 0})
		"home", "back", "stop":
			_op([word])
		"move", "line":
			_op([word, _known(points, "point")])
		"pick":
			var where: String = _known(places, "place")
			var item: String = _word()
			if item != "any" and not ItemDB.is_item(item):
				_bad("there is no thing %s" % item)
			var many: int = _number() if _is("x") else 1
			_op([word, where, item, clampi(many, 1, 20)] + _limit())
		"put":
			_op([word, _known(places, "place")] + _limit())
		"wait":
			_op([word, _asks()] + _limit())
		"pause":
			_op([word, _number()])
		"on", "off", "pulse":
			var name: String = _word()
			if not tags.has(name) or tags[name]["k"] != "output":
				_bad("%s is no output" % name)
				return
			_op([word, int(tags[name]["ch"]), int(tags[name]["i"])])
		"set":
			var name: String = _word()
			if not tags.has(name) or tags[name]["k"] != "num" or not _is("="):
				_bad("write it like: set JOB = JOB + 1")
				return
			_op([word, int(tags[name]["i"]), _made(_num(_or()))])
		"repeat":
			_nest.append(["repeat", ops.size(), _line])
			_op([word, _number(), 0])
			if _nest.size() > DEEP:
				_bad("too much inside of each other")
		"if":
			_nest.append(["if", ops.size(), _line])
			_op([word, _asks(), 0])
			if _nest.size() > DEEP:
				_bad("too much inside of each other")
		"else":
			if _nest.is_empty() or _nest[-1][0] != "if":
				_bad("there is no if")
				return
			_op(["go", 0])
			ops[_nest[-1][1]][2] = ops.size()
			_nest[-1] = ["else", ops.size() - 1, _line]
		"end":
			if _nest.is_empty():
				_bad("there is nothing to end")
				return
			var from: Array = _nest.pop_back()
			match String(from[0]):
				"repeat":
					_op(["next", from[1]])
					ops[from[1]][2] = ops.size()
				"if":
					ops[from[1]][2] = ops.size()
				"else":
					ops[from[1]][1] = ops.size()
		"go":
			_op([word, ">" + _word()])
		"claim", "free":
			_op([word, _known(zones, "zone")])
		"change":
			var t: String = _tool()
			if not _is("at"):
				_bad("write it like: change vacuum_gripper at RACK")
			_op([word, t, _known(places, "place")])
		"work":
			_op([word, _known(places, "place")] + _limit())
		"look":
			var where: String = _known(places, "place")
			var item: String = _word()
			if not ItemDB.is_item(item):
				_bad("there is no thing %s" % item)
			_op([word, where, item])
		"fail":
			_op([word, _text()])
		_:
			_bad("nobody knows %s" % word)


func _word() -> String:
	_at += 1
	if _at > _w.size():
		_bad("something is missing at the end")
		return ""
	return _w[_at - 1]


func _metres() -> float:
	var minus: bool = _is("-")
	var w: String = _word()
	if not w.is_valid_float():
		_bad("a number is missing")
	return w.to_float() * (-1.0 if minus else 1.0)


func _new_name() -> String:
	var name: String = _name()
	if places.has(name) or points.has(name) or zones.has(name) or tags.has(name):
		_bad("%s is there twice" % name)
	return name


func _known(from: Dictionary, what: String) -> String:
	var name: String = _word()
	if not from.has(name):
		_bad("there is no %s %s" % [what, name])
	return name


func _tool() -> String:
	var t: String = _word()
	if not TOOLS.has(t):
		_bad("there is no tool %s, there are %s" % [t, ", ".join(TOOLS)])
	return t


## "for 10s else NONE": tenths, and where to go; 0 for no limit.
func _limit() -> Array:
	if not _is("for"):
		return [0, -1]
	var long: int = maxi(_number(), 1)
	return [long, ">" + _word() if _is("else") else -1]


func _asks() -> PackedInt64Array:
	return _made(_yes(_or()))


func _made(e: Dictionary) -> PackedInt64Array:
	code = PackedInt64Array()
	if not e.is_empty():
		_tree(e)
	return code
