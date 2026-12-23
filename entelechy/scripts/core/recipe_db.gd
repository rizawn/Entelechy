class_name RecipeDB
extends RefCounted
## The one list of everything that can be made, by hand and by machines. The workbench, the
## recipe book, the machines, the planner and the content catalogue all read this list.
##
## id -> {in: {item: n}, out: {item: n}, at: station}, and where they apply:
##   needs  tool that must be carried (it is not used up)
##   load   torque in N*m a machine takes while it works on it
##   work   standard pieces of the native core for one run, 4 shaft revolutions each (default 1)
##   grid   rows of the crafting grid, with key {letter: item}; without it the order is free
##   vein   resource kind that has to lie under the machine
## The first recipe that makes an item carries the item's own id.

const HAND: String = "hand"
const BENCH: String = "workbench"
## The native core: revolutions per standard piece, and the speed below which nothing is worked.
const REVS: float = 4.0
const MIN_RPM: float = 5.0

const RECIPES: Dictionary = {
	# ---- by hand
	"peg": {"in": {"branch": 1}, "out": {"peg": 4}, "at": HAND},
	"rope": {"in": {"plant_fiber": 3}, "out": {"rope": 1}, "at": HAND},
	"rope_bark": {"in": {"bark": 3}, "out": {"rope": 1}, "at": HAND},
	"stone_axe": {"in": {"stone": 2, "branch": 1, "plant_fiber": 1}, "out": {"stone_axe": 1}, "at": HAND, "grid": ["SS", "BF"], "key": {"S": "stone", "B": "branch", "F": "plant_fiber"}},
	"stone_pickaxe": {"in": {"stone": 2, "branch": 1, "plant_fiber": 1}, "out": {"stone_pickaxe": 1}, "at": HAND, "grid": ["SF", "BS"], "key": {"S": "stone", "B": "branch", "F": "plant_fiber"}},
	"sickle": {"in": {"stone": 1, "branch": 1}, "out": {"sickle": 1}, "at": HAND, "grid": ["S", "B"], "key": {"S": "stone", "B": "branch"}},
	"workbench": {"in": {"wood": 6, "stone": 2}, "out": {"workbench": 1}, "at": HAND},
	"crank": {"in": {"wood": 3, "stone": 1}, "out": {"crank": 1}, "at": HAND},
	"shaft": {"in": {"wood": 2}, "out": {"shaft": 1}, "at": HAND},
	"gears": {"in": {"wood": 4, "stone": 2}, "out": {"gears": 1}, "at": HAND},
	"load": {"in": {"wood": 2, "stone": 3}, "out": {"load": 1}, "at": HAND},
	"crusher": {"in": {"wood": 4, "stone": 6, "ore": 2}, "out": {"crusher": 1}, "at": HAND},
	"sawmill": {"in": {"wood": 6, "stone": 4, "crushed_ore": 2}, "out": {"sawmill": 1}, "at": HAND},
	"foundation": {"in": {"stone": 2}, "out": {"foundation": 1}, "at": HAND},
	"floor_stone": {"in": {"gravel": 2, "stone": 1}, "out": {"floor_stone": 1}, "at": HAND},
	"post": {"in": {"wood": 1}, "out": {"post": 1}, "at": HAND},
	"beam": {"in": {"wood": 1}, "out": {"beam": 1}, "at": HAND},
	"brace": {"in": {"wood": 1, "peg": 2}, "out": {"brace": 1}, "at": HAND},
	"wall_log": {"in": {"wood": 3}, "out": {"wall_log": 1}, "at": HAND},
	"fence": {"in": {"branch": 3, "peg": 1}, "out": {"fence": 1}, "at": HAND},
	"gate": {"in": {"branch": 4, "rope": 1}, "out": {"gate": 1}, "at": HAND},
	"ramp_stone": {"in": {"gravel": 4, "stone": 2}, "out": {"ramp_stone": 1}, "at": HAND},
	"floor": {"in": {"planks": 1}, "out": {"floor": 1}, "at": HAND},
	"wall": {"in": {"planks": 2}, "out": {"wall": 1}, "at": HAND},
	"half_wall": {"in": {"planks": 1, "peg": 1}, "out": {"half_wall": 1}, "at": HAND},
	"window": {"in": {"planks": 2, "peg": 2}, "out": {"window": 1}, "at": HAND},
	"doorway": {"in": {"planks": 2}, "out": {"doorway": 1}, "at": HAND},
	"door": {"in": {"planks": 3, "peg": 4}, "out": {"door": 1}, "at": HAND},
	"railing": {"in": {"planks": 1}, "out": {"railing": 1}, "at": HAND},
	"roof": {"in": {"planks": 2}, "out": {"roof": 1}, "at": HAND},
	"stairs": {"in": {"planks": 3, "peg": 4}, "out": {"stairs": 1}, "at": HAND},
	"ramp": {"in": {"planks": 2, "wood": 1}, "out": {"ramp": 1}, "at": HAND},
	"roof_slope": {"in": {"shingle": 4, "timber": 1}, "out": {"roof_slope": 1}, "at": HAND},
	"roof_corner": {"in": {"shingle": 3, "timber": 1}, "out": {"roof_corner": 1}, "at": HAND},
	"roof_ridge": {"in": {"shingle": 2, "timber": 1}, "out": {"roof_ridge": 1}, "at": HAND},
	"wall_stone": {"in": {"stone_block": 3, "gravel": 1}, "out": {"wall_stone": 1}, "at": HAND},
	"half_wall_stone": {"in": {"stone_block": 2}, "out": {"half_wall_stone": 1}, "at": HAND},
	"window_stone": {"in": {"stone_block": 2, "timber": 1}, "out": {"window_stone": 1}, "at": HAND},
	"doorway_stone": {"in": {"stone_block": 3, "timber": 1}, "out": {"doorway_stone": 1}, "at": HAND},
	"post_stone": {"in": {"stone_block": 1}, "out": {"post_stone": 1}, "at": HAND},
	"stairs_stone": {"in": {"stone_block": 4}, "out": {"stairs_stone": 1}, "at": HAND},
	# ---- at a workbench
	"hand_saw": {"in": {"stone": 2, "branch": 2, "rope": 1}, "out": {"hand_saw": 1}, "at": BENCH, "grid": ["BRB", "SS "], "key": {"B": "branch", "R": "rope", "S": "stone"}},
	"chisel": {"in": {"stone": 1, "branch": 1, "rope": 1}, "out": {"chisel": 1}, "at": BENCH, "grid": ["S", "R", "B"], "key": {"B": "branch", "R": "rope", "S": "stone"}},
	"hammer": {"in": {"stone": 3, "branch": 1, "rope": 1}, "out": {"hammer": 1}, "at": BENCH, "grid": ["SSS", " R ", " B "], "key": {"B": "branch", "R": "rope", "S": "stone"}},
	"copper_axe": {"in": {"blade": 2, "rod": 1, "rope": 1}, "out": {"copper_axe": 1}, "at": BENCH, "grid": ["CC", "RO"], "key": {"C": "blade", "O": "rope", "R": "rod"}},
	"copper_pickaxe": {"in": {"blade": 3, "rod": 1, "rope": 1}, "out": {"copper_pickaxe": 1}, "at": BENCH, "grid": ["CCC", " O ", " R "], "key": {"C": "blade", "O": "rope", "R": "rod"}},
	"planks_by_hand": {"in": {"wood": 1}, "out": {"planks": 1}, "at": BENCH, "needs": "hand_saw"},
	"timber_by_hand": {"in": {"wood": 2}, "out": {"timber": 1}, "at": BENCH, "needs": "hand_saw"},
	"block_by_hand": {"in": {"stone": 3}, "out": {"stone_block": 1}, "at": BENCH, "needs": "chisel"},
	"plate_by_hand": {"in": {"copper_grit": 3}, "out": {"copper_plate": 1}, "at": BENCH, "needs": "hammer"},
	"nails_by_hand": {"in": {"copper_plate": 1}, "out": {"nails": 6}, "at": BENCH, "needs": "hammer"},
	"rod": {"in": {"timber": 1}, "out": {"rod": 2}, "at": BENCH},
	"gear_blank": {"in": {"planks": 2}, "out": {"gear_blank": 1}, "at": BENCH},
	"gear_wood": {"in": {"gear_blank": 1, "peg": 4}, "out": {"gear_wood": 1}, "at": BENCH},
	"gear_large": {"in": {"gear_blank": 3, "peg": 8}, "out": {"gear_large": 1}, "at": BENCH},
	"coupling": {"in": {"timber": 1, "rope": 1}, "out": {"coupling": 2}, "at": BENCH},
	"bearing": {"in": {"copper_plate": 1, "timber": 1}, "out": {"bearing": 2}, "at": BENCH, "needs": "hammer"},
	"frame": {"in": {"timber": 2, "peg": 4}, "out": {"frame": 1}, "at": BENCH},
	"belt": {"in": {"rope": 1, "bark": 2}, "out": {"belt": 1}, "at": BENCH},
	"paddle": {"in": {"planks": 1, "peg": 1}, "out": {"paddle": 1}, "at": BENCH},
	"gearbox": {"in": {"frame": 1, "gear_wood": 3, "shaft": 2}, "out": {"gearbox": 1}, "at": BENCH},
	"junction": {"in": {"frame": 1, "gear_wood": 2}, "out": {"junction": 1}, "at": BENCH},
	"pulley": {"in": {"gear_blank": 1, "shaft": 1, "belt": 1}, "out": {"pulley": 1}, "at": BENCH},
	"clutch": {"in": {"gear_blank": 2, "coupling": 1, "crushed_ore": 4}, "out": {"clutch": 1}, "at": BENCH},
	"flywheel": {"in": {"gear_blank": 2, "stone": 4, "crushed_ore": 6}, "out": {"flywheel": 1}, "at": BENCH},
	"brake": {"in": {"gear_blank": 1, "timber": 1, "crushed_ore": 2}, "out": {"brake": 1}, "at": BENCH},
	"waterwheel": {"in": {"timber": 6, "paddle": 8, "coupling": 1, "crushed_ore": 4}, "out": {"waterwheel": 1}, "at": BENCH},
	"crate_small": {"in": {"planks": 2, "peg": 2}, "out": {"crate_small": 1}, "at": BENCH},
	"crate": {"in": {"planks": 5, "peg": 4}, "out": {"crate": 1}, "at": BENCH},
	"bin": {"in": {"timber": 2, "planks": 4}, "out": {"bin": 1}, "at": BENCH},
	"crate_large": {"in": {"timber": 4, "planks": 8, "nails": 12}, "out": {"crate_large": 1}, "at": BENCH},
	"hopper": {"in": {"planks": 3, "peg": 2}, "out": {"hopper": 1}, "at": BENCH},
	"chute": {"in": {"planks": 2}, "out": {"chute": 1}, "at": BENCH},
	"conveyor": {"in": {"planks": 1, "rod": 1, "belt": 1}, "out": {"conveyor": 1}, "at": BENCH},
	"conveyor_corner": {"in": {"planks": 2, "rod": 2, "belt": 1}, "out": {"conveyor_corner": 1}, "at": BENCH},
	"splitter": {"in": {"planks": 3, "gear_wood": 1}, "out": {"splitter": 1}, "at": BENCH},
	"merger": {"in": {"planks": 3, "peg": 4}, "out": {"merger": 1}, "at": BENCH},
	"sorter": {"in": {"planks": 3, "gear_wood": 1, "rope": 1}, "out": {"sorter": 1}, "at": BENCH},
	"sifter": {"in": {"frame": 1, "gear_wood": 1, "planks": 4, "rope": 2}, "out": {"sifter": 1}, "at": BENCH},
	"trip_hammer": {"in": {"frame": 2, "gear_wood": 1, "stone": 6}, "out": {"trip_hammer": 1}, "at": BENCH},
	"grinder": {"in": {"frame": 1, "shaft": 1, "stone": 8}, "out": {"grinder": 1}, "at": BENCH},
	"drill": {"in": {"frame": 2, "gear_wood": 2, "blade": 2, "shaft": 1}, "out": {"drill": 1}, "at": BENCH},
	"lathe": {"in": {"frame": 2, "gear_wood": 1, "blade": 1, "copper_plate": 2}, "out": {"lathe": 1}, "at": BENCH},
	"shaft_bearing": {"in": {"shaft": 1, "bearing": 1}, "out": {"shaft_bearing": 1}, "at": BENCH},
	"gears_large": {"in": {"gear_large": 1, "gear_wood": 1, "frame": 1}, "out": {"gears_large": 1}, "at": BENCH},
	"assembler": {"in": {"frame": 2, "gear_large": 1, "bearing": 2, "bracket": 4}, "out": {"assembler": 1}, "at": BENCH},
	# ---- machines
	"crushed_ore": {"in": {"ore": 1}, "out": {"crushed_ore": 1}, "at": "crusher", "load": 11.0},
	"gravel": {"in": {"stone": 1}, "out": {"gravel": 2}, "at": "crusher", "load": 14.0},
	"planks": {"in": {"wood": 1}, "out": {"planks": 2}, "at": "sawmill", "load": 13.0},
	"timber": {"in": {"wood": 1}, "out": {"timber": 1, "bark": 1}, "at": "sawmill", "load": 10.0},
	"shingle": {"in": {"planks": 1}, "out": {"shingle": 3}, "at": "sawmill", "load": 8.0},
	"copper_grit": {"in": {"crushed_ore": 2}, "out": {"copper_grit": 1, "gravel": 1}, "at": "sifter", "load": 5.0},
	"copper_plate": {"in": {"copper_grit": 2}, "out": {"copper_plate": 1}, "at": "trip_hammer", "load": 18.0, "work": 2},
	"nails": {"in": {"copper_rod": 1}, "out": {"nails": 6}, "at": "trip_hammer", "load": 9.0},
	"bracket": {"in": {"copper_plate": 1}, "out": {"bracket": 2}, "at": "trip_hammer", "load": 12.0},
	"stone_block": {"in": {"stone": 2}, "out": {"stone_block": 1}, "at": "grinder", "load": 12.0, "work": 2},
	"blade": {"in": {"copper_plate": 1}, "out": {"blade": 1}, "at": "grinder", "load": 7.0},
	"copper_rod": {"in": {"copper_plate": 1}, "out": {"copper_rod": 2}, "at": "lathe", "load": 9.0},
	"turn_rod": {"in": {"timber": 1}, "out": {"rod": 4}, "at": "lathe", "load": 6.0},
	"turn_blank": {"in": {"planks": 1}, "out": {"gear_blank": 1}, "at": "lathe", "load": 6.0},
	"turn_peg": {"in": {"rod": 1}, "out": {"peg": 6}, "at": "lathe", "load": 4.0},
	"build_wall": {"in": {"timber": 1, "peg": 2}, "out": {"wall": 1}, "at": "assembler", "load": 8.0, "work": 3},
	"build_frame": {"in": {"timber": 2, "nails": 2}, "out": {"frame": 1}, "at": "assembler", "load": 9.0, "work": 3},
	"build_gear": {"in": {"gear_blank": 1, "peg": 3}, "out": {"gear_wood": 1}, "at": "assembler", "load": 7.0, "work": 3},
	"build_crate": {"in": {"planks": 4, "nails": 4}, "out": {"crate": 1}, "at": "assembler", "load": 9.0, "work": 3},
	"build_shaft": {"in": {"rod": 1, "coupling": 1}, "out": {"shaft": 2}, "at": "assembler", "load": 7.0, "work": 3},
	"build_conveyor": {"in": {"planks": 1, "rod": 1, "belt": 1}, "out": {"conveyor": 2}, "at": "assembler", "load": 10.0, "work": 3},
	"drill_ore": {"in": {}, "out": {"ore": 1}, "at": "drill", "load": 15.0, "work": 7, "vein": "ore"},
	"drill_stone": {"in": {}, "out": {"stone": 1}, "at": "drill", "load": 13.0, "work": 5, "vein": "rock"},
}

static var _by_station: Dictionary = {}


static func has(id: String) -> bool:
	return RECIPES.has(id)


## Recipe ids of a station, in list order.
static func at(station: String) -> Array:
	if _by_station.is_empty():
		for id: String in RECIPES:
			(_by_station.get_or_add(RECIPES[id]["at"], []) as Array).append(id)
	return _by_station.get(station, [])


static func making(item: String) -> Array:
	return RECIPES.keys().filter(func(id: String) -> bool: return (RECIPES[id]["out"] as Dictionary).has(item))


static func using(item: String) -> Array:
	return RECIPES.keys().filter(func(id: String) -> bool: return (RECIPES[id]["in"] as Dictionary).has(item))


static func by_hand(id: String) -> bool:
	return RECIPES[id]["at"] == HAND or RECIPES[id]["at"] == BENCH


## The item a recipe is known by: the first one it makes.
static func product(id: String) -> String:
	return (RECIPES[id]["out"] as Dictionary).keys()[0]


static func title(id: String) -> String:
	return ItemDB.item_name(product(id))


static func station_name(id: String) -> String:
	var where: String = RECIPES[id]["at"]
	return "By hand" if where == HAND else BuildingDB.display_name(where)


static func work(id: String) -> int:
	return int(RECIPES[id].get("work", 1))


## Runs per minute at a shaft speed.
static func rate(id: String, rpm: float) -> float:
	return absf(rpm) / (REVS * work(id)) if absf(rpm) >= MIN_RPM else 0.0


## Stage that opens a recipe: that of its machine or of what it builds, whichever is later.
static func stage(id: String) -> int:
	var where: int = Quests.tier_of(RECIPES[id]["at"]) if RECIPES[id]["at"] != HAND else 1
	return maxi(where, Quests.tier_of(product(id)) if by_hand(id) else 1)
