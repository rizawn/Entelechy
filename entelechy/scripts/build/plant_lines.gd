class_name PlantLines
extends RefCounted
## What the line view (N) shows of steam, water and current: who is joined to whom, and how well it goes.


## Cell -> [colour, [cells it is joined to]]. `medium` is steam, water or wire.
static func of(plant: PlantSim, medium: String) -> Dictionary:
	var out: Dictionary = {}
	var s: GameSession = plant.session
	for c: Vector2i in s.buildings:
		var b: Dictionary = s.buildings[c]
		var part: bool = BuildingDB.INFO[b["kind"]].has("wire") if medium == "wire" else PlantSim.has(b["kind"], medium)
		if not part:
			continue
		var to: Array[Vector2i] = [] if medium == "wire" else plant._mates(c, medium)
		for l: Dictionary in b.get("links", []):
			if BuildingDB.LINKS[l["item"]] == medium:
				to.append(l["to"])
		var full: float = clampf(float(b.get("volts", 0.0)) / PilotCurrent.VOLTS, 0.0, 1.0) if medium == "wire" \
			else 1.0 if b["kind"] == "water_intake" else clampf(float(b.get(medium, 0.0)) / maxf(PlantSim.capacity(b, medium), 0.001), 0.0, 1.0)
		out[c] = [Color(1.0, 0.25, 0.15).lerp(Color(1.0, 0.85, 0.2), full * 2.0) if full < 0.5 else Color(1.0, 0.85, 0.2).lerp(Color(0.3, 0.9, 0.45), full * 2.0 - 1.0), to]
	return out
