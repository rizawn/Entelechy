class_name CircuitText
extends RefCounted
## What electrical parts say about themselves, in words.


## 0 dead, 1 at its rated volts: for the line view and the lamps on machines.
static func health(c: Circuits, cell: Vector2i) -> float:
	var p: CircuitNet.Part = c.by_cell.get(cell)
	if p == null or p.zone == null or p.zone.sources.is_empty():
		return 0.0
	var top: float = 48.0
	for s: CircuitNet.Part in p.zone.sources:
		top = maxf(top, s.el["v"])
	if p.zone.ac and absf(float(p.b.get("volts", 0.0))) > top * 1.2:
		top = 3300.0
	return clampf(float(p.b.get("volts", 0.0)) / top, 0.0, 1.0)


static func diagnose(c: Circuits, cell: Vector2i, b: Dictionary) -> String:
	var p: CircuitNet.Part = c.by_cell.get(cell)
	var el: Dictionary = EraThree.el_of(b["kind"])
	if b.get("tripped", false):
		if el.has("amps"):
			return "%s OPEN: too much current passed. Take a load off, then click to set it again" % ("RELAY" if b["kind"] == "overload_relay" else "FUSE" if el.get("drive") == "trip" or b["kind"] == "fuse_module" else "BREAKER")
		return "BURNT OUT: click it with a copper coil to wind it again" if not el["type"] in ["load", "draw"] else "BURNT OUT: click it with copper wire to mend it"
	if not CircuitNet.conducts(b):
		return "SWITCHED OFF"
	if BuildingDB.group(b["kind"]) == "Electronics" and (p == null or (p.fault == "" and p.zone.fault == "" and not p.left_out)):
		return ElText.diagnose(c.plant, cell, b)
	if p == null:
		return "NOT CONNECTED: tie a cable to it"
	if p.fault != "":
		return p.fault
	if p.zone.fault != "":
		return p.zone.fault
	if p.left_out:
		return "WRONG CURRENT: it needs %s" % ("alternating current" if CircuitNet.NEEDS_AC.has(p.type) else "direct current")
	if BuildingDB.INFO[b["kind"]].has("senses"):
		return Sensors.text(c.plant, cell, b)
	match p.type:
		CircuitNet.CONTACT:
			if p.el["drive"] == "coil":
				return "%s: coil has %.0f of %.0f V" % ["WORKED" if b.get("in", false) else "AT REST", p.volts, p.el["v"]]
			return "%s, %.1f A pass" % ["CLOSED" if b.get("in", false) != (p.el["drive"] == "trip" or b["kind"] == "emergency_stop") else "OPEN", p.amps]
		CircuitNet.BATTERY:
			var full: float = float(b.get("charge", 0.0)) / (float(p.el["kj"]) * 10.0)
			return "%s: %.0f %% full" % ["EMPTY" if full < 0.5 else "CHARGING" if p.watts > 0.5 else "GIVING" if p.watts < -0.5 else "WAITING", full]
	var net: Dictionary = c.island(cell)
	if net["source"] == "":
		return "WAITING FOR POWER: no source reaches it"
	if float(net["cap"]) < 1.0:
		return "WAITING FOR POWER: the %s stands still" % EraThree.name_of(net["source"]).to_lower()
	if p.type in [CircuitNet.DC_MOTOR, CircuitNet.MOTOR, CircuitNet.MOTOR3]:
		if p.lame:
			return "PHASE MISSING: it needs all three wires"
		if absf(p.volts) < float(p.el["v"]) * 0.75:
			return "LOW VOLTAGE: %.0f of %.0f V. Its torque falls with the square of that" % [absf(p.volts), p.el["v"]] if p.type != CircuitNet.DC_MOTOR else "LOW VOLTAGE: %.0f of %.0f V" % [absf(p.volts), p.el["v"]]
		if float(b.get("hot", 0.0)) > 1.4:
			return "OVERHEATING: more current than its winding stands"
	if net.get("over", false):
		return "OVERLOAD: %.0f W asked for, %.0f W available. The voltage drops for everyone" % [net["wanted"], net["cap"]]
	if CircuitNet.SOURCES.has(p.type):
		return "GIVING %.0f W" % p.watts if p.watts > 0.5 else "READY: nothing draws current"
	return "LIVE" if p.amps > 0.001 else "LIVE: nothing draws current here"


## Volts and amperes of its rating plate, nothing for a part that only passes current on.
static func plate(kind: String) -> Vector2:
	var el: Dictionary = EraThree.el_of(kind)
	if not el.has("v") or not (el.has("w") or el.has("va")) or el["type"] == "contact":
		return Vector2.ZERO
	return Vector2(el["v"], float(el.get("va", float(el.get("w", 0.0)) / float(el.get("eff", 1.0)))) / float(el["v"]) / (sqrt(3.0) if String(el["type"]).ends_with("3") else 1.0))


## Lines for the inspector.
static func lines(c: Circuits, cell: Vector2i, out: Array[String]) -> void:
	if BuildingDB.group(c.plant.session.buildings[cell]["kind"]) == "Electronics":
		ElText.lines(c.plant, cell, out)
		return
	var p: CircuitNet.Part = c.by_cell.get(cell)
	if p == null:
		return
	var el: Dictionary = p.el
	var net: Dictionary = c.island(cell)
	var kind: String = "%s" % ("%.1f Hz" % net["hz"] if net["ac"] else "direct current")
	match p.type:
		CircuitNet.JOINT:
			out.append("%.1f V, %.1f A here, %s" % [p.b.get("volts", 0.0), p.amps, kind])
		CircuitNet.TRAFO, CircuitNet.TRAFO3:
			out.append("%.0f V in, %.0f V out, %.1f A out, %.0f of %.0f VA" % [absf(p.volts), c.between(p, 2 if p.type == CircuitNet.TRAFO else 3, 3 if p.type == CircuitNet.TRAFO else 4), p.amps, p.va, el["va"]])
		CircuitNet.CHARGER:
			out.append("%.0f V in, %.0f W taken, %.0f W given at %.0f V" % [absf(p.volts), p.watts, p.va, c.between(p, 2, 3)])
		CircuitNet.CONTACT:
			out.append("%.1f A through its contacts" % p.amps)
		CircuitNet.BATTERY:
			out.append("%.1f V, %.1f A %s, %.0f of %.0f kJ" % [absf(p.volts), p.amps, "going in" if p.watts > 0.0 else "coming out", float(p.b.get("charge", 0.0)) / 1000.0, el["kj"]])
		_:
			out.append("%.1f V, %.2f A, %.0f W, %s" % [absf(p.volts), p.amps, absf(p.watts), kind])
			if net["ac"] and p.va > 1.0 and not Settings.electrical_help:
				out.append("Power factor %.2f, %.0f VA" % [clampf(absf(p.watts) / p.va, 0.0, 1.0), p.va])
	if float(p.b.get("hot", 0.0)) > 0.2 and (el.has("amps") or el.has("rpm")):
		out.append("Winding or wire at %.0f %% of the heat it stands" % (float(p.b["hot"]) / (1.3 if el.has("amps") else Circuits.BURN) * 100.0))
	if el.has("rpm"):
		out.append("Rated %.0f V, %.0f W, %.0f rpm" % [el["v"], el["w"], el["rpm"]])
	elif el.has("sets"):
		out.append("Set to %s" % setting(p.kind, p.b))
	if BuildingDB.like(p.kind) in ["electric_meter", "small_dynamo", "steam_converter", "fuse_module"] or BuildingDB.group(p.kind) in ["Meters", "Switchgear"] or p.type == CircuitNet.JOINT:
		out.append("%d source%s can give %.0f W, %d load%s for %.0f W" % [net["sources"], "" if net["sources"] == 1 else "s", net["cap"], net["loads"], " asks" if net["loads"] == 1 else "s ask", net["wanted"]])
		out.append("Delivered %.0f W, lost on the way %.0f W, still free %.0f W" % [net["used"], maxf(net["given"] - net["used"], 0.0), maxf(net["cap"] - net["given"], 0.0)])
	if not Settings.electrical_help:
		for l: Dictionary in p.b.get("links", []):
			if EraThree.CABLES.has(l["item"]):
				var ohm: float = float(EraThree.CABLES[l["item"]]["ohm"]) * int(l["n"])
				out.append("%s, %d m: %.3f ohm a core, %.1f A, drops %.2f V, %.1f W lost a core" % [ItemDB.item_name(l["item"]), l["n"], ohm, l.get("amps", 0.0), ohm * float(l.get("amps", 0.0)), ohm * float(l.get("amps", 0.0)) ** 2])


## What a meter's dial says.
static func reading(p: CircuitNet.Part) -> String:
	match String(BuildingDB.INFO[p.kind]["shows"] if p.index < 0 else EraThreeParts.PARTS[p.kind].get("shows", "")):
		"V":
			return "%.1f V" % p.volts
		"A":
			return "%.2f A" % p.amps
		"W":
			return "%.0f W" % p.watts
		"Hz":
			return "%.1f Hz" % (p.zone.hz if p.zone != null and p.zone.ac and p.volts > 1.0 else 0.0)
		"pf":
			return "%.2f" % (clampf(p.watts / p.va, 0.0, 1.0) if p.va > 1.0 else 1.0)
		"kJ":
			return "%.1f kJ" % (float(p.b.get("sum", 0.0)) / 1000.0)
	return ""


## Where a meter's needle stands, 0 to 1. Volts and amperes change their range by themselves.
static func needle(p: CircuitNet.Part) -> float:
	if p.type == CircuitNet.DRIVE: # what it gives of what it can
		return p.va / float(p.el["w"])
	match String(BuildingDB.INFO[p.kind].get("shows", "")):
		"V":
			return p.volts / (500.0 if p.volts < 500.0 else 5000.0)
		"A":
			return p.amps / (20.0 if p.amps < 20.0 else 200.0)
		"W":
			return p.watts / (3000.0 if p.watts < 3000.0 else 30000.0)
		"Hz":
			return p.zone.hz / 100.0 if p.zone != null and p.zone.ac else 0.0
		"pf":
			return p.watts / p.va if p.va > 1.0 else 1.0
	return 0.0


static func setting(kind: String, b: Dictionary) -> String:
	var el: Dictionary = EraThree.el_of(kind)
	var k: int = int(b.get("set", 0))
	if BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("govern"):
		var rpm: int = BuildingDB.INFO[kind]["govern"][k % (BuildingDB.INFO[kind]["govern"] as Array).size()]
		return "%d rpm" % rpm if rpm > 0 else "full steam"
	if BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("senses"):
		return "%.0f%s" % [Sensors.set_point(kind, b), Sensors.SETS[BuildingDB.INFO[kind]["senses"]][2]]
	if BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("reads"):
		return "up to %s" % ElSensors.show(BuildingDB.INFO[kind]["reads"], ElSensors.full(kind, b))
	if BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("sets"):
		return ("%s %s" % [BuildingDB.INFO[kind]["sets"][k % (BuildingDB.INFO[kind]["sets"] as Array).size()], BuildingDB.INFO[kind]["unit"] if BuildingDB.INFO[kind].get("unit") is String else ""]).strip_edges()
	if el.has("steps"):
		return "%.0f ohm" % el["steps"][k % (el["steps"] as Array).size()]
	if el.has("sets"):
		return "%s %s" % [el["sets"][k % (el["sets"] as Array).size()], "s" if el.has("delay") else "A"]
	return "%.0f s" % (float(el["delay"]) * (k % 4 + 1)) if el.has("delay") else ""


## How many settings a part has, 0 for none.
static func settings(kind: String) -> int:
	var el: Dictionary = EraThree.el_of(kind)
	if BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("govern"):
		return (BuildingDB.INFO[kind]["govern"] as Array).size()
	if BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("senses"):
		return (Sensors.SETS[BuildingDB.INFO[kind]["senses"]][0] as Array).size()
	if BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("reads"):
		var ends: int = (ElSensors.SCALES[BuildingDB.INFO[kind]["reads"]][1] as Array).size()
		return ends if ends > 1 else 0
	if BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("sets"):
		return (BuildingDB.INFO[kind]["sets"] as Array).size()
	return (el.get("steps", el.get("sets", [])) as Array).size() if el.has("steps") or el.has("sets") else 4 if el.has("delay") else 0
