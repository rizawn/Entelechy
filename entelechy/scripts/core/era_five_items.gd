class_name EraFiveItems
extends RefCounted
## Items of Era V that are not machines, and the components it adds to ElParts. All chemistry is play: closed
## machines, made-up steps, no amounts, temperatures or substances anyone could work with.

const ITEMS: Dictionary = {
	# ---- polymers and rubber
	"polymer_precursor": {"name": "Polymer feedstock", "group": "material", "desc": "What the polymer processor makes of tar and charcoal before it becomes anything useful."},
	"polymer_pellets": {"name": "Polymer pellets", "group": "material", "desc": "Small beads that melt and set again. The start of every polymer part."},
	"flexible_polymer": {"name": "Flexible polymer", "group": "material", "desc": "Bends a thousand times without a crack. For cable jackets."},
	"rigid_polymer": {"name": "Rigid polymer", "group": "material", "desc": "Stiff and tough. For casings and connectors."},
	"insulation_polymer": {"name": "Insulating polymer", "group": "material", "desc": "Keeps current in, even as a thin film."},
	"heat_polymer": {"name": "Heat-proof polymer", "group": "material", "desc": "Stays hard beside a hot transistor."},
	"polymer_sheet": {"name": "Polymer sheet", "group": "material", "desc": "Flat stock, clear or coloured."},
	"polymer_casing": {"name": "Polymer casing", "group": "part", "desc": "A moulded box that needs no paint and no earth wire."},
	"refined_rubber": {"name": "Refined rubber", "group": "material", "desc": "Cleaned and even. Lasts longer than what comes straight from the tree."},
	"electrical_rubber": {"name": "Electrical rubber", "group": "material", "desc": "Rubber with insulating polymer in it."},
	"reinforced_insulation": {"name": "Reinforced insulation", "group": "material", "desc": "Electrical rubber on glass cloth. For what gets hot and is pulled at."},
	"cable_jacket": {"name": "Cable jacket", "group": "part", "desc": "A soft hose of polymer that signal cable is drawn into."},
	"heat_cable_jacket": {"name": "Heat-proof cable jacket", "group": "part", "desc": "For cable that leads past ovens and into machines."},
	"insulating_sleeve": {"name": "Insulating sleeve", "group": "part", "desc": "Slips over a soldered joint, so that it touches nothing."},
	"sealing_gasket": {"name": "Sealing gasket", "group": "part", "desc": "Keeps damp and dust out of a casing."},
	# ---- resin
	"resin_precursor": {"name": "Resin feedstock", "group": "material", "desc": "Runny and sticky. The resin reactor makes the rest of it."},
	"industrial_resin": {"name": "Industrial resin", "group": "material", "desc": "Sets hard once and never melts again."},
	"cured_resin": {"name": "Cured resin", "group": "material", "desc": "Hard blocks that can be sawn and drilled."},
	"encapsulation_resin": {"name": "Encapsulating resin", "group": "material", "desc": "Dense and black. Goes around chips in place of moulding resin, and more of it at once."},
	"substrate_resin": {"name": "Board resin", "group": "material", "desc": "Soaks into cloth and holds copper."},
	"protective_coating": {"name": "Protective coating", "group": "material", "desc": "A clear skin over a finished board. Boards for heavy work get it instead of the green coat."},
	"cleaning_fluid": {"name": "Cleaning fluid", "group": "material", "desc": "Takes flux and finger marks off a board before it is coated."},
	# ---- fibre, ceramic, boards
	"glass_cloth": {"name": "Glass cloth", "group": "material", "desc": "Threads of glass, woven close."},
	"ceramic_powder": {"name": "Ceramic powder", "group": "material", "desc": "Clay and quartz, ground together. Fills polymer and resin, or is fired."},
	"dense_ceramic": {"name": "Dense ceramic", "group": "material", "desc": "Insulates like glass and leads heat nearly as well as metal."},
	"paper_board": {"name": "Resin paper board", "group": "part", "desc": "Paper soaked in resin: a cheap board for small circuits."},
	"reinforced_substrate": {"name": "Reinforced board", "group": "part", "desc": "Three layers of glass cloth. Large boards do not sag on it."},
	"heat_substrate": {"name": "Heat-proof board", "group": "part", "desc": "Glass, ceramic and heat-proof polymer."},
	"metal_substrate": {"name": "Metal core board", "group": "part", "desc": "A copper plate under a thin film. Leads the heat of its parts away."},
	"clad_paper_board": {"name": "Copper-clad paper board", "group": "part", "desc": "One layer of copper on resin paper, for small and cool circuits."},
	"clad_reinforced_board": {"name": "Copper-clad reinforced board", "group": "part", "desc": "Two layers of copper, for the largest boards."},
	"clad_heat_board": {"name": "Copper-clad heat-proof board", "group": "part", "desc": "Two layers of copper. Its parts may get hotter."},
	"clad_metal_board": {"name": "Copper-clad metal core board", "group": "part", "desc": "One layer of copper above a plate that cools it."},
	# ---- metal
	"fine_copper_foil": {"name": "Fine copper foil", "group": "material", "desc": "Even to a hundredth of a millimetre, so that thin tracks come out whole."},
	"refined_tin": {"name": "Refined tin", "group": "material", "desc": "Tin that flows like water when it melts."},
	"solder_alloy": {"name": "Solder alloy", "group": "material", "desc": "Tin with a little copper in it. Holds better than tin and lead."},
	"insulating_film": {"name": "Insulating film", "group": "material", "desc": "Thinner than paper and good for 1000 V."},
	"thermal_pad": {"name": "Thermal pad", "group": "part", "desc": "Fills the gap between a hot part and its heat sink."},
	"heat_sink_blank": {"name": "Heat sink blank", "group": "part", "desc": "A pressed block of copper that wants its fins cut."},
	"heat_sink": {"name": "Heat sink", "group": "part", "desc": "Fins that give heat to the air."},
	# ---- connectors, cases, controls
	"connector_pins": {"name": "Connector pins", "group": "part", "desc": "Tinned springs that a board is pushed into."},
	"edge_connector": {"name": "Edge connector", "group": "part", "desc": "Holds a board by its edge and joins its screws to what is behind."},
	"backplane": {"name": "Backplane", "group": "part", "desc": "A board of nothing but lines and four edge connectors."},
	"sealed_casing": {"name": "Sealed casing", "group": "part", "desc": "A polymer casing with a gasket: damp stays outside."},
	"electronics_enclosure": {"name": "Electronics enclosure", "group": "part", "desc": "Sealed, with a heat sink through its wall."},
	"panel_key": {"name": "Panel key", "group": "part", "desc": "A key with a clean click, for operator panels."},
	"coloured_lens": {"name": "Coloured lens", "group": "part", "desc": "Green, yellow and red."},
	"bus_cable": {"name": "Bus cable", "group": "part", "desc": "Four signals and minus in one jacket. 60 V, 1 A, 24 m from one device to the next."},
}

const BLANKS: PackedStringArray = ["clad_paper_board", "clad_reinforced_board", "clad_heat_board", "clad_metal_board"]

## Components, in the words of ElParts.
const PARTS: Dictionary = {
	"cooled_transistor": {"name": "Cooled power transistor", "as": "npn", "pins": ["B", "C", "E"], "is": 1e-12, "gain": 60.0, "ohm": 0.03, "a": 15.0, "w": 100.0, "v": 80.0, "sign": "npn", "desc": "A power transistor on a heat sink: 15 A and 100 W."},
	"cooled_mosfet": {"name": "Cooled power MOSFET", "as": "nmos", "pins": ["G", "D", "S"], "volt": 2.5, "beta": 20.0, "farad": 3e-9, "a": 40.0, "w": 150.0, "v": 100.0, "sign": "nmos", "desc": "A power MOSFET on a heat sink: 40 A and 150 W."},
	"cooled_regulator": {"name": "Cooled voltage regulator", "as": "reg", "pins": ["IN", "GND", "OUT"], "sets": [5.0, 9.0, 12.0], "unit": "volt", "a": 3.0, "w": 45.0, "v": 35.0, "sign": "regulator", "desc": "5, 9 or 12 V and up to 3 A, on a heat sink that takes 45 W."},
	"schottky_diode": {"name": "Low-drop diode", "as": "d", "pins": ["A", "K"], "is": 1e-6, "n": 1.05, "ohm": 0.03, "a": 3.0, "v": 40.0, "polar": true, "sign": "diode", "desc": "Keeps only a third of a volt for itself. 3 A, and 40 V backwards."},
	"surge_diode": {"name": "Surge diode", "as": "d", "pins": ["A", "K"], "sets": [15.0, 24.0], "unit": "volt", "is": 1e-9, "n": 1.8, "ohm": 0.2, "w": 10.0, "polar": true, "sign": "zener", "desc": "Backwards it opens at 15 or 24 V and swallows what a coil throws back: 10 W."},
	"board_fuse": {"name": "Board fuse", "as": "r", "pins": ["1", "2"], "ohm": 0.1, "w": 0.1, "sign": "resistor", "desc": "A thin wire of a tenth of an ohm. Burns through a little above 1 A, before anything dearer does."},
}


static func all() -> Dictionary:
	var out: Dictionary = ITEMS.duplicate()
	for id: String in PARTS:
		out[id] = {"name": PARTS[id]["name"], "group": "component", "desc": PARTS[id]["desc"]}
	return out
