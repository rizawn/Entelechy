class_name PlcTalk
extends RefCounted
## How machines on a data cable ask each other for values: controllers, robots, panels, control rooms. A question
## names what is wanted and what is to be written; the answer comes back over the same cable and costs its share of
## it. What was not heard for two seconds is not known any more.
##
## Whoever takes part has: tag(name) -> a number or null, and put_tag(name, number) -> whether it may be written.

const EVERY: int = 4 # steps between two questions
const STALE: int = 20 # steps
const MOST: int = 24 # names in one question

var asks: Dictionary = {} # address -> {name: true}
var tells: Dictionary = {} # address -> {name: number}
var once: Dictionary = {} # address -> {name: number}: told a single time, a key that was pressed
var known: Dictionary = {} # address -> {name: number}
var heard: Dictionary = {} # address -> steps since it answered

var _n: int = 0
var _back: Array = []


func alive(a: int) -> bool:
	return int(heard.get(a, STALE)) < STALE


func get_(a: int, name: String) -> int:
	return known.get(a, {}).get(name, 0)


## What goes out in this step: [[address, frame], ...].
func post() -> Array:
	var out: Array = _back
	_back = []
	_n += 1
	for a: int in heard:
		heard[a] = mini(int(heard[a]) + 1, STALE)
	for a: int in once:
		out.append([a, {"put": once[a]}])
	once = {}
	if _n % EVERY == 0:
		var all: Dictionary = {}
		for a: int in asks:
			all[a] = true
		for a: int in tells:
			all[a] = true
		for a: int in all:
			out.append([a, {"get": (asks.get(a, {}) as Dictionary).keys().slice(0, MOST), "put": (tells.get(a, {}) as Dictionary).duplicate()}])
	return out


func hear(from: int, frame: Dictionary, of: Object) -> void:
	if frame.has("told"):
		heard[from] = 0
		(known.get_or_add(from, {}) as Dictionary).merge(frame["told"], true)
		return
	for name: String in frame.get("put", {}):
		of.put_tag(name, int(frame["put"][name]))
	if frame.has("get"):
		var told: Dictionary = {}
		for name: String in frame["get"]:
			var v: Variant = of.tag(name)
			if v != null:
				told[name] = int(v)
		_back.append([from, {"told": told}])


## Bytes a frame takes on the cable.
static func size_of(frame: Dictionary) -> int:
	return 4 + 2 * (frame.get("get", []) as Array).size() + 3 * (frame.get("put", {}) as Dictionary).size() + 3 * (frame.get("told", {}) as Dictionary).size()


## Others may write a key, a switch, a set point, and a bit or number no rung of the program writes itself.
static func may_write(p: PlcText, name: String) -> bool:
	if not p.tags.has(name):
		return false
	return p.tags[name]["k"] in ["key", "switch", "set"] or name == "ACK" or p.tags[name]["k"] == "var" and not p.rungs.any(func(r: Dictionary) -> bool: return r["name"] == name)
