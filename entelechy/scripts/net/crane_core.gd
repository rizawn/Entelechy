class_name CraneCore
extends RefCounted
## A crane in the aisle of a warehouse. It carries one kind of thing at a time from one place to another, a job is a
## number: N_FROM, N_TO, N_MANY and a new N_JOB begin it, N_DONE says the number of the last that is over. The same
## number twice is the same job, it is not done again. Nothing is ever only in the books: what it took is in its
## fork until another place has it, and what finds no room goes back where it came from.
##
## Places are counted along the rail: six to a metre of it, three above each other on the left, then on the right.
## The host knows what is there: look(place) -> [id, how many, room] or [] for no place, take(place, n) -> [id, n],
## give(place, id, n) -> how many went in, energy(joules) -> whether there was that much.

const HOLDS: int = 40
const ALONG: float = 0.12 # metres in a tenth of a second
const UP: float = 0.05 # levels
const GRIP: int = 10 # tenths to take or put
enum {REST, TO_FROM, TAKES, TO_TO, PUTS, BACK, RETURNS}
const FAULTS: PackedStringArray = ["", "there is no such place", "the place is empty", "it finds no room, everything went back", "it stands without current", "the place it came from is full as well"]

var _host: WeakRef = null
var host: Object: # it holds this one, not the other way round
	get:
		return _host.get_ref() if _host != null else null
	set(v):
		_host = weakref(v) if v != null else null
var s: Dictionary = {"x": 0.0, "up": 0.0, "from": 0, "to": 0, "many": HOLDS, "job": 0, "done": 0, "phase": REST, "wait": 0, "id": "", "n": 0, "moved": 0, "fault": 0, "look": 1, "of": 0, "hold": 0, "sum": 0}
var powered: bool = true


func _init(h: Object, state: Dictionary = {}) -> void:
	host = h
	s.merge(state, true)


static func spot(place: int) -> Vector2:
	return Vector2((place - 1) / 6 + 1, (place - 1) % 3)


func tag(name: String) -> Variant:
	match name:
		"N_FROM", "N_TO", "N_MANY", "N_JOB", "N_DONE", "N_MOVED", "N_LOOK", "N_OF", "N_FAULT":
			return s[name.substr(2).to_lower()]
		"HOLD":
			return s["hold"]
		"BUSY":
			return int(s["phase"] != REST)
		"FAULT":
			return int(s["fault"] != 0)
		"N_PLACES":
			return host.places()
		"N_AT":
			return roundi(s["x"])
		"N_HELD":
			return s["n"]
		"N_ITEM", "N_COUNT", "N_ROOM":
			var l: Array = host.look(s["look"])
			return 0 if l.is_empty() else l[1] if name == "N_COUNT" else l[2] if name == "N_ROOM" else PlcText.code_of(l[0]) if l[0] != "" else 0
		"N_HAS", "N_WHERE", "N_FREE":
			var has: int = 0
			var where: int = 0
			var free: int = 0
			for p in range(1, int(host.places()) + 1):
				var l: Array = host.look(p)
				if l.is_empty() or not host.is_rack(p):
					continue
				if l[0] == "":
					free = p if free == 0 else free
				elif PlcText.code_of(l[0]) == int(s["of"]):
					has += int(l[1])
					where = p if where == 0 else where
			return {"N_HAS": has, "N_WHERE": where, "N_FREE": free}[name]
	return null


func put_tag(name: String, v: int) -> bool:
	match name:
		"N_FROM", "N_TO", "N_JOB", "N_LOOK", "N_OF":
			s[name.substr(2).to_lower()] = maxi(v, 0)
		"N_MANY":
			s["many"] = clampi(v, 1, HOLDS)
		"HOLD":
			s["hold"] = int(v != 0)
		_:
			return false
	return true


func _drive(place: int) -> bool:
	var to: Vector2 = spot(place)
	var way: float = absf(to.x - float(s["x"])) + absf(to.y - float(s["up"]))
	if way < 0.001:
		return true
	if not host.energy(60.0 + 40.0 * minf(way, 1.0) + 2.0 * int(s["n"])):
		s["fault"] = 4
		return false
	s["x"] = move_toward(s["x"], to.x, ALONG)
	s["up"] = move_toward(s["up"], to.y, UP)
	return absf(to.x - float(s["x"])) + absf(to.y - float(s["up"])) < 0.001


func _ends(fault: int) -> void:
	s["fault"] = fault
	s["done"] = s["running"]
	s["phase"] = REST


func step() -> void:
	if not powered:
		return
	if s["fault"] == 4:
		s["fault"] = 0
	if s["hold"] != 0:
		return
	match int(s["phase"]):
		REST:
			if int(s["job"]) > 0 and s["job"] != s["done"]:
				s["running"] = s["job"]
				s["a"] = s["from"] # numbers that change now belong to the next job
				s["b"] = s["to"]
				s["want"] = s["many"]
				s["moved"] = 0
				s["fault"] = 0
				if host.look(s["a"]).is_empty() or host.look(s["b"]).is_empty() or s["a"] == s["b"]:
					_ends(1)
				else:
					s["phase"] = TO_FROM
		TO_FROM, TO_TO, BACK:
			if _drive(s["b"] if s["phase"] == TO_TO else s["a"]):
				s["phase"] = int(s["phase"]) + 1
				s["wait"] = GRIP
		TAKES:
			s["wait"] = int(s["wait"]) - 1
			if int(s["wait"]) <= 0:
				var got: Array = host.take(s["a"], s["want"])
				if got.is_empty() or int(got[1]) == 0:
					_ends(2)
				else:
					s["id"] = got[0]
					s["n"] = got[1]
					s["phase"] = TO_TO
		PUTS, RETURNS:
			s["wait"] = int(s["wait"]) - 1
			if int(s["wait"]) <= 0:
				var back: bool = s["phase"] == RETURNS
				var went: int = host.give(s["a"] if back else s["b"], s["id"], s["n"])
				s["n"] = int(s["n"]) - went
				if not back:
					s["moved"] = went
					s["sum"] = int(s["sum"]) + went
				if int(s["n"]) == 0:
					s["id"] = ""
					_ends(3 if back else 0)
				elif back:
					s["fault"] = 5
					s["wait"] = GRIP
				else:
					s["phase"] = BACK


func state() -> String:
	if not powered:
		return "WAITING FOR POWER"
	var load_: String = "" if s["id"] == "" else ", carries %d %s" % [s["n"], ItemDB.item_name(s["id"])]
	if s["hold"] != 0:
		return "HELD by its controller" + load_
	if s["phase"] == REST:
		return ("JOB %d FAILED: %s" % [s["done"], FAULTS[s["fault"]]]) if s["fault"] != 0 else "RESTS after job %d" % s["done"] if s["done"] != 0 else "RESTS: tell it N_FROM, N_TO and a new N_JOB"
	return "JOB %d: %s%s" % [s["running"], ["", "goes to place %d" % s["a"], "takes", "goes to place %d" % s["b"], "puts", "brings it back", "puts it back"][s["phase"]] if s["fault"] == 0 else FAULTS[s["fault"]], load_]


## A state out of a file that nobody may trust. {} when it cannot be.
static func read_state(v: Variant) -> Dictionary:
	if not v is Dictionary:
		return {}
	var out: Dictionary = {}
	for k: String in ["from", "to", "many", "job", "done", "wait", "moved", "look", "of", "hold", "sum", "running", "a", "b", "want"]:
		if v.has(k):
			if GameSession._int_in(v[k], 0, PlcText.BIG) == null:
				return {}
			out[k] = int(v[k])
	if GameSession._int_in(v.get("phase"), REST, RETURNS) == null or GameSession._int_in(v.get("fault"), 0, FAULTS.size() - 1) == null or GameSession._int_in(v.get("n"), 0, HOLDS) == null or not GameSession._number(v.get("x"), 1000.0) or not GameSession._number(v.get("up"), 10.0):
		return {}
	out.merge({"phase": int(v["phase"]), "fault": int(v["fault"]), "n": int(v["n"]), "x": float(v["x"]), "up": float(v["up"]), "id": ""})
	if out["n"] > 0:
		if not v.get("id") is String or not ItemDB.is_item(v["id"]):
			return {}
		out["id"] = v["id"]
	if out["phase"] != REST and not (out.has("a") and out.has("b") and out.has("want") and out.has("running")) or out["phase"] in [TO_TO, PUTS, BACK, RETURNS] and out["id"] == "":
		return {}
	return out
