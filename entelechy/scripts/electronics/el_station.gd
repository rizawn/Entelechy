class_name ElStation
extends RefCounted
## A monitoring station: keeps the last measurements that came over the data cable, writes them down at an interval,
## and sends orders. What it shows was sent by a controller; it measures nothing itself.
##
## What a controller sends: 255, then one byte for each measurement, 0 to 254. A byte without a 255 before it is
## measurement 1.
## building: watch: {"address.number": {name, what, end}};  every: seconds;  log: {"address.number": [bytes]}

const EVERY: Array = [1.0, 5.0, 30.0, 300.0]
const KEEP: int = 200 # points of one curve
const LINES: int = 16
const RUNS_W: float = 55.0
const STARTS_J: float = 25.0 # a line that is too weak lets it start late, not flicker
const STALE_S: float = 10.0

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var now: Dictionary = {} # line -> last byte
var age: Dictionary = {} # line -> seconds since it came
var on: bool = false

var _next: Dictionary = {} # sender -> which measurement comes next
var _wait: float = 0.0
var _out: Array = []


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]


func setup() -> void:
	pass


func fed() -> bool:
	return float(b.get("heat", 0.0)) >= (RUNS_W * ElPorts.STEP if on else STARTS_J) and b.get("on", true) and not b.get("tripped", false)


func step(dt: float) -> void:
	on = fed()
	b["took"] = RUNS_W if on else 0.0
	if not on:
		now.clear()
		age.clear()
		_out.clear()
		return
	b["heat"] = maxf(float(b["heat"]) - RUNS_W * dt, 0.0)
	for line: String in age:
		age[line] += dt
	_wait += dt
	if _wait >= float(EVERY[int(b.get("set", 0)) % EVERY.size()]) - 0.001:
		_wait = 0.0
		for line: String in now:
			var log: Array = (b.get_or_add("log", {}) as Dictionary).get_or_add(line, [])
			log.append(now[line] if age[line] < STALE_S else -1)
			if log.size() > KEEP:
				log.pop_front()


func hear(from: int, code: int) -> void:
	if not on:
		return
	if code == 255:
		_next[from] = 1
		return
	var line: String = "%d.%d" % [from, _next.get(from, 1)]
	if _next.has(from):
		_next[from] = mini(int(_next[from]) + 1, 8)
	if now.has(line) or now.size() < LINES:
		now[line] = code
		age[line] = 0.0


## An order to a controller: it finds the byte at port 12.
func send(to: int, code: int) -> void:
	if on and _out.size() < 64:
		_out.append([clampi(to, 0, 250), code & 255])


func post() -> Array:
	var out: Array = _out
	_out = []
	return out


## What a line means: the name and scale the player gave it, else the bare number.
func read(line: String) -> String:
	if not now.has(line):
		return "nothing came yet"
	if age[line] >= STALE_S:
		return "silent for %.0f s" % age[line]
	return text_of(line, now[line])


func text_of(line: String, raw: int) -> String:
	var w: Dictionary = b.get("watch", {}).get(line, {})
	var what: String = w.get("what", "")
	if not ElSensors.SCALES.has(what):
		return str(raw)
	var v: float = ElSensors.from_byte(raw, float(w.get("end", ElSensors.SCALES[what][1][0])))
	return "sensor broken" if v < 0.0 else ElSensors.show(what, v)


func keep() -> void:
	pass
