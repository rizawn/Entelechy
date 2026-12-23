class_name BuildingDB
extends RefCounted
## Placeable machine kinds. The kind string is identical to the item id that is consumed
## when placing in survival mode, and to the kind passed to visuals/machines.gd make().

## Orientation: 0 = +X, 1 = +Z, 2 = -X, 3 = -Z. The output shaft of a machine points that way.
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const DIR_NAMES: PackedStringArray = ["+X (east)", "+Z (south)", "-X (west)", "-Z (north)"]
const MAX_BUILDINGS: int = 2048

const SOURCE_NONE: int = 0
const SOURCE_CRANK: int = 1
const SOURCE_WHEEL: int = 2

## Selectable gearbox ratios, output speed / input speed.
const GEARBOX: Array[float] = [1.0, 2.0, 3.0, 4.0, 0.5, 0.25]
const GEARBOX_NAMES: PackedStringArray = ["1 : 1", "1 : 2 faster", "1 : 3 faster", "1 : 4 faster", "2 : 1 slower", "4 : 1 slower"]
## A gearbox only shifts below this speed (rad/s), like a real one without synchronisers.
const SHIFT_MAX_RAD_S: float = 0.6

const CLUTCH_NM: float = 250.0
const BELT_NM: float = 150.0
const BELT_EFF: float = 0.95
const BELT_MAX: int = 8
const BRAKE_NM: float = 300.0
const LOAD_BLOCK_NM: float = 4.0

## Waterwheel centre and its along-flow reach, in cells of the wheel's own frame.
const WHEEL_X: float = -2.1
const WHEEL_SPACING: int = 4
const WHEEL_MIN_FLOW: float = 0.3

## What a storage building holds. A bin takes one kind of item only.
const CRATES: Dictionary = {"crate_small": 60, "crate": 200, "bin": 400, "crate_large": 600}
## How many pieces of each input movers put into a machine before they wait (hands may add more).
const FEED_MAX: int = 20

## kind -> mechanics and text.
##   ports   directions of the machine's own frame with a shaft end: 0 +X, 1 +Z, 2 -X, 3 -Z
##   inertia kg*m^2, friction N*m (dry), of every turning half
##   halves  the input (-X) and output (+X) side turn separately
const INFO: Dictionary = {
	"crank": {"name": "Hand crank", "group": "Power", "ports": [0], "inertia": 1.0, "friction": 0.2, "source": SOURCE_CRANK,
		"role": "Power source: your arm. Hold the interact button on it. It slows down under load."},
	"waterwheel": {"name": "Waterwheel", "group": "Power", "ports": [0], "inertia": 300.0, "friction": 4.0, "source": SOURCE_WHEEL,
		"role": "Power source: the river. Stands on the bank with the wheel over flowing water. Slow but strong."},
	"shaft": {"name": "Shaft", "group": "Transmission", "ports": [0, 2], "inertia": 0.3, "friction": 0.05,
		"role": "Carries rotation to the next machine in line."},
	"gears": {"name": "Gear pair", "group": "Transmission", "ports": [0, 2], "inertia": 0.4, "friction": 0.1, "halves": true,
		"role": "Half speed, double torque, reversed direction. Turned around it doubles the speed."},
	"gearbox": {"name": "Gearbox", "group": "Transmission", "ports": [0, 2], "inertia": 0.4, "friction": 0.15, "halves": true,
		"role": "Selectable ratio. It shifts only at a standstill, so put a clutch between it and the power source."},
	"junction": {"name": "Shaft junction", "group": "Transmission", "ports": [0, 1, 2, 3], "inertia": 0.3, "friction": 0.1,
		"role": "Bevel gears join four shafts at one speed. Each branch takes the torque its own load needs."},
	"pulley": {"name": "Belt pulley", "group": "Transmission", "ports": [0, 2], "inertia": 0.5, "friction": 0.08,
		"role": "A belt links two parallel pulleys up to 8 m apart. It slips when overloaded."},
	"clutch": {"name": "Clutch", "group": "Control", "ports": [0, 2], "inertia": 0.3, "friction": 0.05, "halves": true,
		"role": "Connects or separates two shafts while they turn. Slips above 250 N·m."},
	"flywheel": {"name": "Flywheel", "group": "Control", "ports": [0, 2], "inertia": 15.0, "friction": 0.1,
		"role": "Stores energy in its spin and evens out load changes. It creates no power."},
	"brake": {"name": "Brake", "group": "Control", "ports": [0, 2], "inertia": 0.4, "friction": 0.05,
		"role": "Clamps the shaft with up to 300 N·m when applied."},
	"load": {"name": "Mechanical load", "group": "Control", "ports": [0, 2], "inertia": 0.5, "friction": 0.05,
		"role": "Adds a steady 4 N·m of resistance, for testing a line."},
	"shaft_bearing": {"name": "Shaft on bearings", "group": "Transmission", "ports": [0, 2], "inertia": 0.3, "friction": 0.008,
		"role": "A shaft in copper bushings. It drags six times less, which counts on long lines."},
	"gears_large": {"name": "Reduction gears", "group": "Transmission", "ports": [0, 2], "inertia": 0.9, "friction": 0.12, "halves": true,
		"role": "Quarter speed, four times the torque, reversed direction. Turned around it speeds a waterwheel up."},
	"workbench": {"name": "Workbench", "group": "Processing", "ports": [],
		"role": "Needed for tools, parts and machines. Click it, or craft while you stand next to it."},
	"crusher": {"name": "Crusher", "group": "Processing", "ports": [2], "inertia": 2.0, "friction": 1.0,
		"role": "Grinds ore, or stone into gravel. Output leaves on the side away from the shaft."},
	"sawmill": {"name": "Sawmill", "group": "Processing", "ports": [2], "inertia": 1.5, "friction": 1.0,
		"role": "Saws wood into planks or timber, and planks into shingles."},
	"sifter": {"name": "Sifter", "group": "Processing", "ports": [2], "inertia": 0.8, "friction": 0.6,
		"role": "Shakes copper grains out of crushed ore. The rest is gravel."},
	"trip_hammer": {"name": "Trip hammer", "group": "Processing", "ports": [2], "inertia": 4.0, "friction": 1.2,
		"role": "A cam lifts a heavy hammer and lets it fall: plates, nails and brackets from cold copper."},
	"grinder": {"name": "Grindstone", "group": "Processing", "ports": [2], "inertia": 5.0, "friction": 0.8,
		"role": "Grinds stone blocks flat and copper edges sharp."},
	"lathe": {"name": "Lathe", "group": "Processing", "ports": [2], "inertia": 1.0, "friction": 0.6,
		"role": "Turns rods, gear blanks and pegs. Makes twice as much of a timber as a workbench."},
	"drill": {"name": "Rock drill", "group": "Processing", "ports": [2], "inertia": 1.2, "friction": 1.0,
		"role": "Drills deep under a cleared rock or ore deposit. Slow, but it never tires."},
	"assembler": {"name": "Mechanical assembler", "group": "Processing", "ports": [2], "inertia": 2.5, "friction": 1.0,
		"role": "Cams and fingers put parts together: walls, frames, gears, crates, shafts, conveyors."},
	"crate_small": {"name": "Small crate", "group": "Logistics", "ports": [],
		"role": "Holds 60 items."},
	"crate": {"name": "Storage crate", "group": "Logistics", "ports": [],
		"role": "Holds 200 items. Hoppers empty it, conveyors and chutes fill it."},
	"bin": {"name": "Open bin", "group": "Logistics", "ports": [],
		"role": "Holds 400 pieces of one single item, open to see."},
	"crate_large": {"name": "Reinforced crate", "group": "Logistics", "ports": [],
		"role": "Holds 600 items."},
	"hopper": {"name": "Feeder hopper", "group": "Logistics", "ports": [],
		"role": "Takes items from the crate or machine behind it and drops them ahead. Needs no power."},
	"chute": {"name": "Gravity chute", "group": "Logistics", "ports": [],
		"role": "Items slide ahead without power. At most 3 chutes in a row, then the slope runs out."},
	"conveyor": {"name": "Conveyor", "group": "Logistics", "ports": [1, 3], "inertia": 0.6, "friction": 1.5,
		"role": "Carries items ahead while a shaft from the side turns it. Conveyors in a row share the drive."},
	"conveyor_corner": {"name": "Conveyor corner", "group": "Logistics", "ports": [], "inertia": 0.6, "friction": 1.8,
		"role": "Leads a conveyor around a corner. The belt that feeds it also drives it and the next one."},
	"splitter": {"name": "Splitter", "group": "Logistics", "ports": [],
		"role": "Deals items out in turn: ahead, right, left. Skips a side that is full."},
	"merger": {"name": "Merger", "group": "Logistics", "ports": [],
		"role": "Joins up to three lines into one and takes from each in turn."},
	"sorter": {"name": "Sorter", "group": "Logistics", "ports": [],
		"role": "The chosen item goes ahead, everything else to the right. Click it with that item in hand."},
}
const GROUPS: PackedStringArray = ["Power", "Transmission", "Control", "Processing", "Logistics", "Structure", "Walls", "Roof", "Access"]
const MOVERS: PackedStringArray = ["hopper", "chute", "conveyor", "conveyor_corner", "splitter", "merger", "sorter"]
const MAX_CHUTES: int = 3

## Workshop parts live in their own layer (session.structures) and share a cell with a machine.
## slot: "floor", "edge" (one per side, by rotation), "post" (cell corner), "beam", "roof", "step".
## top: how high an edge part blocks (metres). opens: a click opens it. rise: metres climbed per cell.
const STRUCTURES: Dictionary = {
	"foundation": {"name": "Foundation", "group": "Structure", "slot": "floor", "role": "Level stone base. Evens out ground that is too rough for machines."},
	"floor": {"name": "Plank floor", "group": "Structure", "slot": "floor", "role": "Wooden floor for level ground, and for the storeys above."},
	"floor_stone": {"name": "Paving", "group": "Structure", "slot": "floor", "role": "Stone slabs on gravel for yards and paths."},
	"post": {"name": "Post", "group": "Structure", "slot": "post", "role": "Timber post on a cell corner. Carries beams, floors and roofs."},
	"post_stone": {"name": "Stone pillar", "group": "Structure", "slot": "post", "role": "Pillar on a cell corner. Carries beams, floors and roofs."},
	"beam": {"name": "Beam", "group": "Structure", "slot": "beam", "role": "Timber beam at roof height. Needs a post, wall or beam next to it."},
	"brace": {"name": "Corner brace", "group": "Structure", "slot": "brace", "role": "Diagonal timber between a post and a beam."},
	"wall": {"name": "Wall", "group": "Walls", "slot": "edge", "top": 2.5, "role": "Closes one side of a cell. You cannot walk through it."},
	"wall_log": {"name": "Log wall", "group": "Walls", "slot": "edge", "top": 2.5, "role": "Rough round logs. Needs no saw."},
	"wall_stone": {"name": "Stone wall", "group": "Walls", "slot": "edge", "top": 2.5, "role": "Dressed blocks for a solid workshop."},
	"half_wall": {"name": "Half wall", "group": "Walls", "slot": "edge", "top": 1.1, "role": "Waist-high boards. You can look over it."},
	"half_wall_stone": {"name": "Low stone wall", "group": "Walls", "slot": "edge", "top": 1.1, "role": "Waist-high blocks."},
	"window": {"name": "Window", "group": "Walls", "slot": "edge", "top": 2.5, "role": "A wall with an opening for light."},
	"window_stone": {"name": "Stone window", "group": "Walls", "slot": "edge", "top": 2.5, "role": "A stone wall with an opening for light."},
	"doorway": {"name": "Doorway", "group": "Access", "slot": "edge", "top": 0.0, "role": "A framed opening on one side of a cell."},
	"doorway_stone": {"name": "Stone doorway", "group": "Access", "slot": "edge", "top": 0.0, "role": "A stone frame around an opening."},
	"door": {"name": "Door", "group": "Access", "slot": "edge", "top": 2.5, "opens": true, "role": "Click it to open and close."},
	"railing": {"name": "Railing", "group": "Walls", "slot": "edge", "top": 1.05, "role": "Waist-high guard on one side of a cell."},
	"fence": {"name": "Fence", "group": "Walls", "slot": "edge", "top": 1.1, "role": "Woven branches around a yard."},
	"gate": {"name": "Gate", "group": "Access", "slot": "edge", "top": 1.1, "opens": true, "role": "A fence that opens. Click it."},
	"stairs": {"name": "Stairs", "group": "Access", "slot": "step", "rise": 0.83333, "role": "Three in a row climb one storey."},
	"stairs_stone": {"name": "Stone stairs", "group": "Access", "slot": "step", "rise": 0.83333, "role": "Three in a row climb one storey."},
	"ramp": {"name": "Ramp", "group": "Access", "slot": "step", "rise": 0.5, "role": "Five in a row climb one storey."},
	"ramp_stone": {"name": "Gravel ramp", "group": "Access", "slot": "step", "rise": 0.5, "role": "Five in a row climb one storey."},
	"roof": {"name": "Roof", "group": "Roof", "slot": "roof", "role": "Flat boards over a cell. Needs a post, wall, beam or roof next to it."},
	"roof_slope": {"name": "Sloped roof", "group": "Roof", "slot": "roof", "rise": 0.5, "role": "Shingles that rise ahead. The next one behind it continues the slope."},
	"roof_corner": {"name": "Roof corner", "group": "Roof", "slot": "roof", "role": "Joins two slopes at a corner."},
	"roof_ridge": {"name": "Roof ridge", "group": "Roof", "slot": "roof", "role": "Closes the top where two slopes meet."},
}

## Middle of the crank's handle, relative to its turning shaft (metres, output along +X).
const CRANK_GRIP: Vector3 = Vector3(-0.4175, 0.25, 0.0)


static func kinds() -> PackedStringArray:
	return PackedStringArray(INFO.keys())


static func is_kind(kind: String) -> bool:
	return INFO.has(kind)


static func is_structure(kind: String) -> bool:
	return STRUCTURES.has(kind)


static func is_placeable(kind: String) -> bool:
	return INFO.has(kind) or STRUCTURES.has(kind)


static func display_name(kind: String) -> String:
	if INFO.has(kind):
		return INFO[kind]["name"]
	if STRUCTURES.has(kind):
		return STRUCTURES[kind]["name"]
	return kind


static func role(kind: String) -> String:
	return String((INFO.get(kind, STRUCTURES.get(kind, {"role": ""})) as Dictionary)["role"])


static func group(kind: String) -> String:
	return String((INFO.get(kind, STRUCTURES.get(kind, {"group": ""})) as Dictionary)["group"])


## A machine that turns inputs into outputs by a recipe of RecipeDB.
static func is_station(kind: String) -> bool:
	return INFO.has(kind) and INFO[kind]["group"] == "Processing" and kind != "workbench"


static func is_crate(kind: String) -> bool:
	return CRATES.has(kind)


static func dir_of(rot: int) -> Vector2i:
	return DIRS[posmod(rot, 4)]


static func turns(kind: String) -> bool:
	return INFO.has(kind) and INFO[kind].has("inertia")
