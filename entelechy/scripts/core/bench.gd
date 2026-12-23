class_name Bench
extends RefCounted
## Making things with the hands on a workbench. The bench keeps what lies on it:
##   job    {recipe, in: {item: n} already on the bench, work: J done so far}
##   sheet  [[x, y, w, h], ...] pieces of one 10 x 10 plate, a grid unit is 10 x 10 cm
##   scrap  grid units of copper left over, always less than one strip
## Copper is counted in units: 1 plate = 100 = 4 strips = 8 wire, so an offcut is 12.5.

const GRID: int = 10
const STRIP: int = 25
const STRIP_WIDTH: int = 3 # pieces this narrow count as strips
const CUT: String = "copper_strip"
const CUT_J: float = 9.0 # for every unit of length
## Bench work with its own tool and its effort in J. The first run of each has to be done here.
const BY_HAND: Dictionary = {CUT: 90.0, "roll_rod": 260.0, "copper_wire": 320.0, "rubber_sheet": 180.0, "insulated_cable": 200.0, "coil": 260.0}
const PART_J: float = 35.0 # putting anything else together, for every part
const LOAD_NM: float = 20.0 # what the little crank resists with


## Tools of the player that some bench recipe needs.
static func tools(s: GameSession) -> PackedStringArray:
	var out: PackedStringArray = []
	for id: String in RecipeDB.at(RecipeDB.BENCH):
		var t: String = RecipeDB.RECIPES[id].get("needs", "")
		if t != "" and not out.has(t) and s.inventory.count(t) > 0:
			out.append(t)
	return out


static func job(b: Dictionary) -> Dictionary:
	return b.get("job", {})


static func effort(recipe: String) -> float:
	if BY_HAND.has(recipe):
		return BY_HAND[recipe]
	return clampf(PART_J * RecipeDB.RECIPES[recipe]["in"].values().reduce(func(a: int, n: int) -> int: return a + n), 70.0, 420.0)


## Why a recipe cannot be worked on here at all, or "".
static func problem(s: GameSession, recipe: String) -> String:
	if not RecipeDB.has(recipe) or RecipeDB.RECIPES[recipe]["at"] != RecipeDB.BENCH:
		return "That is not made at a workbench"
	if not Quests.unlocked_recipe(s, recipe):
		return "Locked: " + ItemDB.item_name(RecipeDB.product(recipe)) + " comes later"
	var t: String = RecipeDB.RECIPES[recipe].get("needs", "")
	return "" if t == "" or s.is_creative() or s.inventory.count(t) > 0 else "Needs a %s" % ItemDB.item_name(t).to_lower()


## Everything on the bench as items: what cannot go back into a whole piece becomes offcuts.
static func contents(b: Dictionary) -> Dictionary:
	var out: Dictionary = (job(b).get("in", {}) as Dictionary).duplicate()
	var sheet: Array = b.get("sheet", [])
	if sheet.size() == 1 and units(sheet) == GRID * GRID:
		out["copper_plate"] = int(out.get("copper_plate", 0)) + 1
		sheet = []
	var narrow: int = units(sheet, STRIP_WIDTH)
	if narrow >= STRIP:
		out["copper_strip"] = int(out.get("copper_strip", 0)) + narrow / STRIP
	var offcuts: int = (units(sheet) - narrow / STRIP * STRIP + int(b.get("scrap", 0))) * 2 / STRIP
	if offcuts > 0:
		out["wire_offcut"] = offcuts
	return out


## Puts the work aside and gives everything back. Nothing changes when there is no room.
static func clear(s: GameSession, cell: Vector2i) -> String:
	var b: Dictionary = s.buildings[cell]
	if not _give(s, contents(b)):
		return "No room in your inventory"
	for key: String in ["job", "sheet", "scrap"]:
		b.erase(key)
	return ""


static func choose(s: GameSession, cell: Vector2i, recipe: String) -> String:
	var why: String = problem(s, recipe)
	if why == "":
		why = clear(s, cell)
	if why == "":
		s.buildings[cell]["job"] = {"recipe": recipe, "in": {}, "work": 0.0}
		s.dirty = true
	return why


## Lays all that the job needs of one item on the bench.
static func place(s: GameSession, cell: Vector2i, item: String) -> String:
	var b: Dictionary = s.buildings[cell]
	var j: Dictionary = job(b)
	if j.is_empty():
		return "Choose what to make first"
	var need: Dictionary = RecipeDB.RECIPES[j["recipe"]]["in"]
	if not need.has(item):
		return "%s is not part of this" % ItemDB.item_name(item)
	if (j["in"] as Dictionary).has(item) or b.has("sheet"):
		return "That lies on the bench already"
	if not s.is_creative() and not s.inventory.spend({item: int(need[item])}):
		return "Needs %s" % ItemDB.cost_text({item: need[item]})
	if j["recipe"] == CUT:
		b["sheet"] = [[0, 0, GRID, GRID]]
	else:
		j["in"][item] = int(need[item])
	s.dirty = true
	return ""


static func ready(b: Dictionary) -> bool:
	var j: Dictionary = job(b)
	return b.has("sheet") if j.get("recipe") == CUT else not j.is_empty() and (j["in"] as Dictionary).has_all((RecipeDB.RECIPES[j["recipe"]]["in"] as Dictionary).keys())


## What one second at the little crank does: [W, rad/s], from the hand's native torque line.
static func pace() -> Array:
	var c: PackedFloat64Array = SimBridge.source_curve(BuildingDB.INFO["crank"]["source"], 1.0)
	var w: float = float(c[1]) * maxf(1.0 - LOAD_NM / maxf(float(c[0]), 0.001), 0.0)
	return [LOAD_NM * w, w]


## Turns the little crank for `delta` seconds. `cut` is [piece, across x?, grid line] for the shears.
## Returns {} while it goes on, {done: items} or {why}.
static func turn(s: GameSession, cell: Vector2i, delta: float, cut: Array = []) -> Dictionary:
	var b: Dictionary = s.buildings[cell]
	var j: Dictionary = job(b)
	if not ready(b):
		return {"why": "Lay the materials on the bench first"}
	var why: String = problem(s, j["recipe"])
	var goal: float = effort(j["recipe"])
	if j["recipe"] == CUT:
		why = why if why != "" else cut_problem(b["sheet"], cut)
		goal = cut_effort(b["sheet"], cut) if why == "" else 0.0
	var r: Dictionary = RecipeDB.RECIPES[j["recipe"]]
	if why == "" and j["recipe"] != CUT and not s.is_creative() and not s.inventory.fits(r["out"]):
		why = "No room in your inventory"
	if why != "":
		return {"why": why}
	j["work"] = float(j["work"]) + float(pace()[0]) * delta
	s.dirty = true
	if float(j["work"]) < goal:
		return {}
	j["work"] = 0.0
	if j["recipe"] == CUT:
		_split(b["sheet"], cut)
		return {"done": {}}
	j["in"] = {}
	_made(s, j["recipe"], r["out"])
	return {"done": r["out"]}


# ------------------------------------------------------------------ the sheet

static func units(sheet: Array, widest: int = GRID) -> int:
	return sheet.reduce(func(a: int, p: Array) -> int: return a + (int(p[2]) * int(p[3]) if mini(p[2], p[3]) <= widest else 0), 0)


static func cut_problem(sheet: Array, cut: Array) -> String:
	if cut.size() != 3 or int(cut[0]) < 0 or int(cut[0]) >= sheet.size():
		return "Point at a line on the sheet"
	var p: Array = sheet[cut[0]]
	var from: int = p[0] if cut[1] else p[1]
	var side: int = p[2] if cut[1] else p[3]
	return "" if int(cut[2]) > from and int(cut[2]) < from + side else "Cut inside a piece"


static func cut_effort(sheet: Array, cut: Array) -> float:
	return CUT_J * float(sheet[cut[0]][3 if cut[1] else 2])


static func _split(sheet: Array, cut: Array) -> void:
	var p: Array = sheet[cut[0]]
	var at: int = cut[2]
	var rest: Array = [at, p[1], p[0] + p[2] - at, p[3]] if cut[1] else [p[0], at, p[2], p[1] + p[3] - at]
	if cut[1]:
		p[2] = at - p[0]
	else:
		p[3] = at - p[1]
	sheet.append(rest)


## Takes the narrow pieces off the bench as strips; what is left of them stays as scrap.
static func take_strips(s: GameSession, cell: Vector2i) -> Dictionary:
	var b: Dictionary = s.buildings[cell]
	var sheet: Array = b.get("sheet", [])
	var total: int = units(sheet, STRIP_WIDTH) + int(b.get("scrap", 0))
	if units(sheet, STRIP_WIDTH) == 0 or total < STRIP:
		return {"why": "Cut strips up to %d cm wide; one strip is %d squares" % [STRIP_WIDTH * 10, STRIP]}
	var out: Dictionary = {CUT: total / STRIP}
	if not s.is_creative() and not s.inventory.fits(out):
		return {"why": "No room in your inventory"}
	b["sheet"] = sheet.filter(func(p: Array) -> bool: return mini(p[2], p[3]) > STRIP_WIDTH)
	if (b["sheet"] as Array).is_empty():
		b.erase("sheet")
	b["scrap"] = total % STRIP
	_made(s, CUT, out)
	return {"done": out}


static func _made(s: GameSession, recipe: String, items: Dictionary) -> void:
	_give(s, items)
	for id: String in items:
		s.count_stat("crafted:" + id, int(items[id]))
	s.count_stat("by_hand:" + recipe, 1)
	s.dirty = true


static func _give(s: GameSession, items: Dictionary) -> bool:
	if s.is_creative():
		return true
	if not s.inventory.fits(items):
		return false
	for id: String in items:
		s.inventory.add(id, int(items[id]))
	return true


## Reads the bench from an untrusted save. Returns "" or what is wrong.
static func read(e: Dictionary, b: Dictionary) -> String:
	if e.has("job"):
		var j: Variant = e["job"]
		if b["kind"] != "workbench" or typeof(j) != TYPE_DICTIONARY or typeof(j.get("recipe")) != TYPE_STRING or not RecipeDB.has(j["recipe"]) \
				or RecipeDB.RECIPES[j["recipe"]]["at"] != RecipeDB.BENCH or typeof(j.get("in")) != TYPE_DICTIONARY \
				or not GameSession._number(j.get("work"), 1.0e4) or float(j["work"]) < 0.0:
			return "invalid work on a bench"
		var need: Dictionary = RecipeDB.RECIPES[j["recipe"]]["in"]
		var laid: Dictionary = {}
		for id: Variant in j["in"]:
			if not need.has(id) or j["recipe"] == CUT or GameSession._int_in(j["in"][id], int(need[id]), int(need[id])) == null:
				return "invalid parts on a bench"
			laid[String(id)] = int(need[id])
		b["job"] = {"recipe": String(j["recipe"]), "in": laid, "work": float(j["work"])}
	if e.has("scrap"):
		b["scrap"] = GameSession._int_in(e["scrap"], 0, STRIP - 1)
		if b["kind"] != "workbench" or b["scrap"] == null:
			return "invalid scrap on a bench"
	if e.has("sheet"):
		if job(b).get("recipe") != CUT or typeof(e["sheet"]) != TYPE_ARRAY or (e["sheet"] as Array).is_empty() or (e["sheet"] as Array).size() > GRID * GRID:
			return "invalid sheet on a bench"
		var seen: Dictionary = {}
		b["sheet"] = []
		for p: Variant in e["sheet"]:
			if typeof(p) != TYPE_ARRAY or (p as Array).size() != 4:
				return "invalid piece on a bench"
			var q: Array = (p as Array).map(func(v: Variant) -> Variant: return GameSession._int_in(v, 0, GRID))
			if q.has(null) or q[2] < 1 or q[3] < 1 or q[0] + q[2] > GRID or q[1] + q[3] > GRID:
				return "invalid piece on a bench"
			for x in range(q[0], q[0] + q[2]):
				for y in range(q[1], q[1] + q[3]):
					if seen.has(Vector2i(x, y)):
						return "pieces on a bench overlap"
					seen[Vector2i(x, y)] = true
			(b["sheet"] as Array).append(q)
	return ""
