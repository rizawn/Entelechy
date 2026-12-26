extends "res://tests/era2_kit.gd"
## Era II in survival, from the world bridge_check.gd left behind. Same rules: every piece is dug,
## processed, cast and crafted; the player is moved instead of walked, machine time runs fast.
##   godot --path <game> -s res://tests/era2_check.gd -- <dir> [first phase, 1 to 9] [last phase]
## Each phase leaves a save. 9 is a new process that only loads.

## Where this play begins, and the name its own saves go under. era3_check.gd goes on from here.
func _from() -> String:
	return "user://bridge_phases/G.json"


func _era() -> String:
	return "era2"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	_start()
	var first: int = int(args[1]) if args.size() > 1 else 1
	var last: int = int(args[2]) if args.size() > 2 else first
	app.save_path = "user://%s/world.json" % _era()
	for dir: String in ["user://" + _era(), "user://%s_phases" % _era()]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for end: String in [".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(app.save_path + end))
	DirAccess.copy_absolute(ProjectSettings.globalize_path("user://%s_phases/ready.json" % _era() if args.size() > 1 and args[1].ends_with("a") else _from() if first == 1 else _file(first - 1)), ProjectSettings.globalize_path(app.save_path))
	app.show_menu()
	await process_frame
	if not check("load.%d" % first, app.continue_game()):
		quit(1)
		return
	await _ready_world()
	w.sim.set_physics_process(false)
	for kind: String in ItemDB.RESOURCES:
		if Deposits.is_patch(kind):
			raw.append(ItemDB.RESOURCES[kind]["item"])
	raw.append("latex")
	locate()
	home = _mark("Steam works")
	site = _mark("Foundry works")
	if site != Vector2i.ZERO:
		_find_own()
	for i in range(first, last + 1):
		var t0: int = Time.get_ticks_msec()
		await call("_phase_%d" % i)
		if failed > 0:
			break
		if i < 9:
			app.save_game()
			DirAccess.copy_absolute(ProjectSettings.globalize_path(app.save_path), ProjectSettings.globalize_path(_file(i)))
			set("_asked", 0)
		print("ERA phase %d took %.0f s" % [i, (Time.get_ticks_msec() - t0) / 1000.0])
	check("log.no_errors", AppLog.error_count() == 0, AppLog.error_count())
	print("CAREER RESULT %d passed, %d failed; %d gathering hits, %.0f s of machine time" % [passed, failed, hits, machine_seconds])
	if failed > 0:
		print("BAG ", s.inventory.to_dict())
		await shot("failed")
	app.quit_to_menu()
	quit(1 if failed > 0 else 0)


func _file(phase: int) -> String:
	return "user://%s_phases/%d.json" % [_era(), phase]


func _mark(name_: String) -> Vector2i:
	for m: Dictionary in s.markers:
		if m["name"] == name_:
			return Vector2i(floori(m["x"]), floori(m["z"]))
	return Vector2i.ZERO


## After loading: which Era II machines are in the bag, in the crates or on their place.
func _find_own() -> void:
	boil = at(0, 4)
	var all: Dictionary = s.inventory.to_dict()
	for c: Vector2i in s.buildings:
		if BuildingDB.is_crate(s.buildings[c]["kind"]):
			all.merge(Logistics.crate_items(s.buildings[c]))
		elif c in [at(SHAFT_AT.x, SHAFT_AT.y), at(FIRE_AT.x, FIRE_AT.y)]:
			all[s.buildings[c]["kind"]] = 1
	for id: String in all:
		if BuildingDB.is_kind(id) and is_big(id) and not BuildingDB.digs(id) and not (EraThree.owns(id) or EraFour.owns(id)): # a machine with a motor of its own turns on a cable, not on the shaft place
			yard[id] = at(FIRE_AT.x, FIRE_AT.y) if BuildingDB.INFO[id].has("fire") else at(SHAFT_AT.x, SHAFT_AT.y)


# ------------------------------------------------------------------ 1: ground and cement

func _phase_1() -> void:
	var n: int = Quests.tier(s)
	check("era15.done", n == 14, HudText.quest_text(s, w.sim))
	await find_site(16, 14)
	home = home if home != Vector2i.ZERO else site
	(app.map as WorldMap).add_marker(Vector2(site.x + 0.5, site.y + 0.5))
	s.markers[-1]["name"] = "Foundry works"
	await make("wooden_shovel", 1)
	await make("iron_shovel", 1)
	await gather("limestone", 24)
	await make("iron_hoe", 1)
	# uneven ground beside the site is levelled with the hoe
	for ring in 60:
		var c: Vector2i = site + Vector2i(-6 - ring, 5)
		if w.gen.cell_relief(c) > 0.3 and w.gen.cell_height(c) > WorldGen.WATER_Y + 1.0:
			await go(w.build.model_position(c))
			hand("iron_hoe")
			for _i in 30:
				w.interaction._gather_cd = 0.0
				aim(c)
				w.interaction.primary_press()
			check("hoe.levels", w.gen.cell_relief(c) < 0.05, "%.2f m uneven after, %s" % [w.gen.cell_relief(c), said()])
			if int(s.stats.get("levelled", 0)) >= 9:
				break
	boil = await build("boiler", 0, 4)
	await build("steam_pipe", 1, 4)
	await build("steam_engine", 3, 4)
	await build("junction", 4, 4)
	await own("industrial_kiln")
	await own("ball_mill")
	await make("clinker", 6)
	await make("cement", 6)
	await view(at(4, 5), 9.0, 30, 32, "1_first_cement")
	await stage_done(n)


## Large crates beside the old ones, in the row that tidy() uses.
func _more_crates(n: int) -> void:
	for x in range(-20, 40):
		var c: Vector2i = Vector2i(home.x + x, home.y + 18)
		if n > 0 and w.build.where.machine("crate_large", c, 0, true)["ok"]:
			await make("crate_large", 1)
			await go(w.build.model_position(c))
			place("crate_large", c, 0)
			n -= 1
	print("ERA2 crates: %s" % [stores().map(func(c: Vector2i) -> String: return "%s %d" % [s.buildings[c]["kind"], Logistics.crate_total(s.buildings[c])])])


# ------------------------------------------------------------------ 2: concrete

func _phase_2() -> void:
	var n: int = Quests.tier(s)
	await _more_crates(4)
	await cast("concrete_foundation", 12, 5, 13, 6)
	await view(at(12, 5), 7.0, 30, 35, "2_first_slab")
	await own("concrete_mixer")
	await make("wet_concrete", 24)
	await cast("heavy_foundation", 3, 5, 4, 6)
	await cast("heavy_foundation", 8, 6, 9, 7)
	await view(at(4, 5), 9.0, 30, 35, "2_heavy_pads")
	await stage_done(n)


# ------------------------------------------------------------------ 3: iron and steel

func _phase_3() -> void:
	var n: int = Quests.tier(s)
	await make("coke", 6)
	for k: String in ["ore_washer", "blast_furnace"]:
		await own(k)
	await make("cast_iron", 12)
	for k: String in ["ore_crusher", "steel_furnace"]:
		await own(k)
	await make("steel_ingot", 9)
	await own("rolling_mill")
	await make("steel_plate", 6)
	await own("foundry")
	await view(at(9, 6), 8.0, 30, 30, "3_foundry")
	await stage_done(n)


## Whole batches ahead of the many small ones: fewer changes of machine.
func stock_up() -> void:
	await make("coke", 45)
	await make("iron_concentrate", 60)
	await make("cast_iron", 60)
	await make("steel_ingot", 45)


# ------------------------------------------------------------------ 4: heat under control

func _phase_4() -> void:
	var n: int = Quests.tier(s)
	await stock_up()
	for k: String in ["wire_mill", "pipe_former", "industrial_furnace"]:
		await own(k)
	await cast("heavy_foundation", 0, 0, 1, 1)
	var b: Vector2i = await build("industrial_boiler", 1, 0)
	await build("steam_main", 2, 0)
	await cast("concrete_foundation", 12, 0, 13, 1)
	var tank: Vector2i = await build("industrial_tank", 13, 0)
	await pour(tank, 52)
	check("tank.holds", float(s.buildings[tank]["water"]) >= 500.0, "%.0f l" % s.buildings[tank]["water"])
	await cast("concrete_foundation", 2, 1, 2, 1)
	var acc: Vector2i = await build("steam_accumulator", 2, 1)
	remove(at(2, 0))
	await build("steam_main_junction", 2, 0)
	await pour(b, 8)
	await gather("coal", 20)
	await go(w.build.model_position(b))
	give(b, "coal")
	var took: float = await until(900.0, func() -> bool: return float(s.buildings[acc].get("steam", 0.0)) > 310000.0)
	check("accumulator.fills", float(s.buildings[acc].get("steam", 0.0)) > 300000.0, "%.0f kJ after %.0f s, boiler %s" % [float(s.buildings[acc].get("steam", 0.0)) / 1000.0, took, say(b)])
	await view(b, 9.0, 40, 28, "4_boiler")
	await stage_done(n)


# ------------------------------------------------------------------ 5: industrial power

func _phase_5() -> void:
	var n: int = Quests.tier(s)
	await stock_up()
	for k: String in ["precision_lathe", "milling_machine", "winding_machine"]:
		await own(k)
	await cast("heavy_foundation", 3, 0, 5, 0)
	var engine: Vector2i = await build("industrial_engine", 5, 0)
	var cond: Vector2i = await build("condenser", 4, 1)
	await build("radiator", 4, 2)
	await cast("concrete_foundation", 6, 0, 7, 0)
	var dyn: Vector2i = await build("industrial_dynamo", 6, 0)
	var panel: Vector2i = await build("distribution_panel", 8, 2)
	await link(dyn, panel, "reinforced_cable")
	var motors: Array[Vector2i] = []
	for i in 2:
		motors.append(await build("industrial_motor", 11, 3 + i * 6))
		await link(panel if i == 0 else motors[0], motors[i], "reinforced_cable")
		for x in 3:
			await build("load", 12 + x, 3 + i * 6)
	await pour(at(1, 0), 8)
	await gather("coal", 20)
	await go(w.build.model_position(at(1, 0)))
	give(at(1, 0), "coal")
	var most: Array = [0.0]
	await until(900.0, func() -> bool:
		most[0] = maxf(most[0], float(w.sim.readings(engine)["source"]["own"]))
		return Quests.tier(s) > n)
	print("ERA2 engine up to %.0f W, dynamo %.0f rpm, panel %s, condenser %.2f l" % [most[0], absf(w.sim.rpm_of(dyn)), w.sim.plant.current.island(panel), float(s.ledger.get("condensed", 0.0))])
	check("condenser.works", float(s.buildings[cond].get("water", 0.0)) > 0.0, say(cond))
	await view(engine, 9.0, 40, 28, "5_power")
	await stage_done(n)


# ------------------------------------------------------------------ 6: precision manufacturing

func _phase_6() -> void:
	var n: int = Quests.tier(s)
	await stock_up()
	for k: String in ["drill_press", "fastener_machine"]:
		await own(k)
	await make("precision_gear", 8)
	await make("steel_bolt", 40)
	await own("industrial_assembler")
	for id: String in ["steel_shaft", "rebar_cage"]:
		yard["workbench_off"] = Vector2i.ZERO
		await make(id, have(id) + 12)
	for k: String in ["industrial_press", "industrial_saw"]:
		await own(k)
	print("ERA2 assembler runs: %d" % int(s.stats.get("worked:industrial_assembler", 0)))
	for _i in 6:
		if int(s.stats.get("worked:industrial_assembler", 0)) >= 20:
			break
		await make("formwork_panel", have("formwork_panel") + 15)
	await stage_done(n)


# ------------------------------------------------------------------ 7: mining and transport

## Cells of the limestone works apart from the quarry machine, which stands on 0,0 and -1,0.
const QUARRY: Array[Vector2i] = [Vector2i(-7, 0), Vector2i(-6, 0), Vector2i(-5, 0), Vector2i(-4, 0), Vector2i(-3, 0), Vector2i(-2, 0), Vector2i(-2, -1), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
	Vector2i(2, -1), Vector2i(3, -1), Vector2i(4, -1), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(3, 1), Vector2i(4, 1), Vector2i(4, 2), Vector2i(4, 4), Vector2i(4, 5), Vector2i(3, 4)]
var turn_: int = 0 # quarter turns of the field works


## A cell of the field works, given as if they faced +X.
func field(x: int, z: int) -> Vector2i:
	for _i in turn_:
		var old: int = x
		x = -z
		z = old
	return site + Vector2i(x, z)


## Puts the site beside a patch where the drill reaches it and each of these cells of the works has room.
func find_field(vein: String, drill: String, cells: Array[Vector2i]) -> bool:
	var here: Vector2i = WorldGen.chunk_of(w.rig.fp_pos)
	for ring in 40:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				var c: Vector2i = here + Vector2i(x, z)
				if maxi(absi(x), absi(z)) != ring or not (Deposits.kind_of(w.gen, c) == vein or Deposits.kind_2_of(w.gen, c) == vein):
					continue
				for r: Dictionary in w.gen.chunk_resources(c):
					if r["kind"] != vein or int(s.depleted.get(r["id"], 90)) < 80:
						continue
					for k in 100:
						turn_ = k % 4
						site = Vector2i(floori(r["pos"].x) + (k / 4) % 5 - 2, floori(r["pos"].z) + k / 20 - 2)
						if ([Vector2i.ZERO] + cells).any(func(f: Vector2i) -> bool: return w.gen.cell_relief(field(f.x, f.y)) > BuildParts.MAX_RELIEF):
							continue
						await go(r["pos"])
						if not _clear(cells) or not await _even([Vector2i.ZERO] + cells):
							continue
						if w.build.where.vein_id(site, [vein]) != "" and w.build.where.machine(drill, site, turn_, true)["ok"] \
								and cells.all(func(f: Vector2i) -> bool: return w.build.where.machine("load", field(f.x, f.y), 0, true)["ok"]):
							return true
	return check("field.%s" % vein, false, "no spot with room")


## Fells the trees and breaks the rocks in the way of the works. False when a piece of a patch is in the way.
func _clear(cells: Array[Vector2i]) -> bool:
	var ways: Array = []
	for id: String in w.chunks.chunks.values().reduce(func(all: Array, ch: Chunk) -> Array: return all + ch.resources.keys(), []):
		var r: Dictionary = w.chunks.get_resource(id)
		var reach: float = float(ItemDB.RESOURCES[r["kind"]]["block_radius"]) * float(r["scale"]) + 0.5
		if cells.any(func(f: Vector2i) -> bool: return Vector2(field(f.x, f.y).x + 0.5, field(f.x, f.y).y + 0.5).distance_to(Vector2(r["pos"].x, r["pos"].z)) < reach):
			if Deposits.is_patch(r["kind"]) and float(r["scale"]) < 0.8: # loose pieces on a field are in nobody's way
				continue
			if Deposits.is_patch(r["kind"]) or r["kind"] == "latex_tree":
				return false
			ways.append(id)
	for id: String in ways:
		while not w.chunks.get_resource(id).is_empty():
			w.interaction._gather_cd = 0.0
			w.interaction.hover = {"type": "resource", "id": id, "kind": w.chunks.get_resource(id)["kind"]}
			w.interaction.primary_press()
			hits += 1
	return true


## Sets the spirit level in the middle of the works and hoes every cell to it.
func _even(cells: Array) -> bool:
	var y: float = w.gen.cell_height(site)
	for f: Vector2i in cells:
		var c: Vector2i = field(f.x, f.y)
		if absf(w.gen.cell_height(c) - y) > GroundUse.FAR * 0.6 or y < w.gen.water_level() + 0.5:
			return false
	await make("spirit_level", 1)
	await make("iron_hoe", 1)
	for f: Vector2i in cells:
		var c: Vector2i = field(f.x, f.y)
		if f == cells[0]:
			await go(w.build.model_position(c))
			hand("spirit_level")
			w.interaction._gather_cd = 0.0
			aim(c)
			w.interaction.primary_press()
			hand("iron_hoe")
		if w.gen.cell_relief(c) < 0.005 and absf(w.gen.cell_height(c) - y) < 0.005:
			continue
		await go(w.build.model_position(c))
		w.interaction._gather_cd = 0.0
		aim(c)
		w.interaction.primary_press()
		if absf(w.gen.cell_height(c) - y) > 0.01:
			return false
	return true


func set_up(kind: String, x: int, z: int, rot: int = 0) -> Vector2i:
	await tidy()
	await make(kind, 1)
	var c: Vector2i = field(x, z)
	await go(w.build.model_position(c))
	place(kind, c, rot + turn_)
	return c


func fire_up(b: Vector2i, buckets: int, coal: int) -> void:
	for _i in buckets:
		if float(s.buildings[b].get("water", 0.0)) + 10.0 <= float(BuildingDB.INFO[s.buildings[b]["kind"]]["litres"]):
			await pour(b, 1)
	await gather("coal", coal)
	await go(w.build.model_position(b))
	give(b, "coal", ceili(coal / 5.0))


func _phase_7() -> void:
	var n: int = Quests.tier(s)
	var works: Vector2i = site
	await stock_up()
	await tidy(24)
	for k: String in ["quarry_machine", "steam_drill", "ore_crusher", "bulk_inserter"]:
		await make(k, 1)
	await make("fast_conveyor", 4)
	# Limestone: quarry, belt, crusher, crate, arm, crate. One engine turns all of it.
	if not await find_field("limestone", "quarry_machine", QUARRY):
		return
	var a: Vector2i = field(3, 0) - site
	var b: Vector2i = field(4, 1) - site
	await cast("concrete_foundation", mini(a.x, b.x), mini(a.y, b.y), maxi(a.x, b.x), maxi(a.y, b.y))
	var fire: Vector2i = await set_up("boiler", -7, 0)
	await set_up("steam_pipe", -6, 0)
	var engine: Vector2i = await set_up("steam_engine", -4, 0)
	await set_up("gears", -3, 0) # quarry and crusher ask for more torque than the engine has
	await set_up("junction", -2, 0)
	await set_up("junction", -2, -1)
	for x in range(-1, 3):
		await set_up("junction" if x == 1 else "shaft", x, -1) # the junction turns the belts beside it
	await set_up("junction", 3, -1)
	await set_up("junction", 4, -1)
	var quarry: Vector2i = await set_up("quarry_machine", 0, 0)
	for x in [1, 2]:
		await set_up("fast_conveyor", x, 0)
	var mill: Vector2i = await set_up("ore_crusher", 4, 0, 1)
	recipe(mill, "crush_limestone_fast")
	var first: Vector2i = await set_up("steel_crate", 4, 2)
	var arm: Vector2i = await set_up("bulk_inserter", 4, 4, 3)
	var second: Vector2i = await set_up("steel_crate", 4, 5)
	var small: Vector2i = await set_up("boiler", 3, 4)
	await fire_up(small, 2, 10)
	await fire_up(fire, 2, 20)
	await machines(240.0)
	await view(field(1, 1), 11.0, 30, 35, "7_quarry")
	print("ERA2 quarry %s, crusher %s, engine %.0f rpm, arm %s" % [say(quarry), say(mill), absf(w.sim.rpm_of(engine)), say(arm)])
	var t: float = 0.0
	while t < 9000.0 and int(s.stats.get("stored_auto", 0)) < 1000 and not say(quarry).contains("USED UP"):
		await fire_up(fire, 1, 10)
		await fire_up(small, 1, 5)
		await machines(300.0)
		t += 300.0
	var moved: int = Logistics.crate_total(s.buildings[second])
	print("ERA2 field works after %.0f s: %d in the first crate, %d in the second, quarry %s, mill %s, %d stored in all" % [t, Logistics.crate_total(s.buildings[first]), moved, say(quarry), say(mill), int(s.stats.get("stored_auto", 0))])
	check("line.mine_to_crate", moved > 300, moved)
	# Iron with steam alone.
	if not await find_field("iron_ore", "steam_drill", [Vector2i(-1, 0), Vector2i(1, 0)]):
		return
	var drill: Vector2i = await set_up("steam_drill", 0, 0)
	var b2: Vector2i = await set_up("boiler", -1, 0)
	var ore: Vector2i = await set_up("crate", 1, 0)
	await fire_up(b2, 2, 20)
	await until(1800.0, func() -> bool: return Logistics.crate_total(s.buildings[ore]) >= 125)
	check("drill.iron", Logistics.crate_total(s.buildings[ore]) >= 125, "%d ore, %s" % [Logistics.crate_total(s.buildings[ore]), say(drill)])
	await view(drill, 6.0, 30, 30, "7_steam_drill")
	site = works
	await stage_done(n)


# ------------------------------------------------------------------ 8: a hall, books, a plan

func _phase_8() -> void:
	var n: int = Quests.tier(s)
	var works: Vector2i = site
	await find_site(10, 8)
	await cast("reinforced_foundation", 0, 0, 3, 2)
	await make("steel_column", 4)
	await make("steel_roof", 12)
	await make("steel_wall", 4)
	await go(w.build.model_position(at(2, 1)))
	for c: Array in [[0, 0], [3, 0], [0, 2], [3, 2]]:
		place("steel_column", at(c[0], c[1]), 0)
	for x in 4:
		place("steel_wall", at(x, 0), 3)
	for z in 3:
		for x in 4:
			place("steel_roof", at(x, z), 0)
	check("hall.stands", s.structures.values().filter(func(p: Dictionary) -> bool: return p["kind"] == "steel_roof").size() == 12, said())
	# A small line under the roof, drawn on a sheet and built a second time.
	var fire: Vector2i = await build("boiler", 0, 1)
	await build("steam_pipe", 1, 1)
	var tool: Vector2i = await build("steam_assembler", 3, 1)
	check("hall.machines_inside", s.buildings.has(fire) and s.buildings.has(tool), said())
	await view(at(2, 1), 10.0, 30, 25, "8_hall")
	await stage_done(n)
	await tidy(24)
	await make("charcoal_mark", 1)
	await make("blueprint_sheet", 1)
	await go(w.build.model_position(at(2, 1)))
	hand("blueprint_sheet")
	for corner: Vector2i in [at(0, 0), at(3, 2)]:
		w.interaction.pick(w.build.model_position(corner) + Vector3(0, 6, 0), Vector3.DOWN)
		w.interaction.primary_press()
	hand("")
	var plans: PlanUse = w.interaction.plans
	if not check("plan.drawn", not plans.plans.is_empty(), said()):
		return
	var plan: Dictionary = plans.plans[-1]
	var cost: Dictionary = Blueprints.cost(plan)
	for id: String in cost.keys().filter(func(k: String) -> bool: return Concrete.is_cast(k)):
		cost.erase(id) # nobody carries a slab: the plan marks it and it is cast there
	print("ERA2 plan of the hall costs %s" % cost)
	for id: String in cost:
		await make(id, int(cost[id]))
		kept[id] = int(kept.get(id, 0)) + int(cost[id])
	var before: Array = [s.buildings.size(), s.structures.size()]
	for turn in 2:
		await go(w.build.model_position(at(7, 1)))
		plans.start(plan)
		w.interaction.pick(w.build.model_position(at(7, 1)) + Vector3(0, 9, 0), Vector3.DOWN)
		w.interaction.primary_press()
		print("ERA2 plan placed: ", said())
		if turn == 0 and check("plan.marks_its_concrete", s.sites.size() == 1, said()):
			var cells: Array = s.sites.values()[0]["cells"]
			var low: Vector2i = cells.reduce(func(m: Vector2i, c: Vector2i) -> Vector2i: return Vector2i(mini(m.x, c.x), mini(m.y, c.y)), cells[0])
			var high: Vector2i = cells.reduce(func(m: Vector2i, c: Vector2i) -> Vector2i: return Vector2i(maxi(m.x, c.x), maxi(m.y, c.y)), cells[0])
			plans.cancel()
			await cast("reinforced_foundation", low.x - site.x, low.y - site.y, high.x - site.x, high.y - site.y, true)
	for id: String in cost:
		kept[id] = int(kept[id]) - int(cost[id])
	check("plan.built_again", s.buildings.size() > before[0], "%d machines and %d parts more, %s" % [s.buildings.size() - before[0], s.structures.size() - before[1], said()])
	await view(at(4, 1), 13.0, 30, 30, "8_plan")
	app.hud.open_tab("Factory")
	await shot("8_statistics")
	app.hud.close_panels()
	w.interaction.set_process(false)
	site = works
	var file: FileAccess = FileAccess.open("user://era2_phases/state.json", FileAccess.WRITE)
	app.save_game()
	file.store_string(JSON.stringify({"all": everything(), "digest": digest(), "parts": s.structures.size()}))
	file.close()


# ------------------------------------------------------------------ 9: loading again

func _phase_9() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://era2_phases/state.json"))
	var live: GameSession = s
	s = SaveManager.load_game(_file(8))["session"] # as read from the disk: the live world has run on for a moment
	var now: Dictionary = JSON.parse_string(JSON.stringify({"all": everything(), "digest": digest(), "parts": s.structures.size()}))
	s = live
	var other: Array = want["all"].keys().filter(func(k: String) -> bool: return now["all"].get(k) != want["all"][k])
	check("reload.every_machine_as_it_was", other.is_empty() and now["all"].size() == want["all"].size(), "%d machines, different: %s" % [now["all"].size(), other.slice(0, 3).map(func(k: String) -> String: return "%s / %s" % [now["all"].get(k), want["all"][k]])])
	check("reload.same_items_goals_parts", now["digest"]["inventory"] == want["digest"]["inventory"] and now["digest"]["stage"] == want["digest"]["stage"] and now["parts"] == want["parts"], "stage %s, %d parts" % [now["digest"]["stage"], int(now["parts"])])
	var steel: int = int(s.stats.get("made:steel_ingot", 0))
	await make("steel_ingot", have("steel_ingot") + 3)
	check("reload.work_goes_on", int(s.stats.get("made:steel_ingot", 0)) > steel, "%d ingots more" % (int(s.stats.get("made:steel_ingot", 0)) - steel))
	await view(at(4, 5), 12.0, 30, 35, "9_after_loading")
	var quarry: Vector2i = s.buildings.keys().filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "quarry_machine")[0]
	await go(w.build.model_position(quarry) + Vector3(-3, 0, 3))
	for yaw: int in [120, 210, 300]:
		await view(quarry, 12.0, yaw, 50, "9_quarry_%d" % yaw)
	print("ERA2 book of energy and water: ", s.ledger)
	print("ERA2 done in survival: ", s.stats.keys().filter(func(k: String) -> bool: return k.contains(":")).size())
