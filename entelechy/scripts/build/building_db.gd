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

const CRATE_MAX: int = 200
## How many pieces movers put into a machine before they wait (hands may fill it completely).
const FEED_MAX: int = 20

## What a processing machine turns into what. Progress runs in the native core.
const PROCESS: Dictionary = {
	"crusher": {"in": "ore", "out": "crushed_ore", "yield": 1, "load": 11.0},
	"sawmill": {"in": "wood", "out": "planks", "yield": 2, "load": 13.0},
}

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
	"crusher": {"name": "Crusher", "group": "Processing", "ports": [2], "inertia": 2.0, "friction": 1.0,
		"role": "Grinds ore into crushed ore. Output leaves on the side away from the shaft."},
	"sawmill": {"name": "Sawmill", "group": "Processing", "ports": [2], "inertia": 1.5, "friction": 1.0,
		"role": "Saws wood into planks. Output leaves on the side away from the shaft."},
	"crate": {"name": "Storage crate", "group": "Logistics", "ports": [],
		"role": "Holds 200 items. Hoppers empty it, conveyors and chutes fill it."},
	"hopper": {"name": "Feeder hopper", "group": "Logistics", "ports": [],
		"role": "Takes items from the crate or machine behind it and drops them ahead. Needs no power."},
	"chute": {"name": "Gravity chute", "group": "Logistics", "ports": [],
		"role": "Items slide ahead without power. At most 3 chutes in a row, then the slope runs out."},
	"conveyor": {"name": "Conveyor", "group": "Logistics", "ports": [1, 3], "inertia": 0.6, "friction": 1.5,
		"role": "Carries items ahead while a shaft from the side turns it. Conveyors in a row share the drive."},
}
const GROUPS: PackedStringArray = ["Power", "Transmission", "Control", "Processing", "Logistics", "Workshop"]
const MOVERS: PackedStringArray = ["hopper", "chute", "conveyor"]
const MAX_CHUTES: int = 3

## Workshop parts live in their own layer (session.structures) and share a cell with a machine.
## slot: "floor", "edge" (one per side, by rotation), "post" (cell corner), "beam", "roof".
const STRUCTURES: Dictionary = {
	"foundation": {"name": "Foundation", "slot": "floor", "role": "Level stone base. Evens out ground that is too rough for machines."},
	"floor": {"name": "Plank floor", "slot": "floor", "role": "Wooden floor for level ground."},
	"wall": {"name": "Wall", "slot": "edge", "role": "Closes one side of a cell. You cannot walk through it."},
	"doorway": {"name": "Doorway", "slot": "edge", "role": "A framed opening on one side of a cell."},
	"railing": {"name": "Railing", "slot": "edge", "role": "Waist-high guard on one side of a cell."},
	"post": {"name": "Post", "slot": "post", "role": "Timber post on a cell corner. Carries beams and roofs."},
	"beam": {"name": "Beam", "slot": "beam", "role": "Timber beam at roof height. Needs a post, wall or beam next to it."},
	"roof": {"name": "Roof", "slot": "roof", "role": "Covers a cell. Needs a post, wall, beam or roof next to it."},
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
	return String(INFO[kind]["group"]) if INFO.has(kind) else "Workshop"


static func dir_of(rot: int) -> Vector2i:
	return DIRS[posmod(rot, 4)]


static func turns(kind: String) -> bool:
	return INFO.has(kind) and INFO[kind].has("inertia")
