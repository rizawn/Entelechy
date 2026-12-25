class_name EraFour
extends RefCounted
## Machines of Era IV, the Electronic and Digital Age, and its seven phases. BuildingDB, ItemDB and RecipeDB
## merge them into their own lists. What the small components do is in ElParts and Chips.
##
##   bench    it takes a breadboard or a finished board, see Electronics;  own: the board built into it
##   reads    what a sensor feels in the machine behind it, see ElSensors
##   data     a data cable can end on it, see DataNet

const LINE: int = EraThree.LINE
const PAIR: Array = ["L", "N"]
const SIGNALS: Array = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12"]
const RELAYS: Array = ["K1", "K1'", "K2", "K2'", "K3", "K3'", "K4", "K4'"]
const FIRST_SIGNAL: int = 4 # posts before it: L N + -
const FIRST_RELAY: int = 16
const GIVES: float = 10.0 # volts a housing makes for its board and its sensors

const MACHINES: Dictionary = {
	# ---- silicon
	"silicon_furnace": {"name": "Silicon furnace", "group": "Processing", "ports": [], "fire": true, "scale": 2.0, "burns": [], "covers": [Vector2i(-1, 0)], "base": 1, "el": {"type": "draw", "posts": PAIR, "v": 400.0, "w": 8500.0, "into": "fuel", "store": 16000.0},
		"role": "An arc between two carbon rods. Turns quartz powder and coke into silicon, and melts it again until it is clean."},
	"crystal_grower": {"name": "Crystal grower", "group": "Processing", "ports": [], "fire": true, "scale": 1.0, "burns": [], "base": 1, "water": [1, 3], "litres": 60.0, "el": {"type": "draw", "posts": PAIR, "v": 400.0, "w": 4200.0, "into": "fuel", "store": 8000.0},
		"role": "Pulls one single crystal out of molten silicon, a hair at a time. Its walls want cooling water."},
	"wafer_saw": {"name": "Wafer saw", "group": "Processing", "ports": [], "inertia": 2.0, "friction": 0.6, "source": LINE, "water": [1, 3], "litres": 40.0, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 400.0, "rpm": 180.0, "eff": 0.85},
		"role": "A thin wheel under running water. Cuts a crystal into round slices."},
	"wafer_polisher": {"name": "Wafer polisher", "group": "Processing", "ports": [], "inertia": 3.0, "friction": 0.6, "source": LINE, "water": [1, 3], "litres": 40.0, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 400.0, "rpm": 150.0, "eff": 0.85},
		"role": "Rubs wafers until they are mirrors."},
	"process_chamber": {"name": "Process chamber", "group": "Processing", "ports": [], "fire": true, "scale": 0.5, "burns": [], "water": [1, 3], "litres": 40.0, "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 2100.0, "into": "fuel", "store": 4000.0},
		"role": "A closed glowing tube. Lets a trace of donor or acceptor material creep into a wafer: that makes its junctions."},
	"die_saw": {"name": "Die saw", "group": "Processing", "ports": [], "inertia": 1.0, "friction": 0.4, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 250.0, "rpm": 180.0, "eff": 0.82},
		"role": "Parts a wafer into its single dies."},
	"packaging_press": {"name": "Packaging press", "group": "Processing", "ports": [], "inertia": 4.0, "friction": 0.8, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 750.0, "rpm": 150.0, "eff": 0.85},
		"role": "Puts dies on their leads and closes glass or resin around them: diodes, transistors and chips."},
	# ---- components
	"electronics_assembler": {"name": "Electronics assembler", "group": "Processing", "ports": [], "inertia": 3.0, "friction": 0.8, "source": LINE, "covers": [Vector2i(1, 0)], "el": {"type": "motor3", "posts": ["U", "V", "W"], "v": 400.0, "w": 1200.0, "rpm": 180.0, "eff": 0.87},
		"role": "The fourth assembler. Fine grippers for what is too small for the others: resistors, capacitors, sockets and whole modules."},
	# ---- boards
	"laminator": {"name": "Laminator", "group": "Processing", "ports": [], "inertia": 5.0, "friction": 1.0, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 750.0, "rpm": 150.0, "eff": 0.85},
		"role": "Presses glass fibre and resin into boards and copper foil onto them."},
	"pcb_printer": {"name": "Board printer", "group": "Processing", "ports": [], "inertia": 1.0, "friction": 0.4, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 250.0, "rpm": 150.0, "eff": 0.82},
		"role": "Prints the tracks of a released design onto a copper-clad board and takes away the copper between them."},
	"pcb_drill": {"name": "Board drill", "group": "Processing", "ports": [], "inertia": 1.0, "friction": 0.4, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 400.0, "rpm": 180.0, "eff": 0.85},
		"role": "Drills a hole for every leg and through-hole of a design."},
	"pcb_finisher": {"name": "Board finisher", "group": "Processing", "ports": [], "fire": true, "scale": 0.5, "burns": [], "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 2100.0, "into": "fuel", "store": 4000.0},
		"role": "Bakes a green coat onto a board that leaves only the pads bare."},
	"component_placer": {"name": "Component placer", "group": "Processing", "ports": [], "inertia": 1.5, "friction": 0.5, "source": LINE, "covers": [Vector2i(1, 0)], "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 400.0, "rpm": 150.0, "eff": 0.85},
		"role": "Sets every part of a design into its holes, in one run."},
	"reflow_oven": {"name": "Soldering oven", "group": "Processing", "ports": [], "fire": true, "scale": 0.5, "burns": [], "covers": [Vector2i(1, 0)], "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 2100.0, "into": "fuel", "store": 4000.0},
		"role": "Melts the solder of a whole board at once."},
	"board_tester": {"name": "Board tester", "group": "Processing", "ports": [], "inertia": 0.5, "friction": 0.3, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 250.0, "rpm": 150.0, "eff": 0.82},
		"role": "A bed of needles. Compares every connection of a soldered board with its design before it is called finished."},
	# ---- chips
	"wafer_furnace": {"name": "Wafer furnace", "group": "Processing", "ports": [], "fire": true, "scale": 0.5, "burns": [], "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 2100.0, "into": "fuel", "store": 4000.0},
		"role": "Grows a skin of glass on a polished wafer. Only where that skin is opened later does anything reach the silicon."},
	"pattern_projector": {"name": "Pattern projector", "group": "Processing", "ports": [], "inertia": 0.8, "friction": 0.3, "source": LINE, "base": 1, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 250.0, "rpm": 150.0, "eff": 0.82},
		"role": "Shrinks the picture on a glass mask and prints it a hundred times onto one wafer."},
	"die_bonder": {"name": "Die bonder", "group": "Processing", "ports": [], "inertia": 0.8, "friction": 0.3, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 250.0, "rpm": 150.0, "eff": 0.82},
		"role": "Glues a die onto its frame and sews it to the leads with wire as thin as a hair."},
	"chip_tester": {"name": "Wafer tester", "group": "Processing", "ports": [], "inertia": 0.5, "friction": 0.3, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 250.0, "rpm": 150.0, "eff": 0.82},
		"role": "Needles feel every circuit on a wafer and mark the bad ones. What passed gives a third more good dies."},
	# ---- laboratory
	"electronics_workbench": {"name": "Electronics workbench", "group": "Electronics", "ports": [], "covers": [Vector2i(1, 0)], "bench": true, "el": {"type": "housing", "posts": ["L", "N", "+", "-", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12"], "v": 230.0, "w": 150.0, "links": 12},
		"role": "Room for a breadboard, instruments and a soldering iron. Click it to build circuits. Its posts lead to the screws of the board, so a real sensor can be tried here."},
	"electronics_housing": {"name": "Electronics housing", "group": "Electronics", "ports": [], "bench": true, "data": true, "el": {"type": "housing", "posts": ["L", "N", "+", "-"] + SIGNALS + RELAYS, "v": 24.0, "from": 60.0, "w": 60.0, "relays": 4, "links": 24},
		"role": "Takes a finished board or a breadboard out of the laboratory. 12 to 60 V at L and N; it makes 10 V for its board and for sensors at + and -. Posts 1 to 12 are the screws of the board, K1 to K4 the contacts of its relay modules."},
	# ---- controllers with a board built in
	"sensor_controller": {"name": "Sensor controller", "group": "Electronics", "ports": [], "data": true, "own": "sensor", "el": {"type": "housing", "posts": ["L", "N", "+", "-"] + SIGNALS, "v": 24.0, "from": 60.0, "w": 20.0, "links": 16},
		"role": "A small controller for four sensors at posts 1 to 4 with a data cable to tell others about them. No relays."},
	"motor_controller": {"name": "Pump controller", "group": "Electronics", "ports": [], "data": true, "own": "motor", "el": {"type": "housing", "posts": ["L", "N", "+", "-"] + SIGNALS + ["K1", "K1'"], "v": 24.0, "from": 60.0, "w": 20.0, "relays": 1, "links": 16},
		"role": "A controller with two sensor inputs, one relay contact K1 for a pump or valve, and a signal of 0 to 10 V at post 7 for a motor drive."},
	"industrial_controller": {"name": "Industrial controller", "group": "Electronics", "ports": [], "data": true, "own": "industrial", "el": {"type": "housing", "posts": ["L", "N", "+", "-"] + SIGNALS + RELAYS, "v": 24.0, "from": 60.0, "w": 40.0, "relays": 4, "links": 24},
		"role": "Four sensors at 1 to 4, two switched inputs at 5 and 6, four relay contacts K1 to K4 and a data cable. For a whole machine hall."},
	"motor_drive": {"name": "Motor drive", "group": "Electronics", "ports": [], "el": {"type": "drive", "posts": ["L", "N", "+", "-", "S", "D", "0"], "ways": [["230 V in", [0, 1]], ["0 to 130 V out", [2, 3]], ["speed S and 0", [4, 6]], ["direction D and 0", [5, 6]]], "from": 230.0, "v": 130.0, "w": 1500.0, "links": 8},
		"role": "230 V in, 0 to 130 V direct out for a motor. 0 to 10 V at S set the speed, 10 V at D turn it round. It chops the current instead of burning what is too much."},
	# ---- sensors
	"temperature_sensor": {"name": "Temperature sensor", "group": "Electronics", "ports": [], "reads": "heat", "role": "A bead in a steel tube. Stands against a furnace, kiln or boiler."},
	"light_sensor": {"name": "Light sensor", "group": "Electronics", "ports": [], "reads": "light", "role": "Measures the light where it stands."},
	"level_sensor": {"name": "Level sensor", "group": "Electronics", "ports": [], "reads": "level", "role": "A float on an arm. Stands against a tank, boiler, crate or silo and tells how full it is."},
	"pressure_sensor": {"name": "Pressure sensor", "group": "Electronics", "ports": [], "reads": "pressure", "role": "A skin of steel that bends. Stands against a boiler or steam line."},
	"speed_sensor": {"name": "Speed sensor", "group": "Electronics", "ports": [], "reads": "speed", "role": "Counts the teeth that pass by. Stands against a turning machine."},
	"position_sensor": {"name": "Position sensor", "group": "Electronics", "ports": [], "reads": "position", "role": "Tells how a lever stands: a valve, switch, clutch or brake, or which gear is in."},
	"proximity_sensor": {"name": "Proximity sensor", "group": "Electronics", "ports": [], "reads": "piece", "role": "Feels a piece on a belt or a car on a rail without touching it."},
	"current_sensor": {"name": "Current sensor", "group": "Electronics", "ports": [], "reads": "current", "role": "A ring around the cable of the machine behind it. Tells the amperes."},
	"voltage_sensor": {"name": "Voltage sensor", "group": "Electronics", "ports": [], "reads": "voltage", "role": "Tells the volts at the machine behind it."},
	"flow_sensor": {"name": "Flow sensor", "group": "Electronics", "ports": [], "reads": "flow", "role": "Stands against a pump or water pipe and tells how much passes."},
	# ---- computers
	"computer": {"name": "Computer", "group": "Electronics", "ports": [], "covers": [Vector2i(1, 0)], "data": true, "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 120.0, "into": "heat", "store": 60.0},
		"role": "Case, screen and keys. It computes nothing until a processor and memories are put in. Programs are written, stepped and looked into here."},
	"monitoring_station": {"name": "Monitoring station", "group": "Electronics", "ports": [], "covers": [Vector2i(1, 0)], "data": true, "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 80.0, "into": "heat", "store": 40.0},
		"role": "Shows and records what controllers send it over the data cable, and sends them orders."},
	"data_hub": {"name": "Data hub", "group": "Electronics", "ports": [], "data": true, "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 10.0, "into": "heat", "store": 5.0},
		"role": "Joins up to 16 data cables and makes every message fresh again: a cable run is good for 60 m, behind a hub it starts anew."},
}
## What every sensor is to the network.
const SENSOR: Dictionary = {"type": "sensor", "posts": ["+", "-", "S"], "v": 10.0, "w": 0.2, "ohm": 500.0}
const DATA_SPAN: int = 24

const GATES: Array = ["ic_inverter", "ic_schmitt", "ic_and", "ic_or", "ic_nand", "ic_nor", "ic_xor", "ic_xnor", "ic_buffer", "ic_mux", "ic_decoder", "ic_encoder", "ic_display_decoder", "ic_adder", "ic_comparator", "ic_latch", "ic_flipflop", "ic_jk",
	"ic_register", "ic_register_8", "ic_counter", "ic_decade", "ic_shift", "ic_clock_buffer", "ic_bus"]

const STAGES: Array[Dictionary] = [
	{"name": "Semiconductors", "unlocks": ["washed_quartz", "quartz_powder", "quartz_crucible", "industrial_silicon", "refined_silicon", "electronic_silicon", "silicon_crystal", "raw_wafer", "polished_wafer", "donor_material", "acceptor_material",
		"junction_wafer", "transistor_wafer", "junction_die", "transistor_die", "electronic_glass", "moulding_resin", "bonding_wire", "lead_frame", "component_lead", "heat_plate",
		"silicon_furnace", "crystal_grower", "wafer_saw", "wafer_polisher", "process_chamber", "die_saw", "packaging_press",
		"signal_diode", "rectifier_diode", "power_diode", "zener_diode", "led", "photodiode", "npn_transistor", "pnp_transistor", "power_transistor", "nmos_transistor", "pmos_transistor", "power_mosfet"],
		"why": "Sand holds a crystal that conducts only when it is told to.",
		"goals": [
			["quartz", "Wash and grind 12 quartz powder", "made:quartz_powder", 12],
			["silicon", "Melt 6 industrial silicon", "made:industrial_silicon", 6],
			["wafer", "Saw 8 wafers from a silicon crystal", "made:raw_wafer", 8],
			["diode", "Make 4 rectifier diodes", "any:rectifier_diode", 4],
			["transistor", "Make 4 NPN transistors", "any:npn_transistor", 4]]},
	{"name": "Analog electronics", "unlocks": ["electronics_workbench", "tweezers", "precision_cutter", "precision_screwdriver", "breadboard_small", "breadboard", "jumper_wire", "lab_supply", "digital_multimeter", "oscilloscope", "function_generator",
		"ferrite_core", "resistor_paste", "ceramic_substrate", "tin_foil", "sensor_cable", "electronics_assembler",
		"carbon_resistor", "precision_resistor", "power_resistor", "trimmer_resistor", "potentiometer", "thermistor", "photoresistor", "ceramic_capacitor", "film_capacitor", "electrolytic_capacitor", "reservoir_capacitor",
		"signal_inductor", "power_inductor", "board_transformer", "voltage_regulator", "operational_amplifier", "signal_relay", "ic_adc", "ic_dac", "ic_timer", "crystal_clock", "clock_module",
		"temperature_sensor", "light_sensor", "level_sensor", "pressure_sensor", "speed_sensor", "position_sensor", "proximity_sensor", "current_sensor", "voltage_sensor", "flow_sensor"],
		"why": "A signal is a voltage that means something. Learn to hold it, to make it bigger and to turn it into a number.",
		"goals": [
			["bench", "Build an electronics workbench", "placed:electronics_workbench", 1],
			["lamp", "Light a light-emitting diode on a breadboard", "bench:lamp", 1],
			["supply", "Make steady direct current out of the transformer of the bench", "bench:supply", 1],
			["amplifier", "Make the signal of the generator three times as big", "bench:amplifier", 1],
			["converter", "Turn a voltage that changes into a number with a converter chip", "bench:converter", 1]]},
	{"name": "The laboratory", "unlocks": ["breadboard_large", "breadboard_lab", "frequency_counter", "component_tester", "logic_probe", "inspection_lens", "desoldering_pump", "solder_wire", "flux", "fine_soldering_iron", "dip_switch", "led_array"],
		"why": "A prototype is allowed to be wrong. That is what it is for.",
		"goals": [
			["switch", "Let a switch work a lamp through a transistor", "bench:switch", 1],
			["clock", "Build a circuit that swings by itself", "bench:clock", 1],
			["repair", "Find what the bench complains about and mend it", "bench:repair", 1],
			["keep", "Keep a circuit in your library", "design:circuit", 1]]},
	{"name": "Digital logic", "unlocks": GATES + ["pulse_button", "seven_segment", "binary_display", "character_display", "logic_analyzer"],
		"why": "High or low, nothing between. From there on it is only counting.",
		"goals": [
			["not", "Build a NOT from transistors", "bench:not", 1],
			["half", "Build a half adder", "bench:half_adder", 1],
			["full", "Build a full adder", "bench:full_adder", 1],
			["adder", "Add two numbers of four bits", "bench:adder_4", 1],
			["register", "Keep four bits in a register", "bench:register", 1],
			["counter", "Count to nine and show it", "bench:counter", 1],
			["module", "Make a chip of your own out of a circuit that works", "design:chip", 1]]},
	{"name": "Boards and chips", "unlocks": ["glass_fibre", "fibreglass_board", "copper_foil", "copper_clad_board", "etch_resist", "solder_mask", "solder_paste", "hand_drill", "laminator", "pcb_printer", "pcb_drill", "pcb_finisher", "component_placer", "reflow_oven", "board_tester",
		"electronics_housing", "photo_lacquer", "circuit_mask", "oxidised_wafer", "patterned_logic_wafer", "logic_wafer", "logic_die", "mounted_logic_die", "ic_package", "wafer_furnace", "pattern_projector", "die_bonder", "chip_tester", "ic_alu", "ic_memory",
		"line_driver", "motor_bridge", "relay_board"],
		"why": "What works once on the bench can be made a thousand times without a wire.",
		"goals": [
			["blank", "Press 4 copper-clad boards", "made:copper_clad_board", 4],
			["design", "Release a circuit board of your own for making", "design:board", 1],
			["board", "Make a board after your design", "made_board", 1],
			["works", "Let a board work in a housing", "live", 1],
			["chip", "Pack 4 logic chips by machine", "made_chip", 4]]},
	{"name": "The computer", "unlocks": ["ceramic_package", "ic_socket", "patterned_memory_wafer", "memory_wafer", "memory_die", "mounted_memory_die", "patterned_processor_wafer", "processor_wafer", "processor_die", "mounted_processor_die",
		"ram_chip", "rom_chip", "processor_chip", "motherboard", "computer_supply", "computer_case", "keyboard", "screen_tube", "computer"],
		"why": "A machine that does whatever is written down, one step after the other.",
		"goals": [
			["alu", "Build an arithmetic unit that adds and subtracts", "bench:alu", 1],
			["memory", "Write a number into a memory chip and read it again", "bench:memory", 1],
			["processor", "Make a processor", "made:processor_chip", 1],
			["boot", "Fit a computer with processor and memories and switch it on", "live", 1],
			["program", "Let a program write 10 signs on its screen", "signs_written", 10]]},
	{"name": "Control everywhere", "unlocks": ["microcontroller", "serial_interface", "data_cable", "data_hub", "sensor_controller", "motor_controller", "industrial_controller", "motor_drive", "monitoring_station"],
		"why": "A thinking part costs less than a relay now. Put one into every machine.",
		"goals": [
			["sense", "Let a controller read a sensor", "live", 1],
			["act", "Let controllers switch contacts 10 times", "controller_switched", 10],
			["water", "Let a controller start and stop a pump by the level of a tank", "smart_water", 2],
			["network", "Send 20 bytes over data cables", "bytes_sent", 20],
			["watch", "Show 3 measurements at a monitoring station", "live", 3]]},
]


## BuildingDB.INFO with everything of this era in it.
static func with_machines(older: Dictionary) -> Dictionary:
	var out: Dictionary = older.duplicate()
	for kind: String in MACHINES:
		out[kind] = (MACHINES[kind] as Dictionary).duplicate()
		if out[kind].has("reads"):
			out[kind]["el"] = SENSOR
		out[kind]["wire"] = true
		if out[kind]["group"] == "Electronics":
			out[kind]["span"] = 24 # a bus cable goes so far; the others end sooner by themselves
	return out


## What an electrical part of this era is between its posts.
static func el_of(kind: String) -> Dictionary:
	return {} if not MACHINES.has(kind) else SENSOR if MACHINES[kind].has("reads") else MACHINES[kind]["el"]


static func owns(id: String) -> bool:
	return MACHINES.has(id) or EraFourItems.ITEMS.has(id) or ElParts.PARTS.has(id) or ElChips.INFO.has(id)


## Where a cable with so many cores ends on a housing: [[name, [posts]]].
static func ways_of(posts: Array, cores: int) -> Array:
	if cores == 5:
		return EraFive.bus_ways(posts, FIRST_SIGNAL, mini(posts.size(), FIRST_RELAY), 3)
	var out: Array = [["supply L N", [0, 1]], ["+ and -", [2, 3]]] if cores == 2 else []
	for i in range(FIRST_SIGNAL, mini(posts.size(), FIRST_RELAY)):
		out.append(["sensor at %s" % posts[i], [2, 3, i]] if cores == 3 else ["%s and -" % posts[i], [i, 3]])
	for i in range(FIRST_RELAY, posts.size(), 2):
		if cores == 2:
			out.append(["contact %s" % posts[i], [i, i + 1]])
	return out
