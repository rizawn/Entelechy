class_name PlanBook
extends RefCounted
## The official plans that are no circuits: programs of controllers and robots, networks, parts, jobs of machine tools,
## machines and whole works. Each is a text, with settings, tests and what it stands on, and is read, tried and used by
## the same rules as a player's own (Plans). Settings, rules and caps are written as in BlueprintBook.
##
##   sort   which reader understands it, see Plans.SORTS

const TIERS: Dictionary = {11: "Modular controllers", 12: "Robots", 13: "Networks and control rooms", 14: "Warehouse and vehicles", 15: "Hydraulics and air", 16: "Parts by measure", 17: "Machine tools", 18: "Machines of your own", 19: "Whole works"}

static var _all: Dictionary = {}


static func all() -> Dictionary:
	if _all.is_empty():
		for book: Dictionary in [PlansPlc.ALL, PlansPlc2.ALL, PlansRobots.ALL, PlansRobots2.ALL, PlansNet.ALL, PlansNet2.ALL, PlansStore.ALL, PlansStore2.ALL, PlansFluid.ALL, PlansFluid2.ALL, PlansParts.ALL, PlansJobs.ALL, PlansMachines.ALL, PlansSites.ALL, PlansSites2.ALL, PlansSites3.ALL, PlansSites4.ALL, PlansSites5.ALL]:
			_all.merge(book)
	return _all


static func has(id: String) -> bool:
	return all().has(id)


static func of(id: String) -> Dictionary:
	return all().get(id, {})


static func values(id: String, given: Variant) -> Dictionary:
	return BlueprintBook.values_of(of(id), given)


static func rule(id: String, v: Dictionary) -> String:
	return BlueprintBook.rule_of(of(id), v)


## Its text for these settings.
static func text(id: String, v: Dictionary) -> String:
	return expand(of(id).get("text", ""), v)


static func expand(text_: String, v: Dictionary) -> String:
	var out: PackedStringArray = []
	for row: String in text_.split("\n"):
		_row(out, row.strip_edges(), v)
	while not out.is_empty() and out[0] == "":
		out.remove_at(0)
	return "\n".join(out)


static func _row(out: PackedStringArray, row: String, v: Dictionary) -> void:
	if row.begins_with("?"):
		if SheetText.holds(row.get_slice(" ", 0).substr(1), v) == true:
			_row(out, row.substr(row.find(" ") + 1).strip_edges(), v)
	elif row.begins_with("@"):
		var head: String = row.get_slice(" ", 0).substr(1)
		for i in mini(SheetText.number(head.get_slice("<", 1), v), 64):
			_row(out, row.substr(row.find(" ") + 1).strip_edges(), v.merged({head.get_slice("<", 0): i}, true))
	else:
		out.append(SheetText.fill(row, v))


## Its tests for these settings: [{n, x}].
static func tests(id: String, v: Dictionary) -> Array:
	return tests_of(of(id), v)


static func tests_of(e: Dictionary, v: Dictionary) -> Array:
	var out: Array = []
	for t: Array in e.get("tests", []):
		var name: String = t[0]
		var goes: bool = true
		while name.begins_with("?"):
			goes = goes and SheetText.holds(name.get_slice(" ", 0).substr(1), v)
			name = name.substr(name.find(" ") + 1)
		if goes:
			out.append({"n": name, "x": SheetText.fill(t[1], v)})
	return out


## A whole works may be built as soon as its machines may.
static func unlocked(s: GameSession, id: String) -> bool:
	if s.mode == GameSession.MODE_CHALLENGE and of(id)["sort"] == "site":
		return false # there a layout of one's own is what counts
	return lacks(s, id).is_empty() if of(id)["sort"] == "site" else s.is_creative() or Quests.tier(s) >= LateEras.stage_of(of(id)["tier"])


## What a whole works stands on that comes later.
static func lacks(s: GameSession, id: String) -> Array:
	return (of(id)["with"] as Array).filter(func(k: String) -> bool: return not Quests.unlocked(s, k))


static func setting(id: String, name: String, x: int) -> String:
	var p: Array = of(id)["params"][name]
	return String(p[4][x - int(p[1])]) if p.size() > 4 else str(x)


static func words(id: String) -> String:
	var e: Dictionary = of(id)
	return " ".join([id, e["name"], e["purpose"], BlueprintBook.FAMILIES.get(e["family"], e["family"]), " ".join(e.get("use", [])), " ".join((e.get("with", []) as Array).map(ItemDB.item_name))]).to_lower()
