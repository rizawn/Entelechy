class_name Starters
extends RefCounted
## Programs to begin with: at least three for every device that runs one. Each is a text in the language of its device,
## with settings, what has to be connected, what happens when something is missing, and tests. What they are is data:
## StartersBoards, StartersPlc, StartersRobots and StartersTools.
##
##   for      devices it is written for: kind -> settings that differ there
##   lang     asm, plc, robot, job or machine: who reads it (see Plans.SORTS; asm is the Assembler)
##   level    1 first steps, 2 a condition or a number kept, 3 several things together
##   does, needs, gives, fails     what it does, what has to be connected, what it works, what happens without
##   plan     BP number when the text and its tests are those of an official plan;  unit   the one of its units that is meant
##   program  the same for a program of ProgramBook;  const   what its constants become
##   alone    tests that need nothing around it, where the others do
##   yard     units of CellBench around it when it is tried;  bench   settings it is tried with, where the yard asks for them
##   text, params, rule, tests     as in PlanBook;  $arm and $tool stand for those of the robot
##   v        what version of its language it was tried with (LANGS)

const LEVELS: PackedStringArray = ["", "First steps", "With a condition", "Several things together"]
## Changes when a language changes so that older texts mean something else. A text with another number is not offered.
const LANGS: Dictionary = {"asm": 1, "plc": 1, "robot": 1, "job": 1, "machine": 1}
## Where a device gets its orders when it has no text of its own.
const ORDERED: Dictionary = {"smart_drill": "over the data cable", "plc_drill": "over the data cable", "multi_drill": "over the data cable", "cnc_rig": "over the data cable", "extraction_station": "over the data cable", "grading_rig": "over the data cable", "earthmover": "over the data cable", "concrete_pump": "over the data cable",
	"stacker_crane": "over the data cable", "agv_control": "over the data cable", "freight_port": "over the data cable", "rail_signal": "through the outputs of a controller", "route_gate": "through the outputs of a controller",
	"machine_interface": "through the outputs of a controller", "hmi_panel": "from the controller of its row", "wall_display": "from the control station it hangs on"}

static var _all: Dictionary = {}
static var _remarks: RegEx = RegEx.create_from_string(" +//")


static func all() -> Dictionary:
	if _all.is_empty():
		for book: Dictionary in [StartersBoards.ALL, StartersPlc.ALL, StartersRobots.ALL, StartersTools.ALL]:
			_all.merge(book)
	return _all


static func of(id: String) -> Dictionary:
	var e: Dictionary = all().get(id, {})
	return PlanBook.of(e["plan"]).merged(e, true) if e.has("plan") else e


## Every device that runs a program or is told by one.
static func devices() -> PackedStringArray:
	var out: Dictionary = {}
	for id: String in all():
		for kind: String in all()[id]["for"]:
			out[kind] = true
	return PackedStringArray(out.keys())


## Those for one device, the easy ones first.
static func at(kind: String) -> Array:
	var ids: Array = all().keys().filter(func(id: String) -> bool: return (all()[id]["for"] as Dictionary).has(kind) and int(all()[id].get("v", 1)) == LANGS[all()[id]["lang"]])
	ids.sort_custom(func(a: String, b: String) -> bool: return [all()[a]["level"], a] < [all()[b]["level"], b])
	return ids


static func values(id: String, kind: String, given: Variant) -> Dictionary:
	var v: Dictionary = (all()[id]["for"] as Dictionary).get(kind, {}).duplicate()
	if given is Dictionary:
		v.merge(given, true)
	return BlueprintBook.values_of(of(id), v)


static func rule(id: String, v: Dictionary) -> String:
	return BlueprintBook.rule_of(of(id), v)


static func text(id: String, kind: String, v: Dictionary) -> String:
	var e: Dictionary = of(id)
	if e["lang"] == "asm":
		return _asm(e, v)
	var all_: String = PlanBook.expand(_named(e.get("text", ""), kind), v)
	all_ = _remarks.sub(all_, "   //", true)
	return _cut(all_, e["unit"], e["lang"] == "job") if e.has("unit") else all_


static func _named(t: String, kind: String) -> String:
	var arm: String = BuildingDB.INFO.get(kind, {}).get("robot", "")
	return t.replace("$arm", arm).replace("$tool", StartersRobots.TOOL.get(arm, ""))


static func _asm(e: Dictionary, v: Dictionary) -> String:
	if e.has("program"):
		var t: String = ProgramBook.ALL[e["program"]]["text"]
		for name: String in e.get("const", {}):
			t = RegEx.create_from_string("(?m)^(%s\\s*=\\s*)\\d+( *;.*)?" % name).sub(t, "${1}" + SheetText.fill(e["const"][name], v))
		return t
	var rows: PackedStringArray = (e["text"] as String).dedent().strip_edges(false, true).split("\n")
	for i in rows.size():
		rows[i] = SheetText.fill(rows[i], v) # row by row: a semicolon or bracket means nothing here
	return "\n".join(rows).strip_edges(true, false).replace("$wait", ProgramBook.WAIT.strip_edges(true, false)).replace("$print", ProgramBook.PRINT.strip_edges(true, false))


## One unit out of a plan of many. A machine tool keeps the line that names it.
static func _cut(t: String, unit: String, head: bool) -> String:
	var out: PackedStringArray = []
	var on: bool = false
	for row: String in t.split("\n"):
		if row.begins_with("unit ") or row.begins_with("wire "):
			on = row.begins_with("unit %s " % unit)
			if on and head:
				out.append(row)
		elif on:
			out.append(row)
	return "\n".join(out)


## What its tests run on: [sort, text], with everything around it that it leads.
static func bench(id: String, kind: String, v: Dictionary) -> Array:
	var e: Dictionary = of(id)
	if e.has("unit"):
		return [e["sort"], PlanBook.expand(e["text"], v)]
	if e.has("yard"):
		var yard: String = PlanBook.expand(e["yard"], v)
		return ["net", "unit CONTROL plc 1\n%s\n%s" % [text(id, kind, v), yard]] if e["lang"] == "plc" else [e["lang"], text(id, kind, v) + "\n" + yard]
	return [e["lang"], text(id, kind, v)]


## Its tests for these settings: [{n, x}].
static func tests(id: String, kind: String, v: Dictionary) -> Array:
	var out: Array = PlanBook.tests_of(of(id), v)
	for t: Dictionary in out: # the smallest arm lifts one kilogram
		t["x"] = t["x"].replace("$piece", "jumper_wire" if kind == "inspection_robot" else "copper_plate")
	return out


## Those of them that want nothing but the program itself.
static func alone(id: String, kind: String, v: Dictionary) -> Array:
	var e: Dictionary = of(id)
	return PlanBook.tests_of({"tests": e["alone"]}, v) if e.has("alone") else [] if e.has("yard") or e.has("unit") else tests(id, kind, v)


## Mistakes of its text: [[line, words], ...].
static func faults(id: String, text_: String) -> Array:
	return Assembler.build(text_, 1024)["errors"] if of(id)["lang"] == "asm" else Plans.faults(of(id)["lang"], text_)


## Writes it into the player's library, as a plan or program of their own.
static func keep(s: GameSession, id: String, kind: String, v: Dictionary) -> String:
	var e: Dictionary = of(id)
	if e["lang"] == "asm":
		return Designs.add(s, {"kind": "program", "name": Designs.clean(e["name"]), "text": text(id, kind, v)})
	var d: Dictionary = Plans.fresh(e["lang"], e["name"], text(id, kind, v))
	d["note"] = e["does"]
	d["tests"] = alone(id, kind, v)
	return Designs.add(s, d)
