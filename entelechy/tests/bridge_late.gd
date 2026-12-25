extends "res://tests/bridge_kit.gd"
## The later phases of bridge_check.gd: current, the line that feeds itself, plans, loading again.


# ------------------------------------------------------------------ E: a little current

func _phase_e() -> void:
	for tool: String in ["bench_stripper", "bench_cutter", "bench_winder"]:
		await make(tool, 1)
	await build("steam_pipe", 1, 2, 1)
	await build("steam_junction", 1, 1)
	var conv: Vector2i = await build("steam_converter", 2, 0)
	var pole: Vector2i = await build("power_pole", 6, 0)
	var fuse: Vector2i = await build("fuse_module", 8, 0)
	var meter: Vector2i = await build("electric_meter", 9, 0)
	await link(conv, pole, "insulated_cable")
	await link(pole, fuse, "insulated_cable")
	await link(fuse, meter, "insulated_cable")
	var lamp: Vector2i = await build("electric_lamp", 9, 2)
	await link(meter, lamp, "insulated_cable")
	await _fire(12)
	await machines(40.0)
	check("lamp.lit", float(s.buildings[lamp].get("volts", 0.0)) > 12.0, "%.1f V, %s" % [float(s.buildings[lamp].get("volts", 0.0)), say(conv)])
	var motors: Array[Vector2i] = []
	var tools: Array[Vector2i] = []
	for i in 4:
		motors.append(await build("small_motor", 11, i * 2))
		tools.append(await build(["sifter", "sawmill", "sawmill", "sifter"][i], 12, i * 2))
		await link(meter if i < 2 else motors[i - 1], motors[i], "insulated_cable")
	await make("crushed_ore", 40)
	await make("planks", 40)
	await _fire(12)
	hand("")
	await make("wood", 5)
	await go(w.build.model_position(tools[1]))
	hand("")
	use(tools[1], 5) # one log is cut by the swing of a motor that turns already
	await machines(20.0)
	check("motor.too_weak_is_named", say(tools[1]).begins_with("INSUFFICIENT TORQUE"), say(tools[1]))
	for c: Vector2i in tools.slice(1, 3):
		await go(w.build.model_position(c))
		recipe(c, "shingle") # thin boards need less torque than logs
	for i in 4:
		await go(w.build.model_position(tools[i]))
		use(tools[i], 10)
	await until(60.0, func() -> bool: return tools.all(func(c: Vector2i) -> bool: return say(c) == "PROCESSING"))
	var net: Dictionary = w.sim.plant.current.island(meter)
	print("BRIDGE four motors and a lamp: wanted %.0f W, given %.0f W, used %.0f W, motors %s rpm, %s" % [net["wanted"], net["given"], net["used"],
		motors.map(func(c: Vector2i) -> int: return int(absf(w.sim.rpm_of(c)))), tools.map(say)])
	check("motors.drive_four_machines", tools.all(func(c: Vector2i) -> bool: return say(c) == "PROCESSING"), tools.map(say))
	await view(at(10, 3), 9.0, 330, 35, "e_current")
	await machines(60.0)
	# Too much on purpose: brakes on every shaft.
	for z in [8, 10]:
		motors.append(await build("small_motor", 11, z))
		await link(motors[-2], motors[-1], "insulated_cable")
	await make("load", 6)
	await go(w.build.model_position(meter))
	for z in [8, 10]:
		place("load", at(12, z), 0)
		use(at(12, z))
	for i in 4:
		remove(tools[i])
		place("load", at(12, i * 2), 0)
		use(at(12, i * 2))
	await machines(20.0)
	net = w.sim.plant.current.island(meter)
	print("BRIDGE overload: wanted %.0f W, given %.0f W, fuse tripped %s, %s" % [net["wanted"], net["given"], s.buildings[fuse].get("tripped", false), say(fuse)])
	check("current.has_a_limit", float(net["given"]) <= 320.0 + 0.5 and (s.buildings[fuse].get("tripped", false) or float(net["wanted"]) > float(net["given"])), say(meter))
	for z in [8, 10]: # the two motors too many go again
		remove(at(12, z))
		remove(at(11, z))
	for i in 4:
		remove(at(12, i * 2))
		place(["sifter", "sawmill", "sawmill", "sifter"][i], at(12, i * 2), 0)
	hand("")
	var by_current: int = int(s.stats.get("made_by_current", 0))
	if s.buildings[fuse].get("tripped", false):
		await go(w.build.model_position(fuse))
		use(fuse)
	await machines(5.0)
	check("fuse.holds_after_reset", not s.buildings[fuse].get("tripped", false) and float(s.buildings[lamp].get("volts", 0.0)) > 12.0, "%s, lamp %.1f V" % [say(fuse), float(s.buildings[lamp].get("volts", 0.0))])
	await make("crushed_ore", 20)
	await _fire(12)
	await go(w.build.model_position(tools[0]))
	hand("")
	use(tools[0], 6)
	use(tools[3], 4)
	await machines(60.0)
	check("current.comes_back", int(s.stats.get("made_by_current", 0)) > by_current, "%d pieces, then %d, %s" % [by_current, int(s.stats.get("made_by_current", 0)), say(motors[0])])
	await record(desk(), 12)


## Keeps the boiler going: coal up to `n` pieces and a bucket of water when it runs low.
func _fire(n: int) -> void:
	var boil: Vector2i = at(0, 3)
	if Logistics.fuel_count(s.buildings[boil]) < n:
		await make("coal", n)
	await go(w.build.model_position(boil))
	hand("")
	if s.buildings[boil].has("tray"):
		use(boil)
	while Logistics.fuel_count(s.buildings[boil]) < n and have("coal") > 0:
		give(boil, "coal")
	if float(s.buildings[boil]["water"]) <= 10.0:
		await pour(boil, 1)


# ------------------------------------------------------------------ F: the line that feeds itself

func _phase_f() -> void:
	# Two belts bring wire and rubber, two arms feed the assembler, the crate behind it fills up.
	for z in [4, 5, 6, 7]:
		await build("steam_pipe", 1, z, 1)
	await build("steam_junction", 1, 8)
	for x in [2, 3]:
		await build("steam_pipe", x, 8)
	for z in [8, 9, 10, 11]:
		await build("steam_junction", 4, z)
	var asm: Vector2i = await build("steam_assembler", 6, 9)
	var goods: Vector2i = await build("crate", 7, 9)
	var arms: Array[Vector2i] = [await build("steam_inserter", 5, 8, 3), await build("steam_inserter", 5, 11, 1)]
	var bins: Array[Vector2i] = []
	for z in [7, 12]:
		for x in [5, 6, 7]:
			await build("conveyor", x, z, 2)
		await build("hopper", 8, z, 2)
		bins.append(await build("crate", 9, z))
	var pole: Vector2i = await build("power_pole", 10, 7)
	await link(at(9, 0), pole, "insulated_cable")
	var motor: Vector2i = await build("small_motor", 7, 13, 3)
	await link(pole, motor, "insulated_cable")
	await make("copper_wire", 48)
	await make("rubber_sheet", 24)
	await go(w.build.model_position(bins[0]))
	stock(bins[0], "copper_wire", 48)
	stock(bins[1], "rubber_sheet", 24)
	hand("")
	recipe(asm, "steam_cable")
	for a: Vector2i in arms:
		w.interaction.plant.configure(a) # [T]: one cell ahead instead of two
	await _fire(16)
	await machines(60.0)
	print("BRIDGE line: %s / %s / %s / belts %s, %s" % [say(asm), say(arms[0]), say(arms[1]), say(at(6, 7)), say(at(6, 12))])
	for _i in 20:
		if int(Logistics.crate_items(s.buildings[goods]).get("insulated_cable", 0)) >= 20:
			break
		await machines(30.0)
		await _fire(12)
	check("line.cable_by_itself", int(Logistics.crate_items(s.buildings[goods]).get("insulated_cable", 0)) >= 20, "%s, %s" % [Logistics.crate_items(s.buildings[goods]), say(asm)])
	await view(at(5, 9), 9.0, 30, 38, "f_cable_line")
	# Full or missing storage stops it by name, and it goes on when the way is free again.
	hand("")
	await tidy()
	await go(w.build.model_position(goods))
	stock(goods, "insulated_cable", -int(Logistics.crate_items(s.buildings[goods]).get("insulated_cable", 0)))
	remove(goods)
	await until(400.0, func() -> bool: return not say(asm).begins_with("PROCESSING"))
	var made: int = int(s.stats.get("assembled:insulated_cable", 0))
	var why: String = say(asm)
	await machines(60.0)
	check("line.stops_by_name", int(s.stats.get("assembled:insulated_cable", 0)) == made and not why.begins_with("PROCESSING"), why)
	place("crate", goods, 0)
	# Far away and back: the world unloads and comes back as it was.
	await go(w.build.model_position(goods) + Vector3(600, 0, 0))
	await machines(30.0)
	await go(w.build.model_position(goods))
	await _fire(12)
	await machines(60.0)
	check("line.recovers", int(Logistics.crate_items(s.buildings[goods]).get("insulated_cable", 0)) >= 2, "%s, %s" % [Logistics.crate_items(s.buildings[goods]), say(asm)])
	for _i in 12:
		if int(s.stats.get("stored_auto", 0)) >= 200:
			break
		await make("ore", 60)
		await go(w.build.model_position(at(4, 1)))
		stock(at(4, 1), "ore", 60)
		await _fire(12)
		await machines(200.0)
	print("BRIDGE steam and energy book: %s" % s.ledger)
	await record(desk(), 13)


# ------------------------------------------------------------------ G: up a storey, own gears, a plan

func _phase_g() -> void:
	await find_site(12, 8)
	for x in [5, 6, 7]:
		for rot in [1, 3]:
			await make("wall", 1)
			await go(w.build.model_position(at(x, 0)))
			place("wall", at(x, 0), rot)
	for x in [5, 6, 7]:
		await build_up("floor", x, 0)
	var bin: Vector2i = await build("crate", 0, 0)
	await build("hopper", 1, 0)
	var ramp: Vector2i = await build("inclined_conveyor", 2, 0)
	await build_up("conveyor", 5, 0)
	await build_up("crate", 6, 0)
	await build_up("upper_floor_mount", 7, 0)
	await build_up("sifter", 7, 0)
	var top: Vector2i = BuildingDB.on_storey(at(6, 0), 1)
	check("upper.machine_stands", s.buildings.get(BuildingDB.on_storey(at(7, 0), 1), {}).get("kind") == "sifter")
	var drive: Vector2i = await build("custom_drive", 2, 1, 3)
	var crank: Vector2i = await build("crank", 2, 2, 3)
	await make("gear_large", 1)
	await make("gear_wood", 1)
	await make("iron_gear", 1)
	await go(w.build.model_position(drive))
	var ratios: Array[float] = []
	for pair: Array in [["gear_wood", "gear_large"], ["gear_wood", "iron_gear"]]:
		for g: String in pair:
			give(drive, g)
		await hold(crank, 6.0)
		ratios.append(absf(w.sim.rpm_of(ramp) / w.sim.rpm_of(crank)))
		print("BRIDGE own gears %s: %.1f rpm in, %.1f rpm out" % [pair, absf(w.sim.rpm_of(crank)), absf(w.sim.rpm_of(ramp))])
		w.interaction.release_primary()
		if pair[1] == "gear_large":
			use(drive, 2) # both come back into the bag
			check("drive.gears_come_back", have("gear_wood") >= 1 and have("gear_large") >= 1)
	check("drive.two_ratios", absf(ratios[0] - 0.5) < 0.02 and absf(ratios[1] - 0.75) < 0.02, ratios)
	await make("ore", 12)
	await go(w.build.model_position(bin))
	stock(bin, "ore", 12)
	await hold(crank, 60.0)
	w.interaction.release_primary()
	check("incline.carries_up", int(Logistics.crate_items(s.buildings[top]).get("ore", 0)) == 12, Logistics.crate_items(s.buildings[top]))
	await view(at(4, 1), 9.0, 20, 25, "g_upstairs")
	# The whole thing on a sheet, turned, paid for and built again.
	await tidy(24)
	await make("charcoal_mark", 1)
	await make("blueprint_sheet", 1)
	await go(w.build.model_position(at(4, 1)))
	hand("blueprint_sheet")
	for corner: Vector2i in [at(0, 0), at(7, 2)]:
		w.interaction.pick(w.build.model_position(corner) + Vector3(0, 6, 0), Vector3.DOWN)
		w.interaction.primary_press()
	hand("")
	var plans: PlanUse = w.interaction.plans
	check("plan.drawn", not plans.plans.is_empty() and int(s.stats.get("plan_drawn", 0)) == 1, said())
	var plan: Dictionary = plans.plans[-1]
	var cost: Dictionary = Blueprints.cost(plan)
	for id: String in cost:
		await make(id, int(cost[id]))
		kept[id] = int(kept.get(id, 0)) + int(cost[id])
	for id: String in cost:
		kept[id] = int(kept[id]) - int(cost[id])
	var before: int = s.buildings.size()
	await go(w.build.model_position(at(8, 4)))
	plans.start(plan)
	plans.turn()
	w.interaction.pick(w.build.model_position(at(10, 4)) + Vector3(0, 9, 0), Vector3.DOWN)
	w.interaction.primary_press()
	var lists: Array = [Blueprints.missing(s, plan)]
	check("plan.built_turned", int(s.stats.get("plan_built", 0)) == 1 and s.buildings.size() == before + plan["pieces"].filter(func(p: Dictionary) -> bool: return not BuildingDB.is_structure(p["kind"])).size(), "%d machines more, %s" % [s.buildings.size() - before, said()])
	check("plan.is_paid_and_empty", not lists[0].is_empty() and s.buildings.values().filter(func(b: Dictionary) -> bool: return b["kind"] == "crate").slice(-2).all(func(b: Dictionary) -> bool: return (b.get("items", {}) as Dictionary).is_empty()))
	await view(at(8, 3), 13.0, 25, 30, "g_plan")
	site = home
	await go(w.build.model_position(at(4, 3)))
	await _fire(12)
	print("BRIDGE bag at the end: ", s.inventory.to_dict())
	print("BRIDGE book of energy and water: ", s.ledger)
	var file: FileAccess = FileAccess.open("user://bridge_phases/state.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"all": everything(), "digest": digest()}))
	file.close()


# ------------------------------------------------------------------ H: another process, the same world

func _phase_h() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://bridge_phases/state.json"))
	var live: GameSession = s
	s = SaveManager.load_game("user://bridge_phases/G.json")["session"] # as read from the disk: the live world has run on for a moment
	var now: Dictionary = JSON.parse_string(JSON.stringify({"all": everything(), "digest": digest()}))
	s = live
	check("reload.world_is_that_one", s.buildings.size() == want["all"].size(), s.buildings.size())
	var other: Array = want["all"].keys().filter(func(k: String) -> bool: return now["all"].get(k) != want["all"][k])
	check("reload.every_machine_as_it_was", other.is_empty() and now["all"].size() == want["all"].size(), "%d machines, different: %s" % [now["all"].size(), other.slice(0, 3).map(func(k: String) -> String: return "%s / %s" % [now["all"].get(k), want["all"][k]])])
	check("reload.same_items_and_goals", now["digest"]["inventory"] == want["digest"]["inventory"] and now["digest"]["stage"] == want["digest"]["stage"], "stage %s" % now["digest"]["stage"])
	var made: int = int(s.stats.get("made_by_steam", 0))
	await _fire(12)
	await make("ore", 20)
	await go(w.build.model_position(at(4, 1)))
	stock(at(4, 1), "ore", 20)
	await machines(200.0)
	check("reload.steam_goes_on", int(s.stats.get("made_by_steam", 0)) > made, "%d pieces more, %s" % [int(s.stats.get("made_by_steam", 0)) - made, say(at(4, 3))])
	await view(at(4, 5), 14.0, 25, 40, "h_after_loading")
