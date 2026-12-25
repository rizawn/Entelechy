class_name SiteWork
extends RefCounted
## What makes room for a works and gives it a floor: charges and excavators that take a hill down to a level
## (Earthworks), and what brings wet concrete to its formwork (Pouring). Tables only, as in Drills.

const BEHIND: Array = [Vector2i(-1, 0)]
const SIGNALS: Array = ["L", "N", "+", "-", "ENABLE", "SLOW", "RESET", "READY", "RUN", "FAULT", "FULL", "PULSE"]
## How an excavator's level lies to its own foot, in metres.
const LIFTS: Array[float] = [0.0, -0.5, -1.0, -2.0, -3.0, 0.5, 1.0, 2.0, 3.0]
const LEVELS: Array = ["at its foot", "0.5 m below its foot", "1 m below its foot", "2 m below its foot", "3 m below its foot", "0.5 m above its foot", "1 m above its foot", "2 m above its foot", "3 m above its foot"]

## levels: [cells a side of the square behind it, metres it may go from the ground nature made]
## shift: [cubic metres a run, work, load in N*m, rpm]: cubic metres a minute = rpm * m3 / (4 * work)
## fills: puts what it takes away into low places of the same square
const MACHINES: Dictionary = {
	"steam_excavator": {"name": "Steam excavator", "group": "Processing", "ports": [], "covers": BEHIND, "steam": EraTwo.ALL, "joules": 9000.0, "watts": 700.0, "holds": 200, "levels": [9, 8.0], "shift": [4, 1, 15.0, 60.0], "sets": LEVELS,
		"role": "Takes the ground behind it down to its own level, 9 by 9 cells, and never deeper. Earth goes on in front; what finds no room is tipped away."},
	"electric_excavator": {"name": "Electric excavator", "group": "Processing", "ports": [], "covers": BEHIND, "inertia": 12.0, "friction": 1.4, "source": EraThree.LINE, "wire": true, "holds": 400, "levels": [15, 15.0], "shift": [8, 2, 95.0, 150.0], "sets": LEVELS,
		"el": {"type": "dc_motor", "posts": ["+", "-"], "v": 120.0, "w": 2000.0, "rpm": 150.0, "eff": 0.88}, "role": "A chain of buckets on direct current, 120 V. Levels 15 by 15 cells behind it, up to 15 m deep into a slope."},
	"grading_rig": {"name": "Grading rig", "group": "Processing", "ports": [], "covers": [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(-1, 1)], "shop": true, "unit": true, "data": true, "holds": 600, "levels": [21, 25.0], "shift": [20, 3, 200.0, 180.0], "fills": true, "sets": LEVELS,
		"el": {"type": "housing", "posts": SIGNALS, "v": 400.0, "w": 6000.0, "links": 14}, "role": "Cuts and fills: earth from the high places of 21 by 21 cells goes into the low ones. A controller sets level and speed over the data cable."},
	"earthmover": {"name": "Earthmover", "group": "Processing", "ports": [], "covers": [Vector2i(-1, 0), Vector2i(-2, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(-2, -1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-2, 1)],
		"shop": true, "unit": true, "data": true, "holds": 900, "gives": 2, "levels": [31, 60.0], "shift": [32, 2, 400.0, 150.0], "fills": true, "sets": LEVELS,
		"el": {"type": "housing", "posts": SIGNALS, "v": 400.0, "w": 12000.0, "links": 14}, "role": "Moves a hill: 600 cubic metres a minute, 31 by 31 cells, up to 60 m deep. Cuts, fills, and stops when all is level."},
	"concrete_hopper": {"name": "Concrete hopper", "group": "Logistics", "ports": [], "only": "wet_concrete", "pours": [3.0, 0.5],
		"role": "Holds 60 wet concrete and lets it run into formwork up to 3 m away, by its own weight. A belt, an arm or a hand fills it."},
	"concrete_pump": {"name": "Concrete pump", "group": "Logistics", "ports": [], "covers": BEHIND, "only": "wet_concrete", "concrete": true, "shop": true, "unit": true, "data": true,
		"el": {"type": "housing", "posts": SIGNALS, "v": 400.0, "w": 2200.0, "links": 14}, "role": "Presses wet concrete through a hose to a pouring boom, 4 pieces a second. Only concrete: water runs through it without use."},
	"pouring_boom": {"name": "Pouring boom", "group": "Logistics", "ports": [], "only": "wet_concrete", "concrete": true, "pours": [8.0, 0.25],
		"role": "The far end of a concrete hose. Pours into formwork up to 8 m around it, the pour that was begun first."},
}
const CRATES: Dictionary = {"concrete_hopper": 60, "concrete_pump": 80, "pouring_boom": 40}

const OPENS: Dictionary = {"Phase D: Steam conversion": ["blasting_charge"], "Mining and transport": ["steam_excavator"], "Electromechanical control": ["electric_excavator"], "Control everywhere": ["laser_level"],
	"The operator": ["grading_rig"], "The precision factory": ["earthmover"], "Concrete": ["concrete_hopper"], "Power for a country": ["mixer_wagon"], "Electrified industry": ["concrete_pump", "concrete_hose", "pouring_boom"]}

const RECIPES: Dictionary = {
	# a sealed cartridge full of steam: made up, like all it does
	"blasting_charge": {"in": {"metal_cylinder": 1, "metal_seal": 1, "rope": 1}, "out": {"blasting_charge": 4}, "at": "workbench"},
	"laser_level": {"in": {"spirit_level": 1, "light_sensor": 1, "indicator_lamp": 1, "electronics_housing": 1}, "out": {"laser_level": 1}, "at": "workbench"},
	"steam_excavator": {"in": {"steel_frame": 2, "industrial_piston": 1, "cylinder_casting": 1, "steel_plate": 6, "steel_gear": 2, "steam_pipe": 2}, "out": {"steam_excavator": 1}, "at": "workbench", "needs": "wrench"},
	"electric_excavator": {"in": {"steel_frame": 3, "heavy_dc_motor": 1, "industrial_gearbox": 1, "steel_plate": 8, "steel_gear": 4, "industrial_bearing": 4}, "out": {"electric_excavator": 1}, "at": "workbench", "needs": "wrench"},
	"grading_rig": {"in": {"steel_frame": 6, "heavy_motor_kit": 2, "motor_drive": 1, "input_board": 1, "output_board": 1, "laser_level": 1, "steel_plate": 12, "industrial_bearing": 6}, "out": {"grading_rig": 1}, "at": "workbench", "needs": "wrench"},
	"earthmover": {"in": {"grading_rig": 1, "hydraulic_cylinder": 4, "great_motor": 1, "machine_plate": 12, "servo_drive": 2, "steel_frame": 8}, "out": {"earthmover": 1}, "at": "workbench", "needs": "wrench"},
	"concrete_hopper": {"in": {"frame": 1, "iron_plate": 6}, "out": {"concrete_hopper": 1}, "at": "workbench"},
	"mixer_wagon": {"in": {"ore_wagon": 1, "concrete_mixer_2": 1}, "out": {"mixer_wagon": 1}, "at": "workbench", "needs": "wrench"},
	"concrete_pump": {"in": {"steel_frame": 2, "heavy_motor_kit": 1, "industrial_piston": 2, "cylinder_casting": 2, "steel_plate": 4}, "out": {"concrete_pump": 1}, "at": "workbench", "needs": "wrench"},
	"concrete_hose": {"in": {"rubber_sheet": 2, "steel_wire": 4}, "out": {"concrete_hose": 2}, "at": "workbench"},
	"pouring_boom": {"in": {"steel_frame": 2, "water_pipe": 4, "industrial_bearing": 2}, "out": {"pouring_boom": 1}, "at": "workbench", "needs": "wrench"},
}

const ITEMS: Dictionary = {
	"blasting_charge": {"name": "Industrial blasting charge", "group": "tool", "desc": "Takes a hill down to a level, up to 8 by 8 cells at once and never deeper. Mark two corners; nothing that is built comes to harm."},
	"laser_level": {"name": "Laser level", "group": "tool", "desc": "Takes a height from 60 m away for hoe and charge, and paints the ground around: red stands above it, blue lies below."},
	"concrete_hose": {"name": "Concrete hose", "group": "part", "desc": "Wide, with steel wound into it. Leads wet concrete from a pump to a pouring boom, and nothing else."},
	"mixer_wagon": {"name": "Mixer wagon", "group": "machine", "desc": "Carries 120 wet concrete on rails. The axle turns its drum. Standing still it lets it run into formwork up to 4 m beside the track."},
}


## One recipe for each excavator: a run takes so many cubic metres away.
static func add_recipes(all: Dictionary) -> void:
	for kind: String in MACHINES:
		if MACHINES[kind].has("shift"):
			var m: Array = MACHINES[kind]["shift"]
			all["shift_" + kind] = {"in": {}, "out": {"soil": m[0]}, "at": kind, "load": m[2], "work": m[1], "vein": "earth"}


## Cubic metres a minute at its proper speed.
static func rate(kind: String) -> float:
	var m: Array = MACHINES[kind]["shift"]
	return float(m[3]) * float(m[0]) / (RecipeDB.REVS * float(m[1]))
