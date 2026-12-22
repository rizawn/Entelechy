class_name ItemDB
extends RefCounted
## Item definitions, crafting recipes and gatherable resource definitions.
## Item ids are plain Strings everywhere (JSON-friendly save data).

const MAX_STACK: int = 9999

## id -> {name, desc, color, group}. group: "raw", "processed", "component" or "structure".
const ITEMS: Dictionary = {
	"wood": {"name": "Wood", "desc": "Rough timber from trees.", "color": Color(0.55, 0.38, 0.22), "group": "raw"},
	"stone": {"name": "Stone", "desc": "Quarried rock.", "color": Color(0.55, 0.56, 0.58), "group": "raw"},
	"ore": {"name": "Ore", "desc": "Copper-bearing ore. Crush it to use it.", "color": Color(0.80, 0.45, 0.25), "group": "raw"},
	"crushed_ore": {"name": "Crushed ore", "desc": "Ore ground to gravel by the crusher.", "color": Color(0.70, 0.62, 0.52), "group": "processed"},
	"crank": {"name": "Hand crank", "desc": "Turn it by hand to drive a machine.", "color": Color(0.85, 0.72, 0.30), "group": "component"},
	"shaft": {"name": "Shaft", "desc": "Carries rotation along a straight line.", "color": Color(0.62, 0.64, 0.68), "group": "component"},
	"gears": {"name": "Gear pair", "desc": "Two meshed gears: half speed, double torque, reversed direction.", "color": Color(0.70, 0.66, 0.40), "group": "component"},
	"load": {"name": "Mechanical load", "desc": "Steady resistance for testing a line.", "color": Color(0.45, 0.50, 0.58), "group": "component"},
	"crusher": {"name": "Crusher", "desc": "Grinds ore into crushed ore.", "color": Color(0.50, 0.42, 0.40), "group": "component"},
	"planks": {"name": "Planks", "desc": "Sawn timber from the sawmill.", "color": Color(0.76, 0.60, 0.38), "group": "processed"},
	"waterwheel": {"name": "Waterwheel", "desc": "Turns river current into slow, strong rotation.", "color": Color(0.45, 0.33, 0.22), "group": "component"},
	"gearbox": {"name": "Gearbox", "desc": "Six selectable ratios. Shift it at a standstill.", "color": Color(0.36, 0.42, 0.40), "group": "component"},
	"junction": {"name": "Shaft junction", "desc": "Joins up to four shafts at right angles.", "color": Color(0.52, 0.50, 0.44), "group": "component"},
	"pulley": {"name": "Belt pulley", "desc": "Two of them and a belt carry rotation sideways.", "color": Color(0.58, 0.40, 0.28), "group": "component"},
	"clutch": {"name": "Clutch", "desc": "Connects and separates shafts while they turn.", "color": Color(0.62, 0.42, 0.30), "group": "component"},
	"flywheel": {"name": "Flywheel", "desc": "Heavy iron wheel that stores energy.", "color": Color(0.38, 0.40, 0.44), "group": "component"},
	"brake": {"name": "Brake", "desc": "Stops a line and holds it.", "color": Color(0.66, 0.30, 0.26), "group": "component"},
	"sawmill": {"name": "Sawmill", "desc": "Saws wood into planks.", "color": Color(0.60, 0.56, 0.50), "group": "component"},
	"crate": {"name": "Storage crate", "desc": "Holds 200 items.", "color": Color(0.60, 0.44, 0.26), "group": "component"},
	"hopper": {"name": "Feeder hopper", "desc": "Moves items out of a crate or machine.", "color": Color(0.50, 0.50, 0.46), "group": "component"},
	"chute": {"name": "Gravity chute", "desc": "Items slide along it without power.", "color": Color(0.56, 0.46, 0.34), "group": "component"},
	"conveyor": {"name": "Conveyor", "desc": "Driven belt that carries items.", "color": Color(0.30, 0.32, 0.34), "group": "component"},
	"foundation": {"name": "Foundation", "desc": "Level stone base for machines.", "color": Color(0.52, 0.52, 0.50), "group": "structure"},
	"floor": {"name": "Plank floor", "desc": "Wooden floor.", "color": Color(0.58, 0.44, 0.28), "group": "structure"},
	"wall": {"name": "Wall", "desc": "Timber wall for one side of a cell.", "color": Color(0.54, 0.40, 0.26), "group": "structure"},
	"doorway": {"name": "Doorway", "desc": "Framed opening.", "color": Color(0.50, 0.38, 0.26), "group": "structure"},
	"railing": {"name": "Railing", "desc": "Waist-high guard.", "color": Color(0.48, 0.37, 0.26), "group": "structure"},
	"post": {"name": "Post", "desc": "Timber post on a cell corner.", "color": Color(0.46, 0.34, 0.22), "group": "structure"},
	"beam": {"name": "Beam", "desc": "Timber beam at roof height.", "color": Color(0.46, 0.34, 0.22), "group": "structure"},
	"roof": {"name": "Roof", "desc": "Covers a cell.", "color": Color(0.42, 0.34, 0.30), "group": "structure"},
}

## Crafting recipes, keyed by the item they produce. Every component builds one item.
const RECIPES: Dictionary = {
	"crank": {"cost": {"wood": 3, "stone": 1}, "yield": 1},
	"shaft": {"cost": {"wood": 2}, "yield": 1},
	"gears": {"cost": {"wood": 4, "stone": 2}, "yield": 1},
	"load": {"cost": {"wood": 2, "stone": 3}, "yield": 1},
	"crusher": {"cost": {"wood": 4, "stone": 6, "ore": 2}, "yield": 1},
	"waterwheel": {"cost": {"planks": 16, "wood": 6, "crushed_ore": 8}, "yield": 1},
	"gearbox": {"cost": {"planks": 4, "crushed_ore": 6, "stone": 2}, "yield": 1},
	"junction": {"cost": {"wood": 4, "crushed_ore": 2}, "yield": 1},
	"pulley": {"cost": {"planks": 2, "wood": 2}, "yield": 1},
	"clutch": {"cost": {"planks": 2, "crushed_ore": 4}, "yield": 1},
	"flywheel": {"cost": {"stone": 8, "crushed_ore": 6}, "yield": 1},
	"brake": {"cost": {"planks": 2, "crushed_ore": 2, "stone": 2}, "yield": 1},
	"sawmill": {"cost": {"wood": 6, "stone": 4, "crushed_ore": 2}, "yield": 1},
	"crate": {"cost": {"planks": 6}, "yield": 1},
	"hopper": {"cost": {"planks": 3, "crushed_ore": 1}, "yield": 1},
	"chute": {"cost": {"planks": 2}, "yield": 1},
	"conveyor": {"cost": {"planks": 3, "crushed_ore": 2}, "yield": 1},
	"foundation": {"cost": {"stone": 2}, "yield": 1},
	"floor": {"cost": {"planks": 1}, "yield": 1},
	"wall": {"cost": {"planks": 2}, "yield": 1},
	"doorway": {"cost": {"planks": 2}, "yield": 1},
	"railing": {"cost": {"planks": 1}, "yield": 1},
	"post": {"cost": {"wood": 1}, "yield": 1},
	"beam": {"cost": {"wood": 1}, "yield": 1},
	"roof": {"cost": {"planks": 2}, "yield": 1},
}

## Gatherable world resources. "hits" gather actions empty one; each yields "per_hit" items.
## pick_center / pick_radius: analytic picking sphere (local to the resource, scaled).
const RESOURCES: Dictionary = {
	"tree": {"name": "Tree", "item": "wood", "per_hit": 3, "hits": 3, "block_radius": 0.7,
		"pick_center": Vector3(0, 2.0, 0), "pick_radius": 1.5, "verb": "Chop"},
	"rock": {"name": "Rock", "item": "stone", "per_hit": 2, "hits": 4, "block_radius": 1.0,
		"pick_center": Vector3(0, 0.5, 0), "pick_radius": 1.0, "verb": "Quarry"},
	"ore": {"name": "Ore deposit", "item": "ore", "per_hit": 1, "hits": 5, "block_radius": 1.0,
		"pick_center": Vector3(0, 0.6, 0), "pick_radius": 1.1, "verb": "Mine"},
	"bush": {"name": "Bush", "item": "", "per_hit": 0, "hits": 0, "block_radius": 0.5,
		"pick_center": Vector3(0, 0.4, 0), "pick_radius": 0.7, "verb": ""},
}


## Things that can be crafted and placed, in the order the inventory lists them.
static func placeables() -> PackedStringArray:
	var out: PackedStringArray = []
	for g: String in BuildingDB.GROUPS:
		for id: String in RECIPES:
			if BuildingDB.group(id) == g:
				out.append(id)
	return out


static func is_item(id: String) -> bool:
	return ITEMS.has(id)


static func item_name(id: String) -> String:
	if ITEMS.has(id):
		return ITEMS[id]["name"]
	return id


static func is_resource_kind(kind: String) -> bool:
	return RESOURCES.has(kind)


static func cost_text(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id: String in cost:
		parts.append("%d %s" % [cost[id], item_name(id)])
	return ", ".join(parts)
