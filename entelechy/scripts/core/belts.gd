class_name Belts
extends RefCounted
## Belts and what they carry. A belt moves with its shaft, so one kind serves several steps: the wooden one gives 30
## pieces a minute at 7.5 rpm, 60 at 15, 120 at 30 and 240 at 60; the industrial one twice that. The three below reach
## what the largest drills bring up.

## kind -> [units a tenth of a second at 60 rpm, most units a tenth of a second]; 1000 units are a cell, 250 lie between two
## pieces, so units * 2.4 is pieces a minute.
const RATES: Dictionary = {"conveyor": [100.0, 250], "conveyor_corner": [100.0, 250], "inclined_conveyor": [33.0, 83], "fast_conveyor": [200.0, 250], "fast_corner": [200.0, 250], "electric_conveyor": [200.0, 250],
	"rapid_conveyor": [300.0, 300], "precision_conveyor": [400.0, 400], "heavy_conveyor": [500.0, 500], "rapid_corner": [500.0, 500]}

const MACHINES: Dictionary = {
	"rapid_conveyor": {"like": "conveyor", "name": "Rapid conveyor", "group": "Logistics", "ports": [1, 3], "inertia": 1.1, "friction": 1.2, "role": "A smooth plastic belt on ball bearings: 720 pieces a minute from 60 turns of its shaft."},
	"rapid_corner": {"like": "conveyor_corner", "name": "Rapid corner", "group": "Logistics", "ports": [], "inertia": 1.1, "friction": 1.4, "role": "Leads a rapid, precision or heavy conveyor around a corner as fast as they are."},
	"precision_conveyor": {"like": "conveyor", "name": "Precision conveyor", "group": "Logistics", "ports": [1, 3], "inertia": 1.2, "friction": 1.2, "role": "Driven by gears instead of slipping rollers: 960 pieces a minute from 60 turns of its shaft."},
	"heavy_conveyor": {"like": "conveyor", "name": "Heavy conveyor", "group": "Logistics", "ports": [1, 3], "inertia": 1.6, "friction": 1.6, "role": "Steel plates on two chains, for the largest drills: 1200 pieces a minute from 60 turns of its shaft."},
}

const OPENS: Dictionary = {"Materials engineering": ["rapid_conveyor", "rapid_corner"], "Arms for every task": ["precision_conveyor"], "The precision factory": ["heavy_conveyor"]}

const RECIPES: Dictionary = {
	"rapid_conveyor": {"in": {"steel_sheet": 1, "industrial_bearing": 1, "polymer_sheet": 1}, "out": {"rapid_conveyor": 2}, "at": "workbench"},
	"rapid_corner": {"in": {"steel_sheet": 2, "industrial_bearing": 2, "polymer_sheet": 1}, "out": {"rapid_corner": 1}, "at": "workbench"},
	"precision_conveyor": {"in": {"rapid_conveyor": 2, "precision_gear": 1, "steel_rod": 2}, "out": {"precision_conveyor": 2}, "at": "workbench"},
	"heavy_conveyor": {"in": {"precision_conveyor": 2, "machine_plate": 1, "steel_shaft": 1}, "out": {"heavy_conveyor": 2}, "at": "workbench"},
	"assemble_rapid_belt": {"in": {"steel_sheet": 1, "industrial_bearing": 1, "polymer_sheet": 1}, "out": {"rapid_conveyor": 3}, "at": "industrial_assembler", "load": 40.0, "work": 3},
}


## Units a belt moves in a tenth of a second at this speed of its shaft.
static func units(kind: String, rpm: float) -> int:
	var r: Array = RATES.get(kind, [100.0, 250])
	return clampi(int(rpm / 60.0 * float(r[0])), 0, r[1]) if rpm >= 5.0 else 0


## A belt of the same shape that carries more.
static func better(kind: String, old: String) -> bool:
	return RATES.has(kind) and RATES.has(old) and BuildingDB.like(kind) == BuildingDB.like(old) and RATES[kind][0] > RATES[old][0] \
		and BuildingDB.INFO[kind].get("ports", []) == BuildingDB.INFO[old].get("ports", [])
