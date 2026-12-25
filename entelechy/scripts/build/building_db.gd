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
const SOURCE_STEAM_CRANK: int = 3
const SOURCE_STEAM_ENGINE: int = 4
const SOURCE_INDUSTRIAL_ENGINE: int = 6
const SOURCE_TURBINE: int = 7

## Machines on upper floors keep one Vector2i per cell: the storey is added to z in steps far
## beyond the world's edge, so neighbours, shafts and movers work the same on every floor.
const STRIDE: int = 1 << 24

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
static var CRATES: Dictionary = SiteWork.CRATES.merged({"crate_small": 60, "crate": 200, "bin": 400, "crate_large": 600, "steel_crate": 1200, "silo": 4000, "rail_station": 400, "component_feeder": 1200, "pallet": 160, "fixture_table": 4, "tool_rack": 8})
## How many pieces of each input movers put into a machine before they wait (hands may add more).
const FEED_MAX: int = 20

## kind -> mechanics and text.
##   ports   directions of the machine's own frame with a shaft end: 0 +X, 1 +Z, 2 -X, 3 -Z
##   inertia kg*m^2, friction N*m (dry), of every turning half
##   halves  the input (-X) and output (+X) side turn separately
##   covers  further cells of the machine's own frame it stands on, next to its origin
##   water, steam  sides with a pipe port (0..3 as above), or ALL for every free side
##   litres, joules  water and steam it holds;  wire: it has electric terminals
##   fire    it burns fuel;  fit: a tool that has to be built in before it works
static var INFO: Dictionary = _all()
const STEAM_AGE: Dictionary = {
	"crank": {"name": "Hand crank", "group": "Power", "ports": [0], "inertia": 1.0, "friction": 0.2, "source": SOURCE_CRANK,
		"role": "Power source: your arm. Hold the interact button on it. It slows down under load."},
	"waterwheel": {"name": "Waterwheel", "group": "Power", "ports": [0], "inertia": 300.0, "friction": 4.0, "source": SOURCE_WHEEL,
		"role": "Power source: the river. Stands on the bank with the wheel over flowing water. Slow but strong."},
	"steam_crank": {"name": "Steam crank", "group": "Power", "ports": [0], "inertia": 3.0, "friction": 0.4, "source": SOURCE_STEAM_CRANK,
		"steam": [1, 2, 3], "joules": 8000.0,
		"role": "Power source: steam pushes a piston, the piston turns the shaft. 200 W at best, from 1000 W of steam."},
	"steam_engine": {"name": "Small steam engine", "group": "Power", "ports": [0], "inertia": 12.0, "friction": 0.8, "source": SOURCE_STEAM_ENGINE,
		"covers": [Vector2i(-1, 0)], "steam": ALL, "joules": 16000.0,
		"role": "Power source: two cylinders and a flywheel. 480 W at best, from a whole boiler's 2400 W."},
	"small_motor": {"name": "Small motor", "group": "Power", "ports": [0], "inertia": 0.5, "friction": 0.1, "source": EraThree.LINE, "wire": true,
		"role": "Turns a shaft from 48 V. 45 W at best, from 60 W of current."},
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
	"custom_drive": {"name": "Custom transmission", "group": "Transmission", "ports": [0, 2], "inertia": 0.6, "friction": 0.3, "halves": true,
		"role": "An open frame. Fit the gears you choose: their teeth set the ratio."},
	"workbench": {"name": "Workbench", "group": "Processing", "ports": [],
		"role": "Needed for tools, parts and machines. Click it to craft, press E to work on it with your tools."},
	"research_workbench": {"name": "Research desk", "group": "Processing", "ports": [],
		"role": "Write down what your machines have proved. That opens the next phase."},
	"charcoal_kiln": {"name": "Charcoal kiln", "group": "Processing", "ports": [], "fire": true,
		"role": "Chars wood without letting it burn. Needs fuel of its own."},
	"brick_kiln": {"name": "Brick kiln", "group": "Processing", "ports": [], "fire": true,
		"role": "Fires clay and sand into bricks, insulators and crucibles. Needs fuel."},
	"stone_furnace": {"name": "Stone furnace", "group": "Processing", "ports": [], "fire": true, "fit": "crucible",
		"role": "Refines copper and iron ore. Needs fuel and one crucible built in. Slag is left over."},
	"steam_assembler": {"name": "Steam assembler", "group": "Processing", "ports": [], "covers": [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(-1, 1)],
		"steam": ALL, "joules": 6000.0, "watts": 400.0,
		"role": "Puts two materials together with steam: cable, coils, fasteners and more. Slow but steady."},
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
	"drill": {"name": "Shaft drill", "group": "Processing", "ports": [2], "inertia": 1.2, "friction": 1.0,
		"role": "The first drill: a shaft turns it, whatever turns the shaft. It takes ore from the surface of a field, or works on under a cleared rock or ore deposit, slowly and without end."},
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
	"inclined_conveyor": {"name": "Inclined conveyor", "group": "Logistics", "ports": [1, 3], "inertia": 1.8, "friction": 3.0,
		"covers": [Vector2i(1, 0), Vector2i(2, 0)], "role": "Carries items up one storey over three cells. The shaft turns it at the low end."},
	"steam_inserter": {"name": "Steam inserter", "group": "Logistics", "ports": [], "steam": ALL, "joules": 2000.0, "watts": 250.0,
		"role": "An arm that takes one item two cells ahead and puts it beside or behind itself. Click it to turn the drop side."},
	"splitter": {"name": "Splitter", "group": "Logistics", "ports": [],
		"role": "Deals items out in turn: ahead, right, left. Skips a side that is full."},
	"merger": {"name": "Merger", "group": "Logistics", "ports": [],
		"role": "Joins up to three lines into one and takes from each in turn."},
	"sorter": {"name": "Sorter", "group": "Logistics", "ports": [],
		"role": "The chosen item goes ahead, everything else to the right. Click it with that item in hand."},
	"tree_tap": {"name": "Tree tap", "group": "Water", "ports": [], "fit": "collection_cup",
		"role": "Set it on a latex tree and hang a collection cup under it. The sap runs slowly while the tree lives."},
	"water_intake": {"name": "Water intake", "group": "Water", "ports": [], "water": ALL,
		"role": "Draws from a lake or river next to it. The water does not climb by itself: lead it down, or pump it."},
	"fill_funnel": {"name": "Fill funnel", "group": "Water", "ports": [], "water": ALL, "litres": 10.0,
		"role": "Pour a bucket in here. It drains into the pipes, tank or boiler beside it."},
	"water_tank": {"name": "Water tank", "group": "Water", "ports": [], "water": ALL, "litres": 200.0,
		"role": "Holds 200 litres. Water leaves it only towards something lower."},
	"water_pipe": {"name": "Water pipe", "group": "Water", "ports": [], "water": [0, 2], "litres": 10.0,
		"role": "Leads cold water. Steam parts do not fit it."},
	"fluid_junction": {"name": "Water junction", "group": "Water", "ports": [], "water": [0, 1, 2, 3], "litres": 10.0,
		"role": "Joins water pipes from four sides."},
	"water_valve": {"name": "Water valve", "group": "Water", "ports": [], "water": [0, 2], "litres": 10.0,
		"role": "Opens and closes a water line."},
	"siphon_valve": {"name": "Siphon shutoff", "group": "Water", "ports": [], "water": [0, 2], "litres": 10.0,
		"role": "Ends a hose and closes it, so that a filled siphon stays filled."},
	"hand_water_pump": {"name": "Hand water pump", "group": "Water", "ports": [], "water": [0, 2], "lift": 8.0,
		"role": "Hold the interact button to pump water from the back to the front, up to 8 m high."},
	"beam_water_pump": {"name": "Beam water pump", "group": "Water", "ports": [1, 3], "inertia": 4.0, "friction": 0.8, "water": [0, 2], "lift": 15.0,
		"role": "A rocking beam lifts water while a shaft turns it. The higher the lift, the more torque it takes."},
	"boiler": {"name": "Small boiler", "group": "Steam", "ports": [], "fire": true, "water": [1, 2, 3], "litres": 20.0, "steam": [0], "joules": 80000.0,
		"role": "Fire below, water above. Gives up to 2400 W of steam at the front. Pour water in with a bucket or lead it in."},
	"steam_pipe": {"name": "Steam pipe", "group": "Steam", "ports": [], "steam": [0, 2], "joules": 2000.0,
		"role": "Insulated pipe for steam. Every metre loses a little heat."},
	"steam_elbow": {"name": "Steam elbow", "group": "Steam", "ports": [], "steam": [1, 2], "joules": 2000.0,
		"role": "Turns a steam line by a quarter."},
	"steam_junction": {"name": "Steam junction", "group": "Steam", "ports": [], "steam": [0, 1, 2, 3], "joules": 2000.0,
		"role": "Splits a steam line. All branches share the same steam."},
	"steam_valve": {"name": "Steam valve", "group": "Steam", "ports": [], "steam": [0, 2], "joules": 2000.0,
		"role": "Opens and closes a steam line."},
	"steam_relief": {"name": "Steam relief", "group": "Steam", "ports": [], "steam": [0, 2], "joules": 2000.0,
		"role": "Lets steam out by itself when the line reaches its limit."},
	"steam_gauge": {"name": "Steam gauge", "group": "Steam", "ports": [], "steam": [0, 2], "joules": 2000.0,
		"role": "Shows how full the line is and how much steam passes."},
	"steam_buffer": {"name": "Steam buffer", "group": "Steam", "ports": [], "steam": [0, 1, 2, 3], "joules": 40000.0,
		"role": "A small vessel that evens out a line. It stores steam and makes none."},
	"steam_exhaust": {"name": "Exhaust outlet", "group": "Steam", "ports": [], "steam": [0, 1, 2, 3], "joules": 2000.0,
		"role": "Empties a steam line into the open air while it is open."},
	"small_dynamo": {"name": "Small dynamo", "group": "Electric", "ports": [2], "inertia": 2.0, "friction": 0.4, "wire": true,
		"role": "Turns shaft power into 48 V, at most 320 W. It wants 120 rpm and gives back three quarters."},
	"steam_converter": {"name": "Steam-electric converter", "group": "Electric", "ports": [], "covers": [Vector2i(-1, 0), Vector2i(-2, 0)], "steam": ALL, "joules": 16000.0, "wire": true,
		"role": "Engine and dynamo on one bed. 320 W at best, from the same steam the two would take."},
	"power_pole": {"name": "Small power pole", "group": "Electric", "ports": [], "wire": true, "role": "Holds cable up. A cable reaches 8 m from pole to pole."},
	"wall_terminal": {"name": "Wall terminal", "group": "Electric", "ports": [], "wire": true, "role": "A branch point for cable inside a workshop."},
	"dc_switch": {"name": "Manual switch", "group": "Electric", "ports": [], "wire": true, "role": "Connects or separates the cables that end on it."},
	"fuse_module": {"name": "Pilot fuse", "group": "Electric", "ports": [], "wire": true, "role": "Separates its cables when more than 7 A pass. Click it to set it again."},
	"electric_meter": {"name": "Pilot power meter", "group": "Electric", "ports": [], "wire": true, "role": "Shows what the source can give, what is asked for, what arrives and what the cables lose."},
	"electric_lamp": {"name": "Workshop lamp", "group": "Electric", "ports": [], "wire": true, "role": "20 W of warm light."},
}
const ALL: Array = [0, 1, 2, 3, "sides"]
## Cables and hoses that are hung between two machines: item -> what both ends need, reach in cells.
static var LINKS: Dictionary = {"water_hose": "water", "steam_hose": "steam", "data_cable": "data", "hydraulic_hose": "oil", "air_hose": "air", "concrete_hose": "concrete"}.merged(EraThree.CABLES.keys().reduce(func(all: Dictionary, id: String) -> Dictionary: return all.merged({id: "wire"}), {}))
const LINK_MAX: int = 8
const SPAN_MAX: int = 40 # between two transmission towers
## Joules in one piece of fuel, and how many pieces a firebox holds.
const FUELS: Dictionary = {"coke": 1000000.0, "coal": 900000.0, "charcoal": 360000.0, "wood": 200000.0, "branch": 40000.0}
const FUEL_MAX: int = 20
const ASH_J: float = 1500000.0
## Gears a custom transmission takes -> teeth.
const DRIVE_GEARS: Dictionary = {"gear_wood": 12, "iron_gear": 16, "gear_large": 24}
const GROUPS: PackedStringArray = ["Power", "Transmission", "Control", "Processing", "Logistics", "Water", "Steam", "Electric", "Switchgear", "Automation", "Meters", "Electronics", "Fluid power", "Own machines", "Railway", "Concrete", "Structure", "Walls", "Roof", "Access"]
const MOVERS: PackedStringArray = ["hopper", "chute", "conveyor", "conveyor_corner", "inclined_conveyor", "fast_conveyor", "fast_corner", "electric_conveyor", "rapid_conveyor", "rapid_corner", "precision_conveyor", "heavy_conveyor", "splitter", "merger", "sorter", "route_gate"]
const MAX_CHUTES: int = 3

## Workshop parts live in their own layer (session.structures) and share a cell with a machine.
## slot: "floor", "mount", "edge" (one per side, by rotation), "post" (cell corner), "beam", "roof", "step".
## top: how high an edge part blocks (metres). opens: a click opens it. rise: metres climbed per cell.
static var STRUCTURES: Dictionary = WORKSHOP.merged(EraTwo.STRUCTURES)
const WORKSHOP: Dictionary = {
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
	"gable_wall": {"name": "Gable wall", "group": "Walls", "slot": "edge", "top": 2.5, "role": "A wall with a slanted top that closes the end of a sloped roof."},
	"upper_floor_mount": {"name": "Machine floor mount", "group": "Structure", "slot": "mount", "role": "Spreads the weight of a machine on an upper floor. Shaft machines and boilers need one there."},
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
	return INFO.has(kind) and INFO[kind]["group"] == "Processing" and not kind in ["workbench", "research_workbench"]


## A drill: works on what lies in the ground.
static func digs(kind: String) -> bool:
	return kind == "drill" or (INFO.has(kind) and INFO[kind].has("digs"))


static func _all() -> Dictionary:
	return Drills.with_machines(LateEras.machines(EraFive.with_machines(EraFour.with_machines(EraThree.with_machines(STEAM_AGE.merged(EraTwo.MACHINES))))))


## A table by kind, with the entry of an older machine also under the newer ones that are like it.
static func shared(table: Dictionary, but: PackedStringArray = []) -> Dictionary:
	if INFO.is_empty(): # the class that asks was loaded before this one had its tables
		INFO = _all()
	var out: Dictionary = table.duplicate()
	for kind: String in INFO:
		if not out.has(kind) and table.has(like(kind)) and not but.has(kind):
			out[kind] = table[like(kind)]
	return out


## The kind whose controls, texts and rules a machine shares: itself, or an older machine.
static func like(kind: String) -> String:
	return INFO[kind].get("like", kind) if INFO.has(kind) else kind


static func is_crate(kind: String) -> bool:
	return CRATES.has(kind)


static func dir_of(rot: int) -> Vector2i:
	return DIRS[posmod(rot, 4)]


static func turns(kind: String) -> bool:
	return INFO.has(kind) and INFO[kind].has("inertia")


static func storey_of(cell: Vector2i) -> int:
	return floori((cell.y + STRIDE / 2) / float(STRIDE))


## The cell on the ground below (or the cell itself).
static func ground(cell: Vector2i) -> Vector2i:
	return Vector2i(cell.x, cell.y - storey_of(cell) * STRIDE)


static func on_storey(cell: Vector2i, storey: int) -> Vector2i:
	return Vector2i(cell.x, cell.y + storey * STRIDE)


## A direction or offset of a machine's own frame, turned into the world's.
static func turned(v: Vector2i, rot: int) -> Vector2i:
	return v.x * dir_of(rot) + v.y * dir_of(rot + 1)


## Every cell a machine stands on, its origin first.
static func cells_of(cell: Vector2i, b: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = [cell]
	for v: Vector2i in INFO[b["kind"]].get("covers", []):
		out.append(cell + turned(v, b["rot"]))
	return out


## Where a machine's products and a mover's load go.
static func ahead_of(cell: Vector2i, b: Dictionary) -> Vector2i:
	if b["kind"] == "inclined_conveyor":
		return on_storey(cell + dir_of(b["rot"]) * 3, 1)
	return beyond(cell, b, b["rot"])


## The first cell that is not its own, straight away from its origin in a world direction.
static func beyond(cell: Vector2i, b: Dictionary, d: int) -> Vector2i:
	var at: Vector2i = cell + dir_of(d)
	if INFO[b["kind"]].has("covers"):
		var own: Array[Vector2i] = cells_of(cell, b)
		while own.has(at):
			at += dir_of(d)
	return at


## World sides [cell, direction] of a machine that carry a "water" or "steam" port.
static func pipe_sides(cell: Vector2i, b: Dictionary, medium: String) -> Array:
	var sides: Variant = INFO[b["kind"]].get(medium)
	if sides == null:
		return []
	var own: Array[Vector2i] = cells_of(cell, b)
	var out: Array = []
	for c: Vector2i in (own if sides.has("sides") else [cell]):
		for d in 4:
			if sides.has(posmod(d - int(b["rot"]), 4)) and not own.has(c + DIRS[d]):
				out.append([c, d])
	return out


## Teeth ratio (output speed / input speed) of a custom transmission, 0 while gears are missing.
static func drive_ratio(b: Dictionary) -> float:
	var g: Array = b.get("gears", [])
	return 0.0 if g.size() < 2 else -float(DRIVE_GEARS[g[0]]) / float(DRIVE_GEARS[g[1]])
