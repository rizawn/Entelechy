class_name PlantText
extends RefCounted
## What pipes, boilers, arms and terminals say about themselves, in words.


## One line for a machine without a shaft.
static func diagnose(sim: MechSim, cell: Vector2i) -> String:
	var b: Dictionary = sim.session.buildings[cell]
	var kind: String = b["kind"]
	var p: PlantSim = sim.plant
	var seen: Dictionary = p.seen.get(cell, {})
	if BuildingDB.like(kind) == "steam_inserter":
		return sim.logistics.arms.diagnose(cell)
	if BuildingDB.group(kind) == "Logistics":
		return sim.logistics.diagnose(cell)
	if BuildingDB.group(kind) in ["Water", "Steam"] and p.misfit(cell) != "":
		return "WRONG PORT: " + p.misfit(cell)
	if BuildingDB.is_station(kind):
		return _station(b, sim.session.crusher_entry(cell))
	match BuildingDB.like(kind):
		"boiler":
			return _boiler(b)
		"tree_tap":
			if int(sim.session.depleted.get(b.get("vein", ""), 1)) <= 0:
				return "FELLED: this tree gives no more sap"
			if not b.get("fit", false):
				return "NO CUP: click it with a collection cup"
			return "FULL: empty the cup" if int(b.get("tray", {}).get("latex", 0)) >= PlantSim.CUP else "RUNNING: the sap drips"
		"water_intake":
			return "READY: it stands in water"
		"hand_water_pump", "steam_pump":
			if not bool(seen.get("joined", false)):
				return "NOT CONNECTED: it needs water behind it and a pipe, tank or boiler in front"
			if kind == "steam_pump":
				return "PUMPING" if float(seen.get("flow", 0.0)) > 0.0 else "NO STEAM: lead steam to its side" if PlantSim.pressure(b) < 0.02 else "WAITING: no water behind it, or no room in front"
			return "PUMPING" if float(seen.get("flow", 0.0)) > 0.0 else "IDLE: hold the interact button to pump"
		"water_valve", "siphon_valve", "steam_valve":
			if not b.get("on", true):
				return "CLOSED"
		"drain_valve":
			if b.get("on", false):
				return "OPEN: the line runs out onto the ground"
		"radiator":
			return "READY: it cools the condenser beside it" if _next_to(sim, cell, "condenser") else "NOT CONNECTED: put it against a condenser"
		"condenser":
			if not p.heat.serves(cell):
				return "NOT CONNECTED: put it against a steam engine or turbine"
			if float(b.get("water", 0.0)) > 39.9:
				return "FULL: lead its water back to the boiler, exhaust now goes into the air"
			return "CONDENSING" if float(seen.get("flow", 0.0)) > 0.0 else "IDLE: the engine beside it gives no exhaust"
		"heat_exchanger":
			if p.heat.source_of(cell) == null:
				return "NOT CONNECTED: its back has to touch a kiln, furnace or boiler"
			if float(b.get("water", 0.0)) < 1.0:
				return "NEEDS WATER: lead water to its side or pour a bucket in"
		"thermometer":
			var hot: String = _temperature(sim, cell)
			return hot if hot != "" else "NOT CONNECTED: put it against a furnace, kiln or boiler"
	if BuildingDB.INFO[kind].has("wire"):
		return _wired(p, cell, b)
	if BuildingDB.INFO[kind].has("steam"):
		var press: float = PlantSim.pressure(b)
		if kind == "steam_exhaust" and b.get("on", false):
			return "OPEN: the line empties into the air"
		if kind == "steam_relief" and press > PlantSim.LIMIT:
			return "VENTING: the line is at its limit"
		return "NO STEAM" if press < 0.02 else "STEAM: %s" % PlantSim.band(press)
	if BuildingDB.INFO[kind].has("water"):
		return "EMPTY" if float(b.get("water", 0.0)) < 0.01 else "WATER INSIDE"
	return ""


static func _station(b: Dictionary, e: Dictionary) -> String:
	if not PlantSim.fitted(b):
		return "INCOMPLETE: click it with a %s to build one in" % ItemDB.item_name(BuildingDB.INFO[b["kind"]]["fit"]).to_lower()
	var why: String = Processing.problem(e)
	if why != "":
		return why
	if BuildingDB.INFO[b["kind"]].has("watts"):
		return "RUNNING" if float(b.get("steam", 0.0)) >= float(BuildingDB.INFO[b["kind"]]["watts"]) else "NO STEAM: connect it to a steam line"
	if float(b.get("fuel", 0.0)) <= 0.0 and Logistics.fuel_count(b) == 0 and float(b.get("heat", 0.0)) < 100000.0 * PlantSim.size_of(b):
		return "NO FUEL: click it with %s" % _fuels(b["kind"])
	return "RUNNING" if float(b.get("heat", 0.0)) >= 100000.0 * PlantSim.size_of(b) else "HEATING UP"


static func _fuels(kind: String) -> String:
	var names: Array = (BuildingDB.INFO[kind].get("burns", ["coal", "charcoal", "wood"]) as Array).map(func(id: String) -> String: return ItemDB.item_name(id).to_lower())
	return " or ".join(PackedStringArray(names))


static func _next_to(sim: MechSim, cell: Vector2i, kind: String) -> bool:
	return BuildingDB.DIRS.any(func(d: Vector2i) -> bool:
		var n: Vector2i = sim.session.covers.get(cell + d, cell + d)
		return sim.session.buildings.has(n) and sim.session.buildings[n]["kind"] == kind)


## Temperature of a firebox, from its heat: 1000 degrees where work starts, 1600 when full. "" for a cold one.
static func degrees(b: Dictionary) -> int:
	if BuildingDB.INFO[b["kind"]].has("water"):
		return 20 + roundi(80.0 * minf(float(b.get("heat", 0.0)) / (maxf(float(b.get("water", 0.0)), 0.01) * 12000.0), 1.0) + 80.0 * PlantSim.pressure(b))
	var fill: float = float(b.get("heat", 0.0)) / (200000.0 * PlantSim.size_of(b))
	return 20 + roundi(980.0 * minf(fill * 2.0, 1.0) + 600.0 * maxf(fill * 2.0 - 1.0, 0.0))


static func _temperature(sim: MechSim, cell: Vector2i) -> String:
	for d: Vector2i in BuildingDB.DIRS:
		var n: Vector2i = sim.session.covers.get(cell + d, cell + d)
		if sim.session.buildings.has(n) and BuildingDB.INFO[sim.session.buildings[n]["kind"]].has("fire"):
			return "%d °C in the %s" % [degrees(sim.session.buildings[n]), BuildingDB.display_name(sim.session.buildings[n]["kind"]).to_lower()]
	return ""


static func _boiler(b: Dictionary) -> String:
	if not b.get("on", true):
		return "DAMPER CLOSED: the fire is out"
	if float(b.get("water", 0.0)) < PlantSim.size_of(b):
		return "LOW WATER: the fire is held back until there is enough inside"
	if float(b.get("fuel", 0.0)) <= 0.0 and Logistics.fuel_count(b) == 0:
		return "NO FUEL: click it with %s" % _fuels(b["kind"])
	var p: float = PlantSim.pressure(b)
	if p >= 0.98:
		return "HELD BACK: full pressure, the damper has closed by itself"
	return "HEATING THE WATER" if p < 0.02 else "STEAM: %s" % PlantSim.band(p)


static func _wired(p: PlantSim, cell: Vector2i, b: Dictionary) -> String:
	if b.get("tripped", false):
		return "FUSE OPEN: too much current passed. Take a load off, then click to set it again"
	if not PilotCurrent.conducts(b):
		return "SWITCHED OFF"
	var net: Dictionary = p.current.island(cell)
	if int(net["fault"]) == -21:
		return "TWO SOURCES: only one dynamo may feed a group of cables. Separate them"
	if net["source"] == "":
		return "NO CURRENT: no dynamo reaches this terminal"
	if float(net["cap"]) < 1.0:
		return "NO CURRENT: the %s stands still" % BuildingDB.display_name(net["source"]).to_lower()
	if float(net["wanted"]) > float(net["cap"]) + 1.0:
		return "OVERLOAD: %.0f W asked for, %.0f W available. The voltage drops for everyone" % [net["wanted"], net["cap"]]
	return "LIVE" if float(p.seen.get(cell, {}).get("amps", 0.0)) > 0.0 else "LIVE: nothing draws current here"


## Lines for the inspector, below the state and the role.
static func lines(sim: MechSim, cell: Vector2i, out: Array[String]) -> void:
	var b: Dictionary = sim.session.buildings[cell]
	var kind: String = b["kind"]
	var info: Dictionary = BuildingDB.INFO[kind]
	var seen: Dictionary = sim.plant.seen.get(cell, {})
	if info.has("litres"):
		out.append("Water %.1f of %.0f litres" % [float(b.get("water", 0.0)), info["litres"]])
	if info.has("joules"):
		out.append("Pressure %d%% (%s)" % [roundi(PlantSim.pressure(b) * 100.0), PlantSim.band(PlantSim.pressure(b))])
		if BuildingDB.like(kind) != "boiler":
			out.append("Steam passing: %.0f W" % float(seen.get("flow", 0.0)))
	if info.has("fire"):
		var piles: PackedStringArray = []
		for id: String in b.get("coals", {}):
			piles.append("%d %s" % [b["coals"][id], ItemDB.item_name(id).to_lower()])
		out.append("Fuel: %s%s" % [", ".join(piles) if not piles.is_empty() else "none waiting", ", %.0f kJ burning" % (float(b.get("fuel", 0.0)) / 1000.0) if float(b.get("fuel", 0.0)) > 500.0 else ""])
		out.append("Fire gives %.0f W" % float(seen.get("burn", 0.0)))
		out.append("Temperature %d °C" % degrees(b))
		if BuildingDB.like(kind) == "boiler":
			var boil: float = maxf(float(b.get("water", 0.0)), 0.01) * 12000.0
			out.append("Water at %d%% of the boil" % roundi(clampf(float(b.get("heat", 0.0)) / boil, 0.0, 1.0) * 100.0))
	for id: String in b.get("tray", {}):
		out.append("Holds %d %s" % [b["tray"][id], ItemDB.item_name(id).to_lower()])
	if info.has("lift"):
		out.append("Moves %.2f litres a second, %.1f m up (at most %.0f m)" % [float(seen.get("flow", 0.0)), float(seen.get("lift", 0.0)), info["lift"]])
	if info.has("wire"):
		var net: Dictionary = sim.plant.current.island(cell)
		out.append("%.1f V, %.1f A here" % [float(b.get("volts", 0.0)), float(seen.get("amps", 0.0))])
		if BuildingDB.like(kind) in ["electric_meter", "small_dynamo", "steam_converter", "fuse_module"]:
			out.append("Source can give %.0f W, asked for %.0f W" % [net["cap"], net["wanted"]])
			out.append("Delivered %.0f W, lost in cables %.0f W, still free %.0f W" % [net["used"], maxf(net["given"] - net["used"], 0.0), maxf(net["cap"] - net["given"], 0.0)])
	if kind == "water_meter":
		out.append("Passing %.2f litres a second" % float(seen.get("flow", 0.0)))
	if kind == "condenser":
		out.append("Wins back %.3f litres a second, cools up to %.0f W" % [float(seen.get("flow", 0.0)), sim.plant.heat.cooling_of(cell)])
	if kind == "heat_exchanger":
		out.append("Catches %.0f W" % float(seen.get("burn", 0.0)))
	if BuildingDB.like(kind) == "steam_inserter":
		out.append("Takes from %d cells ahead, puts %s" % [int(b.get("reach", 2)), Arms.DROP_NAMES[int(b.get("drop", 2))]])
		out.append("Holds: %s" % ("%d %s" % [int(b.get("grip", 1)), ItemDB.item_name(b["held"]).to_lower()] if b.has("held") else "nothing"))
	if kind == "custom_drive":
		var g: Array = b.get("gears", [])
		out.append("Gears: %s" % (", ".join(PackedStringArray(g.map(func(id: String) -> String: return "%s (%d teeth)" % [ItemDB.item_name(id).to_lower(), BuildingDB.DRIVE_GEARS[id]]))) if not g.is_empty() else "none"))
		if g.size() == 2:
			out.append("Assembly %d-%d: output turns %.2f times as fast, reversed" % [BuildingDB.DRIVE_GEARS[g[0]], BuildingDB.DRIVE_GEARS[g[1]], absf(BuildingDB.drive_ratio(b))])
	for l: Dictionary in b.get("links", []):
		if l["item"] == "water_hose":
			out.append("Hose: %.1f of %.1f litres inside, %.2f litres a second" % [l["fill"], PlantSim.hose_litres(l), absf(float(l.get("flow", 0.0)))])
