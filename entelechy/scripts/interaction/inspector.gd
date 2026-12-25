class_name Inspector
extends RefCounted
## Text of the machine inspector. Only values that exist for the machine and come from the
## running simulation; what is asked for and what is delivered are always named apart.


## {title, lines: Array[String], state: String, graph: bool}
static func describe(s: GameSession, sim: MechSim, cell: Vector2i) -> Dictionary:
	var b: Dictionary = s.buildings[cell]
	var kind: String = b["kind"]
	var lines: Array[String] = []
	var state: String = sim.diagnose(cell) if sim.net != null else ""
	if state != "":
		lines.append(state)
	lines.append(BuildingDB.role(kind))
	var r: Dictionary = sim.readings(cell)
	if not r.is_empty() and sim.fault_of(cell) == "":
		_turning(lines, kind, b, r)
	PlantText.lines(sim, cell, lines)
	if BuildingDB.is_station(kind):
		var e: Dictionary = s.crusher_entry(cell)
		var rec: Dictionary = Processing.recipe_of(e)
		lines.append("Makes %s" % ItemDB.cost_text(rec["out"]))
		if e.has("left"):
			lines.append("Order: %d of %d done%s" % [int(e.get("of", 0)) - int(e["left"]), int(e.get("of", 0)), ", %d more orders wait" % (e.get("queue", []) as Array).size() if not (e.get("queue", []) as Array).is_empty() else ""])
		if not (rec["in"] as Dictionary).is_empty():
			lines.append("In: " + _buffer(rec["in"], e["in"]))
		lines.append("Out: " + _buffer(rec["out"], e["out"]))
		lines.append("This run: %d%%   %.1f runs a minute" % [int(Processing.progress(e) * 100.0), RecipeDB.rate(e["recipe"], 60.0 if BuildingDB.INFO[kind].has("watts") else sim.rpm_of(cell) if BuildingDB.turns(kind) else sim.speed_of(cell))])
		lines.append(rates(sim, cell))
		var ahead: Vector2i = BuildingDB.ahead_of(cell, b)
		if BuildingDB.MOVERS.has(s.buildings.get(ahead, {}).get("kind", "")): # the narrow place of a line is seen from the machine
			var makes: float = float((rec["out"] as Dictionary).values().reduce(func(a: int, n: int) -> int: return a + n, 0)) * RecipeDB.rate(e["recipe"], 60.0 if BuildingDB.INFO[kind].has("watts") else sim.speed_of(cell))
			if makes > sim.logistics.carries(ahead) * 1.02:
				lines.append("Narrow place: it makes %.0f a minute, the %s ahead takes %.0f" % [makes, BuildingDB.display_name(s.buildings[ahead]["kind"]).to_lower(), sim.logistics.carries(ahead)])
		if BuildingDB.INFO[kind].has("levels"):
			_ground(lines, sim, cell)
		if BuildingDB.digs(kind) and b.has("vein"):
			var vein: String = rec["vein"]
			var runs: int = sim.build.chunks.left(b["vein"], vein)
			var pace: float = sim.stats.measured(cell)
			if Drills.tier(kind) > 0:
				lines.append("Drill of tier %d: %.0f a minute at its proper speed on normal ore, %.1f now. Holds %d" % [Drills.tier(kind), Drills.rate(kind), pace * (rec["out"] as Dictionary).values()[0], Processing.limit(e)])
			if Fields.is_id(b["vein"]):
				_field(lines, sim, cell, pace)
				return {"title": BuildingDB.display_name(kind), "lines": lines, "state": state, "graph": BuildingDB.turns(kind) and sim.fault_of(cell) == ""}
			lines.append("Patch: %s, %d runs left%s" % [ItemDB.item_name(ItemDB.RESOURCES[vein]["item"]).to_lower(), runs, ", about %.0f minutes at this pace" % (runs / pace) if pace > 0.0 else ""])
	elif BuildingDB.is_crate(kind):
		for id: String in Logistics.crate_items(b):
			lines.append("  %s %d" % [ItemDB.item_name(id), int(b["items"][id])])
	elif BuildingDB.MOVERS.has(kind):
		var names: PackedStringArray = []
		for it: Array in Logistics.items_of(b):
			names.append(ItemDB.item_name(it[0]).to_lower())
		if b.has("filter"):
			lines.append("Ahead: %s, the rest to the right" % ItemDB.item_name(b["filter"]).to_lower())
		lines.append("Carries: %s" % (", ".join(names) if not names.is_empty() else "nothing"))
		lines.append("Takes %.0f a minute at this speed%s" % [sim.logistics.carries(cell), ", %.0f at 60 rpm, at most %.0f" % [Belts.RATES[kind][0] * 600.0 / Logistics.gap_of(b), Belts.RATES[kind][1] * 600.0 / Logistics.gap_of(b)] if Belts.RATES.has(kind) else ""])
	return {"title": BuildingDB.display_name(kind), "lines": lines, "state": state,
		"graph": BuildingDB.turns(kind) and sim.fault_of(cell) == ""}


## What it took and gave in the last minute, how busy that was, and the power it asks for.
static func rates(sim: MechSim, cell: Vector2i) -> String:
	var rec: Dictionary = Processing.recipe_of(sim.session.crusher_entry(cell))
	var did: float = sim.stats.measured(cell)
	var can: float = sim.stats.possible(cell)
	var sides: PackedStringArray = []
	for side: String in ["in", "out"]:
		sides.append(", ".join((rec[side] as Dictionary).keys().map(func(id: String) -> String: return "%.1f %s" % [did * int(rec[side][id]), ItemDB.item_name(id).to_lower()])))
	return "Last minute: %s%s, %d%% busy%s" % ["" if sides[0] == "" else sides[0] + " to ", sides[1], roundi(100.0 * minf(did / maxf(can, 0.001), 1.0)), sim.stats.costs(cell)]


## What an excavator still has to do.
static func _ground(lines: Array[String], sim: MechSim, cell: Vector2i) -> void:
	var w: Dictionary = sim.ground_of(cell)
	var kind: String = sim.session.buildings[cell]["kind"]
	var left: float = 0.0
	for v: Vector2i in w["cut"]:
		left += sim.build.chunks.gen.height(v.x, v.y) - float(w["cut"][v])
	var pace: float = sim.stats.measured(cell) * float(BuildingDB.INFO[kind]["shift"][0])
	lines.append("Level %.2f m, %s. Open it to set another" % [w["y"], SiteWork.LEVELS[int(sim.session.buildings[cell].get("set", 0)) % SiteWork.LEVELS.size()]])
	lines.append("%d x %d cells behind it: %.0f m3 to take away%s%s" % [BuildingDB.INFO[kind]["levels"][0], BuildingDB.INFO[kind]["levels"][0], left, ", %d places to fill" % w["low"].size() if BuildingDB.INFO[kind].has("fills") else "", ", about %.0f minutes" % maxf(left / pace, 1.0) if pace > 0.0 and left > 0.0 else ""])
	if LevelUse.remarks(w) != "":
		lines.append(LevelUse.remarks(w).strip_edges())


## The ore below a drill, layer by layer, and how long it lasts.
static func _field(lines: Array[String], sim: MechSim, cell: Vector2i, pace: float) -> void:
	var f: Dictionary = sim.build.chunks.field(sim.session.buildings[cell]["vein"])
	if f.is_empty():
		return
	var gone: Dictionary = sim.session.depleted
	var depth: int = sim.depth_of(cell)
	var at: int = Fields.working(f, gone, depth)
	lines.append("Ground: %s" % Fields.title(f))
	for k in Fields.LAYERS.size():
		if int(f["store"][k]) > 0 and k >= depth and not BuildingDB.INFO[sim.session.buildings[cell]["kind"]].has("probe"):
			lines.append("  %s layer: out of reach of this drill, and only a precision drill can tell what it holds" % Fields.LAYERS[k])
		elif int(f["store"][k]) > 0:
			lines.append("  %s layer: %s of %s left%s" % [Fields.LAYERS[k], Fields.many(Fields.left(f, gone, k)), Fields.many(f["store"][k]), "" if k < depth else ", out of reach of this drill"])
	if at < 0:
		return
	var each: int = (RecipeDB.RECIPES[sim.session.crusher_entry(cell)["recipe"]]["out"] as Dictionary).values()[0]
	lines.append("Works in the %s layer%s" % [Fields.LAYERS[at], ", lasts about %s at this pace" % _time(Fields.within(f, gone, depth) / (pace * each)) if pace > 0.0 else ""])


static func _time(minutes: float) -> String:
	return "%.0f minutes" % minutes if minutes < 120.0 else "%.0f hours" % (minutes / 60.0)


static func _turning(lines: Array[String], kind: String, b: Dictionary, r: Dictionary) -> void:
	var src: Dictionary = r["source"]
	if BuildingDB.INFO[kind].get("halves", false):
		lines.append("Speed in %.1f rpm, out %.1f rpm" % [_rpm(r["rpm_in"]), _rpm(r["rpm"])])
		lines.append("Torque in %.1f N·m, out %.1f N·m" % [r["torque_in"], r["torque"]])
		if BuildingDB.like(kind) == "gearbox":
			lines.append("Ratio %s" % BuildingDB.GEARBOX_NAMES[int(b.get("gear", 0))])
		elif BuildingDB.like(kind) in ["clutch", "torque_limiter"]:
			lines.append("Holds up to %.0f N·m" % BuildingDB.INFO[kind].get("nm", BuildingDB.CLUTCH_NM))
		else:
			lines.append("Lost in the teeth: %.1f W" % maxf(float(r["power_in"]) - float(r["power"]), 0.0))
	elif int(BuildingDB.INFO[kind].get("source", 0)) != 0:
		lines.append("Speed %.1f rpm" % _rpm(r["rpm"]))
		if kind == "waterwheel":
			lines.append("River speed at the wheel %.2f m/s" % absf(float(src.get("input", 0.0))))
		if not src.is_empty():
			lines.append("Gives now: %.1f N·m, %.0f W" % [src["torque"], src["own"]])
			lines.append("The line asks for: %.1f N·m" % src["demand"])
			lines.append("Limits: %.0f N·m at standstill, %.0f W at best speed" % [src["stall"], src["peak"]] if int(src["count"]) < 2 else "Limits: %.0f N·m at standstill, %.0f W from all %d sources" % [src["stall"], src["peak"], src["count"]])
	else:
		lines.append("Speed %.1f rpm" % _rpm(r["rpm"]))
		lines.append("Load asks for %.1f N·m, delivered %.1f N·m" % [r["demand"], r["torque"]])
		lines.append("Power through here %.0f W" % r["power"])
	if BuildingDB.like(kind) == "flywheel":
		lines.append("Stored energy %.0f J" % r["energy"])
	if not src.is_empty() and int(BuildingDB.INFO[kind].get("source", 0)) == 0 and float(src["stall"]) > 0.0:
		lines.append("Source: %s, %.0f of %.0f W used" % ["%d sources" % src["count"] if int(src["count"]) > 1 else BuildingDB.display_name(src["kind"]).to_lower(), src["power"], src["peak"]])


static func _buffer(wanted: Dictionary, held: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id: String in wanted:
		parts.append("%d %s" % [int(held.get(id, 0)), ItemDB.item_name(id).to_lower()])
	return ", ".join(parts)


## Rounded for display, never "-0.0".
static func _rpm(v: float) -> float:
	return snappedf(v, 0.1) + 0.0
