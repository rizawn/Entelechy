class_name Challenges
extends RefCounted
## Tasks for the engineer: a yard with a floor that carries everything, a depot, all knowledge and one aim. An aim looks at
## what the simulation measured: pieces that machines made, water that stands in tanks, energy that was used. Nothing
## else ends a challenge. The aims lie above what the layout of the book reaches by itself (tests/challenge_rates.gd).
##
## An aim is [kind, what, how much, minutes]:
##   made   pieces a minute of a good, on the mean of the last minutes       count  pieces made by machines since the start
##   tanks  litres in tanks, held for these minutes                          under  mean W of a book of FactoryStats, at most
##   moves  moves of robots since the start

const YARD: Rect2i = Rect2i(-12, -10, 26, 22)
const LIST: Dictionary = {
	"plate": {"name": "Plate for the bridge", "text": "The bridge builders wait for steel plate. Ore, limestone and coke lie in the depot. Smelt, refine and roll it, and keep the line going.",
		"aims": [["made", "steel_plate", 15.0, 5]], "gold": 45, "from": ["BP-220"], "times": 2,
		"goods": {"iron_ore": 400, "limestone": 120, "coke": 1200, "coal": 600, "filled_bucket": 10}},
	"water": {"name": "Water for the works", "text": "The works want a store that does not run dry. Raise the water of the river into tanks with a pump that makes its own steam, and hold it there.",
		"aims": [["tanks", "", 500, 5]], "gold": 30, "from": ["BP-216"], "times": 2, "goods": {"coal": 200, "filled_bucket": 4}, "river": true},
	"boards": {"name": "Six boards by the evening", "text": "Six circuit boards of the kind you design yourself, or one from the library, made from blank to test by machines.",
		"aims": [["count", "", 6, 0]], "gold": 60, "from": ["BP-232"], "times": 1, "goods": {"coal": 400, "copper_clad_board": 20, "etch_resist": 20, "solder_mask": 20, "solder_paste": 20, "ic_nand": 40, "design_desk": 1, "electronics_workbench": 1, "filled_bucket": 10}},
	"lean": {"name": "The lean line", "text": "Copper plate from ore, with little steam. Every shaft that turns for nothing and every machine that waits costs coal: the measure is the heat that all engines together used.",
		"aims": [["made", "copper_plate", 5.0, 5], ["under", "steam used", 1800.0, 5]], "gold": 40, "from": ["BP-214"], "times": 2, "goods": {"ore": 600, "gears": 6, "coal": 400, "filled_bucket": 10}},
	"robot": {"name": "The night shift", "text": "Mounting rails without a hand on them: a robot feeds a press and empties it. Let it run on its own.",
		"aims": [["made", "mounting_rail", 45.0, 4], ["moves", "", 100, 0]], "gold": 60, "from": ["BP-241"], "times": 2, "goods": {"steel_sheet": 200, "coal": 400, "filled_bucket": 10}},
}


## Everything in the depot: the parts of the layouts it can be done with, half as many belts and pipes again, and goods.
static func depot(id: String) -> Dictionary:
	var out: Dictionary = {}
	for site: String in LIST[id]["from"]:
		var cost: Dictionary = Blueprints.cost(SiteText.read(PlanBook.text(site, PlanBook.values(site, {}))).plan("Depot", true))
		for item: String in cost:
			if not BuildingDB.is_structure(item):
				out[item] = int(out.get(item, 0)) + int(cost[item]) * int(LIST[id]["times"])
	for item: String in ["conveyor", "hopper", "shaft", "junction", "crate", "splitter", "water_pipe", "steam_pipe"]:
		out[item] = maxi(int(out.get(item, 0)), 10) * 3 / 2
	out.merge({"wrench": 1, "trowel": 1})
	for item: String in LIST[id]["goods"]:
		out[item] = int(out.get(item, 0)) + int(LIST[id]["goods"][item])
	return out


## A new world of this kind: all is known, the yard is laid, the depot stands at its edge.
static func open(s: GameSession, id: String) -> void:
	s.challenge = {"id": id, "held": 0.0, "done": 0.0}
	WorldRules.know(s, 99)
	var gen: WorldGen = s.make_gen()
	var at: Vector2i = YARD.position
	if LIST[id].has("river"): # the yard lies beside the water
		at = Vector2i(roundi(WorldGen.RIVER_X - WorldGen.RIVER_HALF) - YARD.size.x - 3, YARD.position.y)
	var floor_y: float = WorldGen.TERRACE_Y if LIST[id].has("river") else WorldGen.PLATEAU_H
	for x in YARD.size.x + 1: # one level, so that a line can go anywhere
		for z in YARD.size.y + 1:
			if gen.height(at.x + x, at.y + z) != floor_y:
				s.terrain[at + Vector2i(x, z)] = floor_y
	for x in YARD.size.x:
		for z in YARD.size.y:
			var c: Vector2i = at + Vector2i(x, z)
			s.structures[BuildParts.key_of("reinforced_foundation", c, 0, 0)] = {"kind": "reinforced_foundation", "rot": 0, "y": floor_y + 0.15}
	for chunk: Vector2i in _chunks(at):
		for r: Dictionary in gen.chunk_resources(chunk):
			if Rect2(at, YARD.size).grow(3.0).has_point(Vector2(r["pos"].x, r["pos"].z)):
				s.depleted[r["id"]] = 0
	s.focus = Vector3(at.x + YARD.size.x * 0.5, floor_y, at.y + YARD.size.y * 0.5)
	_store(s, at, depot(id))
	s.dirty = true


static func _chunks(at: Vector2i) -> Array:
	var out: Array = []
	var a: Vector2i = WorldGen.chunk_of(Vector3(at.x - 4, 0, at.y - 4))
	var b: Vector2i = WorldGen.chunk_of(Vector3(at.x + YARD.size.x + 4, 0, at.y + YARD.size.y + 4))
	for x in range(a.x, b.x + 1):
		for z in range(a.y, b.y + 1):
			out.append(Vector2i(x, z))
	return out


## Steel crates along the north edge of the yard; machines and tools go into the bag as long as there is room.
static func _store(s: GameSession, at: Vector2i, goods: Dictionary) -> void:
	var rest: Array = []
	for item: String in goods:
		if not ItemDB.is_item(item):
			continue
		var n: int = int(goods[item])
		if BuildingDB.is_placeable(item) or ItemDB.group(item) == "tool":
			n -= s.inventory.add(item, n) if s.inventory.slots.count(null) > 4 or not BuildingDB.is_placeable(item) else 0
		if n > 0:
			rest.append([item, n])
	var x: int = 0
	var b: Dictionary = {}
	for r: Array in rest:
		while r[1] > 0:
			if b.is_empty() or Logistics.crate_room(b, r[0], true) == 0 or (b["items"] as Dictionary).size() >= 6:
				b = {"kind": "steel_crate", "rot": 1, "items": {}}
				s.buildings[at + Vector2i(x, 0)] = b
				x += 1
			var n: int = mini(r[1], Logistics.crate_room(b, r[0], true))
			b["items"][r[0]] = int(b["items"].get(r[0], 0)) + n
			r[1] -= n


## [{text, now, want, ok}] of the running challenge.
static func aims(sim: MechSim) -> Array[Dictionary]:
	var s: GameSession = sim.session
	var out: Array[Dictionary] = []
	for a: Array in LIST[s.challenge["id"]]["aims"]:
		var now: float = 0.0
		var ok: bool = false
		var text: String = ""
		match String(a[0]):
			"made", "under":
				var row: PackedFloat32Array = (sim.stats.made if a[0] == "made" else sim.stats.history).get(a[1], PackedFloat32Array())
				var last: Array = Array(row).slice(-int(a[3]) * 6)
				now = 0.0 if last.is_empty() else last.reduce(func(x: float, y: float) -> float: return x + y, 0.0) / last.size()
				var long: bool = last.size() >= int(a[3]) * 6
				ok = long and (now >= float(a[2]) if a[0] == "made" else now <= float(a[2]))
				text = "%s: %s a minute, on the mean of %d minutes" % [ItemDB.item_name(a[1]), String.num(a[2], 1), a[3]] if a[0] == "made" else "%s: at most %.0f W, on the mean of %d minutes" % [String(a[1]).capitalize(), a[2], a[3]]
			"count", "moves":
				for key: String in s.stats:
					if key == "robot_moves" if a[0] == "moves" else key.begins_with("made:board_d") and key != "made:board_d0":
						now += int(s.stats[key])
				ok = now >= int(a[2])
				text = "%s: %d" % ["Boards made by machines" if a[0] == "count" else "Moves of robots", a[2]]
			"tanks":
				for c: Vector2i in s.buildings:
					if BuildingDB.like(s.buildings[c]["kind"]) == "water_tank":
						now += float(s.buildings[c].get("water", 0.0))
				ok = now >= float(a[2])
				text = "Water in tanks: %d litres, for %d minutes" % [a[2], a[3]]
		out.append({"text": text, "now": now, "want": a[2], "ok": ok, "hold": int(a[3]) * 60 if a[0] == "tanks" else 0})
	return out


## Every half second of play. The words for the player when it has just been reached, "" else.
static func watch(sim: MechSim, delta: float) -> String:
	var c: Dictionary = sim.session.challenge
	if c.is_empty() or float(c["done"]) > 0.0:
		return ""
	var all: Array[Dictionary] = aims(sim)
	c["held"] = float(c["held"]) + delta if all.all(func(a: Dictionary) -> bool: return a["ok"]) else 0.0
	if float(c["held"]) <= 0.0 or all.any(func(a: Dictionary) -> bool: return float(c["held"]) < a["hold"]):
		return ""
	c["done"] = maxf(sim.session.play_seconds, 1.0)
	sim.session.dirty = true
	return "Challenge done: %s, %s" % [LIST[c["id"]]["name"], result(c)]


static func result(c: Dictionary) -> String:
	var minutes: float = float(c["done"]) / 60.0
	return "in %.0f minutes%s" % [minutes, ", faster than the %d of the works office" % LIST[c["id"]]["gold"] if minutes <= LIST[c["id"]]["gold"] else ""]


## For the corner of the screen and the journal.
static func text(sim: MechSim) -> String:
	var c: Dictionary = sim.session.challenge
	var lines: PackedStringArray = ["%s%s" % [LIST[c["id"]]["name"], ": done " + result(c) if float(c["done"]) > 0.0 else ""]]
	for a: Dictionary in aims(sim):
		lines.append("[%s] %s  (now %s)" % ["x" if a["ok"] or float(c["done"]) > 0.0 else " ", a["text"], String.num(a["now"], 1)])
	if float(c["held"]) > 0.0 and float(c["done"]) == 0.0:
		lines.append("Held for %d s" % int(c["held"]))
	return "\n".join(lines)


static func read(v: Variant) -> Variant:
	if not v is Dictionary or not LIST.has(v.get("id", "")) or not GameSession._number(v.get("held", 0.0), 1.0e9) or not GameSession._number(v.get("done", 0.0), 1.0e9):
		return null
	return {"id": v["id"], "held": absf(float(v.get("held", 0.0))), "done": absf(float(v.get("done", 0.0)))}
