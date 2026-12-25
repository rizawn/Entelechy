class_name FactoryStats
extends RefCounted
## Measured production of the last minute of play and what holds it back. Reads the running
## simulation only; nothing here changes a machine.

const WINDOW: int = 3600 # ticks, one minute
const SAMPLES: int = 60 # of ten seconds
const BOOKS: Dictionary = {"steam made": "boiled", "steam used": "steam_used", "current made": "current_made", "current used": "current_used"}
const PLANT_FAULTS: PackedStringArray = ["LOW WATER", "NO FUEL", "OVERLOAD", "NO STEAM", "WAITING FOR FLUID"]

var sim: MechSim = null
var _runs: Dictionary = {} # cell -> PackedInt64Array of the ticks at which runs finished
var _since: Dictionary = {} # cell -> tick of the first look at its present recipe
var _recipe: Dictionary = {}
var history: Dictionary = {} # name in BOOKS -> PackedFloat32Array of mean W, the newest last
var _book: Dictionary = {}


func _init(s: MechSim) -> void:
	sim = s


func finished(cell: Vector2i, runs: int) -> void:
	var seen: bool = _recipe.get(cell) == sim.session.crusher_entry(cell)["recipe"]
	_look(cell)
	for _i in runs if seen else runs - 1: # the first run only starts the clock
		(_runs[cell] as Array).append(sim.ticks_run)


func _look(cell: Vector2i) -> void:
	var recipe: String = sim.session.crusher_entry(cell)["recipe"]
	if _recipe.get(cell) != recipe:
		_recipe[cell] = recipe
		_runs[cell] = []
		_since[cell] = sim.ticks_run


## Every ten seconds: what the books of the plant gained since the last time.
func sample() -> void:
	for k: String in BOOKS:
		var now: float = float(sim.session.ledger.get(BOOKS[k], 0.0)) * (WasteHeat.LITRE_J if k == "steam made" else 1.0)
		if _book.has(k):
			var row: PackedFloat32Array = history.get(k, PackedFloat32Array())
			row.append((now - float(_book[k])) / 10.0)
			history[k] = row.slice(maxi(0, row.size() - SAMPLES))
		_book[k] = now


## Turns a minute that count for this machine: of its shaft, or of the steam in it.
func _speed(cell: Vector2i) -> float:
	return sim.speed_of_steam(cell) if BuildingDB.INFO[sim.session.buildings[cell]["kind"]].has("watts") else sim.rpm_of(cell)


## Runs per minute over the last minute (or since the machine started, but at least 5 s).
func measured(cell: Vector2i) -> float:
	_look(cell)
	var list: Array = _runs[cell]
	while not list.is_empty() and int(list[0]) <= sim.ticks_run - WINDOW:
		list.pop_front()
	return list.size() * float(WINDOW) / clampi(sim.ticks_run - int(_since[cell]), 300, WINDOW)


func possible(cell: Vector2i) -> float:
	return RecipeDB.rate(sim.session.crusher_entry(cell)["recipe"], _speed(cell))


func line(cell: Vector2i) -> String:
	var can: float = possible(cell)
	var does: float = measured(cell)
	if can <= 0.0:
		return "Made %.1f runs in the last minute. Not turning now." % does
	var at: String = "" if RecipeDB.RECIPES[sim.session.crusher_entry(cell)["recipe"]].has("heat") else " at %.0f rpm" % absf(_speed(cell))
	return "Measured %.1f runs a minute of %.1f possible%s: busy %d%% of the time." % [does, can, at, int(clampf(does / can, 0.0, 1.0) * 100.0)]


## Item id -> [made per minute, used per minute].
func flows() -> Dictionary:
	var out: Dictionary = {}
	for cell: Vector2i in sim.session.crushers:
		var r: Dictionary = Processing.recipe_of(sim.session.crushers[cell])
		var rate: float = measured(cell)
		for side: int in 2:
			var items: Dictionary = r[["out", "in"][side]]
			for id: String in items:
				var row: Array = out.get_or_add(id, [0.0, 0.0])
				row[side] += rate * int(items[id])
	return out


## Plain sentences about what stops the factory, the most common cause first.
func bottlenecks() -> PackedStringArray:
	var out: PackedStringArray = []
	var s: GameSession = sim.session
	var makers: Dictionary = {} # item -> cells of machines set to make it
	for cell: Vector2i in s.crushers:
		for id: String in Processing.recipe_of(s.crushers[cell])["out"]:
			(makers.get_or_add(id, []) as Array).append(cell)
	var short: Dictionary = {} # item -> machines that wait for it
	for cell: Vector2i in s.crushers:
		var e: Dictionary = s.crushers[cell]
		var name_: String = BuildingDB.display_name(s.buildings[cell]["kind"])
		if not Processing.has_room(e):
			out.append("%s stands still: its output is full. Lead it away or make less." % name_)
		elif not Processing.has_inputs(e):
			for id: String in Processing.recipe_of(e)["in"]:
				if int(e["in"].get(id, 0)) < int(Processing.recipe_of(e)["in"][id]):
					(short.get_or_add(id, []) as Array).append(name_)
		elif BuildingDB.INFO[s.buildings[cell]["kind"]].has("fire"):
			if float(sim.plant.seen.get(cell, {}).get("burn", 0.0)) <= 0.0:
				out.append("%s has material but no fire. %s" % [name_, sim.diagnose(cell)])
		elif absf(_speed(cell)) < RecipeDB.MIN_RPM:
			out.append("%s has material but no speed. %s" % [name_, sim.diagnose(cell)])
	for cell: Vector2i in s.buildings:
		var fault: String = "" if s.crushers.has(cell) else PlantText.diagnose(sim, cell)
		if PLANT_FAULTS.has(fault.get_slice(":", 0)):
			var text: String = "%s: %s" % [BuildingDB.display_name(s.buildings[cell]["kind"]), fault]
			if not out.has(text):
				out.append(text)
	var ids: Array = short.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return short[a].size() > short[b].size() or (short[a].size() == short[b].size() and a < b))
	for id: String in ids:
		var text: String = "%s waits for %s. " % [short[id][0] if short[id].size() == 1 else "%d machines" % short[id].size(), ItemDB.item_name(id).to_lower()]
		if short[id].size() > 1:
			text = text.replace("waits", "wait")
		if not makers.has(id):
			text += "No machine makes it: bring some, or set one up."
		else:
			var from: Vector2i = makers[id][0]
			text += "It comes from the %s: %s" % [BuildingDB.display_name(s.buildings[from]["kind"]).to_lower(), sim.diagnose(from)]
		out.append(text)
	return out


# ---------------------------------------------------------------- planning

## What it takes to make `per_minute` of an item with every shaft at `rpm`; machines with a motor of their own turn
## as fast as that does. {steps: [{recipe, runs, machines, exact, by, watts, litres}], raw: {item: per minute}}.
## `by`: shaft, steam, fire or current, with the watts it takes of it; `litres` of water a minute. `on_the_way`: every
## good that is made and used up again, {item: per minute}.
static func plan(item: String, per_minute: float, rpm: float) -> Dictionary:
	var runs: Dictionary = {}
	var raw: Dictionary = {}
	var between: Dictionary = {}
	_plan_into(item, per_minute, runs, raw, [], between)
	between.erase(item)
	var steps: Array[Dictionary] = []
	for id: String in runs:
		var r: Dictionary = RecipeDB.RECIPES[id]
		var info: Dictionary = BuildingDB.INFO.get(r["at"], {})
		var el: Dictionary = EraThree.el_of(r["at"])
		var turns: float = float(el["rpm"]) if el.has("rpm") else 60.0 if info.has("watts") else rpm
		var rate: float = RecipeDB.rate(id, turns)
		var exact: float = runs[id] / rate if rate > 0.0 else INF
		var one: float = 2400.0 * float(info.get("scale", 1.0)) if r.has("heat") else float(info["watts"]) if info.has("watts") else float(r.get("load", 0.0)) * turns * TAU / 60.0
		if el.has("rpm"):
			one = (one + float(info.get("friction", 0.0)) * turns * TAU / 60.0) / float(el["eff"])
		steps.append({"recipe": id, "runs": runs[id], "exact": exact, "machines": ceili(exact - 1.0e-6) if rate > 0.0 else -1, "watts": one * exact if rate > 0.0 else 0.0,
			"by": "current" if not el.is_empty() else "fire" if r.has("heat") else "steam" if info.has("watts") else "shaft", "litres": float(r.get("litres", 0.0)) * runs[id]})
	return {"steps": steps, "raw": raw, "on_the_way": between}


static func _plan_into(item: String, amount: float, runs: Dictionary, raw: Dictionary, above: Array, between: Dictionary) -> void:
	var id: String = ""
	for r: String in RecipeDB.making(item):
		if not RecipeDB.by_hand(r) and not RecipeDB.RECIPES[r].has("vein") and not above.has(r):
			id = r
			break
	if id == "":
		raw[item] = float(raw.get(item, 0.0)) + amount
		return
	var n: float = amount / int(RecipeDB.RECIPES[id]["out"][item])
	runs[id] = float(runs.get(id, 0.0)) + n
	between[item] = float(between.get(item, 0.0)) + amount
	for i: String in RecipeDB.RECIPES[id]["in"]:
		_plan_into(i, n * int(RecipeDB.RECIPES[id]["in"][i]), runs, raw, above + [id], between)
