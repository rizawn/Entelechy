class_name EraEight
extends RefCounted
## Precision: oil and air under pressure, machine tools that follow a drawing, printing, and machines a player puts
## together from modules. Phases of the Automation Age, see LateEras.
##
##   fluid   what it is in a circuit, written as in FluidText. {n} is its name, {set} what its control stands on;
##           ports are the lines that hoses can end on. TANK and AIR are no ports: they are the same everywhere
##   sets    what its control can stand on

const HOUSED: Array = ["L", "N", "+", "-", "ON", "READY"]
const FEELS: Dictionary = {"type": "gadget", "posts": ["+", "-", "OUT"], "gives": [2], "v": 10.0, "w": 0.1, "ohm": 1000.0, "links": 4}
const COILS: Dictionary = {"type": "gadget", "posts": ["+", "-", "A", "B"], "gives": [], "v": 10.0, "w": 2.0, "ohm": 50.0, "links": 4}
const ENDS: Dictionary = {"type": "gadget", "posts": ["+", "-", "HOME", "END"], "gives": [2, 3], "v": 10.0, "w": 0.2, "ohm": 500.0, "links": 4}
const SHOP: Array = ["L", "N", "+", "-", "START", "STOP", "CLAMPED", "RESET", "READY", "RUN", "DONE", "ALARM"]
const STAND_POSTS: Array = ["L", "N", "+", "-", "IN1", "IN2", "IN3", "IN4", "OUT1", "OUT2", "OUT3", "OUT4"]
const GRIPS: Dictionary = {"type": "gadget", "posts": ["+", "-", "TIGHT"], "gives": [2], "v": 10.0, "w": 0.2, "ohm": 500.0, "links": 4}

## Those that take in what a belt brings from behind.
const FEEDS: PackedStringArray = ["hydraulic_lift", "air_pusher", "air_gate", "air_gripper", "measuring_station", "machine_stand"]

const MACHINES: Dictionary = {
	# ---- oil
	"hydraulic_unit": {"name": "Hydraulic unit", "group": "Fluid power", "ports": [], "el": {"type": "housing", "posts": HOUSED, "v": 400.0, "w": 6500.0, "links": 8},
		"fluid": {"of": "oil", "ports": ["P", "TANK"], "text": "pump {n} TANK P 20 l/min 200 bar 5.5 kW"}, "oil_l": 60.0,
		"role": "Pumps oil out of its tank into line P, 20 litres a minute at up to 200 bar. All oil has to come back to TANK. Fill it with hydraulic oil. It runs while ON is high, or always when nothing is wired to ON."},
	"relief_manifold": {"name": "Relief manifold", "group": "Fluid power", "ports": [], "fluid": {"of": "oil", "ports": ["P", "T"], "text": "relief {n} P T {set} bar"}, "sets": [160, 190, 40, 80, 120], "unit": "bar",
		"role": "Opens when line P is pressed harder than it is set, and lets oil run back through T. What it lets go becomes heat. [T] sets it."},
	"oil_valve": {"name": "Directional valve", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": COILS, "fluid": {"of": "oil", "ports": ["P", "T", "A", "B"], "text": "valve {n} P T A B {set}"}, "sets": ["shut", "vent", "idle"], "unit": "",
		"role": "Coil A leads the oil from P to A and from B to T, coil B the other way round. [T] chooses what the middle does: shut holds, vent lets A and B go, idle sends the pump's oil back."},
	"flow_regulator": {"name": "Flow regulator", "group": "Fluid power", "ports": [], "fluid": {"of": "oil", "ports": ["A", "B"], "text": "flow {n} A B {set} l/min"}, "sets": [4, 8, 15, 1, 2], "unit": "l/min",
		"role": "No more than its setting gets from A to B, whatever pushes. From B to A it is open. [T] sets it."},
	"oil_junction": {"name": "Oil junction", "group": "Fluid power", "ports": [], "fluid": {"of": "oil", "ports": ["1", "2", "3", "4", "5", "6"], "same": true, "text": ""}, "role": "Six ports that are one."},
	"oil_filter": {"name": "Oil filter", "group": "Fluid power", "ports": [], "fluid": {"of": "oil", "ports": ["IN", "OUT"], "text": "filter {n} IN OUT 40 l/min"},
		"role": "Catches dust and chips. The fuller it gets, the harder oil goes through, and in the end it goes past. Click it with a new filter element."},
	"oil_cooler": {"name": "Oil cooler", "group": "Fluid power", "ports": [], "el": {"type": "housing", "posts": ["L", "N", "+", "-"], "v": 230.0, "w": 250.0, "links": 4}, "fluid": {"of": "oil", "ports": ["IN", "OUT"], "text": "cooler {n} IN OUT 40 l/min 4 kW"},
		"role": "Blows air through a bundle of tubes with oil in them. Takes four kilowatts of heat out of hot oil while its fan turns."},
	"oil_accumulator": {"name": "Oil accumulator", "group": "Fluid power", "ports": [], "fluid": {"of": "oil", "ports": ["P"], "text": "store {n} P 4 l 60 bar"},
		"role": "Four litres of gas behind rubber. Takes oil in when there is too much and gives it back when all want some at once. Below 60 bar it is empty."},
	"hydraulic_press": {"name": "Hydraulic press", "group": "Processing", "ports": [], "covers": [Vector2i(0, 1)], "gadget": "fluid", "el": ENDS, "tray_of": true,
		"fluid": {"of": "oil", "ports": ["A", "B"], "text": "cylinder {n} A B 125 70 400 mm\nwall {n} 330 mm"},
		"role": "Up to 240 kN. A piece lies under it until the ram has gone all the way through; with too little pressure it stops there and nothing is made."},
	"hydraulic_lift": {"name": "Hydraulic lift", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": ENDS, "fluid": {"of": "oil", "ports": ["A", "B"], "text": "cylinder {n} A B 50 28 800 mm\nload {n} 2 kN\nlift {n}G {n} {n}_FROM {n}_TO 20"},
		"role": "Takes up to 20 pieces from behind while it is down and gives them to the front when it is up. A shut valve holds it where it is."},
	"hydraulic_clamp": {"name": "Hydraulic clamp", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": GRIPS, "clamps": true, "fluid": {"of": "oil", "ports": ["A", "B"], "text": "cylinder {n} A B 50 28 100 mm\nwall {n} 60 mm"},
		"role": "Holds the work of the machine in front of it. That machine then works only while the clamp is tight."},
	"hydraulic_motor": {"name": "Hydraulic motor", "group": "Fluid power", "ports": [0], "inertia": 0.5, "friction": 0.1, "source": EraThree.LINE, "fluid": {"of": "oil", "ports": ["A", "B"], "text": "motor {n} A B 50 cm3 0 N*m"},
		"role": "Turns a shaft with oil: slow, strong, and it may stand still under load for as long as it likes."},
	# ---- both
	"pressure_transmitter": {"name": "Pressure transmitter", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": FEELS, "fluid": {"of": "", "ports": ["P"], "text": "gauge {n} P"},
		"role": "Gives 0 to 10 V for the pressure in its line: 0 to 250 bar in oil, 0 to 10 bar in air."},
	"flow_transmitter": {"name": "Flow transmitter", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": FEELS, "fluid": {"of": "", "ports": ["IN", "OUT"], "text": "meter {n} IN OUT {set} l/min"}, "sets": [100, 250, 500, 50], "unit": "l/min",
		"role": "Gives 0 to 10 V for what flows through it. [T] sets what 10 V stand for."},
	# ---- air
	"air_compressor": {"name": "Air compressor", "group": "Fluid power", "ports": [], "el": {"type": "housing", "posts": HOUSED, "v": 400.0, "w": 2600.0, "links": 8}, "fluid": {"of": "air", "ports": ["P"], "text": "compressor {n} AIR P 250 l/min 8 bar 2.2 kW"},
		"role": "Draws in 250 litres a minute and presses them to up to 8 bar. It runs while ON is high, or always when nothing is wired to ON. Give it a tank."},
	"air_tank": {"name": "Air tank", "group": "Fluid power", "ports": [], "fluid": {"of": "air", "ports": ["P"], "text": "vessel {n} P 200 l"}, "role": "200 litres. At 7 bar it holds 1400 litres more than an open one."},
	"air_service_unit": {"name": "Air service unit", "group": "Fluid power", "ports": [], "fluid": {"of": "air", "ports": ["IN", "OUT"], "text": "reducer {n} IN OUT {set} bar"}, "sets": [6, 5, 4, 3, 2], "unit": "bar",
		"role": "Dries and cleans the air and holds OUT at the pressure it is set to. [T] sets it."},
	"air_junction": {"name": "Air junction", "group": "Fluid power", "ports": [], "fluid": {"of": "air", "ports": ["1", "2", "3", "4", "5", "6"], "same": true, "text": ""}, "role": "Six ports that are one."},
	"air_valve": {"name": "Air valve", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": COILS, "fluid": {"of": "air", "ports": ["P", "A", "B"], "text": "valve {n} P AIR A B {set}"}, "sets": ["spring", "shut", "vent"], "unit": "",
		"role": "Coil A feeds A and lets B out into the open, coil B the other way round. With the spring it needs only coil A and goes back by itself. [T] chooses."},
	"air_pusher": {"name": "Air pusher", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": ENDS, "fluid": {"of": "air", "ports": ["A", "B"], "text": "cylinder {n} A B 40 16 300 mm\npush {n}G {n} {n}_FROM {n}_TO"},
		"role": "Shoves what comes from behind it on to the front. When there is no room in front it stops with the piece before it."},
	"air_gate": {"name": "Air gate", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": ENDS, "fluid": {"of": "air", "ports": ["A", "B"], "text": "cylinder {n} A B 32 12 200 mm\ngate {n}G {n} {n}_FROM {n}_LEFT {n}_RIGHT"},
		"role": "What comes from behind goes left while its rod is in and right while it is out. In between nothing passes."},
	"air_gripper": {"name": "Air pick unit", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": ENDS, "fluid": {"of": "air", "ports": ["A", "B", "G"], "text": "cylinder {n} A B 32 12 900 mm\njaws {n}G G {n} {n}_FROM {n}_TO 4 bar"},
		"role": "Jaws on a sliding arm. Air in G closes them on a piece behind, the arm carries it to the front, and without air they let go, wherever that is."},
	"air_clamp": {"name": "Air clamp", "group": "Fluid power", "ports": [], "gadget": "fluid", "el": GRIPS, "clamps": true, "fluid": {"of": "air", "ports": ["A", "B"], "text": "cylinder {n} A B 63 20 60 mm\nwall {n} 40 mm"},
		"role": "Holds light work on the machine in front of it. That machine then works only while the clamp is tight."},
	# ---- machine tools
	"cnc_lathe": {"name": "CNC lathe", "group": "Processing", "ports": [], "covers": [Vector2i(0, 1)], "shop": true, "el": {"type": "housing", "posts": SHOP, "v": 400.0, "w": 7500.0, "links": 12},
		"role": "Cuts round parts out of a bar, step after step as their job says. Tools go in by hand and wear by what they cut. A worn one gives misfit parts, a blunt one breaks. Pour cutting fluid in: dry tools last a third."},
	"cnc_mill": {"name": "CNC mill", "group": "Processing", "ports": [], "covers": [Vector2i(0, 1)], "shop": true, "el": {"type": "housing", "posts": SHOP, "v": 400.0, "w": 7500.0, "links": 12},
		"role": "Cuts plates, pockets, holes and gears out of a block. What it cuts comes out as steel scrap. It starts by itself, or on a signal at START when that is wired."},
	"polymer_printer": {"name": "Polymer printer", "group": "Processing", "ports": [], "shop": true, "el": {"type": "housing", "posts": SHOP, "v": 230.0, "w": 1300.0, "links": 12},
		"role": "Lays a part down out of wire, layer on layer. It needs no tools and no clamp, and more time. Half a minute without current and the part comes loose."},
	"measuring_station": {"name": "Measuring station", "group": "Own machines", "ports": [], "shop": true, "el": {"type": "housing", "posts": ["L", "N", "+", "-", "PASS", "REJECT"], "v": 230.0, "w": 500.0, "links": 8},
		"role": "Feels every piece that comes from behind for two seconds. Good ones go on to the front, others to the right. Click it with a part to say which one is good."},
	# ---- machines of one's own
	"machine_bench": {"name": "Machine assembly bench", "group": "Processing", "ports": [], "covers": [Vector2i(0, 1)], "inertia": 1.0, "friction": 0.4, "source": EraThree.LINE, "el": {"type": "motor", "posts": ["L", "N"], "v": 400.0, "w": 1500.0, "rpm": 120.0, "eff": 0.85},
		"role": "Puts machines together: stands, and every machine whose plan you have closed. What goes in is what is in the plan."},
	"machine_stand": {"name": "Machine stand", "group": "Own machines", "ports": [0], "inertia": 0.5, "friction": 0.1, "source": EraThree.LINE, "shop": true, "stand": true, "el": {"type": "housing", "posts": STAND_POSTS, "v": 400.0, "w": 12000.0, "links": 14},
		"role": "Bears a machine of your own. Material comes from behind, what is made leaves to the front and what is bad to the right. Signals go to IN1 to IN4 and come from OUT1 to OUT4. Without a wire at IN1 it is told to run. [T] shows programs to begin with."},
}


## Where a hose ends on a machine, in its own frame: ports sit in a row on its left side.
static func port(kind: String, n: int) -> Vector3:
	var info: Dictionary = BuildingDB.INFO[kind]
	var row: Array = PORTS.get(kind, [0.42, 0.30])
	var many: int = maxi((info["fluid"]["ports"] as Array).size() - 1, 1)
	return Vector3(row[1] * (n - many * 0.5) / many * 1.4 if (info["fluid"]["ports"] as Array).size() > 1 else 0.0, row[0], -0.36)


## Height of the row and how far it reaches to each side, where that is not usual.
const PORTS: Dictionary = {}

const LIGHTS: Dictionary = {
	"hydraulic_unit": {"Fan": Vector3(-0.185, 0.60, 0.08), "Glow": Vector3.ZERO}, "air_compressor": {"Fan": Vector3(0.345, 0.54, 0.05), "Glow": Vector3.ZERO}, "oil_cooler": {"Fan": Vector3(0.02, 0.52, 0.02)},
	"hydraulic_press": {"Rod": Vector3.ZERO}, "hydraulic_lift": {"Rod": Vector3.ZERO}, "hydraulic_clamp": {"Rod": Vector3.ZERO}, "air_pusher": {"Rod": Vector3.ZERO}, "air_gate": {"Rod": Vector3.ZERO},
	"air_gripper": {"Rod": Vector3.ZERO}, "air_clamp": {"Rod": Vector3.ZERO},
	"cnc_lathe": {"Spin": Vector3(0.12, 1.08, 0.0), "Head": Vector3.ZERO, "Glow": Vector3.ZERO}, "cnc_mill": {"Spin": Vector3(0.10, 0.0, 0.5), "Head": Vector3.ZERO, "Glow": Vector3.ZERO},
	"polymer_printer": {"Head": Vector3.ZERO, "Glow": Vector3.ZERO}, "measuring_station": {"Head": Vector3.ZERO, "Glow": Vector3.ZERO}, "machine_stand": {"Built": Vector3.ZERO, "Glow": Vector3.ZERO},
}

## How far a rod goes from one end to the other.
const MOVES: Dictionary = {"hydraulic_press": Vector3(0.0, -0.30, 0.0), "hydraulic_lift": Vector3(0.0, 0.46, 0.0), "hydraulic_clamp": Vector3(0.10, 0.0, 0.0), "air_pusher": Vector3(0.28, 0.0, 0.0), "air_gate": Vector3(0.14, 0.0, 0.0),
	"air_gripper": Vector3(0.72, 0.0, 0.0), "air_clamp": Vector3(0.08, 0.0, 0.0)}

## Which phase brings which part of the plans.
const STAGE_OF: Dictionary = {15: 57, 16: 59, 17: 60, 18: 62, 19: 64}
const STAGES: Array[Dictionary] = [
	{"name": "Oil under pressure", "unlocks": ["hydraulic_oil", "hydraulic_hose", "honed_tube", "piston_rod", "hydraulic_cylinder", "gear_pump", "valve_spool", "valve_block", "filter_element", "gas_bladder", "press_frame", "press_die", "clamp_arm",
			"hydraulic_unit", "relief_manifold", "oil_valve", "flow_regulator", "oil_junction", "oil_filter", "oil_cooler", "oil_accumulator", "hydraulic_press", "hydraulic_lift", "hydraulic_clamp", "hydraulic_motor", "pressure_transmitter", "flow_transmitter",
			"pressed_panel", "pressed_shell", "bearing_set", "coined_contact"],
		"why": "A hand can push a pump that lifts a lorry. Oil does not give way: what goes in on one side comes out on the other, slower and stronger.",
		"goals": [
			["unit", "Build a hydraulic unit", "placed:hydraulic_unit", 1],
			["fill", "Pour 6 cans of hydraulic oil", "oil_cans", 6],
			["power", "Prove a hydraulic power unit", "verified:BP-151", 1],
			["press", "Prove a hydraulic press", "verified:BP-160", 1],
			["panels", "Press 20 panels", "made:pressed_panel", 20]]},
	{"name": "Air that works", "unlocks": ["air_hose", "compressor_head", "air_cylinder", "air_jaws", "silencer", "air_compressor", "air_tank", "air_service_unit", "air_junction", "air_valve", "air_pusher", "air_gate", "air_gripper", "air_clamp"],
		"why": "Where oil is strong, air is quick, clean and cheap to lose. It pushes, sorts, grips and lets go.",
		"goals": [
			["air", "Build an air compressor", "placed:air_compressor", 1],
			["tank", "Build an air tank", "placed:air_tank", 1],
			["supply", "Prove an air compressor", "verified:BP-165", 1],
			["pick", "Prove a pneumatic pick unit", "verified:BP-170", 1],
			["leak", "Prove how a leak is found", "verified:BP-174", 1]]},
	{"name": "Made to measure", "unlocks": ["frame_rail", "machine_plate"],
		"why": "A drawing with numbers on it is a promise. Whoever writes one can say beforehand what will break and what will not fit.",
		"goals": [
			["gear", "Prove a gear of your measures", "verified:BP-176", 1],
			["shaft", "Prove a shaft of your measures", "verified:BP-178", 1],
			["parts", "Prove 6 plans of parts", "plan:part", 6],
			["housing", "Prove a bearing housing", "verified:BP-181", 1]]},
	{"name": "Tools that follow a drawing", "unlocks": ["steel_stock", "bronze_stock", "cutting_fluid", "carbide_insert", "turning_tool", "twist_drill", "end_mill", "gear_cutter", "tool_holder", "tool_magazine", "main_spindle", "machine_bed", "feed_axis", "power_chuck", "misfit_part",
			"cnc_lathe", "cnc_mill"],
		"why": "The lathe turns, the cutter moves, and a list of numbers tells both where. The hundredth part is the same as the first, as long as somebody looks at the tool.",
		"goals": [
			["lathe", "Build a CNC lathe", "placed:cnc_lathe", 1],
			["mill", "Build a CNC mill", "placed:cnc_mill", 1],
			["turned", "Prove a turning job", "verified:BP-191", 1],
			["change", "Prove a tool change", "verified:BP-198", 1],
			["made", "Make 30 parts on machine tools", "cnc_parts", 30]]},
	{"name": "Printed and measured", "unlocks": ["polymer_stock", "print_wire", "print_head", "heated_plate", "measuring_probe", "polymer_printer", "measuring_station"],
		"why": "Some shapes cannot be cut. And whatever was made, by whichever way: nobody knows whether it is right until it is measured.",
		"goals": [
			["printer", "Build a polymer printer", "placed:polymer_printer", 1],
			["housing", "Prove a printed housing", "verified:BP-202", 1],
			["inspect", "Prove an inspection routine", "verified:BP-200", 1],
			["measured", "Measure 50 parts", "measured", 50]]},
	{"name": "Machines of your own", "unlocks": ["drive_kit", "machine_bench", "machine_stand"],
		"why": "Nobody sells the machine that is needed here. Motor, screw, frame and a controller: from today on it is drawn, tried on paper and built.",
		"goals": [
			["bench", "Build a machine assembly bench", "placed:machine_bench", 1],
			["unit", "Prove a motor-gearbox unit", "verified:BP-204", 1],
			["actuator", "Prove a linear actuator", "verified:BP-205", 1],
			["mounted", "Put a machine of your own on a stand", "machine_mounted", 1]]},
	{"name": "The precision factory", "unlocks": [],
		"why": "Oil, air, drawings, tools and machines nobody else has. They make parts for each other now.",
		"goals": [
			["cnc", "Prove a CNC machine cell", "verified:BP-209", 1],
			["cell", "Prove a cell that makes machines", "verified:BP-210", 1],
			["three", "Have 3 machines of your own at work", "machine_mounted", 3],
			["made", "Make 100 pieces with machines of your own", "own_machine_made", 100]]},
	{"name": "Genesis", "unlocks": [],
		"why": "Everything there is has been built once. Now whole works are drawn, tried and set down as one, and the next ore field is far away.",
		"goals": [
			["plan", "Build a whole works from a plan (your bag: Plans)", "plan_built", 1],
			["own", "Write a works of your own at the design desk, try it, and close it as a revision", "plan:site", 1],
			["campus", "Prove the Genesis campus", "verified:BP-250", 1],
			["made", "Make 1000 pieces with machines of your own", "own_machine_made", 1000]]},
]
