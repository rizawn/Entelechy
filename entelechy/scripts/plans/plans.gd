class_name Plans
extends RefCounted
## Plans a player keeps: a draft that may be anything, and revisions that passed their tests and never change again.
##
## design: {kind: "plan", sort, name, of, v, note, text, tests: [{n, x}], revs: [{n, fp, text, tests}], next}
## What a machine was given is a copy of its own: later work on the plan does not reach it.

const SORTS: Dictionary = {"plc": "Program of a controller", "robot": "Program of a robot", "cell": "Cell of robots and controllers", "net": "Controllers on one cable", "fluid": "Circuit of oil or air", "part": "Parts made to measure", "job": "Job of a machine tool", "machine": "Machine of one's own", "site": "Whole works"}
## What a new one of each sort begins with.
const FIRST: Dictionary = {
	"plc": "// one line is one rung\nin START 1.1\nout LAMP 2.1\nLAMP = START\n",
	"robot": "arm cartesian\nuse electric_gripper\nplace FROM any 1 -1\nplace TO any 1 1\nhome\nNEXT:\npick FROM any\nput TO\ngo NEXT\n",
	"cell": "unit LINE plc\nout GO 1.1\nswitch ON \"On\"\nGO = ON\nunit ARM robot\narm cartesian\nuse electric_gripper\nplace FROM any 1 -1\nplace TO any 1 1\ninput GO 1\nhome\nNEXT:\nwait GO\npick FROM any\nput TO\ngo NEXT\nwire LINE.GO ARM.GO\n",
	"fluid": "unit H oil 50\npump PUMP TANK P 20 l/min 200 bar 5.5 kW\nrelief RV P TANK 160 bar\nvalve V P TANK A B\ncylinder CYL A B 63 36 400 mm\n",
	"part": "gear PINION steel teeth=18 module=2 width=20 bore=15\nshaft IN steel diameter=15 length=100\njoin PINION IN\nturn IN PINION\n",
	"job": "unit L lathe\nbar steel 32 117\nmake shaft steel diameter=30 length=100\ntool 1 turning_tool\nclamp\nT1\nface 1\nturn 30 104\ncut 100\nrelease\n",
	"machine": "unit D drive\nmotor M 0.75 kW 1450 rpm\ngearbox 1:10 96 %\nbelt 100 mm 2 m IN OUT\nwire STAND.IN1 D.M\nwire D.RUNS STAND.OUT1\n",
	"site": "put crank C 0 0 east\nput shaft - 1 0 east\nput sawmill SAW 2 0 east recipe=planks\nput crate OUT 3 0\n",
	"net": "unit HEAD plc 1\nnode IO 7\nswitch ON \"On\"\nIO.OUT1 = ON\nunit IO bus 7\n",
}
const TEXT: int = 30000
const REVS: int = 40
const TESTS: int = 40


static func fresh(sort: String, name: String, text: String = "") -> Dictionary:
	return {"kind": "plan", "sort": sort, "name": Designs.clean(name), "of": "", "v": {}, "note": "", "text": text.left(TEXT), "tests": [], "revs": [], "next": 1}


static func from_official(s: GameSession, id: String, v: Dictionary = {}) -> String:
	var e: Dictionary = PlanBook.of(id)
	var set_to: Dictionary = PlanBook.values(id, v)
	var d: Dictionary = fresh(e["sort"], e["name"], PlanBook.text(id, set_to))
	d.merge({"of": id, "v": set_to, "tests": PlanBook.tests(id, set_to)}, true)
	return Designs.add(s, d)


## Mistakes of a text: [[line, words], ...].
static func faults(sort: String, text: String) -> Array:
	match sort:
		"plc":
			return PlcText.read(text).faults
		"robot", "cell", "net", "fluid", "job", "machine":
			return CellBench.faults(sort, text)
		"part":
			return PartCore.read(text).faults
		"site":
			return SiteBench.faults(text)
	return [[0, "nobody can read this"]]


## Tries one test: {ok, why, rows}.
static func try(sort: String, text: String, x: String) -> Dictionary:
	match sort:
		"plc":
			return PlcBench.check(PlcText.read(text), x)
		"robot", "cell", "net", "fluid", "job", "machine":
			return CellBench.check(sort, text, x)
		"part":
			return PartCore.check(text, x)
		"site":
			return SiteBench.check(text, x)
	return {"ok": false, "why": "nobody can try this", "rows": 0}


## {ok, faults, tests: [{n, ok, why, rows}]}
static func examine(sort: String, text: String, tests: Array) -> Dictionary:
	var out: Dictionary = {"faults": faults(sort, text), "tests": [], "ok": false}
	if not out["faults"].is_empty():
		return out
	for t: Dictionary in tests:
		out["tests"].append({"n": t["n"]}.merged(try(sort, text, t["x"])))
	out["ok"] = not tests.is_empty() and (out["tests"] as Array).all(func(t: Dictionary) -> bool: return t["ok"])
	return out


static func mark(text: String) -> String:
	return "\n".join(Array(text.split("\n")).map(func(r: String) -> String: return r.get_slice("//", 0).strip_edges()).filter(func(r: String) -> bool: return r != "")).sha256_text().left(16)


static func last(d: Dictionary) -> Dictionary:
	return (d["revs"] as Array).back() if not (d["revs"] as Array).is_empty() else {}


static func changed(d: Dictionary) -> bool:
	return last(d).is_empty() or last(d)["fp"] != mark(d["text"]) or last(d)["tests"] != d["tests"]


## Things made after the last revision are still in the works. They would change under everybody's hands, so a job or
## a machine keeps its revision until they are used up; a copy of the plan is free to go on.
static func held(s: GameSession, id: String) -> bool:
	var d: Dictionary = s.designs[id]
	return d["sort"] in ["job", "machine"] and not last(d).is_empty() and changed(d) and Designs.in_use(s, id)


## Closes the draft as a revision when `found`, what examine() said, is good. Its number, 0 when not.
static func freeze(s: GameSession, id: String, found: Dictionary) -> int:
	var d: Dictionary = s.designs[id]
	if not found["ok"] or held(s, id):
		return 0
	if not changed(d):
		return last(d)["n"]
	if (d["revs"] as Array).size() >= REVS:
		(d["revs"] as Array).pop_front()
	var n: int = d["next"]
	d["next"] = n + 1
	(d["revs"] as Array).append({"n": n, "fp": mark(d["text"]), "text": d["text"], "tests": (d["tests"] as Array).duplicate(true)})
	s.dirty = true
	Designs._register(id, d)
	RecipeDB.changed()
	s.count_stat("verified", 1)
	s.count_stat("plan:" + String(d["sort"]), 1)
	for official: String in proves(d):
		s.count_stat("verified:" + official, 1)
	return n


## Official plans of this sort whose tests the text passes: made the same way or not, it does the same.
static func proves(d: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	if d["sort"] == "site": # its tests take minutes and just passed: they need not run again for forty others
		return [d["of"]] if d["of"] != "" and d["tests"] == PlanBook.tests(d["of"], PlanBook.values(d["of"], d["v"])) else out
	for id: String in PlanBook.all():
		if PlanBook.of(id)["sort"] != d["sort"]:
			continue
		var v: Dictionary = PlanBook.values(id, d["v"] if id == d["of"] else {})
		var tests: Array = PlanBook.tests(id, v)
		if not tests.is_empty() and tests.all(func(t: Dictionary) -> bool: return try(d["sort"], d["text"], t["x"])["ok"]):
			out.append(id)
	return out


static func read(raw: Dictionary) -> Dictionary:
	if not SORTS.has(raw.get("sort", "")) or not raw.get("text") is String or String(raw["text"]).length() > TEXT:
		return {}
	var d: Dictionary = fresh(raw["sort"], Designs.clean(raw["name"]), raw["text"])
	d["note"] = String(raw["note"]).left(400) if raw.get("note") is String else ""
	if raw.get("of") is String and PlanBook.has(raw["of"]):
		d["of"] = raw["of"]
		d["v"] = PlanBook.values(d["of"], raw.get("v"))
	d["tests"] = _tests(raw.get("tests"))
	for r: Variant in raw["revs"] if raw.get("revs") is Array else []:
		if r is Dictionary and r.get("text") is String and String(r["text"]).length() <= TEXT and GameSession._int_in(r.get("n"), 1, 99999) != null and (d["revs"] as Array).size() < REVS:
			(d["revs"] as Array).append({"n": int(r["n"]), "fp": mark(r["text"]), "text": r["text"], "tests": _tests(r.get("tests"))})
			d["next"] = maxi(d["next"], int(r["n"]) + 1)
	return d


static func _tests(v: Variant) -> Array:
	var out: Array = []
	for t: Variant in v if v is Array else []:
		if t is Dictionary and t.get("n") is String and t.get("x") is String and out.size() < TESTS:
			out.append({"n": String(t["n"]).left(60), "x": String(t["x"]).left(8000)})
	return out
