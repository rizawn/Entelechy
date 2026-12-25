class_name EraFourItems
extends RefCounted
## Items of Era IV that are not machines. Components that stand on a breadboard are described in ElParts and
## ElChips and only listed here.

const ITEMS: Dictionary = {
	# ---- silicon
	"washed_quartz": {"name": "Washed quartz", "group": "material", "desc": "Silica sand without its dirt. A clear grain of it can also keep time."},
	"quartz_powder": {"name": "Quartz powder", "group": "material", "desc": "Ground as fine as flour, so that it reacts. The start of silicon and of clear glass."},
	"quartz_crucible": {"name": "Quartz crucible", "group": "part", "desc": "Holds molten silicon without soiling it. Good for one crystal."},
	"industrial_silicon": {"name": "Industrial silicon", "group": "material", "desc": "Grey lumps, 98 parts in a hundred silicon. Far too dirty to switch anything."},
	"refined_silicon": {"name": "Refined silicon", "group": "material", "desc": "Melted once more with limestone, which takes the dirt along."},
	"electronic_silicon": {"name": "Electronic silicon", "group": "material", "desc": "Less than one foreign atom in a million."},
	"silicon_crystal": {"name": "Silicon crystal", "group": "material", "desc": "One single crystal as thick as an arm."},
	"raw_wafer": {"name": "Raw wafer", "group": "material", "desc": "A slice of the crystal, still rough from the saw."},
	"polished_wafer": {"name": "Polished wafer", "group": "material", "desc": "Smooth to less than a hair's breadth."},
	"donor_material": {"name": "Donor material", "group": "material", "desc": "Gives silicon spare electrons: N-type."},
	"acceptor_material": {"name": "Acceptor material", "group": "material", "desc": "Takes electrons out of silicon and leaves holes: P-type."},
	"junction_wafer": {"name": "Junction wafer", "group": "material", "desc": "P-type on N-type, the whole slice. Every piece of it is a diode."},
	"transistor_wafer": {"name": "Transistor wafer", "group": "material", "desc": "Three layers, two junctions: hundreds of transistors side by side."},
	"oxidised_wafer": {"name": "Oxidised wafer", "group": "material", "desc": "A polished wafer under a skin of glass."},
	"patterned_logic_wafer": {"name": "Patterned wafer, logic", "group": "material", "desc": "The glass is open where gates are to be."},
	"patterned_memory_wafer": {"name": "Patterned wafer, memory", "group": "material", "desc": "The glass is open in rows and columns, one place for each bit."},
	"patterned_processor_wafer": {"name": "Patterned wafer, processor", "group": "material", "desc": "The finest pattern of all: registers, arithmetic and control on one die."},
	"logic_wafer": {"name": "Logic wafer", "group": "material", "desc": "Gates that are not yet told apart from each other. The wiring on top makes the chip."},
	"memory_wafer": {"name": "Memory wafer", "group": "material", "desc": "Thousands of cells that each remember one bit."},
	"processor_wafer": {"name": "Processor wafer", "group": "material", "desc": "A few dozen processors on one slice."},
	"junction_die": {"name": "Junction die", "group": "part", "desc": "One diode without its legs."},
	"transistor_die": {"name": "Transistor die", "group": "part", "desc": "One transistor without its legs."},
	"logic_die": {"name": "Logic die", "group": "part", "desc": "32 gates on a square as wide as a match."},
	"memory_die": {"name": "Memory die", "group": "part", "desc": "4096 bits on a piece of silicon as big as a grain of rice."},
	"processor_die": {"name": "Processor die", "group": "part", "desc": "A whole E8 processor."},
	"mounted_logic_die": {"name": "Mounted logic die", "group": "part", "desc": "Sewn to its frame. It wants a package around it."},
	"mounted_memory_die": {"name": "Mounted memory die", "group": "part", "desc": "Sewn to its frame. It wants a package around it."},
	"mounted_processor_die": {"name": "Mounted processor die", "group": "part", "desc": "Sewn to its frame. It wants a ceramic package: it gets warm."},
	# ---- what goes around a die
	"electronic_glass": {"name": "Clear glass", "group": "material", "desc": "Quartz glass for housings, masks and screens. Nothing in it conducts."},
	"moulding_resin": {"name": "Moulding resin", "group": "material", "desc": "Black, hard and dense once it has set."},
	"bonding_wire": {"name": "Bonding wire", "group": "part", "desc": "Thinner than a hair. Leads from a die to its legs."},
	"lead_frame": {"name": "Lead frame", "group": "part", "desc": "Legs of thin copper, still joined, that a die is set on."},
	"component_lead": {"name": "Component leads", "group": "part", "desc": "Tinned wire legs that solder takes to at once."},
	"heat_plate": {"name": "Cooling plate", "group": "part", "desc": "Copper that carries the heat of a transistor away."},
	"ic_package": {"name": "Chip package", "group": "part", "desc": "Two halves of resin and a row of legs on each side."},
	"ceramic_package": {"name": "Ceramic chip package", "group": "part", "desc": "Porcelain with a metal lid, for dies that get warm."},
	"ic_socket": {"name": "Chip socket", "group": "part", "desc": "Springs that hold the legs of a chip, so that it can be changed."},
	# ---- passive materials
	"ferrite_core": {"name": "Ferrite core", "group": "part", "desc": "Fired iron powder: leads magnetism, but no current."},
	"resistor_paste": {"name": "Resistor paste", "group": "material", "desc": "Coal dust in varnish. How much coal decides how many ohms."},
	"ceramic_substrate": {"name": "Ceramic plate", "group": "part", "desc": "Thin white tiles that small circuits are built on."},
	"tin_foil": {"name": "Tin foil", "group": "material", "desc": "Rolled so thin that it winds up into a capacitor."},
	# ---- boards
	"glass_fibre": {"name": "Glass fibre", "group": "material", "desc": "Threads of glass, woven to a cloth."},
	"fibreglass_board": {"name": "Fibreglass board", "group": "part", "desc": "Glass cloth in resin: stiff, and it does not burn."},
	"copper_foil": {"name": "Copper foil", "group": "material", "desc": "A tenth of a millimetre."},
	"copper_clad_board": {"name": "Copper-clad board", "group": "part", "desc": "Copper all over. What is not to be a track is taken away later."},
	"etch_resist": {"name": "Track ink", "group": "material", "desc": "Covers the copper that has to stay."},
	"solder_mask": {"name": "Green coat", "group": "material", "desc": "Keeps solder on the pads and damp off the tracks."},
	"solder_paste": {"name": "Solder paste", "group": "material", "desc": "Solder powder in flux, for the oven."},
	"solder_wire": {"name": "Solder wire", "group": "material", "desc": "Tin and lead with a core of flux."},
	"flux": {"name": "Flux", "group": "material", "desc": "Takes the skin off old metal, so that solder wets it."},
	"photo_lacquer": {"name": "Photo lacquer", "group": "material", "desc": "Hardens where light falls on it."},
	"circuit_mask": {"name": "Circuit mask", "group": "part", "desc": "A pattern on glass. It wears out after some wafers."},
	# ---- the laboratory
	"jumper_wire": {"name": "Jumper wire", "group": "component", "desc": "Short wires with stiff ends for a breadboard."},
	"sensor_cable": {"name": "Sensor cable", "group": "part", "desc": "Three thin cores: plus, minus and signal. 60 V, 2 A, 16 m."},
	"data_cable": {"name": "Data cable", "group": "part", "desc": "Carries bytes between controllers, computers and stations. 24 m from one to the next."},
	"tweezers": {"name": "Tweezers", "group": "tool", "desc": "For parts that fingers are too thick for."},
	"precision_cutter": {"name": "Flush cutter", "group": "tool", "desc": "Cuts fine wire and leads right at the board."},
	"precision_screwdriver": {"name": "Precision screwdriver", "group": "tool", "desc": "For instruments, housings and sensors."},
	"fine_soldering_iron": {"name": "Fine soldering iron", "group": "tool", "desc": "A tip like a needle. Solders a board by hand."},
	"desoldering_pump": {"name": "Desoldering pump", "group": "tool", "desc": "Sucks solder away: takes a finished board apart and gives its components back."},
	"hand_drill": {"name": "Hand drill", "group": "tool", "desc": "Drills the holes of a board, one after the other."},
	"inspection_lens": {"name": "Inspection lens", "group": "tool", "desc": "Look at a board or breadboard with it: it tells what is wrong with it."},
	"logic_probe": {"name": "Logic probe", "group": "tool", "desc": "Hold it to a housing or controller: it shows which posts are high, low or open."},
	"digital_multimeter": {"name": "Digital multimeter", "group": "tool", "desc": "An instrument for the electronics workbench: volts between any two holes, amperes and ohms of a part."},
	"oscilloscope": {"name": "Oscilloscope", "group": "tool", "desc": "An instrument for the electronics workbench: draws up to four voltages over time."},
	"function_generator": {"name": "Function generator", "group": "tool", "desc": "An instrument for the electronics workbench: sine, square or saw at the screw GEN, 1 to 500 Hz."},
	"lab_supply": {"name": "Laboratory supply", "group": "tool", "desc": "An instrument for the electronics workbench: 0 to 30 V at + and -, and never more current than you set."},
	"frequency_counter": {"name": "Frequency counter", "group": "tool", "desc": "An instrument for the electronics workbench: counts how often a voltage swings in a second."},
	"logic_analyzer": {"name": "Logic analyzer", "group": "tool", "desc": "An instrument for the electronics workbench: shows eight lines as high and low, one below the other."},
	"component_tester": {"name": "Component tester", "group": "tool", "desc": "An instrument for the electronics workbench: how hard every part has to work, and the truth table of a chip."},
	# ---- the computer
	"ram_chip": {"name": "Data memory chip", "group": "part", "desc": "512 bytes. Forgets them without current."},
	"rom_chip": {"name": "Program memory chip", "group": "part", "desc": "1024 bytes that stay. Written at the computer it sits in."},
	"processor_chip": {"name": "Processor E8", "group": "part", "desc": "Eight bits, 4096 addresses, three registers. It fetches an instruction, does it and fetches the next."},
	"motherboard": {"name": "Motherboard", "group": "part", "desc": "Sockets, clock and the buses that join them."},
	"computer_supply": {"name": "Computer supply", "group": "part", "desc": "Makes 5 V out of the mains."},
	"computer_case": {"name": "Computer case", "group": "part", "desc": "Bent sheet with slots for the warm air."},
	"keyboard": {"name": "Keyboard", "group": "part", "desc": "48 buttons and an encoder."},
	"screen_tube": {"name": "Picture tube", "group": "part", "desc": "A beam that writes on glass."},
}
## Instruments that are set up at an electronics workbench.
const INSTRUMENTS: PackedStringArray = ["lab_supply", "digital_multimeter", "oscilloscope", "function_generator", "frequency_counter", "component_tester", "logic_analyzer"]


static func all() -> Dictionary:
	var out: Dictionary = ITEMS.duplicate()
	for id: String in ElParts.PARTS:
		out[id] = {"name": ElParts.PARTS[id]["name"], "group": "component", "desc": ElParts.PARTS[id]["desc"]}
	for id: String in ElChips.INFO:
		out[id] = {"name": ElChips.INFO[id][0], "group": "component", "desc": ElChips.INFO[id][1]}
	for id: String in Bread.BOARDS:
		out[id] = {"name": Bread.BOARDS[id]["name"], "group": "component", "desc": Bread.BOARDS[id]["desc"]}
	return out
