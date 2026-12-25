class_name EraFiveGoals
extends RefCounted
## Goals of Era V: which official blueprints a drawing proves, and what is read off the running boards.

## Goal ids that are read from the running works, all of them kinds of "a board from a drawing at work".
const IDS: PackedStringArray = ["board_works", "board_motor", "two_boards", "five_boards"]


## Every blueprint whose signals a sheet has, by name and direction, and whose usual tests it passes. It does not
## matter what it is made of or whether it began as a copy: a circuit that does the same is the same.
## A copy made with other settings, so with other signals, is measured by the tests that belong to those: of, v.
static func proves(sheet: Dictionary, of: String = "", with: Dictionary = {}) -> PackedStringArray:
	var out: PackedStringArray = []
	var own: Array = _signals(sheet)
	var flat: Dictionary = {}
	for id: String in BlueprintBook.all():
		var v: Dictionary = BlueprintBook.values(id, {})
		if _signals_of(id) != own:
			if id != of or _signals(Modules.sheet_of(id, 0, BlueprintBook.values(id, with))) != own:
				continue
			v = BlueprintBook.values(id, with)
		if flat.is_empty():
			flat = SheetFlat.of(sheet)
		if BlueprintBook.tests(id, v).all(func(t: Dictionary) -> bool: return SheetBench.check(sheet, t, flat)["ok"]):
			out.append(id)
	return out


static func _signals(sheet: Dictionary) -> Array:
	var out: Array = (sheet["ports"] as Array).map(func(q: Dictionary) -> String: return "%s %s" % [q["d"], q["n"]])
	out.sort()
	return out


static var _known: Dictionary = {}


static func _signals_of(id: String) -> Array:
	if not _known.has(id):
		_known[id] = _signals(Modules.sheet_of(id, 0, BlueprintBook.values(id, {})))
	return _known[id]


static func have(id: String, s: GameSession, sim: MechSim) -> int:
	var n: int = 0
	for c: Vector2i in sim.plant.boards.runs:
		var r: ElHouse = sim.plant.boards.runs[c] as ElHouse
		if r == null or r.bench or not r.fed() or float(r.b.get("took", 0.0)) <= 0.005 or not s.buildings.has(c):
			continue
		if id == "board_motor" and not _drives(s, sim, c):
			continue
		for made: Array in ElRack.all_in(r.b):
			n += int(Designs.of(made[0]).has("from") and not (made[1] as Array).any(func(p: Dictionary) -> bool: return p.get("burnt", false)))
	return n


## Whether a motor drive that turns something hangs on a signal of this housing.
static func _drives(s: GameSession, sim: MechSim, c: Vector2i) -> bool:
	for n: Vector2i in s.buildings:
		var b: Dictionary = s.buildings[n]
		if b["kind"] == "motor_drive" and absf(float(b.get("duty", 0.0))) > 0.05 and sim.plant.current.by_cell.has(n) and sim.plant.current.by_cell[n].va > 1.0:
			if (b.get("links", []) as Array).any(func(l: Dictionary) -> bool: return l["to"] == c) or (s.buildings[c].get("links", []) as Array).any(func(l: Dictionary) -> bool: return l["to"] == n):
				return true
	return false
