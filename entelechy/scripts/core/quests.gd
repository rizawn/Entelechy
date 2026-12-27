class_name Quests
extends RefCounted
## The roadmap: Era I has seven stages, the bridge to steam (Era 1.5) six phases, Era II eight stages, Era III seven, each with goals that are checked against what the player
## really did (GameSession.stats) and what the machines really do (MechSim). Finishing a stage
## unlocks the machines of the next. Creative worlds have everything unlocked and no goals.
## What a phase's own experiment needs is unlocked by the phase before it or by itself, never later.
## Each phase of the bridge ends with a record at the research desk. Eras IV and V are announced, not playable.

## goal: [id, text, stat or "live", needed amount]
static var TIERS: Array[Dictionary] = Drills.with_stages(FIRST_TIERS + EraTwo.STAGES + EraThree.STAGES + EraFour.STAGES + EraFive.STAGES + LateEras.stages())
const FIRST_TIERS: Array[Dictionary] = [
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
	{"name": "Phase A: Mechanical maturity", "unlocks": ["research_workbench", "prepared_fibre_sheet", "charcoal_mark", "blueprint_sheet", "custom_drive", "gable_wall", "inclined_conveyor", "upper_floor_mount", "port_adapter"],
		"why": "Know the limits of what you have before you leave it: one source, more and more load.",
		"goals": [
			["bench3", "Load test: let 3 machines work on one line at the same time", "live", 1],
			["desk", "Build a research desk", "placed:research_workbench", 1],
			["record", "Write the result down at the research desk (1 blueprint sheet and a marking stick)", "research:8", 1]]},
	{"name": "Phase B: Controlled heat", "unlocks": ["charcoal_kiln", "charcoal", "brick_kiln", "fired_brick", "refractory_brick", "ceramic_insulator", "crucible", "stone_furnace", "refined_copper", "refined_iron",
		"metal_mould", "iron_plate", "iron_rod", "iron_gear", "iron_fastener_pack", "heat_insulation", "metal_seal", "metal_tube", "metal_cylinder", "piston_assembly", "crankshaft_assembly"],
		"why": "Fire does what no hammer can. Clay, sand, coal, iron and copper lie open in coloured patches.",
		"goals": [
			["clay", "Dig 12 clay from an open patch", "gathered:clay", 12],
			["brick", "Fire 4 bricks in a brick kiln", "made:fired_brick", 4],
			["char", "Make 4 charcoal in a charcoal kiln", "made:charcoal", 4],
			["iron", "Refine 4 iron in a stone furnace", "made:refined_iron", 4],
			["record", "Record it at the research desk", "research:9", 1]]},
	{"name": "Phase C: Fluids and conductors", "unlocks": ["empty_bucket", "fill_funnel", "water_tank", "collection_cup", "tree_tap", "rubber_gel", "rubber_sheet", "water_hose", "water_intake", "priming_bulb", "siphon_valve",
		"hand_water_pump", "beam_water_pump", "water_pipe", "fluid_junction", "water_valve", "manual_shears", "bench_vice", "bench_roller", "wire_draw_die", "wire_drawer", "bench_press", "bench_cutter", "bench_stripper",
		"bench_winder", "bench_insulation_jig", "copper_strip", "copper_wire", "insulated_cable"],
		"why": "Water has to be carried, led or pumped. Wire has to be drawn, one length at a time.",
		"goals": [
			["bucket", "Fill a bucket at a lake or river", "bucket_filled", 1],
			["latex", "Tap 6 latex from a latex tree", "made:latex", 6],
			["wire", "Draw 4 copper wire", "crafted:copper_wire", 4],
			["cable", "Make 2 insulated cable", "crafted:insulated_cable", 2],
			["record", "Record it at the research desk", "research:10", 1]]},
	{"name": "Phase D: Steam conversion", "unlocks": ["boiler", "steam_pipe", "steam_elbow", "steam_junction", "steam_valve", "steam_relief", "steam_buffer", "steam_hose", "steam_gauge", "steam_exhaust", "steam_crank"],
		"why": "Fuel and water become motion. One boiler gives 2400 W of steam, a steam crank turns a fifth of its share into work.",
		"goals": [
			["steam", "Bring a boiler to pressure", "live", 1],
			["crank", "Take 60 W from a steam crank", "live", 60],
			["work", "Make 20 pieces with steam power", "made_by_steam", 20],
			["record", "Record it at the research desk", "research:11", 1]]},
	{"name": "Phase E: Pilot current", "unlocks": ["steam_engine", "coil", "magnet_core", "permanent_magnet", "generator_rotor", "generator_stator", "commutator", "brush_assembly", "terminal_block", "small_dynamo", "steam_converter",
		"power_pole", "wall_terminal", "dc_switch", "fuse_module", "electric_meter", "small_motor", "electric_lamp"],
		"why": "A dynamo lends the shaft long arms. It is small and it can be overloaded.",
		"goals": [
			["volts", "Light a lamp from a turning dynamo", "live", 1],
			["watts", "Deliver 100 W to motors and lamps at once", "live", 100],
			["motor", "Make 10 pieces with a motor", "made_by_current", 10],
			["record", "Record it at the research desk", "research:12", 1]]},
	{"name": "Phase F: Sustained automation", "unlocks": ["steam_inserter", "steam_assembler", "assembler_upgrade_kit"],
		"why": "The steam line now feeds itself with parts. Cable is the first product that nobody touches.",
		"goals": [
			["arm", "Let steam inserters move 30 items", "arm_moves", 30],
			["cable", "Let a steam assembler make 20 insulated cable", "assembled:insulated_cable", 20],
			["store", "Let the line put 200 products into crates by itself", "stored_auto", 200],
			["record", "Record it at the research desk", "research:13", 1]]},
]
## The last stage of Era I; what follows is the bridge.
const ERA_ONE: int = 7
## The last phase of the bridge; what follows is Era II.
const BRIDGE: int = 13
## Last stage of Era II.
const ERA_TWO: int = 21
## Last phase of Era III.
const ERA_THREE: int = 28
## Where one era ends and the next begins.
## Last phase of Era IV.
const ERA_FOUR: int = 35
const ERA_FIVE: int = EraSix.FIRST
const ERA_SIX: int = EraSix.FIRST + 12 # phases of EraSix and EraSeven
const ENDS: Array = [ERA_ONE, BRIDGE, ERA_TWO, ERA_THREE, ERA_FOUR, ERA_FIVE, ERA_SIX]

const ERAS: Array[Dictionary] = [
	{"name": "Era I: Mechanical industry", "text": "Rotation, gears, water power and the first automatic line."},
	{"name": "Era 1.5: Steambridge", "text": "Fire, water, steam and the first current, built on the shafts you have."},
	{"name": "Era II: Industrial Revolution", "text": "Concrete, steel, kilowatts and machines that make machines."},
	{"name": "Era III: Electrical Revolution", "text": "Generators, motors, transformers, relays, batteries and an electric railway, on the steam you have."},
	{"name": "Era IV: Electronic and digital age", "text": "Silicon, transistors, chips, circuit boards, a computer you program yourself and controllers in every machine."},
	{"name": "Era V: Advanced materials and programmable circuits", "text": "New boards and insulation, logic from single gates, circuits you draw, prove, make by the dozen and set to work."},
	{"name": "Era VI: The Automation Age", "text": "Controllers, robots, networks, a warehouse and vehicles without drivers: works that run by themselves."},
	{"name": "Era VII: Precision engineering", "text": "Oil and air, parts made to measure, tools that follow a drawing and machines of your own design."},
]


## "Era I, stage 3 of 7", "Era 1.5, phase A", "Era II, stage 1 of 8", "Era III, phase A" or "Era IV, phase A".
static func place_name(t: int) -> String:
	if t > TIERS.size():
		return "Era VII complete"
	if t > ERA_SIX:
		return "Era VII, phase %d" % (t - ERA_SIX)
	if t > ERA_FIVE:
		return "Era VI, phase %d" % (t - ERA_FIVE)
	if t > ERA_FOUR:
		return "Era V, phase %s" % "ABCDEFGHIJ"[t - ERA_FOUR - 1]
	if t > ERA_THREE:
		return "Era IV, phase %s" % "ABCDEFG"[t - ERA_THREE - 1]
	if t > ERA_TWO:
		return "Era III, phase %s" % "ABCDEFG"[t - ERA_TWO - 1]
	if t > BRIDGE:
		return "Era II, stage %d of %d" % [t - BRIDGE, ERA_TWO - BRIDGE]
	return "Era I, stage %d of %d" % [t, ERA_ONE] if t <= ERA_ONE else "Era 1.5, phase %s" % "ABCDEF"[t - ERA_ONE - 1]


## Writes the running phase down at the research desk. {ok, reason}
static func record(s: GameSession, sim: MechSim) -> Dictionary:
	var t: int = tier(s)
	if s.is_creative():
		return {"ok": false, "reason": "Creative world: everything is known already"}
	if t <= ERA_ONE or t > BRIDGE:
		return {"ok": false, "reason": "Finish Era I first" if t <= ERA_ONE else "Every phase is recorded. The goals of later eras count while you work."}
	for g: Dictionary in goals_of(s, t, sim):
		if not g["done"] and not String(g["key"]).ends_with(".record") and int(g["have"]) < int(g["need"]):
			return {"ok": false, "reason": "Not proved yet: %s" % g["text"]}
	if s.inventory.count("charcoal_mark") < 1 or s.inventory.count("blueprint_sheet") < 1:
		return {"ok": false, "reason": "Needs a blueprint sheet and a marking stick"}
	s.inventory.spend({"blueprint_sheet": 1})
	s.count_stat("research:%d" % t, 1)
	return {"ok": true, "reason": "Recorded: %s" % TIERS[t - 1]["name"]}


static func goal_key(tier: int, id: String) -> String:
	return "%d.%s" % [tier, id]


static func is_goal(key: String) -> bool:
	for t in TIERS.size():
		for g: Array in TIERS[t]["goals"]:
			if goal_key(t + 1, g[0]) == key:
				return true
	return false


## Stage the player works on, 1..TIERS.size(); TIERS.size() + 1 when all are complete.
static func tier(s: GameSession) -> int:
	if not is_same(_known_goals, s.goals) or _known_size != s.goals.size(): # goals are only ever added
		_known_goals = s.goals
		_known_size = s.goals.size()
		_known_tier = _tier(s)
	return _known_tier


static func _tier(s: GameSession) -> int:
	for t in TIERS.size():
		for g: Array in TIERS[t]["goals"]:
			if not s.goals.has(goal_key(t + 1, g[0])):
				return t + 1
	return TIERS.size() + 1


static var _opens: Dictionary = {}
static var _known_goals: Dictionary = {}
static var _known_size: int = -1
static var _known_tier: int = 1


## Stage that unlocks a kind (1 when it is always available).
static func tier_of(kind: String) -> int:
	if _opens.is_empty():
		for t in range(TIERS.size() - 1, -1, -1): # the first stage that names it counts
			for id: String in TIERS[t]["unlocks"]:
				_opens[id] = t + 1
	return _opens.get(kind, 1)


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


## "any:item" counts what was made by hand and by machine; boards and chips count whatever their design.
static func _counted(s: GameSession, stat: String) -> int:
	if stat in ["made_board", "made_chip"]:
		var of: PackedStringArray = ["made:board_d", "crafted:board_d"] if stat == "made_board" else ["made:ic_", "made:chip_d"]
		var sum: int = 0
		for key: String in s.stats:
			if (key.begins_with(of[0]) or key.begins_with(of[1])) and not key in ["made:ic_package", "made:ic_socket", "made:board_d0", "crafted:board_d0"]:
				sum += int(s.stats[key])
		return sum
	if stat.begins_with("any:"):
		return int(s.stats.get("made:" + stat.substr(4), 0)) + int(s.stats.get("crafted:" + stat.substr(4), 0))
	return int(s.stats.get(stat, 0))


## [{key, text, have, need, done}] of a stage.
static func goals_of(s: GameSession, t: int, sim: MechSim) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for g: Array in TIERS[t - 1]["goals"]:
		var key: String = goal_key(t, g[0])
		var done: bool = s.goals.has(key)
		var have: int = int(g[3]) if done else mini(_live(g[0], s, sim) if g[2] == "live" else _counted(s, g[2]), int(g[3]))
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
		news.append("Stage %d complete: %s" % [t, TIERS[t - 1]["name"]] if t <= ERA_ONE else "Stage complete: %s" % TIERS[t - 1]["name"])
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
	if id == "steam":
		return int(s.buildings.keys().any(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "boiler" and PlantSim.pressure(s.buildings[c]) > 0.5))
	if EraSixGoals.IDS.has(id):
		return EraSixGoals.have(id, s, sim)
	if EraFiveGoals.IDS.has(id):
		return EraFiveGoals.have(id, s, sim)
	if EraFourGoals.IDS.has(id):
		return EraFourGoals.have(id, s, sim)
	if CircuitGoals.IDS.has(id):
		return CircuitGoals.have(id, s, sim)
	if id in ["boiler", "accumulate", "tank", "hall"]:
		for c: Vector2i in s.buildings:
			var b: Dictionary = s.buildings[c]
			match id + ":" + String(b["kind"]):
				"boiler:industrial_boiler":
					best = maxi(best, int(PlantSim.pressure(b) > 0.5))
				"accumulate:steam_accumulator":
					best = maxi(best, int(float(b.get("steam", 0.0)) / 1000.0))
				"tank:industrial_tank":
					best = maxi(best, int(float(b.get("water", 0.0))))
		for k: Vector3i in (s.structures if id == "hall" else {}):
			best += int(s.structures[k]["kind"] in ["steel_roof", "glass_roof"])
		return best
	var working: Dictionary = {} # network id -> {cell: kind} of processing machines at work
	for cell: Vector2i in sim.net.node_of:
		var kind: String = s.buildings[cell]["kind"]
		var rpm: float = absf(sim.rpm_of(cell))
		match id:
			"turn", "geared", "branch", "both", "bench3":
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
			"crank":
				if kind == "steam_crank":
					best = maxi(best, int(float(sim.readings(cell)["source"].get("own", 0.0))))
			"engine":
				if kind in ["industrial_engine", "steam_turbine"]:
					best = maxi(best, int(float(sim.readings(cell)["source"].get("own", 0.0))))
			"watt":
				if kind == "waterwheel":
					best = maxi(best, int(sim.readings(cell)["source"].get("own", 0.0)))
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
			"bench3":
				best = maxi(best, 1 if cells.keys().filter(func(c: Vector2i) -> bool: return Processing.can_work(s.crusher_entry(c))).size() >= 3 else 0)
			"both":
				if cells.values().has("crusher") and cells.values().has("sawmill") and sim.source_kinds(cells.keys()[0]).has("waterwheel"):
					best = 1
	return best
