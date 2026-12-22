class_name ItemDB
extends RefCounted
## Item definitions, crafting recipes and gatherable resource definitions.
## Item ids are plain Strings everywhere (JSON-friendly save data).

const MAX_STACK: int = 9999

## id -> {name, desc, color, group}. group: "raw", "processed" or "component".
const ITEMS: Dictionary = {
	"wood": {"name": "Wood", "desc": "Rough timber from trees.", "color": Color(0.55, 0.38, 0.22), "group": "raw"},
	"stone": {"name": "Stone", "desc": "Quarried rock.", "color": Color(0.55, 0.56, 0.58), "group": "raw"},
	"ore": {"name": "Ore", "desc": "Copper-bearing ore. Crush it to use it.", "color": Color(0.80, 0.45, 0.25), "group": "raw"},
	"crushed_ore": {"name": "Crushed ore", "desc": "Ore ground to gravel by the crusher.", "color": Color(0.70, 0.62, 0.52), "group": "processed"},
	"crank": {"name": "Hand crank", "desc": "Turn it by hand to drive a machine.", "color": Color(0.85, 0.72, 0.30), "group": "component"},
	"shaft": {"name": "Shaft", "desc": "Carries rotation along a straight line.", "color": Color(0.62, 0.64, 0.68), "group": "component"},
	"gears": {"name": "Gear pair", "desc": "Two meshed gears: half speed, double torque, reversed direction.", "color": Color(0.70, 0.66, 0.40), "group": "component"},
	"load": {"name": "Mechanical load", "desc": "A brake that resists rotation.", "color": Color(0.45, 0.50, 0.58), "group": "component"},
	"crusher": {"name": "Crusher", "desc": "Grinds ore into crushed ore.", "color": Color(0.50, 0.42, 0.40), "group": "component"},
}

## Crafting recipes, keyed by the item they produce. Every component builds one item.
const RECIPES: Dictionary = {
	"crank": {"cost": {"wood": 3, "stone": 1}, "yield": 1},
	"shaft": {"cost": {"wood": 2}, "yield": 1},
	"gears": {"cost": {"wood": 4, "stone": 2}, "yield": 1},
	"load": {"cost": {"wood": 2, "stone": 3}, "yield": 1},
	"crusher": {"cost": {"wood": 4, "stone": 6, "ore": 2}, "yield": 1},
}
const RECIPE_ORDER: PackedStringArray = ["crank", "shaft", "gears", "load", "crusher"]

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
