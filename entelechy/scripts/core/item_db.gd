class_name ItemDB
extends RefCounted
## Every item of the game and the natural resources they come from. Item ids are plain Strings
## and never change once released: saves refer to them. How items are made is in RecipeDB.

const STACK: int = 200
## Largest pile a save may hold in one slot; worlds from before v0.3.5 had piles above STACK.
const MAX_STACK: int = 9999
const GROUPS: PackedStringArray = ["raw", "material", "part", "tool", "machine", "structure"]
const GROUP_NAMES: PackedStringArray = ["Raw", "Materials", "Parts", "Tools", "Machines", "Construction"]

## id -> {name, desc, group}. Machines and workshop parts are described in BuildingDB.
const ITEMS: Dictionary = {
	"wood": {"name": "Wood", "group": "raw", "desc": "A rough log. The start of nearly everything."},
	"branch": {"name": "Branch", "group": "raw", "desc": "Springy green wood for handles and pegs."},
	"bark": {"name": "Bark", "group": "raw", "desc": "Tough strips. Twisted into rope or stitched into belts."},
	"plant_fiber": {"name": "Plant fibre", "group": "raw", "desc": "Cut from bushes. Twists into rope."},
	"stone": {"name": "Stone", "group": "raw", "desc": "Quarried rock."},
	"ore": {"name": "Ore", "group": "raw", "desc": "Rock with grains of native copper in it. Crush it first."},
	"planks": {"name": "Planks", "group": "material", "desc": "Sawn boards."},
	"timber": {"name": "Timber", "group": "material", "desc": "A squared beam that carries load."},
	"rod": {"name": "Wooden rod", "group": "material", "desc": "Turned round and straight."},
	"peg": {"name": "Pegs", "group": "material", "desc": "Hold wooden joints together without metal."},
	"shingle": {"name": "Shingles", "group": "material", "desc": "Thin split boards that shed rain."},
	"rope": {"name": "Rope", "group": "material", "desc": "Twisted fibre."},
	"stone_block": {"name": "Stone block", "group": "material", "desc": "Stone ground to flat faces."},
	"gravel": {"name": "Gravel", "group": "material", "desc": "Crushed stone for bedding and paving."},
	"crushed_ore": {"name": "Crushed ore", "group": "material", "desc": "Ore ground to grit. Sift it for copper, or use it as ballast."},
	"copper_grit": {"name": "Copper grit", "group": "material", "desc": "Grains of native copper, soft enough to hammer cold."},
	"copper_plate": {"name": "Copper plate", "group": "material", "desc": "Hammered flat without any fire."},
	"copper_rod": {"name": "Copper rod", "group": "material", "desc": "Turned from plate."},
	"gear_blank": {"name": "Gear blank", "group": "part", "desc": "A wooden disc waiting for its teeth."},
	"gear_wood": {"name": "Wooden gear", "group": "part", "desc": "A blank with pegs for teeth."},
	"gear_large": {"name": "Large gear", "group": "part", "desc": "Built up from segments for the heavy side of a mesh."},
	"bearing": {"name": "Bearing", "group": "part", "desc": "Copper bushing in a wooden block. Runs almost without friction."},
	"coupling": {"name": "Coupling", "group": "part", "desc": "Joins two shaft ends."},
	"nails": {"name": "Copper nails", "group": "part", "desc": "Hold where pegs would split the board."},
	"bracket": {"name": "Bracket", "group": "part", "desc": "Bent copper that stiffens a corner."},
	"blade": {"name": "Blade", "group": "part", "desc": "Copper edge, ground sharp."},
	"frame": {"name": "Machine frame", "group": "part", "desc": "Timber skid that machines are built on."},
	"belt": {"name": "Belt", "group": "part", "desc": "Bark stitched on rope: for pulleys and conveyors."},
	"paddle": {"name": "Paddle", "group": "part", "desc": "Board that a river pushes."},
	"stone_axe": {"name": "Stone axe", "group": "tool", "desc": "Fells trees twice as fast as bare hands."},
	"stone_pickaxe": {"name": "Stone pickaxe", "group": "tool", "desc": "Breaks rock and ore twice as fast as bare hands."},
	"copper_axe": {"name": "Copper axe", "group": "tool", "desc": "Fells trees three times as fast as bare hands."},
	"copper_pickaxe": {"name": "Copper pickaxe", "group": "tool", "desc": "Breaks rock and ore three times as fast as bare hands."},
	"sickle": {"name": "Sickle", "group": "tool", "desc": "Cuts bushes in one stroke and takes all the fibre."},
	"hand_saw": {"name": "Hand saw", "group": "tool", "desc": "Saws planks and timber at a workbench. A sawmill gives twice as much."},
	"chisel": {"name": "Chisel", "group": "tool", "desc": "Dresses stone blocks at a workbench. A grinder wastes less."},
	"hammer": {"name": "Stone hammer", "group": "tool", "desc": "Beats copper at a workbench. A trip hammer wastes less."},
}

## Tools that speed up gathering: id -> {for: resource kinds, wait: seconds between strokes, all: takes everything}.
const TOOLS: Dictionary = {
	"stone_axe": {"for": ["tree"], "wait": 0.45},
	"copper_axe": {"for": ["tree"], "wait": 0.3},
	"stone_pickaxe": {"for": ["rock", "ore"], "wait": 0.45},
	"copper_pickaxe": {"for": ["rock", "ore"], "wait": 0.3},
	"sickle": {"for": ["bush"], "wait": 0.45},
}
const BARE_HANDS_WAIT: float = 0.9

## Gatherable world resources. "hits" gather actions empty one; each yields "per_hit" items and
## what "extra" lists. pick_center / pick_radius: analytic picking sphere (local, scaled).
const RESOURCES: Dictionary = {
	"tree": {"name": "Tree", "item": "wood", "per_hit": 3, "hits": 3, "block_radius": 0.7, "extra": {"branch": 2, "bark": 1},
		"pick_center": Vector3(0, 2.0, 0), "pick_radius": 1.5, "verb": "Chop"},
	"rock": {"name": "Rock", "item": "stone", "per_hit": 2, "hits": 4, "block_radius": 1.0, "extra": {},
		"pick_center": Vector3(0, 0.5, 0), "pick_radius": 1.0, "verb": "Quarry"},
	"ore": {"name": "Ore deposit", "item": "ore", "per_hit": 1, "hits": 5, "block_radius": 1.0, "extra": {},
		"pick_center": Vector3(0, 0.6, 0), "pick_radius": 1.1, "verb": "Mine"},
	"bush": {"name": "Bush", "item": "plant_fiber", "per_hit": 2, "hits": 2, "block_radius": 0.5, "extra": {"branch": 1},
		"pick_center": Vector3(0, 0.4, 0), "pick_radius": 0.7, "verb": "Cut"},
}


static func ids() -> PackedStringArray:
	return PackedStringArray(ITEMS.keys() + BuildingDB.INFO.keys() + BuildingDB.STRUCTURES.keys())


## Things that can be placed in the world, in the order the catalogue lists them.
static func placeables() -> PackedStringArray:
	var out: PackedStringArray = []
	for g: String in BuildingDB.GROUPS:
		out.append_array((BuildingDB.INFO.keys() + BuildingDB.STRUCTURES.keys()).filter(
			func(id: String) -> bool: return BuildingDB.group(id) == g))
	return out


static func is_item(id: String) -> bool:
	return ITEMS.has(id) or BuildingDB.is_placeable(id)


static func item_name(id: String) -> String:
	return String(ITEMS[id]["name"]) if ITEMS.has(id) else BuildingDB.display_name(id)


static func desc(id: String) -> String:
	return String(ITEMS[id]["desc"]) if ITEMS.has(id) else BuildingDB.role(id)


static func group(id: String) -> String:
	if ITEMS.has(id):
		return ITEMS[id]["group"]
	return "structure" if BuildingDB.is_structure(id) else "machine"


static func stack_of(id: String) -> int:
	return 1 if group(id) == "tool" else STACK


static func is_resource_kind(kind: String) -> bool:
	return RESOURCES.has(kind)


static func cost_text(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id: String in cost:
		parts.append("%d %s" % [cost[id], item_name(id).to_lower()])
	return ", ".join(parts)
