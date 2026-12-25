class_name EraThree
extends RefCounted
## Machines and parts of Era III, the Electrical Revolution, and what every electrical part is between
## its posts. BuildingDB, ItemDB and RecipeDB merge them into their own lists.

const ALL: Array = [0, 1, 2, 3, "sides"]
const LINE: int = 9 # MECH_SOURCE_LINE
const RIVER: int = 10 # MECH_SOURCE_RIVER

## Cables: ohm per metre of one core, amperes and volts they stand, metres they reach.
const CABLES: Dictionary = {
	"insulated_cable": {"cores": 2, "ohm": 0.02, "amps": 10.0, "volts": 300.0, "span": 8},
	"reinforced_cable": {"cores": 2, "ohm": 0.0025, "amps": 60.0, "volts": 500.0, "span": 16},
	"control_wire": {"cores": 1, "ohm": 0.03, "amps": 6.0, "volts": 300.0, "span": 12},
	"three_core_cable": {"cores": 3, "ohm": 0.006, "amps": 40.0, "volts": 500.0, "span": 12},
	"overhead_line": {"cores": 3, "ohm": 0.004, "amps": 60.0, "volts": 4000.0, "span": 40, "bare": true},
	"armoured_cable": {"cores": 3, "ohm": 0.004, "amps": 60.0, "volts": 4000.0, "span": 24, "buried": true},
	"contact_wire": {"cores": 1, "ohm": 0.0005, "amps": 120.0, "volts": 700.0, "span": 12, "bare": true},
	"railway_cable": {"cores": 2, "ohm": 0.002, "amps": 80.0, "volts": 750.0, "span": 16},
	"feeder_cable": {"cores": 3, "ohm": 0.001, "amps": 200.0, "volts": 600.0, "span": 12},
	"sensor_cable": {"cores": 3, "ohm": 0.08, "amps": 2.0, "volts": 60.0, "span": 16},
	"bus_cable": {"cores": 5, "ohm": 0.1, "amps": 1.0, "volts": 60.0, "span": 24},
}

## How a part behaves (Circuits.TYPES), its posts, and:
##   v, w     rated volts and watts;  rpm, eff: rating plate of a motor or generator;  ohm, henry, farad
##   ways     named groups of posts a cable of two or three cores is tied to. Without: neighbours in turn
##   poles    contacts: common, closed when worked, closed at rest (-1 for none);  through: always closed
##   drive    what works them: hand, push, trip, sense, coil;  coil, reset, delay: of a relay
##   amps     current that opens it, tau: how fast it warms;  hub: all its cables end on one bar
##   tough    never burns out;  into, store: which joules of the machine it fills, up to how many
const OLD: Dictionary = {
	"small_dynamo": {"type": "dynamo", "posts": ["+", "-"], "v": 48.0, "w": 320.0, "rpm": 120.0, "eff": 0.85, "tough": true},
	"industrial_dynamo": {"type": "dynamo", "posts": ["+", "-"], "v": 48.0, "w": 2400.0, "rpm": 120.0, "eff": 0.88, "tough": true},
	"small_motor": {"type": "dc_motor", "posts": ["+", "-"], "v": 48.0, "w": 45.0, "rpm": 120.0, "eff": 0.75, "tough": true},
	"industrial_motor": {"type": "dc_motor", "posts": ["+", "-"], "v": 48.0, "w": 750.0, "rpm": 150.0, "eff": 0.8, "tough": true},
	"steam_converter": {"type": "steam", "posts": ["+", "-"], "v": 48.0, "w": 320.0, "tough": true},
	"electric_lamp": {"type": "load", "posts": ["+", "-"], "v": 48.0, "w": 20.0},
	"power_pole": {"type": "joint", "posts": ["1", "2", "3"]},
	"wall_terminal": {"type": "joint", "posts": ["1", "2", "3"]},
	"utility_pole": {"type": "joint", "posts": ["1", "2", "3"]},
	"junction_box": {"type": "joint", "posts": ["1", "2", "3"]},
	"electric_meter": {"type": "joint", "posts": ["1", "2", "3"]},
	"distribution_panel": {"type": "joint", "posts": ["1", "2", "3"]},
	"dc_switch": {"type": "joint", "posts": ["1", "2", "3"], "hub": true},
	"disconnect_switch": {"type": "joint", "posts": ["1", "2", "3"], "hub": true},
	"fuse_module": {"type": "joint", "posts": ["1", "2", "3"], "hub": true, "amps": 7.0, "tau": 2.0},
	"circuit_breaker": {"type": "joint", "posts": ["1", "2", "3"], "hub": true, "amps": 40.0, "tau": 12.0},
}

const PAIR: Array = ["L", "N"]
const PHASES: Array = ["U", "V", "W"]
const TWO_POLE: Dictionary = {"posts": ["L1", "N1", "L2", "N2"], "ways": [["line", [0, 1]], ["load", [2, 3]]], "poles": [[0, -1, 2], [1, -1, 3]]}
const THREE_POLE: Dictionary = {"posts": ["L1", "L2", "L3", "T1", "T2", "T3"], "ways": [["line", [0, 1, 2]], ["load", [3, 4, 5]]], "poles": [[0, -1, 3], [1, -1, 4], [2, -1, 5]]}
const CLOSED_WORKED_2: Array = [[0, 2, -1], [1, 3, -1]]
const CLOSED_WORKED_3: Array = [[0, 3, -1], [1, 4, -1], [2, 5, -1]]
const CHANGEOVER: Dictionary = {"posts": ["11", "14", "12"], "ways": [["11-14, closes", [0, 1]], ["11-12, opens", [0, 2]]], "poles": [[0, 1, 2]]}

const MACHINES: Dictionary = {
	# ---- generation
	"dc_generator": {"like": "small_dynamo", "name": "Direct current generator", "group": "Electric", "ports": [2], "inertia": 8.0, "friction": 0.8, "covers": [Vector2i(1, 0)], "base": 1,
		"el": {"type": "dynamo", "posts": ["+", "-"], "v": 120.0, "w": 1500.0, "rpm": 150.0, "eff": 0.88, "peak": 2.0}, "role": "1500 W at 120 V and 150 rpm. Higher volts need fewer amperes, so the same cable loses six times less than at 48 V."},
	"alternator": {"like": "small_dynamo", "name": "Single-phase alternator", "group": "Electric", "ports": [2], "inertia": 8.0, "friction": 0.8, "covers": [Vector2i(1, 0)], "base": 1,
		"el": {"type": "alternator", "posts": PAIR, "v": 230.0, "w": 1500.0, "rpm": 150.0, "eff": 0.9, "peak": 3.0}, "role": "1500 W at 230 V. Twenty poles: 150 rpm make 50 Hz. The frequency follows the shaft."},
	"three_phase_alternator": {"like": "small_dynamo", "name": "Three-phase alternator", "group": "Electric", "ports": [2], "inertia": 25.0, "friction": 1.5, "covers": [Vector2i(1, 0)], "base": 2,
		"el": {"type": "alternator3", "posts": PHASES, "v": 400.0, "w": 5000.0, "rpm": 150.0, "eff": 0.92, "peak": 3.0}, "role": "5 kW at 400 V on three wires, 50 Hz at 150 rpm. Lamps go between two of its wires, big motors on all three."},
	"turbo_alternator": {"like": "small_dynamo", "name": "Turbo alternator", "group": "Electric", "ports": [2], "inertia": 60.0, "friction": 3.0, "covers": [Vector2i(1, 0), Vector2i(2, 0)], "base": 3,
		"el": {"type": "alternator3", "posts": PHASES, "v": 400.0, "w": 12000.0, "rpm": 300.0, "eff": 0.94, "peak": 3.0}, "role": "12 kW at 400 V and 300 rpm, for the shaft of several steam turbines. The heart of a power station."},
	"hydro_turbine": {"like": "waterwheel", "name": "River turbine", "group": "Power", "ports": [0], "inertia": 80.0, "friction": 2.0, "source": RIVER, "base": 1,
		"role": "A propeller in the stream. Its power grows with the cube of the water's speed: twice the speed, eight times the power."},
	# ---- motors
	"dc_motor": {"like": "small_motor", "name": "Direct current motor", "group": "Power", "ports": [0], "inertia": 1.5, "friction": 0.3, "source": LINE,
		"el": {"type": "dc_motor", "posts": ["+", "-"], "v": 120.0, "w": 500.0, "rpm": 150.0, "eff": 0.85}, "role": "500 W at 120 V. Strong from standstill, and it slows down under load. Swap its wires and it turns the other way."},
	"heavy_dc_motor": {"like": "small_motor", "name": "Heavy direct current motor", "group": "Power", "ports": [0], "inertia": 6.0, "friction": 0.8, "source": LINE, "covers": [Vector2i(-1, 0)], "base": 1,
		"el": {"type": "dc_motor", "posts": ["+", "-"], "v": 120.0, "w": 2000.0, "rpm": 150.0, "eff": 0.88}, "role": "2 kW at 120 V, for rolling mills and crushers."},
	"induction_motor": {"like": "small_motor", "name": "Induction motor", "group": "Power", "ports": [0], "inertia": 1.5, "friction": 0.3, "source": LINE,
		"el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 750.0, "rpm": 150.0, "eff": 0.85}, "role": "750 W at 230 V, alternating. No brushes to wear. Runs a little slower than the field and draws a heavy current while it starts."},
	"three_phase_motor": {"like": "small_motor", "name": "Three-phase motor", "group": "Power", "ports": [0], "inertia": 6.0, "friction": 0.8, "source": LINE, "covers": [Vector2i(-1, 0)], "base": 1,
		"el": {"type": "motor3", "posts": PHASES, "v": 400.0, "w": 3000.0, "rpm": 150.0, "eff": 0.9}, "role": "3 kW at 400 V. Needs all three wires: with one missing it does not start."},
	"great_motor": {"like": "small_motor", "name": "Great three-phase motor", "group": "Power", "ports": [0], "inertia": 20.0, "friction": 2.0, "source": LINE, "covers": [Vector2i(-1, 0), Vector2i(-2, 0)], "base": 2,
		"el": {"type": "motor3", "posts": PHASES, "v": 400.0, "w": 7500.0, "rpm": 150.0, "eff": 0.92}, "role": "7.5 kW at 400 V for a whole line shaft."},
	# ---- storage
	"battery_bank": {"name": "Battery bank", "group": "Electric", "ports": [], "el": {"type": "battery", "posts": ["+", "-"], "v": 48.0, "kj": 1500.0, "amps": 40.0, "ohm": 0.05},
		"role": "Sealed cells for 48 V, 1500 kJ. Gives when the line sags and takes when there is more than 51 V. Returns 85 % of what it took."},
	"battery_rack": {"name": "Battery rack", "group": "Electric", "ports": [], "covers": [Vector2i(1, 0)], "base": 1, "el": {"type": "battery", "posts": ["+", "-"], "v": 120.0, "kj": 6000.0, "amps": 60.0, "ohm": 0.06},
		"role": "Sealed cells for 120 V, 6000 kJ. Carries a workshop through the time a boiler needs."},
	"battery_charger": {"name": "Battery charger", "group": "Electric", "ports": [], "el": {"type": "charger", "posts": ["L", "N", "+", "-"], "ways": [["230 V in", [0, 1]], ["55 V out", [2, 3]]], "from": 230.0, "v": 55.0, "w": 1000.0},
		"role": "A motor and a small dynamo in one housing: 230 V alternating in, 55 V direct out. Fills a battery bank without boiling it."},
	"rotary_converter": {"name": "Rotary converter", "group": "Electric", "ports": [], "covers": [Vector2i(1, 0)], "base": 1, "el": {"type": "charger", "posts": ["L", "N", "+", "-"], "ways": [["230 V in", [0, 1]], ["138 V out", [2, 3]]], "from": 230.0, "v": 138.0, "w": 4000.0},
		"role": "4 kW from 230 V alternating to 138 V direct: for battery racks and for trains."},
	"traction_substation": {"name": "Traction substation", "group": "Railway", "ports": [], "covers": [Vector2i(1, 0)], "base": 2, "el": {"type": "charger", "posts": ["L1", "L2", "+", "-"], "ways": [["400 V in", [0, 1]], ["600 V out", [2, 3]]], "from": 400.0, "v": 600.0, "w": 12000.0, "reserve": 80000.0},
		"role": "A motor, a flywheel and a generator on one shaft: up to 12 kW from two wires of a 400 V line, 600 V direct for trains. The flywheel carries a train over its start. The plus goes to the wire over the track, the minus to the rails."},
	# ---- railway
	"rail": {"name": "Rail", "group": "Railway", "ports": [], "role": "One metre of track. Pieces join by themselves where their ends meet, also up one step of the ground. A train cannot start on two in a row: level them."},
	"rail_curve": {"name": "Rail curve", "group": "Railway", "ports": [], "covers": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2)], "role": "A quarter turn to the right with a radius of 2.5 m. From its other end it turns left."},
	"rail_switch": {"name": "Rail switch, right", "group": "Railway", "ports": [], "covers": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2)], "role": "Leads straight on or to the right. Click it to set it over; not while a car stands on it."},
	"rail_switch_left": {"name": "Rail switch, left", "group": "Railway", "ports": [], "covers": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, -1), Vector2i(2, -1), Vector2i(2, -2)], "role": "Leads straight on or to the left. Click it to set it over; not while a car stands on it."},
	"rail_buffer": {"name": "Buffer stop", "group": "Railway", "ports": [], "role": "The end of a track. An automatic train turns back in front of it."},
	"rail_station": {"name": "Railway platform", "group": "Railway", "ports": [], "role": "Stands beside a rail and faces it. Holds 400 pieces and gives them to the wagon in front of it, or takes them. Arms and belts serve it like a crate."},
	"rail_signal": {"name": "Rail signal", "group": "Railway", "ports": [], "el": {"type": "load", "posts": ["1", "2"], "v": 24.0, "w": 5.0}, "role": "Faces the rail on the right of the coming train. With 24 V it shows clear; without current it is at danger and automatic trains wait. [T] shows programs to begin with."},
	"catenary_mast": {"name": "Railway mast", "group": "Railway", "ports": [], "span": 12, "el": {"type": "joint", "posts": ["+"]}, "role": "Faces the rail and holds the contact wire over its middle. Up to 12 m to the next mast, closer in a curve. Where no wire hangs between two masts, a section ends."},
	"rail_feeder": {"name": "Rail feeder", "group": "Railway", "ports": [], "span": 12, "el": {"type": "joint", "posts": ["+", "-"]}, "role": "Faces the rail. The cable from the substation ends here: contact wire leads its plus up to a mast, a copper bond joins its minus to the rails."},
	# ---- distribution
	"distribution_pole": {"like": "power_pole", "name": "Line pole", "group": "Electric", "ports": [], "span": 24, "el": {"type": "joint", "posts": ["1", "2", "3"]}, "role": "A crossarm with three porcelain insulators. Overhead line reaches 24 m to the next one."},
	"transmission_tower": {"like": "power_pole", "name": "Transmission tower", "group": "Electric", "ports": [], "span": 40, "covers": [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "base": 1, "el": {"type": "joint", "posts": ["1", "2", "3"]}, "role": "Steel lattice. Overhead line reaches 40 m between two towers."},
	"cable_marker": {"like": "wall_terminal", "name": "Cable pit", "group": "Electric", "ports": [], "span": 24, "el": {"type": "joint", "posts": ["1", "2", "3"]}, "role": "Where armoured cable goes under the ground and comes up again, up to 24 m away."},
	"busbar": {"like": "wall_terminal", "name": "Busbar", "group": "Electric", "ports": [], "span": 12, "el": {"type": "joint", "posts": ["L1", "L2", "L3"], "links": 16}, "role": "Three copper bars on insulators. Sixteen cables may end on it."},
	"grounding_rod": {"name": "Earth rod", "group": "Electric", "ports": [], "el": {"type": "joint", "posts": ["E"]}, "role": "Copper driven into the ground. A transformer for 3300 V only works with one within 4 m."},
	"control_transformer": {"name": "Control transformer", "group": "Electric", "ports": [], "el": {"type": "trafo", "posts": ["1U", "1V", "2U", "2V"], "ways": [["230 V", [0, 1]], ["24 V", [2, 3]]], "from": 230.0, "v": 24.0, "va": 200.0},
		"role": "230 V to 24 V, 200 VA: a safe voltage for buttons, relays and signal lamps."},
	"lighting_transformer": {"name": "Lighting transformer", "group": "Electric", "ports": [], "el": {"type": "trafo", "posts": ["1U", "1V", "2U", "2V"], "ways": [["400 V", [0, 1]], ["230 V", [2, 3]]], "from": 400.0, "v": 230.0, "va": 3000.0},
		"role": "Takes two wires of a 400 V line and gives 230 V for lamps and small motors, 3 kVA."},
	"step_up_transformer": {"name": "Step-up transformer", "group": "Electric", "ports": [], "covers": [Vector2i(1, 0)], "base": 2, "earth": true, "el": {"type": "trafo3", "posts": ["1U", "1V", "1W", "2U", "2V", "2W"], "ways": [["400 V", [0, 1, 2]], ["3300 V", [3, 4, 5]]], "from": 400.0, "v": 3300.0, "va": 15000.0},
		"role": "400 V to 3300 V, 15 kVA. An eighth of the current, a seventieth of the loss on the way. Needs an earth rod."},
	"step_down_transformer": {"name": "Step-down transformer", "group": "Electric", "ports": [], "covers": [Vector2i(1, 0)], "base": 2, "earth": true, "el": {"type": "trafo3", "posts": ["1U", "1V", "1W", "2U", "2V", "2W"], "ways": [["3300 V", [0, 1, 2]], ["400 V", [3, 4, 5]]], "from": 3300.0, "v": 400.0, "va": 15000.0},
		"role": "3300 V to 400 V at the far end of a transmission line. Needs an earth rod."},
	"pole_transformer": {"name": "Pole transformer", "group": "Electric", "ports": [], "earth": true, "el": {"type": "trafo3", "posts": ["1U", "1V", "1W", "2U", "2V", "2W"], "ways": [["3300 V", [0, 1, 2]], ["400 V", [3, 4, 5]]], "from": 3300.0, "v": 400.0, "va": 4000.0},
		"role": "3300 V to 400 V, 4 kVA, hung on its own pole for one far workshop. Needs an earth rod."},
	# ---- switchgear
	"knife_switch": {"name": "Two-pole switch", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "hand", "posts": TWO_POLE["posts"], "ways": TWO_POLE["ways"], "poles": CLOSED_WORKED_2}, "role": "Copper blades that separate both wires. For a line without much current on it."},
	"isolator": {"name": "Three-pole isolator", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "hand", "posts": THREE_POLE["posts"], "ways": THREE_POLE["ways"], "poles": CLOSED_WORKED_3}, "role": "Opens all three wires in plain sight, before anybody works on them."},
	"fuse_box": {"name": "Fuse box", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "trip", "amps": 15.0, "tau": 2.0, "posts": TWO_POLE["posts"], "ways": TWO_POLE["ways"], "poles": TWO_POLE["poles"]}, "role": "Two porcelain fuses for 15 A. Quick, and each new wire costs a copper wire.", "mends": "copper_wire"},
	"line_breaker": {"name": "Two-pole breaker", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "hand", "rest": true, "amps": 16.0, "tau": 6.0, "posts": TWO_POLE["posts"], "ways": TWO_POLE["ways"], "poles": CLOSED_WORKED_2}, "role": "16 A. Lets a motor start and opens on overload. Click to switch, click again after a fault."},
	"motor_breaker": {"name": "Three-pole breaker", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "hand", "rest": true, "amps": 25.0, "tau": 8.0, "posts": THREE_POLE["posts"], "ways": THREE_POLE["ways"], "poles": CLOSED_WORKED_3}, "role": "25 A on three wires."},
	"main_breaker": {"name": "Main breaker", "group": "Switchgear", "ports": [], "covers": [Vector2i(1, 0)], "el": {"type": "contact", "drive": "hand", "rest": true, "amps": 80.0, "tau": 12.0, "posts": THREE_POLE["posts"], "ways": THREE_POLE["ways"], "poles": CLOSED_WORKED_3}, "role": "80 A on three wires, slower than the breakers behind it, so that only the faulty branch goes dark."},
	"overload_relay": {"name": "Motor overload relay", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "trip", "amps": 10.0, "sets": [2.5, 5.0, 10.0, 16.0], "tau": 30.0, "posts": ["L1", "L2", "L3", "T1", "T2", "T3", "95", "96", "97", "98"],
		"ways": [["line", [0, 1, 2]], ["motor", [3, 4, 5]], ["95-96, opens", [6, 7]], ["97-98, closes", [8, 9]]], "through": [[0, 3], [1, 4], [2, 5]], "poles": [[6, -1, 7], [8, 9, -1]]}, "role": "Warms like the motor behind it. Its small contact 95-96 belongs in the coil circuit of the contactor. [T] sets the amperes."},
	"emergency_stop": {"name": "Emergency stop", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "hand", "posts": ["11", "12"], "poles": [[0, -1, 1]]}, "role": "A red mushroom. One blow opens the control circuit, and it stays open until it is pulled out again."},
	"transfer_switch": {"name": "Transfer switch", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "coil", "v": 230.0, "w": 5.0, "pick": 0.85, "drop": 0.75, "posts": ["L1", "N1", "L2", "N2", "L", "N"], "ways": [["first source", [0, 1]], ["second source", [2, 3]], ["load", [4, 5]]],
		"coil": [0, 1], "poles": [[4, 0, 2], [5, 1, 3]]}, "role": "Takes the first source while it is alive and the second when it is not. Never both."},
	"load_shedder": {"name": "Load shedder", "group": "Switchgear", "ports": [], "el": {"type": "contact", "drive": "coil", "v": 400.0, "w": 5.0, "pick": 0.9, "drop": 0.82, "delay": 3.0, "hold": 3.0, "posts": THREE_POLE["posts"], "ways": THREE_POLE["ways"], "coil": [0, 1], "poles": CLOSED_WORKED_3},
		"role": "Drops what is behind it when the line stays below 330 V for 3 seconds, and takes it back when 360 V have held for a while. [T] sets how long: what matters most comes back first."},
	# ---- control
	"contactor": {"name": "Contactor", "group": "Automation", "ports": [], "el": {"type": "contact", "drive": "coil", "v": 230.0, "w": 12.0, "posts": ["L1", "L2", "L3", "T1", "T2", "T3", "A1", "A2", "13", "14", "21", "22"],
		"ways": [["line", [0, 1, 2]], ["load", [3, 4, 5]], ["coil A1-A2", [6, 7]], ["13-14, closes", [8, 9]], ["21-22, opens", [10, 11]]], "coil": [6, 7], "poles": [[0, 3, -1], [1, 4, -1], [2, 5, -1], [8, 9, -1], [10, -1, 11]]}, "role": "A magnet closes three heavy contacts. The coil takes 230 V, direct or alternating, and 12 W."},
	"control_contactor": {"name": "Contactor for 24 V", "group": "Automation", "ports": [], "el": {"type": "contact", "drive": "coil", "v": 24.0, "w": 12.0, "posts": ["L1", "L2", "L3", "T1", "T2", "T3", "A1", "A2", "13", "14", "21", "22"],
		"ways": [["line", [0, 1, 2]], ["load", [3, 4, 5]], ["coil A1-A2", [6, 7]], ["13-14, closes", [8, 9]], ["21-22, opens", [10, 11]]], "coil": [6, 7], "poles": [[0, 3, -1], [1, 4, -1], [2, 5, -1], [8, 9, -1], [10, -1, 11]]}, "role": "The same with a coil for 24 V, so that the push buttons carry a safe voltage."},
	"control_cabinet": {"name": "Control cabinet", "group": "Automation", "ports": [], "board": 24, "el": {"type": "joint", "posts": ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12"], "links": 12}, "role": "A steel box with a mounting plate for relays, fuses and terminals. Twelve posts lead outside. Click it to wire it."},
	"push_button_station": {"name": "Push buttons", "group": "Automation", "ports": [], "el": {"type": "contact", "drive": "push", "posts": ["13", "14", "21", "22"], "ways": [["13-14, closes", [0, 1]], ["21-22, opens", [2, 3]]], "poles": [[0, 1, -1], [2, -1, 3]]}, "role": "One contact closes and one opens while the button is down."},
	"selector_station": {"name": "Selector switch", "group": "Automation", "ports": [], "el": {"type": "contact", "drive": "hand", "posts": CHANGEOVER["posts"], "ways": CHANGEOVER["ways"], "poles": CHANGEOVER["poles"]}, "role": "Hand or automatic: leads post 11 to 14 or to 12, and stays there."},
	"float_switch": {"name": "Float switch", "group": "Automation", "ports": [], "senses": "level", "el": {"type": "contact", "drive": "sense", "posts": CHANGEOVER["posts"], "ways": CHANGEOVER["ways"], "poles": CHANGEOVER["poles"]}, "role": "Stands against a tank. 11-14 closes when the tank is full and stays closed until it is nearly empty. [T] sets the level."},
	"pressure_switch": {"name": "Pressure switch", "group": "Automation", "ports": [], "senses": "pressure", "el": {"type": "contact", "drive": "sense", "posts": CHANGEOVER["posts"], "ways": CHANGEOVER["ways"], "poles": CHANGEOVER["poles"]}, "role": "Stands against a boiler or steam line. 11-14 closes at its pressure. [T] sets it."},
	"temperature_switch": {"name": "Temperature switch", "group": "Automation", "ports": [], "senses": "heat", "el": {"type": "contact", "drive": "sense", "posts": CHANGEOVER["posts"], "ways": CHANGEOVER["ways"], "poles": CHANGEOVER["poles"]}, "role": "Stands against a furnace, kiln or boiler. 11-14 closes above its temperature. [T] sets it."},
	"speed_switch": {"name": "Speed switch", "group": "Automation", "ports": [], "senses": "speed", "el": {"type": "contact", "drive": "sense", "posts": CHANGEOVER["posts"], "ways": CHANGEOVER["ways"], "poles": CHANGEOVER["poles"]}, "role": "Stands against a turning machine. 11-14 closes above its speed. [T] sets it."},
	"limit_switch": {"name": "Limit switch", "group": "Automation", "ports": [], "senses": "piece", "el": {"type": "contact", "drive": "sense", "posts": CHANGEOVER["posts"], "ways": CHANGEOVER["ways"], "poles": CHANGEOVER["poles"]}, "role": "Its roller lies against a belt, crate or rail. 11-14 closes while something is there, or once a crate is full."},
	"solenoid_valve": {"like": "water_valve", "name": "Solenoid valve", "group": "Water", "ports": [], "water": [0, 2], "litres": 10.0, "el": {"type": "contact", "drive": "coil", "v": 24.0, "w": 10.0, "posts": ["A1", "A2"], "coil": [0, 1], "opens": true}, "role": "A magnet lifts the valve: water passes while its coil has 24 V."},
	"steam_solenoid_valve": {"like": "steam_valve", "name": "Magnetic steam valve", "group": "Steam", "ports": [], "steam": [0, 2], "joules": 2000.0, "el": {"type": "contact", "drive": "coil", "v": 24.0, "w": 20.0, "posts": ["A1", "A2"], "coil": [0, 1], "opens": true}, "role": "Steam passes while its coil has 24 V. With a pressure switch it governs an engine."},
	"signal_lamp": {"like": "electric_lamp", "name": "Signal lamp", "group": "Automation", "ports": [], "el": {"type": "load", "posts": ["1", "2"], "v": 24.0, "w": 5.0}, "role": "24 V. Tells from far away what a circuit is doing."},
	"alarm_bell": {"name": "Alarm bell", "group": "Automation", "ports": [], "el": {"type": "load", "posts": ["1", "2"], "v": 24.0, "w": 8.0}, "role": "24 V. Rings as long as it has current."},
	# ---- instruments
	"voltmeter": {"name": "Voltmeter", "group": "Meters", "ports": [], "shows": "V", "el": {"type": "meter", "posts": ["1", "2"], "across": [0, 1]}, "role": "Tied across a line it shows its volts."},
	"ammeter": {"name": "Ammeter", "group": "Meters", "ports": [], "shows": "A", "el": {"type": "meter", "posts": TWO_POLE["posts"], "ways": TWO_POLE["ways"], "series": [[0, 2], [1, 3]]}, "role": "The current passes through it. Tie it into the line, not across."},
	"wattmeter": {"name": "Wattmeter", "group": "Meters", "ports": [], "shows": "W", "el": {"type": "meter", "posts": TWO_POLE["posts"], "ways": TWO_POLE["ways"], "across": [0, 1], "series": [[0, 2], [1, 3]]}, "role": "Volts times amperes, as far as they pull together."},
	"frequency_meter": {"name": "Frequency meter", "group": "Meters", "ports": [], "shows": "Hz", "el": {"type": "meter", "posts": ["1", "2"], "across": [0, 1]}, "role": "Shows how often the current turns round in a second."},
	"power_factor_meter": {"name": "Power factor meter", "group": "Meters", "ports": [], "shows": "pf", "el": {"type": "meter", "posts": TWO_POLE["posts"], "ways": TWO_POLE["ways"], "across": [0, 1], "series": [[0, 2], [1, 3]]}, "role": "Share of the current that does work. Motors pull it down, capacitors bring it back."},
	"energy_meter": {"name": "Energy meter", "group": "Meters", "ports": [], "shows": "kJ", "el": {"type": "meter", "posts": TWO_POLE["posts"], "ways": TWO_POLE["ways"], "across": [0, 1], "series": [[0, 2], [1, 3]], "sums": true}, "role": "Adds up what has passed. Its disc turns with the power."},
	"waveform_analyzer": {"name": "Waveform analyzer", "group": "Meters", "ports": [], "shows": "wave", "el": {"type": "meter", "posts": TWO_POLE["posts"], "ways": TWO_POLE["ways"], "across": [0, 1], "series": [[0, 2], [1, 3]]}, "role": "Draws volts and amperes over time. A motor's current runs behind, a capacitor's ahead."},
	"power_factor_bank": {"name": "Capacitor bank", "group": "Electric", "ports": [], "el": {"type": "capacitor", "posts": PAIR, "v": 400.0, "farad": 0.00002}, "role": "Gives motors the current that magnetises them, so that the line does not have to carry it."},
	# ---- light, heat and air
	"factory_lamp": {"like": "electric_lamp", "name": "Factory lamp", "group": "Electric", "ports": [], "el": {"type": "load", "posts": PAIR, "v": 230.0, "w": 60.0}, "role": "60 W at 230 V, under an enamel shade."},
	"arc_floodlight": {"like": "electric_lamp", "name": "Floodlight", "group": "Electric", "ports": [], "el": {"type": "load", "posts": PAIR, "v": 230.0, "w": 400.0}, "role": "400 W on a mast. Lights a yard or a building site."},
	"street_lamp": {"like": "electric_lamp", "name": "Street lamp", "group": "Electric", "ports": [], "el": {"type": "load", "posts": PAIR, "v": 230.0, "w": 100.0}, "role": "100 W at 230 V on a cast iron post."},
	"ventilation_fan": {"name": "Ventilation fan", "group": "Electric", "ports": [], "el": {"type": "load", "posts": PAIR, "v": 230.0, "w": 150.0}, "role": "Blows on what stands beside it. Motors and cables there carry a fifth more before they burn."},
	"cooling_tower": {"name": "Forced cooler", "group": "Steam", "ports": [], "el": {"type": "load", "posts": PAIR, "v": 230.0, "w": 500.0}, "role": "A radiator with a pump and a fan. Against a condenser it takes away 24 kW, four times a plain radiator."},
	"electrical_workstation": {"name": "Electrical workstation", "group": "Electric", "ports": [], "covers": [Vector2i(1, 0)], "board": 40, "el": {"type": "joint", "posts": ["1", "2", "3", "4", "5", "6", "7", "8"], "links": 8}, "role": "A bench for circuits: mount parts, wire their posts, switch on and measure. Also makes finer electrical parts than a workbench."},
	# ---- movers
	"electric_inserter": {"like": "steam_inserter", "name": "Electric inserter", "group": "Logistics", "ports": [], "watts": 120.0, "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 400.0, "into": "heat", "store": 400.0}, "role": "Twice as quick as a steam arm on a third of its power, and it draws nothing while it waits."},
	"electric_pump": {"like": "beam_water_pump", "name": "Electric pump", "group": "Water", "ports": [], "inertia": 1.0, "friction": 0.3, "source": LINE, "water": [0, 2], "lift": 12.0, "stroke": 0.5, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 250.0, "rpm": 150.0, "eff": 0.8}, "role": "1.2 litres a second, 12 m high, on 230 V."},
	"electric_industrial_pump": {"like": "beam_water_pump", "name": "Industrial electric pump", "group": "Water", "ports": [], "inertia": 4.0, "friction": 0.6, "source": LINE, "water": [0, 2], "lift": 25.0, "stroke": 2.0, "base": 1, "el": {"type": "motor3", "posts": PHASES, "v": 400.0, "w": 2200.0, "rpm": 150.0, "eff": 0.87}, "role": "5 litres a second, 25 m high, on 400 V."},
	"high_capacity_pump": {"like": "beam_water_pump", "name": "High-capacity pump", "group": "Water", "ports": [], "inertia": 12.0, "friction": 1.5, "source": LINE, "water": [0, 2], "covers": [Vector2i(0, 1)], "lift": 30.0, "stroke": 6.0, "base": 2, "el": {"type": "motor3", "posts": PHASES, "v": 400.0, "w": 7500.0, "rpm": 150.0, "eff": 0.9}, "role": "15 litres a second, 30 m high: water for a whole power station."},
	"resistance_furnace": {"name": "Resistance furnace", "group": "Processing", "ports": [], "fire": true, "scale": 1.0, "burns": [], "works_as": "stone_furnace", "el": {"type": "draw", "posts": PAIR, "v": 400.0, "w": 4200.0, "into": "fuel", "store": 8000.0}, "role": "Glowing wire instead of fire: no coal, no ash. Takes 4 kW of 400 V while it works."},
	"electric_arc_furnace": {"name": "Electric melting furnace", "group": "Processing", "ports": [], "fire": true, "scale": 3.0, "burns": [], "covers": [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(-1, 1)], "base": 2, "works_as": "industrial_furnace", "el": {"type": "draw", "posts": PAIR, "v": 400.0, "w": 12500.0, "into": "fuel", "store": 24000.0}, "role": "Melts washed iron, copper, tin and bronze without a gram of coke. 12 kW: only for a real power station."},
}

## Machines with a motor of their own: kind -> [older machine, name, volts, watts, rpm, what is better].
## Up to 1 kW they take 230 V between two wires, above that 400 V on three.
const ELECTRIFIED: Dictionary = {
	"electric_crusher": ["ore_crusher", "Electric crusher", 400.0, 1500.0, 150.0, "Jaws for four pieces on their own motor."],
	"electric_grinder": ["ball_mill", "Electric ball mill", 230.0, 600.0, 180.0, "Grinds half as fast again as on a line shaft."],
	"electric_rolling_mill": ["rolling_mill", "Electric rolling mill", 400.0, 1500.0, 150.0, "Holds its speed when the ingot bites."],
	"electric_lathe": ["precision_lathe", "Electric lathe", 230.0, 750.0, 180.0, "Turns without the shaking of a long belt."],
	"electric_milling_machine": ["milling_machine", "Electric milling machine", 230.0, 900.0, 180.0, "Cuts gears at a steady speed."],
	"electric_drill_press": ["drill_press", "Electric drill press", 230.0, 600.0, 180.0, "Drills flanges and plates wherever a cable reaches."],
	"electric_press": ["industrial_press", "Electric press", 400.0, 1800.0, 150.0, "The motor spins its flywheel up again between two strokes."],
	"electric_saw": ["industrial_saw", "Electric saw", 230.0, 750.0, 180.0, "Plate, rebar and logs."],
	"electric_wire_mill": ["wire_mill", "Electric wire drawing machine", 230.0, 750.0, 180.0, "Draws copper and steel through a row of dies."],
	"electric_coil_winder": ["winding_machine", "Electric coil winder", 230.0, 500.0, 180.0, "Winds armatures and transformer coils as well."],
	"electric_assembler": ["industrial_assembler", "Electric assembler", 400.0, 1200.0, 180.0, "The third assembler. Does the work of an industrial one half as fast again and joins electrical parts."],
	"electric_concrete_mixer": ["concrete_mixer_2", "Electric concrete mixer", 400.0, 1200.0, 150.0, "Double batches on a building site that has no steam."],
	"electric_pipe_former": ["pipe_former", "Electric pipe former", 230.0, 900.0, 180.0, "Rolls plate into tube."],
	"electric_fastener_machine": ["fastener_machine", "Electric fastener machine", 230.0, 600.0, 180.0, "Bolts, nuts and washers without end."],
	"electric_drill": ["industrial_drill", "Electric mining drill", 400.0, 2400.0, 240.0, "Goes where no steam pipe would reach."],
	"electric_ore_washer": ["ore_washer", "Electric ore washer", 230.0, 400.0, 180.0, "Washes ore. Lead a water pipe to its side."],
	"electric_conveyor": ["fast_conveyor", "Electric conveyor", 230.0, 250.0, 120.0, "A drum with a motor inside. Pulls the belts in front of it and behind it along, eight in all."],
}

static var _el: Dictionary = {}


## BuildingDB.INFO with everything of this era in it.
static func with_machines(older: Dictionary) -> Dictionary:
	var out: Dictionary = older.duplicate()
	for kind: String in MACHINES:
		out[kind] = (MACHINES[kind] as Dictionary).duplicate()
		if out[kind].has("el"):
			out[kind]["wire"] = true
	for kind: String in ELECTRIFIED:
		var x: Array = ELECTRIFIED[kind]
		var info: Dictionary = (older[x[0]] as Dictionary).duplicate()
		info.merge({"like": x[0] if not older[x[0]].has("like") else older[x[0]]["like"], "works_as": x[0], "name": x[1], "ports": [], "source": LINE, "wire": true, "role": "%s %s" % [older[x[0]]["role"], x[5]],
			"el": {"type": "motor3" if x[2] > 300.0 else "motor", "posts": PHASES if x[2] > 300.0 else PAIR, "v": x[2], "w": x[3], "rpm": x[4], "eff": 0.87}}, true)
		out[kind] = info
	return out


## What an electrical part is between its posts: a machine, or a component of a board.
static func el_of(kind: String) -> Dictionary:
	if _el.is_empty():
		_el = OLD.duplicate()
		for k: String in MACHINES:
			if MACHINES[k].has("el"):
				_el[k] = MACHINES[k]["el"]
		for k: String in ELECTRIFIED:
			_el[k] = BuildingDB.INFO[k]["el"]
		_el["electric_locomotive"] = Rails.CARS["electric_locomotive"]["el"]
		for k: String in EraThreeParts.PARTS:
			_el[k] = EraThreeParts.PARTS[k]["el"]
		for k: String in EraFour.MACHINES:
			_el[k] = EraFour.el_of(k)
		for k: String in EraFive.MACHINES:
			_el[k] = EraFive.el_of(k)
		for k: String in Drills.MACHINES:
			_el[k] = Drills.MACHINES[k].get("el", {})
		for k: String in SiteWork.MACHINES:
			_el[k] = SiteWork.MACHINES[k].get("el", {})
		for k: String in LateEras.own():
			_el[k] = LateEras.el_of(k)
	return _el.get(kind, {})


static func owns(id: String) -> bool:
	return EraThreeItems.ITEMS.has(id) or MACHINES.has(id) or ELECTRIFIED.has(id) or EraThreeParts.PARTS.has(id)


static func name_of(kind: String) -> String:
	return ItemDB.item_name(kind)


## Where a cable with so many cores can end on a part: [[name, [posts]]].
static func ways_of(kind: String, cores: int) -> Array:
	var posts: Array = el_of(kind)["posts"]
	if cores == 1:
		return range(posts.size()).map(func(i: int) -> Array: return [posts[i], [i]])
	var house: bool = el_of(kind)["type"] == "housing"
	if house or el_of(kind)["type"] == "gadget":
		var all: Array = EraFour.ways_of(posts, cores) if house else EraFive.ways_of(posts, cores)
		return all if not all.is_empty() else [["+ and -", [2, 3] if house else [0, 1]]] # no signals here: the other cores stay free
	if el_of(kind).has("ways"):
		return (el_of(kind)["ways"] as Array).map(func(x: Array) -> Array: return [x[0], (x[1] as Array).slice(0, cores)])
	if cores == 2 and posts.size() == 3: # any two of three
		return [[0, 1], [1, 2], [2, 0]].map(func(x: Array) -> Array: return ["%s-%s" % [posts[x[0]], posts[x[1]]], x])
	var out: Array = []
	for i in range(0, posts.size(), mini(cores, posts.size())):
		var own: Array = range(i, mini(i + cores, posts.size()))
		if out.is_empty() or own.size() == mini(cores, posts.size()):
			out.append(["-".join(PackedStringArray(own.map(func(k: int) -> String: return posts[k]))), own])
	return out


static func posts_of(kind: String, way: int, cores: int) -> Array:
	var ways: Array = ways_of(kind, cores)
	return ways[clampi(way, 0, ways.size() - 1)][1]


const STAGES: Array[Dictionary] = [
	{"name": "Direct current", "unlocks": ["pliers", "screwdriver", "soldering_iron", "multimeter", "lead_ingot", "lead_plate", "varnish", "magnet_wire", "electrical_sheet", "insulating_paper", "copper_bar", "heating_wire", "sealed_electrolyte", "laminated_core",
		"contact_tip", "steel_spring", "electromagnet", "wound_stator", "meter_movement", "lamp_bulb", "electrical_enclosure", "control_wire", "electrical_workstation", "dc_generator", "dc_motor", "heavy_dc_motor",
		"terminal_strip", "battery_cell", "hand_generator", "bench_motor", "resistor_small", "resistor_large", "rheostat", "indicator_lamp", "toggle_switch", "cartridge_fuse", "panel_breaker", "panel_voltmeter", "panel_ammeter",
		"knife_switch", "fuse_box", "line_breaker", "voltmeter", "ammeter", "wattmeter", "energy_meter"],
		"why": "Volts push, ohms hold back, amperes are what comes of it. Learn it on a bench before it runs a hall.",
		"goals": [
			["station", "Build an electrical workstation", "placed:electrical_workstation", 1],
			["glow", "Light a lamp on its board from a hand generator or cell", "live", 1],
			["dc", "Take 300 W from motors on a 120 V line", "live", 300]]},
	{"name": "Alternating current", "unlocks": ["slip_rings", "cage_rotor", "three_phase_stator", "transformer_coil", "crimping_tool", "three_core_cable", "feeder_cable", "alternator", "three_phase_alternator", "induction_motor", "three_phase_motor", "great_motor",
		"inductor", "capacitor", "mains_indicator", "bench_transformer", "factory_lamp", "ventilation_fan", "frequency_meter", "power_factor_meter", "waveform_analyzer", "power_factor_bank", "isolator", "motor_breaker", "porcelain"],
		"why": "Turn the current round a hundred times a second, and a motor needs no brushes any more.",
		"goals": [
			["hertz", "Keep an alternator between 47 and 53 Hz with 300 W on it", "live", 300],
			["induction", "Take 500 W from induction motors", "live", 500],
			["three", "Run a three-phase motor on all three wires", "live", 1]]},
	{"name": "Distribution", "unlocks": ["insulating_oil", "overhead_line", "armoured_cable", "distribution_pole", "transmission_tower", "cable_marker", "busbar", "grounding_rod", "control_transformer", "lighting_transformer", "step_up_transformer", "step_down_transformer", "pole_transformer",
		"main_breaker", "street_lamp", "arc_floodlight"],
		"why": "Eight times the volts, an eighth of the amperes, a sixty-fourth of the loss.",
		"goals": [
			["transform", "Send 300 W through a transformer", "live", 300],
			["far", "Bring 1000 W out of a 3300 V line", "live", 1000],
			["reset", "Set a breaker or fuse again that has opened", "breaker_reset", 1]]},
	{"name": "Electromechanical control", "unlocks": ["solenoid", "buzzer", "selector_switch", "push_button_no", "push_button_nc", "relay", "industrial_relay", "mains_relay", "latching_relay", "time_relay", "small_contactor", "contactor", "control_contactor", "overload_relay", "emergency_stop",
		"control_cabinet", "push_button_station", "selector_station", "float_switch", "pressure_switch", "temperature_switch", "speed_switch", "limit_switch", "solenoid_valve", "steam_solenoid_valve", "signal_lamp", "alarm_bell", "electric_pump"],
		"why": "A small current moves a contact, the contact moves a big one. Now a machine can start another.",
		"goals": [
			["cabinet", "Wire four components in a control cabinet", "live", 4],
			["switched", "Let relays and contactors switch 10 times", "relay_switched", 10],
			["pump", "Let a float switch start and stop an electric pump by itself", "auto_pump", 2]]},
	{"name": "Electrified industry", "unlocks": ["motor_kit", "heavy_motor_kit", "electric_crusher", "electric_grinder", "electric_rolling_mill", "electric_lathe", "electric_milling_machine", "electric_drill_press", "electric_press", "electric_saw", "electric_wire_mill", "electric_coil_winder",
		"electric_assembler", "electric_concrete_mixer", "electric_pipe_former", "electric_fastener_machine", "electric_drill", "electric_ore_washer", "electric_conveyor", "electric_inserter", "electric_industrial_pump", "high_capacity_pump", "cooling_tower",
		"resistance_furnace", "electric_arc_furnace"],
		"why": "No line shaft, no steam pipe: each machine gets a cable and stands where the work wants it.",
		"goals": [
			["runs", "Let machines with their own motor work 60 runs", "worked:electric", 60],
			["assembler", "Let an electric assembler make 10 parts", "worked:electric_assembler", 10],
			["furnace", "Make 20 runs in an electric furnace", "worked:electric_furnace", 20]]},
	{"name": "Stored energy", "unlocks": ["battery_bank", "battery_rack", "battery_charger", "rotary_converter", "transfer_switch", "load_shedder"],
		"why": "A boiler needs minutes, a lamp cannot wait. Something has to stand between them.",
		"goals": [
			["stored", "Keep 1000 kJ in batteries", "live", 1000],
			["backup", "Let a transfer switch go over to its second source", "transferred", 1],
			["shed", "Let a load shedder drop its line and take it back", "shed", 2]]},
	{"name": "Power for a country", "unlocks": ["hydro_turbine", "turbo_alternator", "rail", "rail_curve", "rail_switch", "rail_buffer", "rail_station", "rail_signal", "catenary_mast", "rail_switch_left", "rail_feeder", "traction_substation", "contact_wire", "railway_cable", "railway_insulator", "wheelset", "coupler", "traction_motor", "current_collector", "drum_controller", "ore_wagon", "electric_locomotive"],
		"why": "One station, one line, and trains that bring what it feeds.",
		"goals": [
			["hydro", "Take 1000 W from river turbines", "live", 1000],
			["central", "Deliver 6000 W at once", "live", 6000],
			["haul", "Let an electric train deliver 100 pieces", "hauled", 100]]},
]
