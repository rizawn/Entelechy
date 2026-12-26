extends "res://tests/era2_check.gd"
## The first automatic factories in survival, from the world of era2_check.gd after its stage "Mining and transport":
## ore out of the ground, over a belt, into furnaces and out as metal with steam alone, then the ground of a new site
## levelled and concrete poured by machine. Nothing is given; ore, metal and concrete are not carried by hand.
##   godot --path <game> -s res://tests/factory_check.gd -- <dir> [first phase, 1 to 4] [last phase]

## Cells of the works beside the drill, which stands on 0,0 and digs towards +X.
const LINE: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0), Vector2i(2, -1), Vector2i(3, -1), Vector2i(4, -1), Vector2i(5, -1), Vector2i(3, 1), Vector2i(3, 2)]


func _from() -> String:
	return "user://era2_phases/7.json"


func _era() -> String:
	return "factory"


func _phase_1() -> void:
	await stock_up()
	await _metal("iron_ore", "refined_iron")


func _phase_2() -> void:
	await _metal("copper_ore", "refined_copper")


## One drill, one belt and one furnace; then the place that is too narrow is found and made wider.
func _metal(vein: String, metal: String) -> void:
	for kind: String in ["steam_drill", "boiler", "steam_engine", "stone_furnace", "splitter"]:
		await make(kind, 1)
	if not await find_field(vein, "steam_drill", LINE):
		return
	var drill: Vector2i = await set_up("steam_drill", 0, 0)
	var head: Vector2i = await set_up("boiler", -1, 0)
	for x in [1, 2, 3]:
		await set_up("conveyor", x, 0)
	await set_up("junction", 2, -1)
	await set_up("steam_engine", 3, -1, 2)
	var fire: Vector2i = await set_up("boiler", 5, -1, 2)
	var ends: Array[Vector2i] = [await _furnace(4, 0, 0, metal)]
	for b: Vector2i in [head, fire]:
		await fire_up(b, 2, 20)
	var by_hand_: int = have(metal)
	await machines(120.0)
	var one: float = await _rate(ends, metal)
	check("%s.comes_by_itself" % metal, one > 1.0, "%.1f a minute out of one furnace; %s, %s" % [one, say(drill), say(field(3, 0))])
	var full: float = await until(1500.0, func() -> bool: return say(drill).begins_with("OUTPUT BLOCKED"))
	check("%s.the_furnace_is_too_slow" % metal, full < 1500.0, "after %.0f s more the drill says: %s" % [full, say(drill)])
	hand("")
	remove(field(3, 0))
	await set_up("splitter", 3, 0)
	ends.append(await _furnace(3, 1, 1, metal))
	await fire_up(head, 1, 10)
	await fire_up(fire, 1, 10)
	await machines(120.0)
	var two: float = await _rate(ends, metal)
	check("%s.a_second_furnace_doubles_it" % metal, two > one * 1.7, "%.1f a minute, it was %.1f" % [two, one])
	check("%s.no_piece_through_the_bag" % metal, have(metal) == by_hand_, "%d in the bag before and after, %d in the crates" % [have(metal), _stored(ends, metal)])
	await view(field(2, 0), 9.0, 30, 35, "factory_" + metal)
	print("FACTORY %s at %s: %s; %s" % [metal, site, w.build.where.ore_text(site), ends.map(func(c: Vector2i) -> Dictionary: return Logistics.crate_items(s.buildings[c]))])


## A slope becomes a level place by charges, and a floor on it is poured by machine: mixer, hopper, formwork.
func _phase_3() -> void:
	const SIDE: int = 8
	await make("blasting_charge", 4)
	await make("spirit_level", 1)
	var pad: Variant = await _slope(SIDE)
	if not check("ground.a_slope", pad != null, pad):
		return
	var cells: Array = []
	for z in SIDE:
		for x in SIDE:
			cells.append((pad as Vector2i) + Vector2i(x, z))
	var heights: Array = cells.map(func(c: Vector2i) -> float: return w.gen.cell_height(c))
	var low: Vector2i = cells[heights.find(heights.min())]
	var y: float = heights.min()
	var hi: Vector2i = (pad as Vector2i) + Vector2i.ONE * (SIDE - 1)
	var plan: Dictionary = Earthworks.survey(w.build, pad, hi, y, Earthworks.CHARGE_DEEP)
	await make("blasting_charge", LevelUse.charges(plan))
	await go(w.build.model_position((pad as Vector2i) + Vector2i(4, 4)))
	await view((pad as Vector2i) + Vector2i(4, 4), 20.0, 30, 35, "ground_before")
	hand("spirit_level")
	press(low)
	var had: int = have("blasting_charge")
	hand("blasting_charge")
	for c: Vector2i in [pad, hi]:
		press(c)
	hand("")
	var high: float = cells.map(func(c: Vector2i) -> float: return w.gen.cell_height(c)).max()
	check("ground.level", high - y < 0.02, "%.2f m between highest and lowest before, %.2f m after; %d charges, %.0f m3; %s" % [heights.max() - y, high - y, had - have("blasting_charge"), plan["volume"], said()])
	await view((pad as Vector2i) + Vector2i(4, 4), 20.0, 30, 35, "ground_after")
	# boiler, engine, mixer, hopper; the formwork beside the hopper
	turn_ = 0
	site = pad
	await _pour()


## A click that does not come too soon after the last one.
func press(c: Vector2i) -> void:
	w.interaction._gather_cd = 0.0
	aim(c)
	w.interaction.primary_press()


## The place nearest to here that is uneven by one to three metres, dry and empty.
func _slope(side: int) -> Variant:
	var here: Vector2i = BuildManager.cell_of(w.rig.fp_pos)
	for ring in 60:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				var a: Vector2i = here + Vector2i(x, z) * 4
				if maxi(absi(x), absi(z)) != ring:
					continue
				var hs: Array = []
				for k in 25:
					hs.append(w.gen.height(a.x + side * (k % 5) / 4.0, a.y + side * (k / 5) / 4.0))
				if hs.min() < w.gen.water_level() + 1.0 or hs.max() - hs.min() < 1.0 or hs.max() - hs.min() > 3.0:
					continue
				await go(Vector3(a.x + side * 0.5, 0, a.y + side * 0.5))
				var hi: Vector2i = a + Vector2i.ONE * (side - 1)
				var plan: Dictionary = Earthworks.survey(w.build, a, hi, hs.min(), Earthworks.CHARGE_DEEP)
				if int(plan["kept"]) + int(plan["wet"]) + int(plan["deep"]) == 0 and float(plan["volume"]) < 100.0:
					return a
	return null


func _pour() -> void:
	const FLOOR: Array[Vector2i] = [Vector2i(5, 0), Vector2i(7, 2)]
	var works: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1)]
	var floor_: Array = []
	for z in 3:
		for x in 3:
			floor_.append(FLOOR[0] + Vector2i(x, z))
	check("ground.the_hoe_does_the_rest", await _even([Vector2i.ZERO] + works + floor_), "%s" % said())
	var held: Dictionary = {}
	for tool: String in ["measuring_tape", "carpenter_hammer", "crowbar", Concrete.finisher("concrete_foundation")]:
		await _hold(tool, 1, held)
	var need: Dictionary = Concrete.needs("concrete_foundation", floor_.map(func(c: Vector2i) -> Vector2i: return field(c.x, c.y)), 0)
	for id: String in need:
		if id != "wet_concrete":
			await _hold(id, int(need[id]), held)
	var wet: int = need["wet_concrete"]
	var runs: int = ceili(wet / 6.0)
	for x: Array in [["cement", runs], ["sand", runs * 2], ["gravel", runs * 3]]:
		await _hold(x[0], x[1], held)
	var fire: Vector2i = await set_up("boiler", 0, 1)
	await set_up("steam_engine", 2, 1)
	var mixer: Vector2i = await set_up("concrete_mixer", 3, 1)
	var hopper: Vector2i = await set_up("concrete_hopper", 4, 1)
	for id: String in ["cement", "sand", "gravel"]: # some of it may have gone into the machines
		await make(id, 0)
	recipe(mixer, "wet_concrete")
	while float(s.buildings[mixer].get("water", 0.0)) < runs * 10.0:
		var was: float = float(s.buildings[mixer].get("water", 0.0))
		await pour(mixer, 1)
		if float(s.buildings[mixer].get("water", 0.0)) <= was:
			break
	await go(w.build.model_position(hopper))
	hand("measuring_tape")
	w.interaction.site.kind = "concrete_foundation"
	for c: Vector2i in FLOOR:
		aim(field(c.x, c.y))
		w.interaction.primary_press()
	if not check("pour.marked", not s.sites.is_empty(), said()):
		return
	var t: Dictionary = s.sites[s.sites.keys()[-1]]
	hand("carpenter_hammer")
	aim(field(5, 0))
	w.interaction.primary_press()
	hand("")
	var by_hand_: int = have("wet_concrete")
	for id: String in ["cement", "sand", "gravel"]: # a hand full at a time
		for _i in 20:
			if have(id) > int(kept.get(id, 0)) - int(held[id]) and int(s.crusher_entry(mixer)["in"].get(id, 0)) < runs * int(RecipeDB.RECIPES["wet_concrete"]["in"][id]):
				give(mixer, id)
	print("FACTORY mixer has %s, %.0f l; %s" % [s.crusher_entry(mixer)["in"], float(s.buildings[mixer].get("water", 0.0)), say(mixer)])
	await fire_up(fire, 2, 15)
	var took: float = await until(900.0, func() -> bool: return int(t["poured"]) >= wet)
	check("pour.by_machine", int(t["poured"]) >= wet and have("wet_concrete") == by_hand_, "%d of %d in the formwork after %.0f s, none by hand; mixer %s, hopper %s" % [t["poured"], wet, took, say(mixer), say(hopper)])
	await view(field(4, 1), 9.0, 30, 35, "pour_by_machine")
	hand(Concrete.finisher("concrete_foundation"))
	aim(field(5, 0))
	w.interaction.primary_press()
	var cures: float = t["left"]
	check("pour.cures", Concrete.state(t) == "curing", "%s, %.0f s" % [Concrete.state(t), cures])
	hand("")
	await machines(5.0)
	Concrete.tick(s, cures + 1.0)
	hand("crowbar")
	aim(field(5, 0))
	w.interaction.primary_press()
	hand("")
	for id: String in held:
		kept[id] = int(kept[id]) - int(held[id])
	var stands: int = floor_.filter(func(c: Vector2i) -> bool: return s.structures.has(Vector3i(field(c.x, c.y).x, field(c.x, c.y).y, 0))).size()
	check("pour.a_floor_stands", stands == 9, "%d of 9 cells" % stands)
	var tank: Vector2i = await set_up("industrial_tank", 6, 1)
	check("pour.carries_a_machine", String(s.buildings.get(tank, {}).get("kind", "")) == "industrial_tank", said())
	await view(field(5, 1), 9.0, 30, 35, "floor_with_a_machine")


## The steam excavator takes a slope down to its own foot and stops; the earth goes into a store before it.
func _phase_4() -> void:
	for kind: String in ["steam_excavator", "boiler", "steel_crate"]:
		await make(kind, 1)
	var here: Vector2i = BuildManager.cell_of(w.rig.fp_pos)
	var found: Array = []
	for ring in 160:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				if maxi(absi(x), absi(z)) == ring and found.is_empty():
					var c: Vector2i = here + Vector2i(x, z) * 3
					for rot in 4:
						var back: Vector2i = -BuildingDB.dir_of(rot)
						var up: float = w.gen.cell_height(c + back * 7) - w.gen.cell_height(c)
						if up > 1.0 and up < 3.0 and w.gen.cell_height(c) > w.gen.water_level() + 1.0 and found.is_empty():
							var side: Vector2i = BuildingDB.dir_of(rot + 1)
							var all: Array = [c, c + back, c + side, c + BuildingDB.dir_of(rot)]
							if all.any(func(q: Vector2i) -> bool: return w.gen.cell_relief(q) > BuildParts.MAX_RELIEF or w.gen.cell_height(q) != w.gen.cell_height(c)):
								continue
							await go(w.build.model_position(c))
							if w.build.where.machine("steam_excavator", c, rot, true)["ok"] and [c + side, c + BuildingDB.dir_of(rot)].all(func(q: Vector2i) -> bool: return w.build.where.machine("boiler", q, 0, true)["ok"]):
								found = [c, rot, side]
	if not check("dig.a_place", not found.is_empty()):
		return
	turn_ = 0
	site = found[0]
	var it: Vector2i = await set_up("steam_excavator", 0, 0, found[1])
	var fire: Vector2i = await set_up("boiler", found[2].x, found[2].y, int(found[1]) + 3) # its front to the excavator
	var ahead: Vector2i = BuildingDB.dir_of(found[1])
	var store: Vector2i = await set_up("steel_crate", ahead.x, ahead.y)
	w.sim.refresh()
	var todo: float = w.sim.ground_of(it)["volume"]
	await view(it, 18.0, 30, 35, "dig_before")
	await fire_up(fire, 2, 20)
	var took: float = await until(1800.0, func() -> bool: return bool(s.crusher_entry(it).get("spent", false)))
	check("dig.level", todo > 3.0 and w.sim.ground_of(it)["cut"].is_empty(), "%.0f m3 in %.0f s: %s; %d soil in the crate" % [todo, took, say(it), int(Logistics.crate_items(s.buildings[store]).get("soil", 0))])
	check("dig.earth_goes_on", int(Logistics.crate_items(s.buildings[store]).get("soil", 0)) > 0, say(store))
	await view(it, 18.0, 30, 35, "dig_after")


## A furnace with its crucible, a hand full of coal and a crate in front of it. Returns the crate.
func _furnace(x: int, z: int, rot: int, metal: String) -> Vector2i:
	var c: Vector2i = await set_up("stone_furnace", x, z, rot)
	await make("crucible", 1)
	await gather("coal", 15)
	await go(w.build.model_position(c))
	give(c, "crucible")
	give(c, "coal", 3)
	recipe(c, metal)
	var ahead: Vector2i = Vector2i(x, z) + BuildingDB.dir_of(rot)
	return await set_up("crate", ahead.x, ahead.y)


func _stored(ends: Array[Vector2i], metal: String) -> int:
	return ends.reduce(func(n: int, c: Vector2i) -> int: return n + int(Logistics.crate_items(s.buildings[c]).get(metal, 0)), 0)


## Pieces a minute over five minutes in which nobody touches anything.
func _rate(ends: Array[Vector2i], metal: String) -> float:
	var was: int = _stored(ends, metal)
	await machines(300.0)
	return (_stored(ends, metal) - was) / 5.0
