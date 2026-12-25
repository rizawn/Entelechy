class_name ShaftText
extends RefCounted
## What a machine on a shaft says about itself, in words.


## Follows the shafts from a standing machine: an open clutch or a closed brake on the way, or "".
static func _held_by(sim: MechSim, cell: Vector2i) -> String:
	var seen: Dictionary = {cell: true}
	var todo: Array[Vector2i] = [cell]
	var clutch: bool = false
	var brake: bool = false
	var source: bool = false
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		var b: Dictionary = sim.session.buildings[c]
		source = source or int(BuildingDB.INFO[b["kind"]].get("source", 0)) != 0
		brake = brake or (b["kind"] == "brake" and b.get("on", false))
		if BuildingDB.like(b["kind"]) == "clutch" and not b.get("on", true):
			clutch = true
			continue
		for n: Vector2i in sim.net.joined[c]:
			if not seen.has(n):
				seen[n] = true
				todo.append(n)
	if not source and clutch:
		return "WAITING FOR POWER: a clutch on this line is open"
	return "HELD: a brake on this line is applied" if brake else ""


## One line saying what a machine is doing and, when it is not working, exactly why.
static func diagnose(sim: MechSim, cell: Vector2i) -> String:
	var b: Dictionary = sim.session.buildings[cell]
	var kind: String = b["kind"]
	if sim.fault_of(cell) != "":
		return "BLOCKED: " + sim.fault_of(cell)
	var r: Dictionary = sim.readings(cell)
	var src: Dictionary = r["source"]
	if kind == "custom_drive" and BuildingDB.drive_ratio(b) == 0.0:
		return "INCOMPLETE: fit two gears first"
	if BuildingDB.is_station(kind):
		var why: String = Processing.problem(sim.session.crusher_entry(cell))
		if why != "":
			return why
	if kind == "brake" and b.get("on", false):
		return "BRAKE ON: holding the shaft"
	if bool(r["stalled"]):
		if sim._out[(sim.net.node_of[cell] as Vector2i).x * MechSim.OUT + 5] == 2.0:
			return "OPPOSED: two power sources push this line in opposite directions. Turn one of them around or put a gear pair between them."
		if not src.is_empty() and float(src["demand"]) > float(src["stall"]):
			return "INSUFFICIENT TORQUE: the load needs %.0f N·m at the %s, which gives at most %.0f N·m" % [
				src["demand"], BuildingDB.display_name(src["kind"]).to_lower(), src["stall"]]
		return "INSUFFICIENT TORQUE: too much load behind this point"
	if bool(r["slipping"]):
		return "SLIPPING: more torque asked than this coupling can hold"
	if BuildingDB.like(kind) == "clutch" and not b.get("on", true):
		return "CLUTCH OPEN: the far side gets no power"
	if absf(float(r["rpm"])) < 0.5 and absf(float(r["rpm_in"])) < 0.5:
		if sim.net.hints.has(cell):
			return "NOT CONNECTED: " + String(sim.net.hints[cell])
		if src.is_empty():
			return "WAITING FOR POWER: no source reaches this machine" if not (sim.net.joined[cell] as Array).is_empty() else "NOT CONNECTED"
		var held: String = _held_by(sim, cell)
		if held != "":
			return held
		if src["kind"] == "crank" and float(src["input"]) == 0.0:
			return "WAITING FOR POWER: nobody is turning the crank"
		if BuildingDB.like(src["kind"]) == "waterwheel" and absf(float(src["input"])) < BuildingDB.WHEEL_MIN_FLOW:
			return "WAITING FOR POWER: the water here does not flow"
		if int(BuildingDB.INFO[src["kind"]]["source"]) >= BuildingDB.SOURCE_STEAM_CRANK and float(src["input"]) < 0.02:
			return "WAITING FOR POWER: the motor on this line gets no voltage" if BuildingDB.INFO[src["kind"]].get("wire", false) else "WAITING FOR FLUID: no oil under pressure reaches the motor on this line" if BuildingDB.INFO[src["kind"]].has("fluid") else "WAITING FOR FLUID: the steam machine on this line gets none"
		return "IDLE"
	if BuildingDB.is_station(kind) and absf(float(r["rpm"])) < RecipeDB.MIN_RPM:
		return "INSUFFICIENT TORQUE: too slow, it needs at least 5 rpm"
	return "PROCESSING" if BuildingDB.is_station(kind) else "RUNNING"
