class_name EraFive
extends RefCounted
## Machines of Era V, advanced materials and programmable circuits, and its seven phases. BuildingDB, ItemDB and
## RecipeDB merge them into their own lists. The circuits themselves are drawings of the player (Sheet) or come out
## of the BlueprintBook; how the devices here behave is in ElGadgets.
##
##   gadget   a device that lives on the 10 V of a housing: posts "+", "-", then signals;  gives: those it drives
##   rack     so many boards stand in it, see ElHouse
##   feeds    hands what lies in it to the machine beside it, without an arm

const LINE: int = EraThree.LINE
const PAIR: Array = ["L", "N"]
const PHASES: Array = ["U", "V", "W"]
const RACK: int = 4

const MACHINES: Dictionary = {
	# ---- materials
	"polymer_processor": {"name": "Polymer processor", "group": "Processing", "ports": [], "fire": true, "scale": 0.5, "burns": [], "covers": [Vector2i(-1, 0)], "water": [1, 3], "litres": 60.0, "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 3000.0, "into": "fuel", "store": 6000.0},
		"role": "A closed vessel and a heated screw. Makes polymer out of tar and coal, and gives it the kind that is asked for: soft, stiff, insulating or heat-proof."},
	"resin_reactor": {"name": "Resin reactor", "group": "Processing", "ports": [], "fire": true, "scale": 0.5, "burns": [], "water": [1, 3], "litres": 60.0, "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 2100.0, "into": "fuel", "store": 4000.0},
		"role": "A closed kettle with a stirrer. Resin for boards, for coats and for what goes around a chip."},
	"curing_chamber": {"name": "Curing chamber", "group": "Processing", "ports": [], "fire": true, "scale": 0.5, "burns": [], "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 2100.0, "into": "fuel", "store": 4000.0},
		"role": "Even warmth for hours. Resin and polymer come out of it hard and in shape."},
	"fibre_loom": {"name": "Fibre loom", "group": "Processing", "ports": [], "inertia": 3.0, "friction": 0.8, "source": LINE, "el": {"type": "motor", "posts": PAIR, "v": 230.0, "w": 400.0, "rpm": 150.0, "eff": 0.85},
		"role": "Draws threads out of clear glass and weaves them into cloth."},
	"foil_mill": {"name": "Foil mill", "group": "Processing", "ports": [], "base": 1, "inertia": 6.0, "friction": 1.2, "source": LINE, "covers": [Vector2i(1, 0)], "el": {"type": "motor3", "posts": PHASES, "v": 400.0, "w": 1500.0, "rpm": 180.0, "eff": 0.88},
		"role": "Six ground rolls behind each other. Copper foil and film of one even thickness, half as much again as a rolling mill makes of a strip."},
	"composite_press": {"name": "Composite press", "group": "Processing", "ports": [], "base": 1, "fire": true, "scale": 0.5, "burns": [], "covers": [Vector2i(1, 0)], "el": {"type": "draw", "posts": PAIR, "v": 400.0, "w": 3500.0, "into": "fuel", "store": 7000.0},
		"role": "Hot plates that press cloth, resin and copper into one board. Each kind of board stands something the others do not."},
	"solder_station": {"name": "Solder works", "group": "Processing", "ports": [], "fire": true, "scale": 0.5, "burns": [], "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 1500.0, "into": "fuel", "store": 3000.0},
		"role": "Cleans tin, alloys it and makes wire and paste of it, without lead."},
	# ---- boards by the order
	"industrial_electronics_assembler": {"name": "Industrial electronics assembler", "group": "Processing", "ports": [], "base": 1, "inertia": 4.0, "friction": 1.0, "source": LINE, "covers": [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "orders": true, "el": {"type": "motor3", "posts": PHASES, "v": 400.0, "w": 2400.0, "rpm": 180.0, "eff": 0.88},
		"role": "Prints, drills, places, solders and tests in one housing. Give it orders: which board, which revision, how many. It takes the parts from belts, arms and component feeders beside it and stops when an order is done."},
	"component_feeder": {"name": "Component feeder", "group": "Logistics", "ports": [], "feeds": true,
		"role": "120 drawers. Hands components to the machine beside it by itself, whatever it lacks. Fill it by hand, belt or arm."},
	# ---- design
	"design_desk": {"name": "Design desk", "group": "Electronics", "ports": [], "covers": [Vector2i(1, 0)], "el": {"type": "draw", "posts": PAIR, "v": 230.0, "w": 60.0, "into": "heat", "store": 30.0},
		"role": "Draw circuits, test them, keep them as modules and lay out boards. Paper costs nothing: components are only needed for what is built."},
	# ---- devices around a board
	"control_rack": {"name": "Control rack", "group": "Electronics", "ports": [], "bench": true, "rack": RACK, "el": {"type": "housing", "posts": ["L", "N", "+", "-"] + EraFour.SIGNALS + EraFour.RELAYS, "v": 24.0, "from": 60.0, "w": 120.0, "relays": 4, "links": 24},
		"role": "Four boards on one backplane. Line 1 to 12 joins the same screw of every board; any screw can be led to another line or to none. The relay modules of all boards share K1 to K4 in order."},
	"machine_interface": {"name": "Machine interface", "group": "Electronics", "ports": [], "gadget": "interface", "el": {"type": "gadget", "posts": ["+", "-", "ENABLE", "STOP", "RUN", "FAULT", "INPUT", "SPACE", "DONE"], "gives": [4, 5, 6, 7, 8], "v": 10.0, "w": 0.3, "ohm": 330.0, "links": 12},
		"role": "Stands against a machine or belt. ENABLE and STOP decide whether it may work; RUN, FAULT, INPUT, SPACE and DONE tell how it does. A key on it: automatic, by hand or off."},
	"item_reader": {"name": "Item reader", "group": "Electronics", "ports": [], "gadget": "reader", "el": {"type": "gadget", "posts": ["+", "-", "VALID", "CLASS0", "CLASS1", "MOVE", "SPACE"], "gives": [2, 3, 4, 5, 6], "v": 10.0, "w": 0.3, "ohm": 330.0, "links": 10},
		"role": "Looks at the piece on a belt or in a route gate behind it. Choose three things: CLASS tells as a number which of them it is, 0 for anything else. MOVE is high while the belt runs, SPACE while there is room ahead."},
	"route_gate": {"name": "Route gate", "group": "Logistics", "ports": [], "gadget": "gate", "el": {"type": "gadget", "posts": ["+", "-", "ROUTE0", "ROUTE1", "READY1", "READY2", "READY3"], "gives": [4, 5, 6], "v": 10.0, "w": 1.0, "ohm": 100.0, "links": 10},
		"role": "Holds one piece until it is told where to: ROUTE 1 left, 2 ahead, 3 right, 0 stay. READY 1 to 3 tell which way has room. [T] shows programs to begin with."},
	"operator_panel": {"name": "Operator panel", "group": "Electronics", "ports": [], "gadget": "panel", "el": {"type": "gadget", "posts": ["+", "-", "KEY1", "KEY2", "KEY3", "KEY4", "LAMP1", "LAMP2", "LAMP3", "LAMP4"], "gives": [2, 3, 4, 5], "v": 10.0, "w": 0.5, "ohm": 200.0, "links": 12},
		"role": "Four keys and four lamps for a board. Each key either stays or springs back."},
	"signal_tower": {"name": "Signal tower", "group": "Electronics", "ports": [], "gadget": "tower", "el": {"type": "gadget", "posts": ["+", "-", "GREEN", "YELLOW", "RED", "HORN"], "gives": [], "v": 10.0, "w": 0.3, "ohm": 330.0, "links": 8},
		"role": "Three lamps on a pole and a horn, each lit by a signal. To be seen across a hall."},
	"signal_terminal": {"name": "Signal terminal", "group": "Electronics", "ports": [], "gadget": "terminal", "el": {"type": "gadget", "posts": ["+", "-", "1", "2", "3", "4", "5", "6", "7", "8"], "gives": [], "v": 10.0, "w": 0.02, "ohm": 5000.0, "links": 24},
		"role": "Eight screws that join what is led to them. Splits a bus cable into its lines and brings lines together. For signals, not for power."},
	"governor_drive": {"name": "Governor drive", "group": "Electronics", "ports": [], "gadget": "governor", "el": {"type": "gadget", "posts": ["+", "-", "SPEED", "STEAM"], "gives": [3], "v": 10.0, "w": 2.0, "ohm": 50.0, "links": 6},
		"role": "Stands against a steam engine or turbine and sets its governor. SPEED takes 1 to 9 V: none to all of the speed the engine is made for. STEAM is high while the engine has some to work with. Without a clear signal it closes the steam."},
}

## Parts of their models that light up, turn or go down; see MachineMotion.PARTS and PlantViews.
const LIGHTS: Dictionary = {
	"operator_panel": {"Lamp0": Vector3.ZERO, "Lamp1": Vector3.ZERO, "Lamp2": Vector3.ZERO, "Lamp3": Vector3.ZERO, "Key0": Vector3.ZERO, "Key1": Vector3.ZERO, "Key2": Vector3.ZERO, "Key3": Vector3.ZERO},
	"signal_tower": {"Lamp0": Vector3.ZERO, "Lamp1": Vector3.ZERO, "Lamp2": Vector3.ZERO},
	"signal_terminal": {},
	"route_gate": {"Glow": Vector3.ZERO, "Vane": Vector3(-0.14, 0.45, 0.0)},
}

## Kinds of board. size: how many of Pcb.SIZES;  layers of copper;  cool: how much more heat its parts stand
const STUFFS: Dictionary = {
	"paper": {"name": "Resin paper", "blank": "clad_paper_board", "size": 3, "layers": 1, "cool": 0.8, "coat": "solder_mask", "desc": "Cheap. One layer of copper, up to 64 by 44 steps, and its parts must stay cooler."},
	"": {"name": "Fibreglass", "blank": "copper_clad_board", "size": 6, "layers": 2, "cool": 1.0, "coat": "solder_mask", "desc": "Two layers, up to 150 by 110 steps."},
	"strong": {"name": "Reinforced", "blank": "clad_reinforced_board", "size": 7, "layers": 2, "cool": 1.1, "coat": "protective_coating", "desc": "Two layers and the largest boards there are, 200 by 140 steps, with up to 160 parts."},
	"heat": {"name": "Heat-proof", "blank": "clad_heat_board", "size": 6, "layers": 2, "cool": 1.6, "coat": "protective_coating", "desc": "Its parts stand 1.6 times the heat."},
	"metal": {"name": "Metal core", "blank": "clad_metal_board", "size": 5, "layers": 1, "cool": 3.0, "coat": "protective_coating", "desc": "Copper plate inside: its parts stand three times the heat, but there is only one layer to lay tracks on."},
}

## The phase that brings the blueprints of a stage of the book.
const STAGE_OF: Dictionary = {0: 37, 2: 38, 4: 40, 5: 41, 6: 42, 7: 43, 8: 44}

const STAGES: Array[Dictionary] = [
	{"name": "Materials engineering", "unlocks": ["polymer_processor", "resin_reactor", "curing_chamber", "fibre_loom", "foil_mill", "composite_press", "solder_station",
		"polymer_precursor", "polymer_pellets", "flexible_polymer", "rigid_polymer", "insulation_polymer", "heat_polymer", "polymer_sheet", "polymer_casing", "refined_rubber", "electrical_rubber", "reinforced_insulation", "cable_jacket", "heat_cable_jacket",
		"insulating_sleeve", "sealing_gasket", "resin_precursor", "industrial_resin", "cured_resin", "encapsulation_resin", "substrate_resin", "protective_coating", "cleaning_fluid", "glass_cloth", "paper_board", "reinforced_substrate", "heat_substrate", "metal_substrate",
		"clad_paper_board", "clad_reinforced_board", "clad_heat_board", "clad_metal_board", "fine_copper_foil", "refined_tin", "solder_alloy", "ceramic_powder", "dense_ceramic", "insulating_film", "thermal_pad", "heat_sink_blank", "heat_sink"],
		"why": "A circuit is only as good as what holds it, insulates it and carries its heat away.",
		"goals": [
			["pellets", "Make 12 polymer pellets", "made:polymer_pellets", 12],
			["cloth", "Weave 6 glass cloth", "made:glass_cloth", 6],
			["foil", "Roll 12 fine copper foil", "made:fine_copper_foil", 12],
			["solder", "Alloy 6 solder without lead", "made:solder_alloy", 6],
			["boards", "Press 4 clad boards of a new kind", "new_blanks", 4]]},
	{"name": "Logic from one gate", "unlocks": ["design_desk", "schottky_diode", "surge_diode", "board_fuse", "cooled_transistor", "cooled_mosfet", "cooled_regulator"],
		"why": "One gate is enough. Everything that can be decided from yes and no can be built of NAND.",
		"goals": [
			["desk", "Build a design desk", "placed:design_desk", 1],
			["nand", "Prove a NAND made of transistors", "verified:BP-001", 1],
			["not", "Prove a NOT", "verified:BP-002", 1],
			["and", "Prove an AND", "verified:BP-003", 1],
			["or", "Prove an OR", "verified:BP-004", 1],
			["xor", "Prove an XOR", "verified:BP-005", 1]]},
	{"name": "Circuit design", "unlocks": ["connector_pins", "edge_connector", "sealed_casing"],
		"why": "Draw it once, prove it once, use it a hundred times.",
		"goals": [
			["draft", "Begin a drawing of your own", "design:sheet", 1],
			["close", "Close 3 revisions that passed their tests", "verified", 3],
			["module", "Use a proved drawing as a module in another and prove that one too", "verified_modules", 1],
			["half", "Prove a half adder", "verified:BP-006", 1]]},
	{"name": "Board engineering", "unlocks": ["component_feeder", "industrial_electronics_assembler", "electronics_enclosure", "bus_cable", "signal_terminal"],
		"why": "From a drawing to a shelf full of boards that are all alike.",
		"goals": [
			["made", "Make a board from one of your revisions", "made_drawn", 1],
			["order", "Let the industrial electronics assembler finish an order of 5 boards or more", "orders_done", 1],
			["ten", "Make 10 boards from drawings", "made_drawn", 10],
			["board_works", "Let a board from a drawing work in a housing", "live", 1]]},
	{"name": "Logic systems", "unlocks": ["operator_panel", "panel_key", "coloured_lens", "signal_tower"],
		"why": "A circuit that remembers can count, wait and take turns.",
		"goals": [
			["compare", "Prove a comparator of four bits", "verified:BP-008", 1],
			["latch", "Prove a latch", "verified:BP-011", 1],
			["register", "Prove a register", "verified:BP-013", 1],
			["counter", "Prove a counter", "verified:BP-014", 1],
			["divider", "Prove a clock divider", "verified:BP-015", 1],
			["clean", "Prove an input conditioner", "verified:BP-016", 1]]},
	{"name": "Industrial control", "unlocks": ["machine_interface", "item_reader", "control_rack", "backplane"],
		"why": "Now it leaves the desk and gets a pump, a boiler and a belt to look after.",
		"goals": [
			["driver", "Prove a relay driver", "verified:BP-020", 1],
			["water", "Let a board of gates or amplifiers start and stop a pump by the level of a tank", "board_water", 2],
			["machine", "Let a board start and stop a machine through its interface 4 times", "interface_switched", 4],
			["board_motor", "Let a board drive a motor through a motor drive", "live", 1],
			["two_boards", "Let two boards work at once in one plant", "live", 2]]},
	{"name": "Industrial intelligence", "unlocks": ["route_gate"],
		"why": "Boards that build boards. The works look after themselves, and you look after the works.",
		"goals": [
			["auto", "Make 20 boards in the industrial electronics assembler", "order_boards", 20],
			["batch", "Let a board stop a machine after a batch", "batches", 1],
			["sort", "Send 30 pieces through route gates told by a board", "gate_moves", 30],
			["five_boards", "Keep 5 boards from drawings at work at once", "live", 5]]},
	{"name": "Arithmetic and order", "unlocks": ["governor_drive"],
		"why": "A works that can reckon, wait and take turns needs nobody to stand beside it.",
		"goals": [
			["subtract", "Prove a subtractor", "verified:BP-032", 1],
			["alu", "Prove an arithmetic unit", "verified:BP-031", 1],
			["timer", "Prove a timer", "verified:BP-041", 1],
			["steps", "Prove a sequence control", "verified:BP-043", 1],
			["turns", "Prove who may go first", "verified:BP-046", 1]]},
	{"name": "Works under control", "unlocks": [],
		"why": "Water, steam, current, stock and trains: each looked after by a board of its own.",
		"goals": [
			["tanks", "Prove a control for several tanks", "verified:BP-051", 1],
			["governed", "Let a board hold the speed of a steam engine for a minute", "governed", 60],
			["arm", "Let a board hold and release an arm 4 times", "arm_switched", 4],
			["shed", "Prove a control that sheds loads", "verified:BP-060", 1],
			["request", "Prove a material request", "verified:BP-064", 1],
			["hub", "Prove a monitoring hub", "verified:BP-070", 1]]},
]


static func with_machines(older: Dictionary) -> Dictionary:
	var out: Dictionary = older.duplicate()
	for kind: String in MACHINES:
		out[kind] = (MACHINES[kind] as Dictionary).duplicate()
		if out[kind].has("el"):
			out[kind]["wire"] = true
		if out[kind].has("gadget") or out[kind]["group"] == "Electronics":
			out[kind]["span"] = 24 # a bus cable goes so far; the others end sooner by themselves
	return out


static func el_of(kind: String) -> Dictionary:
	return (MACHINES.get(kind, {}) as Dictionary).get("el", {})


static func owns(id: String) -> bool:
	return MACHINES.has(id) or EraFiveItems.ITEMS.has(id) or EraFiveItems.PARTS.has(id)


## Which way of a cable with so many cores fits a device: [[name, [posts]]].
static func ways_of(posts: Array, cores: int) -> Array:
	var out: Array = [["+ and -", [0, 1]]] if cores == 2 else []
	if cores == 5:
		return bus_ways(posts, 2, posts.size(), 1)
	for i in range(2, posts.size()):
		out.append(["+, - and %s" % posts[i], [0, 1, i]] if cores == 3 else ["%s and -" % posts[i], [i, 1]])
	return out


## Four signals next to each other and minus.
static func bus_ways(posts: Array, from: int, to: int, minus: int) -> Array:
	var out: Array = []
	for i in range(from, to - 3):
		out.append(["%s to %s and -" % [posts[i], posts[i + 3]], [i, i + 1, i + 2, i + 3, minus]])
	return out
