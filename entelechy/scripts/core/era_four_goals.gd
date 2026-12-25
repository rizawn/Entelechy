class_name EraFourGoals
extends RefCounted
## Goals about electronics that are read off the running boards and machines. Quests asks for them by id.

const IDS: PackedStringArray = ["works", "boot", "sense", "watch"]


static func have(id: String, _s: GameSession, sim: MechSim) -> int:
	var best: int = 0
	var boards: Electronics = sim.plant.boards
	for c: Vector2i in boards.runs:
		var r: Object = boards.runs[c]
		match id:
			"works": # a made board in a housing, with current, and nothing burnt on it
				if r is ElHouse and not r.bench and r.b.has("made") and r.fed() and float(r.b.get("took", 0.0)) > 0.005 and not (r as ElHouse).c.parts.any(func(p: Dictionary) -> bool: return p.get("burnt", false)):
					best = 1
			"boot":
				if r is ElComputer and r.on and float(r.cpu.of("count")) > 0.0:
					best = 1
			"sense": # a program looked at a pin that a working sensor hangs on
				if r is ElBrain and r.fed() and range(4).any(func(k: int) -> bool: return int(r.cpu.m[Processor.IN + 2 + k]) >= 20) and boards.has_sensor(c):
					best = 1
			"watch":
				if r is ElStation:
					best = maxi(best, (r as ElStation).now.keys().filter(func(line: String) -> bool: return float(r.age[line]) < ElStation.STALE_S).size())
	return best
