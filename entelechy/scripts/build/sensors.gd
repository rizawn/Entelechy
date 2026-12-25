class_name Sensors
extends RefCounted
## What the switches of a control circuit feel in the machine beside them. Each closes at its set
## point and lets go only some way below it, so that it does not chatter.

## What it feels -> [set points, how far below it lets go, unit].
const SETS: Dictionary = {
	"level": [[95.0, 75.0, 50.0, 25.0], 0.3, "% full"],
	"pressure": [[80.0, 60.0, 40.0, 20.0], 0.7, "% pressure"],
	"heat": [[1000.0, 1200.0, 1400.0, 80.0], 0.9, " °C"],
	"speed": [[60.0, 120.0, 180.0, 240.0], 0.85, " rpm"],
	"piece": [[1.0], 1.0, ""],
}


static func set_point(kind: String, b: Dictionary) -> float:
	var all: Array = SETS[BuildingDB.INFO[kind]["senses"]][0]
	return all[int(b.get("set", 0)) % all.size()]


## The machine it looks at: the one behind it, or any other beside it that it can feel.
static func target(plant: PlantSim, cell: Vector2i, b: Dictionary) -> Variant:
	for turn: int in [2, 1, 3, 0]:
		var n: Vector2i = cell + BuildingDB.dir_of(int(b["rot"]) + turn)
		n = plant.session.covers.get(n, n)
		if plant.session.buildings.has(n) and value(plant, n, BuildingDB.INFO[b["kind"]]["senses"]) >= 0.0:
			return n
	return null


## The reading, -1 when this machine has nothing of the kind.
static func value(plant: PlantSim, c: Vector2i, what: String) -> float:
	var b: Dictionary = plant.session.buildings[c]
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	match what:
		"level":
			return 100.0 * float(b.get("water", 0.0)) / float(info["litres"]) if info.has("litres") else -1.0
		"pressure":
			return 100.0 * PlantSim.pressure(b) if info.has("joules") else -1.0
		"heat":
			return float(PlantText.degrees(b)) if info.has("fire") else -1.0
		"speed":
			return absf(plant.sim.rpm_of(c)) if BuildingDB.turns(b["kind"]) else -1.0
	if Rails.is_track(b["kind"]):
		return float(plant.trains.stands_on(c))
	if BuildingDB.is_crate(b["kind"]):
		return float(Logistics.crate_total(b) >= int(BuildingDB.CRATES[b["kind"]]))
	return float(not (b.get("items", []) as Array).is_empty()) if BuildingDB.MOVERS.has(b["kind"]) else -1.0


static func reads(plant: PlantSim, cell: Vector2i, b: Dictionary, was: bool) -> bool:
	var at: Variant = target(plant, cell, b)
	if at == null:
		return false
	var what: String = BuildingDB.INFO[b["kind"]]["senses"]
	var goal: float = set_point(b["kind"], b)
	return value(plant, at, what) >= goal * (float(SETS[what][1]) if was else 1.0)


static func text(plant: PlantSim, cell: Vector2i, b: Dictionary) -> String:
	var what: String = BuildingDB.INFO[b["kind"]]["senses"]
	var at: Variant = target(plant, cell, b)
	if at == null:
		return "NOT CONNECTED: put its back against %s" % {"level": "a tank or boiler", "pressure": "a boiler or steam line", "heat": "a furnace, kiln or boiler", "speed": "a turning machine", "piece": "a belt or crate"}[what]
	var name: String = BuildingDB.display_name(plant.session.buildings[at]["kind"]).to_lower()
	if what == "piece":
		return "%s: %s" % ["WORKED" if b.get("in", false) else "AT REST", name]
	return "%s: %.0f%s at the %s, set to %.0f" % ["WORKED" if b.get("in", false) else "AT REST", value(plant, at, what), SETS[what][2], name, set_point(b["kind"], b)]
