class_name EraSevenItems
extends RefCounted
## Parts of what EraSeven has, and the vehicle itself: it stands on lanes, not in a cell of its own.

const ITEMS: Dictionary = {
	"network_board": {"name": "Network board", "group": "part", "desc": "Listens until the cable is quiet, then speaks. Knows its own address and nobody else's."},
	"large_display": {"name": "Large display", "group": "part", "desc": "A pane of thousands of small lamps, one metre wide."},
	"rack_beam": {"name": "Rack beam", "group": "part", "desc": "Rolled steel with slots that hook into each other. Holds a shelf without a single bolt."},
	"crane_mast": {"name": "Crane mast", "group": "part", "desc": "A tall frame with rails on both sides that a carriage climbs."},
	"telescopic_fork": {"name": "Telescopic fork", "group": "part", "desc": "Slides out to the left or to the right, under what it is to lift."},
	"guide_wire": {"name": "Guide wire", "group": "part", "desc": "Lies in a slot in the floor and hums so softly that only a vehicle hears it."},
	"drive_wheel": {"name": "Drive wheel", "group": "part", "desc": "Wheel, gear and motor in one, and it can be steered."},
	"vehicle_battery": {"name": "Vehicle battery", "group": "part", "desc": "900 kJ in a tray that slides out. Good for a kilometre and more."},
	"lane_reader": {"name": "Lane reader", "group": "part", "desc": "Two coils that hear on which side the wire is, and an eye for what stands in the way."},
	"guided_vehicle": {"name": "Guided vehicle", "group": "machine", "desc": "Follows the wire in the floor and carries up to 40 pieces. Click a lane to put it there. It gets a number, and vehicle control tells it where to go."},
}
