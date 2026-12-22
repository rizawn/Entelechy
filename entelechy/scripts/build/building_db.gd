class_name BuildingDB
extends RefCounted
## Placeable machine kinds. The kind string is identical to the item id that is consumed
## when placing in survival mode, and to the kind passed to visuals/machines.gd make().

const KINDS: PackedStringArray = ["crank", "shaft", "gears", "load", "crusher"]
const HOTBAR: PackedStringArray = ["crank", "shaft", "gears", "load", "crusher"]

## Orientation: 0 = +X, 1 = +Z, 2 = -X, 3 = -Z. The output shaft of a machine points that way.
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const DIR_NAMES: PackedStringArray = ["+X (east)", "+Z (south)", "-X (west)", "-Z (north)"]

## Gameplay parameters handed to the native model as `load` (N*m, resisting torque at the
## last shaft). The native core owns what these loads DO to speed and stall.
const CRUSHER_LOAD_NM: float = 6.0
const LOAD_BLOCK_NM: float = 4.0

const MAX_CHAIN_LENGTH: int = 64
const MAX_BUILDINGS: int = 2048

const INFO: Dictionary = {
	"crank": {"name": "Hand crank", "role": "Input. Hold the interact button on it to turn it."},
	"shaft": {"name": "Shaft", "role": "Carries rotation to the next machine in line."},
	"gears": {"name": "Gear pair", "role": "Half speed, double torque, reversed direction. Needs a shaft on both sides."},
	"load": {"name": "Mechanical load", "role": "Adds resistance. Counts as a shaft in the line."},
	"crusher": {"name": "Crusher", "role": "End of the line. Feed ore, turn the crank, collect crushed ore."},
}


## Middle of the crank's handle, relative to its turning shaft (metres, output along +X).
const CRANK_GRIP: Vector3 = Vector3(-0.4175, 0.25, 0.0)


static func is_kind(kind: String) -> bool:
	return KINDS.has(kind)


static func display_name(kind: String) -> String:
	if INFO.has(kind):
		return INFO[kind]["name"]
	return kind


static func dir_of(rot: int) -> Vector2i:
	return DIRS[posmod(rot, 4)]


## Number of single gears a kind contributes to the native chain model.
static func gear_count(kind: String) -> int:
	return 2 if kind == "gears" else 0


## Number of shafts a kind contributes (a load block is a shaft that resists).
static func shaft_count(kind: String) -> int:
	return 1 if (kind == "shaft" or kind == "load") else 0
