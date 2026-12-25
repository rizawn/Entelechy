class_name ItemDB
extends RefCounted
## Every item of the game and the natural resources they come from. Item ids are plain Strings
## and never change once released: saves refer to them. How items are made is in RecipeDB.

const STACK: int = 200
## Largest pile a save may hold in one slot; worlds from before v0.3.5 had piles above STACK.
const MAX_STACK: int = 9999
const GROUPS: PackedStringArray = ["raw", "material", "part", "component", "tool", "machine", "structure"]
const GROUP_NAMES: PackedStringArray = ["Raw", "Materials", "Parts", "Electrical components", "Tools", "Machines", "Construction"]

## id -> {name, desc, group}. Machines and workshop parts are described in BuildingDB.
static var ITEMS: Dictionary = BRIDGE_ITEMS.merged(EraTwoItems.ITEMS).merged(EraThreeItems.all()).merged(EraFourItems.all()).merged(EraFiveItems.all()).merged(EraSixItems.ITEMS)
const BRIDGE_ITEMS: Dictionary = {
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
	"prepared_fibre_sheet": {"name": "Fibre sheet", "group": "material", "desc": "Pressed plant fibre to draw on."},
	"coal": {"name": "Coal", "group": "raw", "desc": "Burns long and hot. Lies open in dark patches."},
	"iron_ore": {"name": "Iron ore", "group": "raw", "desc": "Rusty red rock. Only a furnace gets the iron out."},
	"copper_ore": {"name": "Copper ore", "group": "raw", "desc": "Green veined rock, richer than common ore. Needs a furnace."},
	"clay": {"name": "Clay", "group": "raw", "desc": "Soft grey earth. Fired it turns to brick."},
	"sand": {"name": "Sand", "group": "raw", "desc": "Clean grains for heat-proof bricks and insulators."},
	"latex": {"name": "Raw latex", "group": "raw", "desc": "Milky sap of the latex tree."},
	"charcoal": {"name": "Charcoal", "group": "material", "desc": "Wood with the water driven out. Burns hotter than it."},
	"ash": {"name": "Ash", "group": "material", "desc": "What a fire leaves behind."},
	"slag": {"name": "Slag", "group": "material", "desc": "Glassy waste of a furnace. A crusher makes gravel of it."},
	"fired_brick": {"name": "Fired brick", "group": "material", "desc": "Stands heat that would crack stone."},
	"refractory_brick": {"name": "Refractory brick", "group": "material", "desc": "Lines furnaces and boilers."},
	"refined_copper": {"name": "Refined copper", "group": "material", "desc": "Clean copper from the furnace."},
	"refined_iron": {"name": "Refined iron", "group": "material", "desc": "A forged bloom, ready to be shaped."},
	"iron_plate": {"name": "Iron plate", "group": "material", "desc": "For boilers, cylinders and presses."},
	"iron_rod": {"name": "Iron rod", "group": "material", "desc": "For pistons, cranks and fasteners."},
	"copper_strip": {"name": "Copper strip", "group": "material", "desc": "A quarter of a plate, cut with shears."},
	"copper_wire": {"name": "Copper wire", "group": "material", "desc": "Bare wire drawn through a die."},
	"wire_offcut": {"name": "Copper offcut", "group": "material", "desc": "Scrap from cutting. Ten of them melt down to one refined copper."},
	"rubber_gel": {"name": "Rubber gel", "group": "material", "desc": "Thickened latex."},
	"rubber_sheet": {"name": "Rubber sheet", "group": "material", "desc": "Seals cold water and insulates wire."},
	"ceramic_insulator": {"name": "Ceramic insulator", "group": "part", "desc": "Keeps current where it belongs."},
	"iron_gear": {"name": "Iron gear", "group": "part", "desc": "Sixteen teeth that do not split."},
	"iron_fastener_pack": {"name": "Fastener pack", "group": "part", "desc": "Bolts and rivets for one assembly."},
	"heat_insulation": {"name": "Heat insulation", "group": "part", "desc": "Fibre and brick dust around hot parts."},
	"metal_seal": {"name": "Heat-proof seal", "group": "part", "desc": "Copper and insulation for steam joints."},
	"metal_tube": {"name": "Metal tube", "group": "part", "desc": "Rolled iron with a sealed seam."},
	"metal_cylinder": {"name": "Cylinder", "group": "part", "desc": "The chamber a piston runs in."},
	"piston_assembly": {"name": "Piston", "group": "part", "desc": "Steam pushes it back and forth."},
	"crankshaft_assembly": {"name": "Crankshaft", "group": "part", "desc": "Turns back and forth into round and round."},
	"collection_cup": {"name": "Collection cup", "group": "part", "desc": "Hangs under a tree tap and holds eight pieces of latex."},
	"coil": {"name": "Copper coil", "group": "part", "desc": "Insulated wire wound on a core."},
	"magnet_core": {"name": "Magnetic core", "group": "part", "desc": "Iron shaped to carry a field."},
	"permanent_magnet": {"name": "Permanent magnet", "group": "part", "desc": "A core that keeps its field."},
	"generator_rotor": {"name": "Generator rotor", "group": "part", "desc": "The turning half of a dynamo or motor."},
	"generator_stator": {"name": "Generator stator", "group": "part", "desc": "The standing half of a dynamo or motor."},
	"commutator": {"name": "Commutator", "group": "part", "desc": "Keeps the current flowing one way."},
	"brush_assembly": {"name": "Brushes", "group": "part", "desc": "Charcoal contacts that ride on the commutator."},
	"terminal_block": {"name": "Terminal block", "group": "part", "desc": "Where cable meets machine."},
	"water_hose": {"name": "Water hose", "group": "part", "desc": "Hang it between two water ports up to 8 m apart. Full of water it carries over a rise."},
	"steam_hose": {"name": "Steam hose", "group": "part", "desc": "Lined hose for steam. Hang it between two steam ports."},
	"insulated_cable": {"name": "Insulated cable", "group": "part", "desc": "Hang it between two terminals: one piece a metre, out and back."},
	"assembler_upgrade_kit": {"name": "Assembler upgrade kit", "group": "part", "desc": "Click a mechanical assembler with it, and a steam crank in your bag, to convert it."},
	"port_adapter": {"name": "Port adapter", "group": "part", "desc": "A loose docking lip. Machines grow their own beside a conveyor; a steel silo is bolted together with two of these."},
	"blueprint_sheet": {"name": "Blueprint sheet", "group": "part", "desc": "Takes one plan of a factory, or the record of one experiment."},
	"stone_axe": {"name": "Stone axe", "group": "tool", "desc": "Fells trees twice as fast as bare hands."},
	"stone_pickaxe": {"name": "Stone pickaxe", "group": "tool", "desc": "Breaks rock and ore twice as fast as bare hands."},
	"copper_axe": {"name": "Copper axe", "group": "tool", "desc": "Fells trees three times as fast as bare hands."},
	"copper_pickaxe": {"name": "Copper pickaxe", "group": "tool", "desc": "Breaks rock and ore three times as fast as bare hands."},
	"sickle": {"name": "Sickle", "group": "tool", "desc": "Cuts bushes twice as fast as bare hands."},
	"hand_saw": {"name": "Hand saw", "group": "tool", "desc": "Saws planks and timber at a workbench. A sawmill gives twice as much."},
	"chisel": {"name": "Chisel", "group": "tool", "desc": "Dresses stone blocks at a workbench. A grinder wastes less."},
	"hammer": {"name": "Stone hammer", "group": "tool", "desc": "Beats copper at a workbench. A trip hammer wastes less."},
	"charcoal_mark": {"name": "Marking stick", "group": "tool", "desc": "Draws on fibre sheets. It is not used up."},
	"empty_bucket": {"name": "Bucket", "group": "tool", "desc": "Fill it at a lake or river: 10 litres."},
	"half_bucket": {"name": "Bucket, half full", "group": "tool", "desc": "Five litres of water."},
	"filled_bucket": {"name": "Bucket of water", "group": "tool", "desc": "Ten litres of water. Pour it into a funnel, tank or boiler."},
	"priming_bulb": {"name": "Priming bulb", "group": "tool", "desc": "Click a hose end with it to fill the hose with water."},
	"crucible": {"name": "Crucible", "group": "tool", "desc": "Holds glowing metal. A furnace needs one built in."},
	"metal_mould": {"name": "Casting mould", "group": "tool", "desc": "Gives gears and cylinders their shape."},
	"manual_shears": {"name": "Metal shears", "group": "tool", "desc": "Cut plate on the workbench."},
	"bench_vice": {"name": "Bench vice", "group": "tool", "desc": "Holds a piece still on the workbench."},
	"bench_roller": {"name": "Hand roller", "group": "tool", "desc": "Rolls strips into rods on the workbench."},
	"wire_draw_die": {"name": "Wire die", "group": "tool", "desc": "A hard plate with a fine hole."},
	"wire_drawer": {"name": "Wire drawer", "group": "tool", "desc": "Pulls rods through a die into wire."},
	"bench_press": {"name": "Bench press", "group": "tool", "desc": "Presses rubber and plate flat."},
	"bench_cutter": {"name": "Wire cutter", "group": "tool", "desc": "Cuts wire and cable to length."},
	"bench_stripper": {"name": "Wire stripper", "group": "tool", "desc": "Bares the ends of a cable."},
	"bench_winder": {"name": "Coil winder", "group": "tool", "desc": "Winds wire evenly on a core."},
	"bench_insulation_jig": {"name": "Insulation jig", "group": "tool", "desc": "Guides a wire into its rubber sleeve."},
}

## Tools that speed up gathering: id -> {for: resource kinds, wait: seconds between strokes}.
static var TOOLS: Dictionary = _tools()
const BRIDGE_TOOLS: Dictionary = {
	"stone_axe": {"for": ["tree", "latex_tree"], "wait": 0.45},
	"copper_axe": {"for": ["tree", "latex_tree"], "wait": 0.3},
	"stone_pickaxe": {"for": ["rock", "ore", "coal", "iron_ore", "copper_ore", "clay", "sand"], "wait": 0.45},
	"copper_pickaxe": {"for": ["rock", "ore", "coal", "iron_ore", "copper_ore", "clay", "sand"], "wait": 0.3},
	"sickle": {"for": ["bush"], "wait": 0.45},
}
const BARE_HANDS_WAIT: float = 0.9

## Gatherable world resources. "hits" gather actions empty one; each yields "per_hit" items and
## what "extra" lists. pick_center / pick_radius: analytic picking sphere (local, scaled).
static var RESOURCES: Dictionary = BRIDGE_RESOURCES.merged(EraTwoItems.RESOURCES)
const BRIDGE_RESOURCES: Dictionary = {
	"tree": {"name": "Tree", "item": "wood", "per_hit": 3, "hits": 3, "block_radius": 0.7, "extra": {"branch": 2, "bark": 1},
		"pick_center": Vector3(0, 2.0, 0), "pick_radius": 1.5, "verb": "Chop"},
	"rock": {"name": "Rock", "item": "stone", "per_hit": 2, "hits": 4, "block_radius": 1.0, "extra": {},
		"pick_center": Vector3(0, 0.5, 0), "pick_radius": 1.0, "verb": "Quarry"},
	"ore": {"name": "Ore deposit", "item": "ore", "per_hit": 1, "hits": 5, "block_radius": 1.0, "extra": {},
		"pick_center": Vector3(0, 0.6, 0), "pick_radius": 1.1, "verb": "Mine"},
	"bush": {"name": "Bush", "item": "plant_fiber", "per_hit": 2, "hits": 2, "block_radius": 0.5, "extra": {"branch": 1},
		"pick_center": Vector3(0, 0.4, 0), "pick_radius": 0.7, "verb": "Cut"},
	"latex_tree": {"name": "Latex tree", "item": "wood", "per_hit": 2, "hits": 3, "block_radius": 0.7, "extra": {"branch": 1},
		"pick_center": Vector3(0, 2.0, 0), "pick_radius": 1.3, "verb": "Chop"},
	"coal": {"name": "Coal patch", "item": "coal", "per_hit": 2, "hits": 90, "block_radius": 1.2, "extra": {},
		"pick_center": Vector3(0, 0.2, 0), "pick_radius": 1.1, "verb": "Mine"},
	"iron_ore": {"name": "Iron patch", "item": "iron_ore", "per_hit": 2, "hits": 90, "block_radius": 1.2, "extra": {},
		"pick_center": Vector3(0, 0.2, 0), "pick_radius": 1.1, "verb": "Mine"},
	"copper_ore": {"name": "Copper patch", "item": "copper_ore", "per_hit": 2, "hits": 90, "block_radius": 1.2, "extra": {},
		"pick_center": Vector3(0, 0.2, 0), "pick_radius": 1.1, "verb": "Mine"},
	"clay": {"name": "Clay patch", "item": "clay", "per_hit": 2, "hits": 90, "block_radius": 1.2, "extra": {},
		"pick_center": Vector3(0, 0.1, 0), "pick_radius": 1.1, "verb": "Dig"},
	"sand": {"name": "Sand patch", "item": "sand", "per_hit": 2, "hits": 90, "block_radius": 1.2, "extra": {},
		"pick_center": Vector3(0, 0.1, 0), "pick_radius": 1.1, "verb": "Dig"},
}


static func _tools() -> Dictionary:
	var out: Dictionary = BRIDGE_TOOLS.duplicate(true)
	for id: String in EraTwoItems.TOOLS_ALSO:
		out[id]["for"].append_array(EraTwoItems.TOOLS_ALSO[id])
	return out.merged(EraTwoItems.TOOLS)


## The tool itself and every better one that does the same work.
static func tool_or_better(id: String) -> Array:
	return [id] + (EraTwoItems.BETTER.get(id, []) as Array)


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
