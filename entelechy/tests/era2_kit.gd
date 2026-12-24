extends "res://tests/bridge_kit.gd"
## Helpers of era2_check.gd: big machines take turns on one engine shaft and on one furnace place,
## concrete is cast with tape, hammer, cages and float, all by the clicks a player makes.

const SHAFT_AT: Vector2i = Vector2i(4, 5) # of the site: the shaft end faces it from the north
const FIRE_AT: Vector2i = Vector2i(9, 6)
var boil: Vector2i
var big: bool = false # the industrial engine drives the shaft place


## Every open patch is a source, whichever layer it lies in.
func _deposit(kind: String) -> Variant:
	var here: Vector2i = WorldGen.chunk_of(w.rig.fp_pos)
	for ring in 40:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				var c: Vector2i = here + Vector2i(x, z)
				if maxi(absi(x), absi(z)) == ring and (Deposits.kind_of(w.gen, c) == kind or Deposits.kind_2_of(w.gen, c) == kind) \
						and w.gen.chunk_resources(c).any(func(r: Dictionary) -> bool: return r["kind"] == kind and int(s.depleted.get(r["id"], 1)) > 0):
					return c
	return null


func gather(item: String, want: int) -> void:
	for kind: String in ItemDB.RESOURCES:
		if ItemDB.RESOURCES[kind]["item"] == item and Deposits.is_patch(kind):
			while have(item) < want:
				var c: Variant = _deposit(kind)
				if c == null or not await _dig(c, kind, item, want):
					print("ERA2 no more %s at %s: %d of %d, %s, bag %s" % [item, c, have(item), want, said(), s.inventory.to_dict()])
					break
			return
	await super(item, want)


## Waste is worked up when there is some, never made for its own sake: sand, waste, sand would go round.
func _way(id: String) -> String:
	var ways: Array = RecipeDB.making(id).filter(func(x: String) -> bool:
		return Quests.unlocked_recipe(s, x) and yard.has(RecipeDB.RECIPES[x]["at"]) and not (RecipeDB.RECIPES[x]["in"] as Dictionary).has("foundry_waste"))
	return ways[0] if not ways.is_empty() else super(id) if id != "foundry_sand" else "foundry_sand"


func make(id: String, n: int) -> bool:
	if id == "filled_bucket":
		await tidy(8)
		var all: int = n + int(kept.get(id, 0))
		await fill_bucket(all)
		return have(id) >= all or check("make.filled_bucket", false, "%d of %d, %s" % [have(id), all, said()])
	await tidy(8)
	return await super(id, n)


## With something in the hand a click on a crate would build or pour instead of opening it.
func stock(cell: Vector2i, id: String, n: int) -> int:
	hand("")
	return super(cell, id, n)


func is_big(kind: String) -> bool:
	return (EraTwo.MACHINES.has(kind) or (EraThree.owns(kind) or EraFour.owns(kind))) and BuildingDB.is_station(kind)


## Owned Era II machines are as good as a station of the hand line.
func own(kind: String) -> void:
	await tidy()
	if await make(kind, 1):
		yard[kind] = at(FIRE_AT.x, FIRE_AT.y) if BuildingDB.INFO[kind].has("fire") else at(SHAFT_AT.x, SHAFT_AT.y)
		check("own.%s" % kind, true, "stage %s" % Quests.tier(s))


func mount(kind: String) -> Vector2i:
	var cell: Vector2i = yard[kind]
	if s.buildings.has(cell):
		if s.buildings[cell]["kind"] == kind:
			return cell
		await go(w.build.model_position(cell))
		hand("")
		remove(cell)
		if s.buildings.has(cell):
			check("take_down.%s" % s.buildings[cell]["kind"], false, said())
	await tidy(8)
	await make(kind, 1)
	await go(w.build.model_position(cell))
	place(kind, cell, 0 if BuildingDB.INFO[kind].has("fire") else 1)
	if BuildingDB.INFO[kind].has("fit") and s.buildings.has(cell):
		await make(BuildingDB.INFO[kind]["fit"], 1)
		await go(w.build.model_position(cell))
		give(cell, BuildingDB.INFO[kind]["fit"])
	return cell


## Water and coal for the engine's boiler.
func steam_up() -> void:
	var b: Dictionary = s.buildings[boil]
	if float(b.get("water", 0.0)) < 6.0 * PlantSim.size_of(b):
		await pour(boil, 1 if not big else 4)
	if Logistics.fuel_count(b) < 3:
		await gather("coal", 10 + int(kept.get("coal", 0)))
		await go(w.build.model_position(boil))
		give(boil, "coal")


func process(way: String, runs: int) -> void:
	print("ERA2 . %s x%d at %d s, cast iron %d kept %s, steel %d, bag %d" % [way, runs, int(machine_seconds), have("cast_iron"), kept.get("cast_iron", 0), have("steel_ingot"), s.inventory.to_dict().size()])
	var r: Dictionary = RecipeDB.RECIPES[way]
	var cell: Vector2i = Vector2i.MAX
	for part: String in r["in"]: # not burnt, and not into a crate, while the machine is made ready
		kept[part] = int(kept.get(part, 0)) + int(r["in"][part]) * runs
	if is_big(r["at"]):
		cell = await _ready_for(way, runs)
	else:
		await super(way, runs)
	for part: String in r["in"]:
		kept[part] = int(kept[part]) - int(r["in"][part]) * runs
	if not s.buildings.has(cell):
		return
	var fire: bool = r.has("heat")
	await go(w.build.model_position(cell))
	hand("")
	recipe(cell, way)
	var e: Dictionary = s.crusher_entry(cell)
	use(cell, runs)
	var t: float = 0.0
	while Processing.can_work(e) and t < 1500.0:
		await machines(10.0)
		t += 10.0
		if not fire and int(t) % 100 == 0:
			await steam_up()
			await go(w.build.model_position(cell))
			hand("")
	if Processing.can_work(e):
		print("ERA2 stuck on %s: %s, boiler %s %s" % [way, say(cell), say(boil), _line_state()])
	if (e["out"] as Dictionary).is_empty():
		print("ERA2 nothing made of %s: %s, in %s, water %.1f, bag %s" % [way, say(cell), e["in"], float(s.buildings[cell].get("water", 0.0)), s.inventory.to_dict()])
	for _i in 3: # a click on an empty tray would feed the next run
		if not (e["out"] as Dictionary).is_empty():
			use(cell)


## The machine on its place, with fuel or steam and water for that many runs.
func _ready_for(way: String, runs: int) -> Vector2i:
	var r: Dictionary = RecipeDB.RECIPES[way]
	var cell: Vector2i = await mount(r["at"])
	if not s.buildings.has(cell):
		return cell
	if r.has("heat"):
		var fuel: String = BuildingDB.INFO[r["at"]].get("burns", ["coal"])[0]
		var need: int = mini(ceili(float(r["heat"]) * runs / float(BuildingDB.FUELS[fuel]) * 1.6) + 2, BuildingDB.FUEL_MAX)
		var clicks: int = ceili((need - Logistics.fuel_count(s.buildings[cell])) / float(PlantUse.HANDFUL))
		if clicks > 0:
			if fuel == "coal":
				await gather("coal", clicks * PlantUse.HANDFUL + int(kept.get("coal", 0)))
			else:
				await make(fuel, clicks * PlantUse.HANDFUL)
				cell = await mount(r["at"]) # baking coke took its place
			await go(w.build.model_position(cell))
			give(cell, fuel, clicks)
	else:
		await steam_up()
	if r.has("litres"):
		var was: float = -1.0
		while float(s.buildings[cell].get("water", 0.0)) < float(r["litres"]) * runs and float(s.buildings[cell].get("water", 0.0)) > was \
				and PlantSim.capacity(s.buildings[cell], "water") - float(s.buildings[cell].get("water", 0.0)) > 9.0:
			was = float(s.buildings[cell].get("water", 0.0))
			await pour(cell, 1)
	return cell


func _hold(id: String, n: int, held: Dictionary) -> void:
	await make(id, n)
	kept[id] = int(kept.get(id, 0)) + n
	held[id] = n


## Casts a slab, wall or column between two cells of the site, or one that a plan has marked there.
func cast(kind: String, ax: int, az: int, bx: int, bz: int, marked: bool = false) -> void:
	await tidy()
	var a: Vector2i = at(ax, az)
	var b: Vector2i = at(bx, bz)
	var held: Dictionary = {} # stays in the bag until the slab stands
	for tool: String in ["measuring_tape", "carpenter_hammer", "crowbar", "construction_bucket", Concrete.finisher(kind)]:
		await _hold(tool, 1, held)
	var piece: bool = BuildingDB.STRUCTURES[kind]["cast"]["over"] == "piece"
	var cells: Array = []
	for z in range(az, bz + 1):
		for x in range(ax, bx + 1):
			cells.append(at(x, z))
	var need: Dictionary = Concrete.needs(kind, cells, 0)
	for id: String in need: # everything lies ready before the ground is marked
		await _hold(id, int(need[id]), held)
	for c: Vector2i in cells:
		if s.buildings.has(c):
			remove(c)
	await go(w.build.model_position(a))
	hand("measuring_tape")
	w.interaction.site.kind = kind
	for c: Vector2i in [] if marked else [a] if piece else [a, b]:
		aim(c)
		w.interaction.primary_press()
	hand("")
	if s.sites.is_empty():
		check("cast.%s_marked" % kind, false, w.interaction.prompt + " | " + said())
		return
	var t: Dictionary = s.sites[s.sites.keys()[-1]]
	var before: int = s.structures.size()
	for id: String in ["carpenter_hammer", "rebar_cage", "wet_concrete", Concrete.finisher(kind)]:
		if not need.has(id) and id in ["rebar_cage", "wet_concrete"]:
			continue
		for _i in 200:
			var was: String = "%s %s %s" % [Concrete.state(t), t["bars"], t["poured"]]
			hand(id)
			aim(a)
			w.interaction.primary_press()
			if was == "%s %s %s" % [Concrete.state(t), t["bars"], t["poured"]] or (id != "wet_concrete" and id != "rebar_cage") or have(id) == 0:
				break
	check("cast.%s_cures" % kind, Concrete.state(t) == "curing", "%s, %.0f s" % [Concrete.state(t), t["left"]])
	var secs: float = t["left"]
	hand("")
	await machines(5.0)
	Concrete.tick(s, secs + 1.0)
	hand("crowbar")
	aim(a)
	w.interaction.primary_press()
	hand("")
	for id: String in held:
		kept[id] = int(kept[id]) - int(held[id])
	check("cast.%s_stands" % kind, s.structures.size() == before + (t["cells"] as Array).size() and have("formwork_panel") >= int(need.get("formwork_panel", 0)),
		"%d cells in %.0f s, formwork back: %d panels" % [(t["cells"] as Array).size(), secs, have("formwork_panel")])


## Every goal of the stage is reached, and the next one opens.
func stage_done(n: int) -> void:
	await machines(1.0)
	check("stage.%d_done" % n, Quests.tier(s) == n + 1, HudText.quest_text(s, w.sim))


func say(cell: Vector2i) -> String:
	return super(cell) if s.buildings.has(cell) else "nothing there"


func _line_state() -> String:
	return ""
