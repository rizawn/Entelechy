class_name BlueprintBook
extends RefCounted
## The official blueprints: BP-001 to BP-015 in BlueprintsLogic, from BP-016 on in BlueprintsControl. Each is a
## sheet written as text, with settings, tests and what it is good for: the same sheet a player draws, opened,
## tested and made by the same rules. Nothing in the game asks whether a circuit is official.
##
##   params  name -> [usual, least, most, what it is, names of its values or none]
##   rule    [[question about the settings, what to say when it is not so], ...]
##   caps    [[question, setting, most it may be then], ...]
##   tests   [[name, "table" or "steps", text, volts of the supply], ...];  "?make=0 " before a name: only then

const TIERS: PackedStringArray = ["", "Fundamental logic", "Combinational logic", "Sequential logic", "Electronic interfaces", "Industrial control", "Factory intelligence", "Advanced logic", "Time and order", "Machines and utilities", "Works and railway"]
## What a drawing is about, whatever its level. The older ones are sorted here, the others say it themselves.
const FAMILIES: Dictionary = {"gates": "Gates", "arithmetic": "Arithmetic", "memory": "Memory", "timing": "Time and order", "interfaces": "Signals and supply", "motors": "Motors", "fluids": "Water", "thermal": "Heat and steam", "energy": "Energy", "production": "Production", "railway": "Railway", "monitoring": "Monitoring", "control": "Control", "robots": "Robots", "network": "Networks", "warehouse": "Warehouse", "vehicles": "Vehicles", "hydraulics": "Hydraulics", "pneumatics": "Compressed air", "parts": "Parts by measure", "tools": "Machine tools", "machines": "Machines", "works": "Whole works"}
const OLDER: Dictionary = {"gates": ["BP-001", "BP-002", "BP-003", "BP-004", "BP-005", "BP-009", "BP-010"], "arithmetic": ["BP-006", "BP-007", "BP-008"], "memory": ["BP-011", "BP-012", "BP-013", "BP-014", "BP-015"],
	"interfaces": ["BP-016", "BP-017", "BP-018", "BP-019", "BP-020"], "motors": ["BP-021", "BP-022", "BP-023"], "fluids": ["BP-024", "BP-025"], "thermal": ["BP-026", "BP-027"], "production": ["BP-028", "BP-029", "BP-030"]}
## The devices the older ones work with.
const OLDER_WITH: Dictionary = {"BP-016": ["pressure_switch"], "BP-018": ["level_sensor", "temperature_sensor", "pressure_sensor"], "BP-019": ["level_sensor"], "BP-020": ["contactor"], "BP-021": ["contactor"], "BP-022": ["motor_drive"],
	"BP-023": ["voltage_sensor", "current_sensor"], "BP-024": ["level_sensor", "electric_pump"], "BP-025": ["level_sensor", "electric_pump"], "BP-026": ["level_sensor", "pressure_sensor"], "BP-027": ["temperature_sensor", "electric_pump"],
	"BP-028": ["item_reader", "signal_tower"], "BP-029": ["item_reader", "route_gate"], "BP-030": ["machine_interface"]}



static func all() -> Dictionary:
	return _lists()


static var _all: Dictionary = {}


static func _lists() -> Dictionary:
	if _all.is_empty():
		for book: Dictionary in [BlueprintsLogic.ALL, BlueprintsControl.ALL, BlueprintsArithmetic.ALL, BlueprintsTiming.ALL, BlueprintsUtilities.ALL, BlueprintsWorks.ALL]:
			_all.merge(book)
	return _all


static func has(id: String) -> bool:
	return _lists().has(id)


static func of(id: String) -> Dictionary:
	return _lists().get(id, {})


## Whether this world has got far enough for it. Every blueprint belongs to a stage of the works.
static func unlocked(s: GameSession, id: String) -> bool:
	return s.is_creative() or not EraFive.STAGE_OF.has(of(id)["stage"]) or Quests.tier(s) >= EraFive.STAGE_OF[of(id)["stage"]]


## Settings inside their limits, usual where none are given.
static func values(id: String, given: Variant) -> Dictionary:
	return values_of(of(id), given)


static func values_of(e: Dictionary, given: Variant) -> Dictionary:
	var out: Dictionary = {}
	for name: String in e.get("params", {}):
		var x: Variant = given.get(name) if given is Dictionary else null
		var p: Array = e["params"][name]
		out[name] = clampi(int(x), p[1], p[2]) if (x is int or x is float) and is_finite(float(x)) else int(p[0])
	for cap: Array in e.get("caps", []):
		if SheetText.holds(cap[0], out) == true:
			out[cap[1]] = mini(out[cap[1]], cap[2])
	return out


## Why these settings do not go together, "" when they do.
static func rule(id: String, v: Dictionary) -> String:
	return rule_of(of(id), v)


static func rule_of(e: Dictionary, v: Dictionary) -> String:
	for r: Array in e.get("rule", []):
		if SheetText.holds(r[0], v) == false:
			return r[1]
	return ""


static func sheet(id: String, v: Dictionary) -> Dictionary:
	var r: Dictionary = SheetText.read(of(id).get("make", ""), v)
	if r["why"] != "":
		push_error("%s: %s" % [id, r["why"]])
		return {}
	SheetLayout.arrange(r["sheet"])
	return r["sheet"]


## Its tests for these settings: [{n, t, x, v}].
static func tests(id: String, v: Dictionary) -> Array:
	var out: Array = []
	for t: Array in of(id).get("tests", []):
		var name: String = t[0]
		var goes: bool = true
		while name.begins_with("?"):
			goes = goes and SheetText.holds(name.get_slice(" ", 0).substr(1), v)
			name = name.substr(name.find(" ") + 1)
		if goes:
			out.append({"n": name, "t": t[1], "x": SheetText.fill(t[2], v), "v": float(t[3]) if t.size() > 3 else 10.0})
	return out


## The blueprints used inside, at any depth.
static func uses(id: String, v: Dictionary = {}) -> PackedStringArray:
	var out: PackedStringArray = []
	_uses(Modules.sheet_of(id, 0, v), out)
	return out


static func _uses(s: Dictionary, out: PackedStringArray) -> void:
	for p: Dictionary in s.get("parts", []):
		if Sheet.is_module(p["k"]) and Modules.official((p["k"] as String).substr(2)):
			if not out.has((p["k"] as String).substr(2)):
				out.append((p["k"] as String).substr(2))
			_uses(Modules.sheet_of((p["k"] as String).substr(2), 0, p.get("v", {})), out)


## Whether every signal has a screw, so that a board of it can work in a housing; else it is a module.
static func fits_board(s: Dictionary) -> bool:
	return (s["ports"] as Array).all(func(q: Dictionary) -> bool: return int(q["s"]) > 0)


## How a setting reads: "make: NAND chips", "n: 4".
static func setting(id: String, name: String, x: int) -> String:
	var p: Array = of(id)["params"][name]
	return String(p[4][x - int(p[1])]) if p.size() > 4 else str(x)


static func family(id: String) -> String:
	var e: Dictionary = of(id)
	if e.has("family"):
		return e["family"]
	for f: String in OLDER:
		if (OLDER[f] as Array).has(id):
			return f
	return ""


## Devices around it, by item.
static func around(id: String) -> Array:
	return of(id).get("with", OLDER_WITH.get(id, []))


## Everything one may look it up by.
static func words(id: String) -> String:
	var e: Dictionary = of(id)
	var out: Array = [id, e["name"], e["purpose"], FAMILIES.get(family(id), ""), " ".join(e.get("use", [])), " ".join(around(id).map(ItemDB.item_name)), " ".join(uses(id))]
	return " ".join(out).to_lower()
