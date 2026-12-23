class_name MachineMotion
extends RefCounted
## Which parts of a machine model move, about which point and how far. MachineModels reads this.

const AXIS := Vector3(0.0, 0.5, 0.0)
const PLANET_R := 0.216

## kind -> { spin group name: [ratio, pivot, follows the input half?, axis if not "x"] }
static var SPIN: Dictionary = {
	"crank": {"Spin_Main": [1.0, AXIS]},
	"shaft": {"Spin_Main": [1.0, AXIS]},
	"gears": {
		"Spin_Sun": [-2.0, AXIS],
		"Spin_Ring": [1.0, AXIS],
		"Spin_Planet1": [4.0, _planet(0.0)],
		"Spin_Planet2": [4.0, _planet(TAU / 3.0)],
		"Spin_Planet3": [4.0, _planet(2.0 * TAU / 3.0)],
	},
	"load": {"Spin_Main": [1.0, AXIS]},
	"crusher": {"Spin_A": [1.0, AXIS], "Spin_B": [-1.0, Vector3(0.0, 0.5, 0.17)]},
	"waterwheel": {"Spin_Main": [1.0, AXIS]},
	"gearbox": {"Spin_In": [1.0, AXIS, true], "Spin_Out": [1.0, AXIS]},
	"junction": {"Spin_Main": [1.0, AXIS], "Spin_Side": [1.0, AXIS, false, "z"]},
	"pulley": {"Spin_Main": [1.0, AXIS]},
	"clutch": {"Spin_In": [1.0, AXIS, true], "Spin_Out": [1.0, AXIS]},
	"flywheel": {"Spin_Main": [1.0, AXIS]},
	"brake": {"Spin_Main": [1.0, AXIS]},
	"sawmill": {"Spin_Main": [1.0, AXIS]},
	"conveyor": {"Spin_Side": [1.0, Vector3(0.0, 0.295, 0.0), false, "z"]},
	"shaft_bearing": {"Spin_Main": [1.0, AXIS]},
	"gears_large": {
		"Spin_Sun": [-4.0, AXIS],
		"Spin_Ring": [1.0, AXIS],
		"Spin_Planet1": [8.0 / 3.0, _planet(0.0, 0.2)],
		"Spin_Planet2": [8.0 / 3.0, _planet(TAU / 3.0, 0.2)],
		"Spin_Planet3": [8.0 / 3.0, _planet(2.0 * TAU / 3.0, 0.2)],
	},
	"sifter": {"Spin_Main": [1.0, AXIS]},
	"trip_hammer": {"Spin_Main": [1.0, AXIS]},
	"grinder": {"Spin_Main": [1.0, AXIS]},
	"lathe": {"Spin_Main": [1.0, AXIS]},
	"drill": {"Spin_Main": [1.0, AXIS], "Spin_Rod": [2.0 / 3.0, Vector3.ZERO, false, "y"]},
	"assembler": {"Spin_Main": [1.0, AXIS], "Spin_Side": [-2.0, Vector3(0.0, 0.8, 0.0)]},
	"steam_crank": {"Spin_Main": [1.0, AXIS]},
	"steam_engine": {"Spin_Main": [1.0, AXIS]},
	"steam_converter": {"Spin_Main": [1.0, AXIS]},
	"small_motor": {"Spin_Main": [1.0, AXIS]},
	"small_dynamo": {"Spin_Main": [1.0, AXIS]},
	"custom_drive": {"Spin_In": [1.0, AXIS, true], "Spin_Out": [1.0, AXIS]},
	"beam_water_pump": {"Spin_Side": [1.0, AXIS, false, "z"]},
	"inclined_conveyor": {"Spin_Side": [1.0, Vector3(0.0, 0.40, 0.0), false, "z"]},
}
## Parts that the shaft shakes or lifts: kind -> [pivot, turn (rad) or move (m) at the top, times per
## turn, falls back at once?]
const ROCKS: Dictionary = {
	"sifter": [Vector3.ZERO, Vector3(0.022, 0.0, 0.0), 1.0, false],
	"trip_hammer": [Vector3(0.07, 0.69, 0.40), Vector3(0.2, 0.0, 0.0), 4.0, true],
	"assembler": [Vector3.ZERO, Vector3(0.0, 0.09, 0.0), 1.0, true],
	"steam_crank": [Vector3.ZERO, Vector3(0.0, 0.075, 0.0), 1.0, false],
	"steam_engine": [Vector3.ZERO, Vector3(0.0, 0.08, 0.0), 1.0, false],
	"steam_converter": [Vector3.ZERO, Vector3(0.0, 0.08, 0.0), 1.0, false],
	"steam_assembler": [Vector3.ZERO, Vector3(0.0, -0.28, 0.0), 1.0, true],
	"hand_water_pump": [Vector3(-0.10, 0.96, 0.0), Vector3(0.0, 0.0, 0.32), 1.0, false],
	"beam_water_pump": [Vector3(0.0, 1.29, 0.0), Vector3(0.0, 0.0, 0.17), 1.0, false],
}
## Parts that show an amount or a state; PlantViews moves them. kind -> group -> pivot.
const PARTS: Dictionary = {
	"charcoal_kiln": {"Glow": Vector3(0.18, 0.1, 0.0)},
	"brick_kiln": {"Glow": Vector3(0.18, 0.1, 0.0)},
	"stone_furnace": {"Glow": Vector3(0.12, 0.2, 0.0), "Fit": Vector3.ZERO},
	"boiler": {"Glow": Vector3(0.0, 0.2, 0.26), "Needle": Vector3(-0.10, 1.02, 0.0)},
	"steam_gauge": {"Needle": Vector3(0.0, 0.78, 0.0)},
	"electric_meter": {"Needle": Vector3(0.0, 0.96, 0.0)},
	"electric_lamp": {"Glow": Vector3(0.32, 1.86, 0.0)},
	"water_tank": {"Level": Vector3.ZERO},
	"tree_tap": {"Fit": Vector3.ZERO},
	"steam_inserter": {"Boom": Vector3.ZERO, "Arm": Vector3.ZERO, "Grip": Vector3.ZERO},
	"gable_wall": {"Slope": Vector3.ZERO, "Fill": Vector3.ZERO},
}
## kind -> [lever pivot, axis, and for simple switches: property, its resting value, angle otherwise]
const LEVERS: Dictionary = {"gearbox": [Vector3(0.0, 0.66, 0.0), Vector3(0, 0, 1)],
	"clutch": [Vector3(0.145, 0.35, 0.22), Vector3(0, 0, 1)], "brake": [Vector3(0.06, 0.53, 0.31), Vector3(1, 0, 0), "on", false, 0.42],
	"water_valve": [Vector3(0.0, 0.5, 0.0), Vector3(0, 1, 0), "on", true, PI / 2.0],
	"siphon_valve": [Vector3(0.0, 0.5, 0.0), Vector3(0, 1, 0), "on", true, PI / 2.0],
	"steam_valve": [Vector3(0.0, 0.62, 0.0), Vector3(0, 1, 0), "on", true, 1.2],
	"steam_exhaust": [Vector3(0.0, 0.62, 0.0), Vector3(0, 0, 1), "on", false, 0.9],
	"dc_switch": [Vector3(0.05, 0.80, 0.0), Vector3(0, 0, 1), "on", true, -1.0],
	"fuse_module": [Vector3(0.09, 1.06, 0.0), Vector3(0, 0, 1), "tripped", false, -1.5]}


static func _planet(phi: float, r: float = PLANET_R) -> Vector3:
	return Vector3(0.0, 0.5 + r * cos(phi), r * sin(phi))
