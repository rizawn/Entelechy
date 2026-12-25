class_name ElSensors
extends RefCounted
## Sensors that measure instead of switching. Each feels the machine at its back and turns the reading into volts:
## 1 V at nothing, 9 V at the end of its scale, 0 V when it is broken or has no supply. So a program can tell an
## empty tank from a cut cable.

const OHM: float = 100.0 # behind its output
const LEAST_V: float = 8.0 # supply it needs
const LOW: float = 1.0
const HIGH: float = 9.0
const SHADE: float = 0.3 # light under a roof

## What it feels -> [name, ends of its scale to choose from, unit]
const SCALES: Dictionary = {
	"heat": ["Temperature", [1600.0, 400.0, 100.0], "°C"],
	"light": ["Light", [1.0], ""],
	"level": ["Level", [100.0], "%"],
	"pressure": ["Pressure", [100.0], "%"],
	"speed": ["Speed", [300.0, 1200.0], "rpm"],
	"position": ["Position", [1.0], ""],
	"piece": ["Piece", [1.0], ""],
	"current": ["Current", [10.0, 50.0, 250.0], "A"],
	"voltage": ["Voltage", [500.0, 50.0, 5000.0], "V"],
	"flow": ["Flow", [2.0, 10.0], "l/s"],
	"load": ["Weight", [100.0, 1000.0, 10000.0], "kg"],
}
const BEHIND: Dictionary = {"heat": "a furnace, kiln or boiler", "level": "a tank, boiler, crate, battery or silo", "pressure": "a boiler or steam line", "speed": "a turning machine", "position": "a valve, switch, clutch, brake or gearbox",
	"piece": "a belt, crate or rail", "current": "a machine with a cable", "voltage": "a machine with a cable", "flow": "a pump or a water pipe", "load": "a crate, pallet, belt or axis"}


static func full(kind: String, b: Dictionary) -> float:
	var all: Array = SCALES[BuildingDB.INFO[kind]["reads"]][1]
	return all[int(b.get("set", 0)) % all.size()]


## The machine it feels: the one behind it, or any other beside it. Light needs none.
static func target(plant: PlantSim, cell: Vector2i, b: Dictionary) -> Variant:
	var what: String = BuildingDB.INFO[b["kind"]]["reads"]
	if what == "light":
		return cell
	for turn: int in [2, 1, 3, 0]:
		var n: Vector2i = cell + BuildingDB.dir_of(int(b["rot"]) + turn)
		n = plant.session.covers.get(n, n)
		if plant.session.buildings.has(n) and value(plant, n, what) >= 0.0:
			return n
	return null


## The reading in its own unit, -1 when that machine has nothing of the kind.
static func value(plant: PlantSim, c: Vector2i, what: String) -> float:
	var b: Dictionary = plant.session.buildings[c]
	var kind: String = b["kind"]
	match what:
		"light":
			return plant.boards.light(c)
		"level":
			if BuildingDB.is_crate(kind):
				return 100.0 * Logistics.crate_total(b) / float(BuildingDB.CRATES[kind])
			if EraThree.el_of(kind).has("kj"):
				return 100.0 * float(b.get("charge", 0.0)) / (float(EraThree.el_of(kind)["kj"]) * 1000.0)
		"speed":
			return absf(plant.sim.rpm_of(c)) if BuildingDB.turns(kind) else -1.0
		"position":
			if BuildingDB.like(kind) == "gearbox":
				return float(b.get("gear", 0)) / (BuildingDB.GEARBOX.size() - 1)
			if EraThree.el_of(kind).get("type", "") == "contact":
				return float(b.get("in", false))
			return float(b.get("on", true)) if PlantSim.VALVES.has(kind) or BuildingDB.like(kind) in ["clutch", "brake"] else -1.0
		"current", "voltage":
			var p: CircuitNet.Part = plant.current.by_cell.get(c)
			return -1.0 if p == null or p.type in [CircuitNet.SENSOR, CircuitNet.HOUSING] else p.amps if what == "current" else absf(float(b.get("volts", 0.0)))
		"load":
			return RobotUnit.weight(b)
		"flow":
			return plant.boards.flow(c) if PlantSim.LINES["water"].has(kind) or BuildingDB.INFO[kind].has("lift") else -1.0
	return Sensors.value(plant, c, what)


## Volts at S with so many volts of supply.
static func volts(plant: PlantSim, cell: Vector2i, b: Dictionary, supply: float) -> float:
	if supply < LEAST_V:
		return 0.0
	if b.has("fixture"):
		return volts_for(int(b["fixture"]["p"]) / 100.0)
	var at: Variant = target(plant, cell, b)
	return 0.0 if at == null else volts_for(value(plant, at, BuildingDB.INFO[b["kind"]]["reads"]) / full(b["kind"], b))


static func volts_for(share: float) -> float:
	return LOW + (HIGH - LOW) * clampf(share, 0.0, 1.0)


## A byte as a controller reads it back into a reading; -1 when the sensor is broken.
static func from_byte(raw: int, end: float) -> float:
	var v: float = raw * EraFour.GIVES / 255.0
	return -1.0 if v < LOW * 0.5 else clampf((v - LOW) / (HIGH - LOW), 0.0, 1.0) * end


## The byte that stands for a share of the scale: for the programs in the book.
static func to_byte(share: float) -> int:
	return roundi(volts_for(share) / EraFour.GIVES * 255.0)


static func show(what: String, v: float) -> String:
	if what in ["piece", "position"]:
		return "yes" if v > 0.5 else "no"
	if what == "light":
		return "%.0f %%" % (v * 100.0)
	return "%s %s" % [String.num(v, 2 if absf(v) < 10.0 else 0), SCALES[what][2]]


static func text(plant: PlantSim, cell: Vector2i, b: Dictionary) -> String:
	var what: String = BuildingDB.INFO[b["kind"]]["reads"]
	var at: Variant = target(plant, cell, b)
	if at == null:
		return "FEELS NOTHING: put its back against %s" % BEHIND[what]
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	var where: String = "" if what == "light" else " at the %s" % BuildingDB.display_name(plant.session.buildings[at]["kind"]).to_lower()
	var now: String = "%s%s" % [show(what, value(plant, at, what)), where]
	if p == null:
		return "NOT CONNECTED: %s. Lead a sensor cable to a housing or controller" % now
	if absf(p.volts) < LEAST_V:
		return "NO SUPPLY: %.1f V between + and -, it needs %.0f" % [absf(p.volts), LEAST_V]
	return "MEASURING: %s, %.1f V at S" % [now, p.va]
