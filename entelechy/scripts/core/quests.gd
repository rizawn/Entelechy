class_name Quests
extends RefCounted
## The roadmap: Era I has seven stages, each with goals that are checked against what the player
## really did (GameSession.stats) and what the machines really do (MechSim). Finishing a stage
## unlocks the machines of the next. Creative worlds have everything unlocked and no goals.
## Eras II to V are announced, not playable, in this version.

## goal: [id, text, stat or "live", needed amount]
const TIERS: Array[Dictionary] = [
	{"name": "Primitive workshop", "unlocks": ["workbench", "crank", "shaft", "crusher", "load", "foundation", "post", "wall_log", "fence", "gate", "floor_stone", "ramp_stone"],
		"why": "Hands and raw materials. A crank turns muscle into rotation.",
		"goals": [
			["wood", "Chop trees: gather 12 wood", "gathered:wood", 12],
			["stone", "Quarry rocks: gather 8 stone", "gathered:stone", 8],
			["ore", "Mine a deposit: gather 5 ore", "gathered:ore", 5],
			["bench", "Build a workbench (I or Tab opens the inventory)", "crafted:workbench", 1],
			["crank", "Craft a hand crank", "crafted:crank", 1],
			["crusher", "Craft a crusher", "crafted:crusher", 1]]},
	{"name": "Manual mechanics", "unlocks": ["gears", "sawmill", "crate_small", "beam", "brace", "roof", "floor", "wall", "half_wall", "doorway", "railing", "stairs", "ramp"],
		"why": "Torque times speed is power. Your arm gives a fixed amount of it.",
		"goals": [
			["turn", "Place crank, shaft and crusher in one line and turn the crank", "live", 1],
			["crush", "Crush 6 ore by hand", "made:crushed_ore", 6]]},
	{"name": "Mechanical transmission", "unlocks": ["gearbox", "junction", "pulley", "crate", "sifter", "grinder", "window", "door", "roof_slope", "roof_corner", "roof_ridge",
		"wall_stone", "half_wall_stone", "window_stone", "doorway_stone", "post_stone", "stairs_stone"],
		"why": "Gears trade speed for torque. Nothing is won for free: each mesh loses 5 %.",
		"goals": [
			["geared", "Run a machine through a gear pair", "live", 1],
			["saw", "Saw 10 planks", "made:planks", 10],
			["branch", "Drive two machines from one source with a junction or belt", "live", 1]]},
	{"name": "Mechanical control", "unlocks": ["clutch", "brake", "flywheel", "trip_hammer", "lathe", "shaft_bearing", "gears_large", "bin"],
		"why": "A line you can separate, stop and even out is a line you can run safely.",
		"goals": [
			["clutch", "Open and close a clutch on a turning shaft", "live", 1],
			["brake", "Stop a turning line with a brake", "live", 1],
			["store", "Store 200 J in one flywheel", "live", 200]]},
	{"name": "Sustained power", "unlocks": ["waterwheel"],
		"why": "A river works day and night. It is slow and strong, so gear it up.",
		"goals": [
			["wheel", "Place a waterwheel on the bank of a river (follow the ground down, east of the start)", "live", 1],
			["watt", "Gear a waterwheel up and take 80 W from it", "live", 80],
			["water", "Make 20 pieces with water power", "made_by_water", 20]]},
	{"name": "Industrial automation", "unlocks": ["hopper", "chute", "conveyor", "conveyor_corner", "merger"],
		"why": "Power, transport and storage joined: the line works while you look elsewhere.",
		"goals": [
			["auto", "Let the line put 40 products into crates by itself", "stored_auto", 40],
			["both", "Run a crusher and a sawmill from one waterwheel at the same time", "live", 1],
			["roof", "Give the workshop 6 roof pieces", "live", 6]]},
	{"name": "Mechanical factory", "unlocks": ["drill", "assembler", "splitter", "sorter", "crate_large"],
		"why": "Machines that make the parts of machines. Now find the slowest one and widen it.",
		"goals": [
			["copper", "Hammer 10 copper plates by machine", "worked:trip_hammer", 10],
			["assemble", "Let an assembler make 20 parts", "worked:assembler", 20],
			["used", "Build 6 pieces of what the assembler made", "placed_assembled", 6]]},
]

const ERAS: Array[Dictionary] = [
	{"name": "Era I: Mechanical industry", "text": "Rotation, gears, water power and the first automatic line."},
	{"name": "Era II: Thermal age", "text": "Planned for v0.4.0. Not in this version."},
	{"name": "Era III: Electrical age", "text": "Planned for v0.5.0. Not in this version."},
	{"name": "Era IV: Electronic and digital age", "text": "Planned for v0.6.0. Not in this version."},
]


static func goal_key(tier: int, id: String) -> String:
	return "%d.%s" % [tier, id]


static func is_goal(key: String) -> bool:
	for t in TIERS.size():
		for g: Array in TIERS[t]["goals"]:
			if goal_key(t + 1, g[0]) == key:
				return true
	return false


## Stage the player works on, 1..TIERS.size(); TIERS.size() + 1 when Era I is complete.
static func tier(s: GameSession) -> int:
	for t in TIERS.size():
		for g: Array in TIERS[t]["goals"]:
			if not s.goals.has(goal_key(t + 1, g[0])):
				return t + 1
	return TIERS.size() + 1


## Stage that unlocks a kind (1 when it is always available).
static func tier_of(kind: String) -> int:
	for t in TIERS.size():
		if (TIERS[t]["unlocks"] as Array).has(kind):
			return t + 1
	return 1


static func unlocked(s: GameSession, kind: String) -> bool:
	return s.is_creative() or tier_of(kind) <= tier(s)


static func unlocked_recipe(s: GameSession, id: String) -> bool:
	return s.is_creative() or RecipeDB.stage(id) <= tier(s)


## Goals that v0.3.5 added to stages which older worlds may have finished already.
static func grant_new_goals(s: GameSession) -> void:
	if s.goals.has(goal_key(1, "crank")):
		s.goals[goal_key(1, "bench")] = true


## Worlds from v0.1 and v0.2 could build gears from the start: they begin at stage 3.
static func grant_legacy(s: GameSession) -> void:
	for t in 2:
		for g: Array in TIERS[t]["goals"]:
			s.goals[goal_key(t + 1, g[0])] = true


## [{key, text, have, need, done}] of a stage.
static func goals_of(s: GameSession, t: int, sim: MechSim) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for g: Array in TIERS[t - 1]["goals"]:
		var key: String = goal_key(t, g[0])
		var done: bool = s.goals.has(key)
		var have: int = int(g[3]) if done else mini(_live(g[0], s, sim) if g[2] == "live" else int(s.stats.get(g[2], 0)), int(g[3]))
		out.append({"key": key, "text": g[1], "have": have, "need": int(g[3]), "done": done})
	return out


## Marks reached goals of the current stage. Returns the texts of what was just finished; a
## finished stage adds an entry that starts with "Stage".
static func update(s: GameSession, sim: MechSim) -> PackedStringArray:
	var news: PackedStringArray = []
	var t: int = tier(s)
	if t > TIERS.size() or s.is_creative():
		return news
	for g: Dictionary in goals_of(s, t, sim):
		if not g["done"] and int(g["have"]) >= int(g["need"]):
			s.goals[g["key"]] = true
			s.dirty = true
			news.append("Goal reached: %s" % g["text"])
	if tier(s) > t:
		news.append("Stage %d complete: %s" % [t, TIERS[t - 1]["name"]])
	return news


## Goals about machines in motion, measured on the running simulation.
static func _live(id: String, s: GameSession, sim: MechSim) -> int:
	if sim == null or sim.net == null:
		return 0
	sim.refresh()
	var best: int = 0
	if id == "roof":
		for k: Vector3i in s.structures:
			best += int(String(s.structures[k]["kind"]).begins_with("roof"))
		return best
	var working: Dictionary = {} # network id -> {cell: kind} of processing machines at work
	for cell: Vector2i in sim.net.node_of:
		var kind: String = s.buildings[cell]["kind"]
		var rpm: float = absf(sim.rpm_of(cell))
		match id:
			"turn", "geared", "branch", "both":
				if BuildingDB.is_station(kind) and rpm >= 5.0:
					working.get_or_add(sim.network_of(cell), {})[cell] = kind
			"clutch":
				best = maxi(best, 1 if int(s.stats.get("clutch_open", 0)) > 0 and int(s.stats.get("clutch_closed", 0)) > 0 else 0)
			"brake":
				best = maxi(best, 1 if int(s.stats.get("braked", 0)) > 0 else 0)
			"store":
				if kind == "flywheel":
					best = maxi(best, int(sim.readings(cell)["energy"]))
			"wheel":
				best = maxi(best, 1 if kind == "waterwheel" else 0)
			"watt":
				if kind == "waterwheel":
					best = maxi(best, int(sim.readings(cell)["source"].get("power", 0.0)))
	for net_id: int in working:
		var cells: Dictionary = working[net_id]
		match id:
			"turn":
				best = 1
			"geared":
				for c: Vector2i in sim.net.node_of:
					if sim.network_of(c) == net_id and String(s.buildings[c]["kind"]).begins_with("gears"):
						best = 1
			"branch":
				best = maxi(best, 1 if cells.size() >= 2 else 0)
			"both":
				if cells.values().has("crusher") and cells.values().has("sawmill") and sim.source_kind(cells.keys()[0]) == "waterwheel":
					best = 1
	return best
