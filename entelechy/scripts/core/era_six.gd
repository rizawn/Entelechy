class_name EraSix
extends RefCounted
## Machines of Era VI, the Automation Age, and its seven phases: modular controllers, motion, robots and the cell they
## work in. BuildingDB, ItemDB and RecipeDB merge them into their own lists.
##
##   plc      module of a controller, see PlcRack;  robot: which arm of RobotArm it is
##   motion   "axis" or "table", see MotionUnit;  kg: what it moves

const PAIR: Array = ["L", "N"]
const HOUSED: Array = ["L", "N", "+", "-"]
const EIGHT: Array = ["1", "2", "3", "4", "5", "6", "7", "8"]
const FOUR: Array = ["1", "2", "3", "4"]
const ROBOT_POSTS: Array = ["L", "N", "+", "-", "IN1", "IN2", "IN3", "IN4", "IN5", "IN6", "OUT1", "OUT2", "OUT3", "OUT4", "OUT5", "OUT6"]

const MACHINES: Dictionary = {
	# ---- the controller and its modules
	"plc_cpu": {"name": "Controller processor", "group": "Electronics", "ports": [], "gadget": "plc", "plc": true, "data": true, "el": {"type": "gadget", "posts": ["+", "-"], "gives": [], "v": 10.0, "w": 2.0, "ohm": 50.0, "links": 6},
		"role": "The head of a modular controller. Put its modules in a row to its right, side by side and turned the same way: that row is the backplane. Runs a program of rungs ten times a second."},
	"plc_supply": {"name": "Controller supply", "group": "Electronics", "ports": [], "plc": true, "el": {"type": "housing", "posts": HOUSED, "v": 230.0, "w": 60.0, "links": 12},
		"role": "Makes 10 V for a whole row of modules and for the sensors at them out of 230 V. Stands left of the processor or anywhere in the row."},
	"plc_inputs": {"name": "Input module", "group": "Electronics", "ports": [], "gadget": "plc", "plc": true, "el": {"type": "gadget", "posts": ["+", "-"] + EIGHT, "gives": [], "v": 10.0, "w": 0.3, "ohm": 330.0, "links": 24},
		"role": "Eight inputs that are on or off: above 6 V is on, below is off."},
	"plc_outputs": {"name": "Output module", "group": "Electronics", "ports": [], "gadget": "plc", "plc": true, "el": {"type": "gadget", "posts": ["+", "-"] + EIGHT, "gives": [2, 3, 4, 5, 6, 7, 8, 9], "v": 10.0, "w": 0.5, "ohm": 200.0, "links": 24},
		"role": "Eight outputs of 10 V for signals: interfaces, gates, lamps, robots. For load take relays."},
	"plc_relays": {"name": "Relay module", "group": "Electronics", "ports": [], "gadget": "plc", "plc": true, "el": {"type": "gadget", "posts": ["+", "-", "K1", "K1'", "K2", "K2'", "K3", "K3'", "K4", "K4'"], "gives": [], "relays": 4, "v": 10.0, "w": 1.0, "ohm": 100.0, "links": 16},
		"role": "Four contacts of 10 A that belong to no voltage: for the coils of contactors, valves and small motors."},
	"plc_analog_in": {"name": "Analog input module", "group": "Electronics", "ports": [], "gadget": "plc", "plc": true, "el": {"type": "gadget", "posts": ["+", "-"] + FOUR, "gives": [], "v": 10.0, "w": 0.5, "ohm": 200.0, "links": 16},
		"role": "Four readings of 1 to 9 V in thousandths. Knows a cut wire from an empty tank."},
	"plc_analog_out": {"name": "Analog output module", "group": "Electronics", "ports": [], "gadget": "plc", "plc": true, "el": {"type": "gadget", "posts": ["+", "-"] + FOUR, "gives": [2, 3, 4, 5], "v": 10.0, "w": 0.7, "ohm": 150.0, "links": 16},
		"role": "Four voltages that a program sets: 0 to 10 V for motor drives, 1 to 9 V for governor drives and axes."},
	"plc_counter": {"name": "Counter module", "group": "Electronics", "ports": [], "gadget": "counter", "plc": true, "el": {"type": "gadget", "posts": ["+", "-"] + FOUR, "gives": [], "v": 10.0, "w": 0.4, "ohm": 250.0, "links": 16},
		"role": "Four counters that count by themselves, five a second, whatever the program is doing meanwhile. After 65535 comes 0."},
	"plc_link": {"name": "Rack link", "group": "Electronics", "ports": [], "gadget": "plc", "plc": true, "data": true, "el": {"type": "gadget", "posts": ["+", "-"], "gives": [], "v": 10.0, "w": 0.3, "ohm": 330.0, "links": 4},
		"role": "Ends a row. Lead a data cable to a second one, and the row goes on behind that: inputs at the other end of a hall."},
	"hmi_panel": {"name": "Operator screen", "group": "Electronics", "ports": [], "gadget": "screen", "plc": true, "data": true, "el": {"type": "gadget", "posts": ["+", "-"], "gives": [], "v": 10.0, "w": 2.0, "ohm": 50.0, "links": 4},
		"role": "Shows what the program of a controller wants shown: readings, lamps, alarms, keys and set points. In the row of its controller, or anywhere at its data cable."},
	# ---- motion
	"linear_axis": {"name": "Servo axis", "group": "Electronics", "ports": [], "motion": "axis", "kg": 60.0, "speed": 0.35, "covers": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "el": {"type": "housing", "posts": HOUSED + ["TARGET", "ENABLE", "RESET", "POSITION", "READY", "HOMED", "FAULT"], "v": 230.0, "w": 400.0, "links": 12},
		"role": "A carriage on a screw, four metres long, with a servo motor that knows where it is. Goes where TARGET says, 1 V one end, 9 V the other. Takes up to 60 kg at the near end and hands on at the far one."},
	"stepper_axis": {"name": "Stepper axis", "group": "Electronics", "ports": [], "motion": "axis", "kg": 15.0, "speed": 0.25, "open": true, "covers": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "el": {"type": "housing", "posts": HOUSED + ["TARGET", "ENABLE", "RESET", "POSITION", "READY", "HOMED", "FAULT"], "v": 230.0, "w": 150.0, "links": 12},
		"role": "The cheap one: it only counts its steps. With more than 15 kg it loses some, stands elsewhere than it says and has to go home again."},
	"indexing_table": {"name": "Indexing table", "group": "Electronics", "ports": [], "motion": "table", "kg": 40.0, "speed": 0.5, "covers": [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "el": {"type": "housing", "posts": HOUSED + ["MOVE", "LOCK", "AT_PLACE", "LOCKED", "LOADED"], "v": 230.0, "w": 300.0, "links": 12},
		"role": "A round table with four places. MOVE turns it, LOCK holds it. While it is locked it takes a piece from behind and hands one on in front."},
	# ---- robots
	"cartesian_robot": {"name": "Cartesian robot", "group": "Electronics", "ports": [], "robot": "cartesian", "data": true, "el": {"type": "housing", "posts": ROBOT_POSTS, "v": 230.0, "w": 700.0, "links": 16},
		"role": "Three straight axes. Reaches 2.6 m ahead and 1.6 m to each side, from above, up to 10 kg. The robot to begin with."},
	"scara_robot": {"name": "SCARA robot", "group": "Electronics", "ports": [], "robot": "scara", "data": true, "el": {"type": "housing", "posts": ROBOT_POSTS, "v": 230.0, "w": 800.0, "links": 16},
		"role": "Two flat joints and a quick hand. The fastest for small parts: 2.1 m around, from above, up to 6 kg."},
	"palletizer_robot": {"name": "Four-axis robot", "group": "Electronics", "ports": [], "base": 1, "robot": "fouraxis", "data": true, "el": {"type": "housing", "posts": ROBOT_POSTS, "v": 400.0, "w": 2400.0, "links": 16},
		"role": "Strong and simple, its tool always points down. 80 kg, 3 m around: for pallets, crates and whole machines."},
	"sixaxis_robot": {"name": "Six-axis robot", "group": "Electronics", "ports": [], "robot": "sixaxis", "data": true, "el": {"type": "housing", "posts": ROBOT_POSTS, "v": 400.0, "w": 1800.0, "links": 16},
		"role": "Reaches in from every side, so it can also load a machine through its door. 2.4 m around, up to 20 kg."},
	"gantry_robot": {"name": "Gantry robot", "group": "Electronics", "ports": [], "base": 1, "robot": "gantry", "data": true, "covers": [Vector2i(5, 0)], "el": {"type": "housing", "posts": ROBOT_POSTS, "v": 400.0, "w": 2000.0, "links": 16},
		"role": "A bridge on two feet, five metres apart. Everything below it is free, and it lifts 120 kg."},
	"inspection_robot": {"name": "Inspection robot", "group": "Electronics", "ports": [], "robot": "inspection", "data": true, "el": {"type": "housing", "posts": ROBOT_POSTS, "v": 230.0, "w": 500.0, "links": 16},
		"role": "A light arm with a camera. Lifts nothing worth the name, looks at everything within 1.7 m."},
	# ---- the cell
	"assembly_station": {"name": "Assembly station", "group": "Processing", "ports": [], "by_robot": true,
		"role": "A bench for robots: whatever a mechanical or an electronics assembler makes, put together by an arm with an assembly tool. It does nothing by itself."},
	"fixture_table": {"name": "Fixture table", "group": "Logistics", "ports": [], "role": "Holds four pieces where an arm finds them."},
	"pallet": {"name": "Pallet", "group": "Logistics", "ports": [], "role": "160 pieces, stacked. Belts, arms and robots put things on it and take them off."},
	"tool_rack": {"name": "Tool rack", "group": "Logistics", "ports": [], "role": "Eight places for the tools of a robot. It takes one and leaves the other by itself."},
	"zone_marker": {"name": "Zone marker", "group": "Electronics", "ports": [], "gadget": "zone", "el": {"type": "gadget", "posts": ["+", "-", "BUSY"], "gives": [2], "v": 10.0, "w": 0.3, "ohm": 330.0, "links": 4},
		"role": "Names a piece of room by a number. Robots whose programs claim that number take turns. BUSY is high while one is in it."},
	"load_sensor": {"name": "Load sensor", "group": "Electronics", "ports": [], "reads": "load", "role": "Feels how heavy what lies in the crate, on the pallet or on the belt behind it is."},
}

const LIGHTS: Dictionary = {
	"hmi_panel": {"Screen": Vector3.ZERO},
	"linear_axis": {"Car": Vector3.ZERO}, "stepper_axis": {"Car": Vector3.ZERO}, "indexing_table": {"Disc": Vector3(0.5, 0.0, 0.5)},
	"cartesian_robot": {"J0": Vector3.ZERO, "J1": Vector3.ZERO, "J2": Vector3.ZERO, "Tool": Vector3.ZERO},
	"gantry_robot": {"J0": Vector3.ZERO, "J1": Vector3.ZERO, "J2": Vector3.ZERO, "Tool": Vector3.ZERO},
	"scara_robot": {"J0": Vector3.ZERO, "J1": Vector3(1.1, 0.0, 0.0), "J2": Vector3(2.1, 0.0, 0.0), "Tool": Vector3(2.1, 0.0, 0.0)},
	"palletizer_robot": {"J0": Vector3.ZERO, "J1": Vector3(0.0, 0.8, 0.0), "J2": Vector3(1.5, 0.8, 0.0), "Tool": Vector3(3.1, 0.8, 0.0)},
	"sixaxis_robot": {"J0": Vector3.ZERO, "J1": Vector3(0.0, 0.7, 0.0), "J2": Vector3(1.25, 0.7, 0.0), "Tool": Vector3(2.45, 0.7, 0.0)},
	"inspection_robot": {"J0": Vector3.ZERO, "J1": Vector3(0.0, 0.8, 0.0), "J2": Vector3(0.9, 0.8, 0.0), "Tool": Vector3(1.8, 0.8, 0.0)},
	"zone_marker": {},
}

## Everything with parts that move or light up: LIGHTS, and the lamp nearly every electronic machine has.
static func glowing() -> Dictionary:
	var out: Dictionary = {}
	for k: String in MACHINES:
		if LIGHTS.has(k) or MACHINES[k]["group"] == "Electronics" and not MACHINES[k].has("reads"):
			out[k] = (LIGHTS.get(k, {}) as Dictionary).merged({} if k == "hmi_panel" else {"Glow": Vector3.ZERO})
	return out


## The phase that brings the plans of a part of the PlanBook, and the first phase of this era.
const FIRST: int = 44
const STAGE_OF: Dictionary = {11: 45, 12: 48}

const STAGES: Array[Dictionary] = [
	{"name": "Modular controllers", "unlocks": ["plc_cpu", "plc_supply", "plc_inputs", "plc_outputs", "plc_relays", "plc_analog_in", "plc_analog_out", "plc_counter", "plc_link", "mounting_rail", "module_casing", "backplane_connector",
		"core_board", "input_board", "output_board", "converter_board", "plc_memory", "isolator_chip"],
		"why": "A board for each task was yesterday. From now on one controller learns whatever is written into it.",
		"goals": [
			["cpu", "Build a controller processor", "placed:plc_cpu", 1],
			["input", "Build an input module", "placed:plc_inputs", 1],
			["plc_acts", "Build an output or relay module", "live", 1],
			["supply", "Give a row 10 V and let a program go round 100 times", "plc_scans", 100]]},
	{"name": "Programs of rungs", "unlocks": [],
		"why": "Contacts, coils, timers and counters, drawn as every electrician reads them, changed without a soldering iron.",
		"goals": [
			["load", "Load a program into a controller", "plc_loaded", 1],
			["seal", "Prove a start and stop station", "verified:BP-075", 1],
			["count", "Prove a counter of fast events", "verified:BP-077", 1],
			["steps", "Prove a timer sequence", "verified:BP-076", 1],
			["water", "Prove a water works", "verified:BP-090", 1]]},
	{"name": "The operator", "unlocks": ["hmi_panel", "touch_glass", "load_sensor", "load_cell"],
		"why": "Who runs a hall wants to see it, and to be told when something is wrong.",
		"goals": [
			["screen", "Build an operator screen", "placed:hmi_panel", 1],
			["press", "Use the keys of a screen 5 times", "panel_used", 5],
			["alarm", "Prove alarms that have to be seen", "verified:BP-095", 1],
			["panel", "Prove a panel for a machine", "verified:BP-094", 1]]},
	{"name": "Motion", "unlocks": ["servo_motor", "stepper_motor", "position_encoder", "encoder_disc", "motor_brake", "ball_screw", "linear_rail", "servo_drive", "stepper_drive", "reduction_gear", "linear_axis", "stepper_axis", "indexing_table"],
		"why": "A motor that turns is power. A motor that stops where it should is motion.",
		"goals": [
			["servo", "Make 4 servo motors", "made:servo_motor", 4],
			["motion_built", "Build a servo axis or an indexing table", "live", 1],
			["home", "Let an axis find its home and reach 10 targets", "axis_moves", 10],
			["turn", "Prove an indexed table", "verified:BP-085", 1]]},
	{"name": "The first arm", "unlocks": ["robot_foot", "robot_link", "robot_joint", "heavy_joint", "cable_harness", "robot_controller", "tool_flange", "gripper_jaw", "suction_cup", "teach_pendant", "cartesian_robot", "electric_gripper", "fixture_table", "pallet", "zone_marker"],
		"why": "It takes one piece and puts it down somewhere else. All that follows is made of this.",
		"goals": [
			["robot", "Build a Cartesian robot", "placed:cartesian_robot", 1],
			["program", "Load a program into a robot", "robot_loaded", 1],
			["pick", "Let robots carry 20 pieces", "robot_moves", 20],
			["zone", "Prove how two robots share a room", "verified:BP-104", 1],
			["home", "Prove a homing routine", "verified:BP-103", 1]]},
	{"name": "Arms for every task", "unlocks": ["scara_robot", "sixaxis_robot", "palletizer_robot", "gantry_robot", "gantry_beam", "heavy_gripper", "vacuum_gripper", "assembly_tool", "tool_rack", "assembly_station"],
		"why": "One is quick, one is strong, one reaches around corners. Choose by the work.",
		"goals": [
			["robot_kinds", "Have robots of two kinds", "live", 2],
			["change", "Let a robot change its tool", "tool_changed", 1],
			["build", "Let a robot put 5 things together at an assembly station", "robot_built", 5],
			["scara", "Prove a SCARA assembly cell", "verified:BP-097", 1],
			["tend", "Prove how a robot tends a machine", "verified:BP-108", 1]]},
	{"name": "The cell that runs itself", "unlocks": ["inspection_robot", "camera_tool"],
		"why": "Controller and robots, each knowing its part and asking the other. Nobody has to stand beside it.",
		"goals": [
			["look", "Let a robot look at 10 pieces", "robot_looked", 10],
			["inspect", "Prove an inspection cell", "verified:BP-107", 1],
			["recover", "Prove a recovery routine", "verified:BP-109", 1],
			["cell", "Prove a cell of controller and robot", "verified:BP-110", 1],
			["hundred", "Let robots carry 200 pieces", "robot_moves", 200]]},
]


static func with_machines(older: Dictionary) -> Dictionary:
	return EraSix.merged(older, MACHINES)


## Machines of an era in the form BuildingDB wants.
static func merged(older: Dictionary, more: Dictionary) -> Dictionary:
	var out: Dictionary = older.duplicate()
	for kind: String in more:
		out[kind] = (more[kind] as Dictionary).duplicate()
		if out[kind].has("reads"):
			out[kind]["el"] = EraFour.SENSOR
		if out[kind].has("el"):
			out[kind]["wire"] = true
		if out[kind].has("gadget") or out[kind]["group"] == "Electronics":
			out[kind]["span"] = 24
	return out


static func el_of(kind: String) -> Dictionary:
	var e: Dictionary = MACHINES.get(kind, {})
	return EraFour.SENSOR if e.has("reads") else e.get("el", {})


static func owns(id: String) -> bool:
	return MACHINES.has(id) or EraSixItems.ITEMS.has(id)
