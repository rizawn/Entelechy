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
	if BuildingDB.PROCESS.has(kind):
		var p: Dictionary = BuildingDB.PROCESS[kind]
		var e: Dictionary = s.crusher_entry(cell)
		lines.append("In: %d %s   Out: %d %s" % [int(e["hopper"]), ItemDB.item_name(p["in"]).to_lower(),
			int(e["output"]), ItemDB.item_name(p["out"]).to_lower()])
		lines.append("Current piece: %d%%" % int(maxf(sim.crusher_progress(cell), 0.0) * 100.0))
	elif kind == "crate":
		lines.append("Holds %d of %d" % [Logistics.crate_total(b), BuildingDB.CRATE_MAX])
		for id: String in Logistics.crate_items(b):
			lines.append("  %s %d" % [ItemDB.item_name(id), int(b["items"][id])])
	elif BuildingDB.MOVERS.has(kind):
		var names: PackedStringArray = []
		for it: Array in Logistics.items_of(b):
			names.append(ItemDB.item_name(it[0]).to_lower())
		lines.append("Carries: %s" % (", ".join(names) if not names.is_empty() else "nothing"))
	return {"title": BuildingDB.display_name(kind), "lines": lines, "state": state,
		"graph": BuildingDB.turns(kind) and sim.fault_of(cell) == ""}


static func _turning(lines: Array[String], kind: String, b: Dictionary, r: Dictionary) -> void:
	var src: Dictionary = r["source"]
	if BuildingDB.INFO[kind].get("halves", false):
		lines.append("Speed in %.1f rpm, out %.1f rpm" % [_rpm(r["rpm_in"]), _rpm(r["rpm"])])
		lines.append("Torque in %.1f N·m, out %.1f N·m" % [r["torque_in"], r["torque"]])
		if kind == "gearbox":
			lines.append("Ratio %s" % BuildingDB.GEARBOX_NAMES[int(b.get("gear", 0))])
		elif kind == "clutch":
			lines.append("Holds up to %.0f N·m" % BuildingDB.CLUTCH_NM)
		else:
			lines.append("Lost in the teeth: %.1f W" % maxf(float(r["power_in"]) - float(r["power"]), 0.0))
	elif int(BuildingDB.INFO[kind].get("source", 0)) != 0:
		lines.append("Speed %.1f rpm" % _rpm(r["rpm"]))
		if kind == "waterwheel":
			lines.append("River speed at the wheel %.2f m/s" % absf(float(src.get("input", 0.0))))
		if not src.is_empty():
			lines.append("Gives now: %.1f N·m, %.0f W" % [src["torque"], src["power"]])
			lines.append("The line asks for: %.1f N·m" % src["demand"])
			lines.append("Limits: %.0f N·m at standstill, %.0f W at best speed" % [src["stall"], src["peak"]])
	else:
		lines.append("Speed %.1f rpm" % _rpm(r["rpm"]))
		lines.append("Load asks for %.1f N·m, delivered %.1f N·m" % [r["demand"], r["torque"]])
		lines.append("Power through here %.0f W" % r["power"])
	if kind == "flywheel":
		lines.append("Stored energy %.0f J" % r["energy"])
	if not src.is_empty() and int(BuildingDB.INFO[kind].get("source", 0)) == 0 and float(src["stall"]) > 0.0:
		lines.append("Source: %s, %.0f of %.0f W used" % [BuildingDB.display_name(src["kind"]).to_lower(), src["power"], src["peak"]])


## Rounded for display, never "-0.0".
static func _rpm(v: float) -> float:
	return snappedf(v, 0.1) + 0.0
