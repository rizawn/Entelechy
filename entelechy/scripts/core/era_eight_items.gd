class_name EraEightItems
extends RefCounted
## Materials, parts and tools of oil under pressure, compressed air, machine tools and machines of one's own.

const ITEMS: Dictionary = {
	# ---- oil
	"hydraulic_oil": {"name": "Hydraulic oil", "group": "material", "desc": "Ten litres in a can. Does not foam, does not rust anything and hardly gives way when it is pressed. Pour it into a hydraulic unit."},
	"hydraulic_hose": {"name": "Hydraulic hose", "group": "part", "desc": "Rubber with two layers of steel wire. Hang it between two oil ports, up to 8 m."},
	"honed_tube": {"name": "Honed tube", "group": "part", "desc": "Ground inside until a seal can slide in it for years."},
	"piston_rod": {"name": "Piston rod", "group": "part", "desc": "Round, hard and shiny. Comes out clean every time."},
	"hydraulic_cylinder": {"name": "Hydraulic cylinder", "group": "part", "desc": "Oil on one side pushes it out, oil on the other side pulls it in."},
	"gear_pump": {"name": "Gear pump", "group": "part", "desc": "Two gears that carry oil round in the gaps between their teeth."},
	"valve_spool": {"name": "Valve spool", "group": "part", "desc": "A rod with grooves that opens one way and closes another when it is shifted."},
	"valve_block": {"name": "Valve block", "group": "part", "desc": "A block of steel full of holes that meet in the right places."},
	"filter_element": {"name": "Filter element", "group": "part", "desc": "Folded glass cloth. Holds back what would scratch a pump. Put a new one in when it is full."},
	"gas_bladder": {"name": "Gas bladder", "group": "part", "desc": "Rubber with gas in it. Oil squeezes it together and is pushed back later."},
	"press_frame": {"name": "Press frame", "group": "part", "desc": "Four columns and two plates. Whatever the cylinder pushes, this has to hold."},
	"press_die": {"name": "Press die", "group": "part", "desc": "Upper and lower half of a shape."},
	"clamp_arm": {"name": "Clamp arm", "group": "part", "desc": "Turns the short way of a rod into a firm grip."},
	# ---- air
	"air_hose": {"name": "Air hose", "group": "part", "desc": "Light blue and easy to bend. Hang it between two air ports, up to 8 m."},
	"compressor_head": {"name": "Compressor head", "group": "part", "desc": "Two pistons with valves of thin steel. Gets hot at work."},
	"air_cylinder": {"name": "Air cylinder", "group": "part", "desc": "Quick, light and never quite stiff, for air can be squeezed."},
	"air_jaws": {"name": "Air jaws", "group": "part", "desc": "Two fingers that close under pressure and let go without it."},
	"silencer": {"name": "Silencer", "group": "part", "desc": "Porous bronze. What was a bang becomes a hiss."},
	# ---- made by the press
	"pressed_panel": {"name": "Pressed panel", "group": "part", "desc": "Sheet with beads pressed into it: twice as stiff, not a gram heavier."},
	"pressed_shell": {"name": "Pressed shell", "group": "part", "desc": "Half a housing out of one plate, without a seam."},
	"bearing_set": {"name": "Bearing set", "group": "part", "desc": "Bearings pressed onto their shaft. They come off again only with the same force. A spindle for tools runs in two of them."},
	"coined_contact": {"name": "Coined contact", "group": "part", "desc": "Copper pressed so hard that it takes every line of the die."},
	# ---- machine tools
	"steel_stock": {"name": "Steel stock", "group": "material", "desc": "100 cm3 of clean steel, for machine tools. A job says how much of it a piece needs."},
	"bronze_stock": {"name": "Bronze stock", "group": "material", "desc": "100 cm3 of bronze. Easy to cut and it slides well on steel."},
	"polymer_stock": {"name": "Polymer stock", "group": "material", "desc": "100 cm3 of hard polymer."},
	"cutting_fluid": {"name": "Cutting fluid", "group": "material", "desc": "Milky oil and water. Cools the edge and washes the chips away."},
	"carbide_insert": {"name": "Carbide insert", "group": "part", "desc": "A small hard triangle. When an edge is blunt it is turned round."},
	"turning_tool": {"name": "Turning tool", "group": "tool", "desc": "For a CNC lathe: faces, turns and bores."},
	"twist_drill": {"name": "Twist drill set", "group": "tool", "desc": "3 to 40 mm. For a CNC lathe or mill."},
	"end_mill": {"name": "End mill set", "group": "tool", "desc": "4 to 20 mm. For a CNC mill: profiles, pockets and slots."},
	"gear_cutter": {"name": "Gear cutter set", "group": "tool", "desc": "One cutter for each module from 1 to 6. For a CNC mill."},
	"tool_holder": {"name": "Tool holder", "group": "part", "desc": "Holds a tool so that it sits in the same place every time."},
	"tool_magazine": {"name": "Tool magazine", "group": "part", "desc": "Places for eight tools and an arm that changes them."},
	"main_spindle": {"name": "Main spindle", "group": "part", "desc": "Runs true to a hundredth of a millimetre with a motor of its own."},
	"machine_bed": {"name": "Machine bed", "group": "part", "desc": "Heavy cast iron. What does not move does not chatter."},
	"feed_axis": {"name": "Feed axis", "group": "part", "desc": "Guide, screw and servo in one piece."},
	"power_chuck": {"name": "Power chuck", "group": "part", "desc": "Three jaws that a cylinder closes, with a switch that tells whether they did."},
	"measuring_probe": {"name": "Measuring probe", "group": "part", "desc": "A ruby on a thin stem. Feels a hundredth of a millimetre."},
	"misfit_part": {"name": "Misfit part", "group": "part", "desc": "Nearly right, and good for nothing: a measuring station keeps it out of your works. Its machine had a worn tool or was interrupted."},
	# ---- printing
	"print_wire": {"name": "Printing wire", "group": "material", "desc": "10 cm3 of polymer drawn to an even wire."},
	"print_head": {"name": "Print head", "group": "part", "desc": "Melts wire and lays it down four tenths of a millimetre wide."},
	"heated_plate": {"name": "Heated plate", "group": "part", "desc": "Holds the first layer, so that all others have something to stand on."},
	# ---- machines of one's own
	"frame_rail": {"name": "Frame rail", "group": "part", "desc": "Steel profile with a slot along each side. Everything can be bolted to it anywhere."},
	"machine_plate": {"name": "Machine plate", "group": "part", "desc": "A flat plate with holes in a grid."},
	"drive_kit": {"name": "Motor of a machine", "group": "part", "desc": "A motor with a flange of the usual size and its starter, for a machine of your own."},
}
