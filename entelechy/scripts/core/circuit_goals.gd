class_name CircuitGoals
extends RefCounted
## Goals about current, measured on the running circuits. Quests asks for them by id.

const IDS: PackedStringArray = ["volts", "watts", "kilowatt", "glow", "dc", "hertz", "induction", "three", "transform", "far", "cabinet", "stored", "hydro", "central"]
const TAKES: Array = [CircuitNet.LOAD, CircuitNet.DRAW, CircuitNet.DC_MOTOR, CircuitNet.MOTOR, CircuitNet.MOTOR3]


static func have(id: String, s: GameSession, sim: MechSim) -> int:
	var sum: float = 0.0
	if id == "hydro":
		for c: Vector2i in sim.net.node_of:
			if s.buildings[c]["kind"] == "hydro_turbine":
				sum += float(sim.readings(c)["source"].get("own", 0.0))
		return int(sum)
	if id == "stored":
		for b: Dictionary in s.buildings.values():
			sum += float(b.get("charge", 0.0)) / 1000.0
		return int(sum)
	if id == "cabinet":
		for b: Dictionary in s.buildings.values():
			if b["kind"] == "control_cabinet" and b.has("board") and (b["board"]["wires"] as Array).size() >= 4:
				sum = maxf(sum, (b["board"]["parts"] as Array).size())
		return int(sum)
	for p: CircuitNet.Part in sim.plant.current.parts:
		var taken: float = p.watts if TAKES.has(p.type) else 0.0
		match id:
			"volts":
				sum = maxf(sum, float(taken > 5.0 and p.kind == "electric_lamp"))
			"watts", "kilowatt", "central":
				sum += taken
			"glow":
				sum = maxf(sum, float(p.index >= 0 and p.type == CircuitNet.LOAD and taken > 2.0 and EraThreeParts.PARTS[p.kind]["sign"] == "lamp"))
			"dc":
				sum += taken if p.type == CircuitNet.DC_MOTOR and absf(p.volts) > 90.0 else 0.0
			"hertz":
				sum += taken if p.zone != null and p.zone.ac and absf(p.zone.hz - 50.0) <= 3.0 else 0.0
			"induction":
				sum += taken if p.type in [CircuitNet.MOTOR, CircuitNet.MOTOR3] else 0.0
			"three":
				sum = maxf(sum, float(p.type == CircuitNet.MOTOR3 and p.volts > 300.0 and absf(p.omega) > 8.0))
			"transform":
				sum += p.va if p.type in [CircuitNet.TRAFO, CircuitNet.TRAFO3] else 0.0
			"far":
				sum += p.va if p.type == CircuitNet.TRAFO3 and float(p.el["from"]) > 1000.0 else 0.0
	return int(sum)
