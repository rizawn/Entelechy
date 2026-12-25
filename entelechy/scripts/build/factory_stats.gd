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
var made: Dictionary = {} # item -> PackedFloat32Array: pieces a minute in every ten seconds, the newest last
var used: Dictionary = {} # and what went into machines
var _count: Array = [{}, {}] # item -> pieces since the last sample


func _init(s: MechSim) -> void:
	sim = s


func finished(cell: Vector2i, runs: int) -> void:
	var seen: bool = _recipe.get(cell) == sim.session.crusher_entry(cell)["recipe"]
	_look(cell)
	var r: Dictionary = Processing.recipe_of(sim.session.crusher_entry(cell))
	for side: int in 2:
		for id: String in r[["out", "in"][side]]:
			_count[side][id] = int(_count[side].get(id, 0)) + runs * int(r[["out", "in"][side]][id])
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
	for side: int in 2:
		var all: Dictionary = [made, used][side]
		for id: String in _count[side]:
			all.get_or_add(id, PackedFloat32Array())
		for id: String in all.keys():
			var row: PackedFloat32Array = all[id]
			row.append(float(_count[side].get(id, 0)) * 6.0)
			all[id] = row.slice(maxi(0, row.size() - SAMPLES))
			if Array(all[id]).max() <= 0.0: # not seen for ten minutes
				all.erase(id)
		_count[side] = {}


## [in the last ten seconds, mean of what is remembered] pieces a minute.
static func now_and_mean(row: PackedFloat32Array) -> Array:
	return [0.0, 0.0] if row.is_empty() else [row[-1], Array(row).reduce(func(a: float, b: float) -> float: return a + b, 0.0) / row.size()]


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


## The power a machine asks for, in words, "" when it asks for none.
func costs(cell: Vector2i) -> String:
	var kind: String = sim.session.buildings[cell]["kind"]
	var w: float = float(EraThree.el_of(kind).get("w", 0.0))
	if w > 0.0:
		return ", %.0f W of current" % w
	var r: Dictionary = sim.readings(cell) if BuildingDB.turns(kind) else {}
	return ", %.0f W at its shaft" % r["power_in"] if not r.is_empty() and sim.fault_of(cell) == "" else ""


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
## good that is made and used up again, {item: per minute}. `choice`: item -> recipe that shall make it, "" for none, so
## that it is brought in. `circles`: goods that would go into themselves; there the chain is cut and they are brought in.
static func plan(item: String, per_minute: float, rpm: float, choice: Dictionary = {}) -> Dictionary:
	var runs: Dictionary = {}
	var raw: Dictionary = {}
	var between: Dictionary = {}
	var circles: Dictionary = {}
	_plan_into(item, per_minute, runs, raw, [], between, choice, circles)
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
	return {"steps": steps, "raw": raw, "on_the_way": between, "circles": circles.keys()}


## The recipes of machines that make an item, the usual one first.
static func ways(item: String) -> Array:
	return RecipeDB.making(item).filter(func(r: String) -> bool: return not RecipeDB.by_hand(r) and not RecipeDB.RECIPES[r].has("vein"))


## A plan against the machines that stand: for every step {recipe, need (runs a minute), stand, can, does, why, cell}.
## can is what they would do at the speed they have now, does what they did in the last minute, why what stops the first
## that does not work. `share`: how much of the plan the weakest step allows, `first` that step, "" when none is short.
func against(p: Dictionary) -> Dictionary:
	var out: Dictionary = {"steps": [], "raw": {}, "share": 1.0, "does": 1.0, "first": ""}
	var by: Dictionary = {}
	for c: Vector2i in sim.session.crushers:
		(by.get_or_add(sim.session.crushers[c]["recipe"], []) as Array).append(c)
	for step: Dictionary in p["steps"]:
		var row: Dictionary = {"recipe": step["recipe"], "need": step["runs"], "stand": 0, "can": 0.0, "does": 0.0, "why": "", "cell": null}
		for c: Vector2i in by.get(step["recipe"], []):
			row["stand"] += 1
			row["can"] += possible(c)
			row["does"] += measured(c)
			var state: String = sim.diagnose(c)
			if row["why"] == "" and StateOverlay.color_of(state) != StateOverlay.GOOD:
				row["why"] = state
				row["cell"] = c
		_weigh(out, row, step["recipe"])
		out["steps"].append(row)
	for id: String in p["raw"]:
		var row: Dictionary = {"need": p["raw"][id], "can": 0.0, "does": 0.0, "stand": 0, "why": "", "cell": null}
		for r: String in RecipeDB.making(id):
			for c: Vector2i in by.get(r, []):
				row["stand"] += 1
				row["can"] += possible(c) * int(RecipeDB.RECIPES[r]["out"][id])
				row["does"] += measured(c) * int(RecipeDB.RECIPES[r]["out"][id])
		if row["stand"] > 0: # what nobody digs here is carried in by hand
			_weigh(out, row, id)
		out["raw"][id] = row
	return out


static func _weigh(out: Dictionary, row: Dictionary, name_: String) -> void:
	var share: float = float(row["can"]) / maxf(row["need"], 0.0001)
	if share < float(out["share"]):
		out["share"] = share
		out["first"] = name_
	out["does"] = minf(out["does"], float(row["does"]) / maxf(row["need"], 0.0001))


static func _plan_into(item: String, amount: float, runs: Dictionary, raw: Dictionary, above: Array, between: Dictionary, choice: Dictionary, circles: Dictionary) -> void:
	var id: String = ""
	for r: String in [choice[item]] if choice.has(item) else ways(item):
		if above.has(r):
			circles[item] = true
		elif r != "":
			id = r
			break
	if id == "":
		raw[item] = float(raw.get(item, 0.0)) + amount
		return
	var n: float = amount / int(RecipeDB.RECIPES[id]["out"][item])
	runs[id] = float(runs.get(id, 0.0)) + n
	between[item] = float(between.get(item, 0.0)) + amount
	for i: String in RecipeDB.RECIPES[id]["in"]:
		_plan_into(i, n * int(RecipeDB.RECIPES[id]["in"][i]), runs, raw, above + [id], between, choice, circles)
