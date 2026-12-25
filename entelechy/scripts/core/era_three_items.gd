class_name EraThreeItems
extends RefCounted
## Items and tools of Era III. The components of a board (EraThreeParts) are items as well.

const ITEMS: Dictionary = {
	# ---- materials
	"lead_ingot": {"name": "Lead ingot", "group": "material", "desc": "Soft and heavy. A big furnace wins a little of it back out of slag."},
	"lead_plate": {"name": "Lead plate", "group": "material", "desc": "For sealed battery cells and cable sheaths."},
	"varnish": {"name": "Insulating varnish", "group": "material", "desc": "Coal tar and latex. A thin skin of it keeps wire from wire."},
	"insulating_oil": {"name": "Insulating oil", "group": "material", "desc": "Cools a transformer and keeps sparks out of it."},
	"magnet_wire": {"name": "Magnet wire", "group": "material", "desc": "Copper wire in varnish instead of rubber: twice the turns in the same room."},
	"electrical_sheet": {"name": "Electrical sheet", "group": "material", "desc": "Thin varnished steel. A field that changes heats it far less than solid iron."},
	"insulating_paper": {"name": "Insulating paper", "group": "material", "desc": "Fibre sheet soaked in varnish."},
	"copper_bar": {"name": "Copper bar", "group": "material", "desc": "For busbars and heavy contacts."},
	"porcelain": {"name": "Porcelain insulator", "group": "material", "desc": "Glazed and ribbed. Stands 3300 volts in the rain."},
	"heating_wire": {"name": "Heating wire", "group": "material", "desc": "Steel wire on ceramic that glows for years."},
	"sealed_electrolyte": {"name": "Sealed electrolyte", "group": "material", "desc": "A closed insert for battery cells. Nobody opens it."},
	# ---- parts
	"laminated_core": {"name": "Laminated core", "group": "part", "desc": "Stacked electrical sheet for everything that works on alternating current."},
	"contact_tip": {"name": "Contact set", "group": "part", "desc": "Tinned copper on springs. Opens and closes a million times."},
	"steel_spring": {"name": "Spring", "group": "part", "desc": "Pulls a contact back when its magnet lets go."},
	"electromagnet": {"name": "Electromagnet", "group": "part", "desc": "A coil on a core. Pulls as long as current flows."},
	"slip_rings": {"name": "Slip rings", "group": "part", "desc": "Two bronze rings that lead current in and out of a rotor without turning it round."},
	"cage_rotor": {"name": "Cage rotor", "group": "part", "desc": "Copper bars in laminated steel. No wire leads to it, the field drags it along."},
	"wound_stator": {"name": "Wound stator", "group": "part", "desc": "One winding in a laminated ring."},
	"three_phase_stator": {"name": "Three-phase stator", "group": "part", "desc": "Three windings, a third of a turn apart. Their field walks round by itself."},
	"transformer_coil": {"name": "Transformer winding", "group": "part", "desc": "Fine wire over coarse wire, paper between them."},
	"meter_movement": {"name": "Meter movement", "group": "part", "desc": "A tiny coil on a hairspring, with a needle."},
	"lamp_bulb": {"name": "Lamp bulb", "group": "part", "desc": "A carbon thread in an empty glass."},
	"electrical_enclosure": {"name": "Switch box", "group": "part", "desc": "Steel box with a door and a rubber seal."},
	"railway_insulator": {"name": "Railway insulator", "group": "part", "desc": "Porcelain in an iron clamp. Holds a contact wire at 600 V away from its mast."},
	"wheelset": {"name": "Wheelset", "group": "part", "desc": "Two flanged wheels on one axle. The flanges keep it on the rails."},
	"coupler": {"name": "Coupler", "group": "part", "desc": "Hook, chain and two buffers. Joins cars when they touch."},
	"traction_motor": {"name": "Traction motor", "group": "part", "desc": "A direct current motor for 600 V that hangs in a locomotive and turns its axles through a gear."},
	"current_collector": {"name": "Current collector", "group": "part", "desc": "A sprung frame that presses a copper bow against the wire over the track."},
	"drum_controller": {"name": "Drum controller", "group": "part", "desc": "Contacts on a drum: each notch takes a part of the resistor out of the motor circuit."},
	"ore_wagon": {"name": "Ore wagon", "group": "machine", "desc": "Carries 200 pieces. Put it on a rail, couple it by running another car against it, or push it by hand."},
	"electric_locomotive": {"name": "Electric locomotive", "group": "machine", "desc": "6 kW from 600 V over the track; the current goes back through the rails. Drive it yourself or let it run between loading platforms."},
	"motor_kit": {"name": "Motor kit, 230 V", "group": "part", "desc": "A small induction motor with its bracket and gear. Click a machine of the last era with it to give it a motor of its own."},
	"heavy_motor_kit": {"name": "Motor kit, 400 V", "group": "part", "desc": "The same for the heavy machines, on three phases."},
	# ---- cables
	"control_wire": {"name": "Control wire", "group": "part", "desc": "One thin wire from one post to one other: for buttons, relays and lamps. 6 A."},
	"three_core_cable": {"name": "Three-core cable", "group": "part", "desc": "Three wires in one sheath for 400 V, 40 A."},
	"railway_cable": {"name": "Railway feeder cable", "group": "part", "desc": "Two heavy cores for 750 V and 80 A, from a traction substation to the rail feeder."},
	"contact_wire": {"name": "Contact wire", "group": "part", "desc": "Hard grooved copper over the track, for 600 V. Hangs between railway masts and starts at a rail feeder."},
	"feeder_cable": {"name": "Feeder cable", "group": "part", "desc": "Three heavy cores for 200 A, from a generator to its busbar."},
	"overhead_line": {"name": "Overhead line", "group": "part", "desc": "Three bare wires between poles, for 3300 V. 24 m between line poles, 40 m between towers."},
	"armoured_cable": {"name": "Armoured cable", "group": "part", "desc": "Lead sheath and steel tape: lies in the ground between two cable pits, up to 24 m and 3300 V."},
	# ---- tools
	"pliers": {"name": "Combination pliers", "group": "tool", "desc": "Take one cable off at a time. A burnt one is lost."},
	"screwdriver": {"name": "Screwdriver", "group": "tool", "desc": "For terminals. Every switch box is closed with it."},
	"soldering_iron": {"name": "Soldering iron", "group": "tool", "desc": "Heated in the fire. Joins fine wire with tin."},
	"crimping_tool": {"name": "Crimping tool", "group": "tool", "desc": "Presses lugs on heavy cable."},
	"multimeter": {"name": "Test meter", "group": "tool", "desc": "Hold it: shows volts between the posts of what you look at, its amperes, and what is wrong with it."},
}

## What a kit makes of an older machine is in EraThree.ELECTRIFIED; heavy ones need the heavy kit.
static func kit_for(kind: String) -> String:
	return "heavy_motor_kit" if float(EraThree.ELECTRIFIED[kind][2]) > 300.0 else "motor_kit"


static func all() -> Dictionary:
	var out: Dictionary = ITEMS.duplicate()
	for id: String in EraThreeParts.PARTS:
		out[id] = {"name": EraThreeParts.PARTS[id]["name"], "group": "component", "desc": EraThreeParts.PARTS[id]["desc"]}
	return out
