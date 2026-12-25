class_name EraSeven
extends RefCounted
## What controllers do together: nodes and gateways on a cable, control rooms, a warehouse with a crane, vehicles
## that drive themselves and a platform that talks to the works. Phases of the Automation Age, see LateEras.
##
##   unit    it has an Equipment page and is told what to do over the data cable, see NetUnit

const HOUSED: Array = ["L", "N", "+", "-"]
const IO: Array = ["+", "-", "IN1", "IN2", "IN3", "IN4", "OUT1", "OUT2", "OUT3", "OUT4"]

const MACHINES: Dictionary = {
	# ---- networks
	"bus_node": {"name": "Fieldbus node", "group": "Electronics", "ports": [], "gadget": "net", "unit": true, "data": true, "el": {"type": "gadget", "posts": IO, "gives": [6, 7, 8, 9], "v": 10.0, "w": 0.6, "ohm": 160.0, "links": 24},
		"role": "Four inputs and four outputs at the end of a data cable, far from any controller. When nobody speaks to it any more it switches its outputs off by itself."},
	"plc_port": {"name": "Network port", "group": "Electronics", "ports": [], "gadget": "plc", "plc": true, "data": true, "el": {"type": "gadget", "posts": ["+", "-"], "gives": [], "v": 10.0, "w": 0.5, "ohm": 200.0, "links": 4},
		"role": "A module that gives a controller a second address on another cable. The two cables stay apart: only what the program carries over goes through."},
	"control_station": {"name": "Control station", "group": "Electronics", "ports": [], "covers": [Vector2i(0, 1)], "data": true, "el": {"type": "housing", "posts": HOUSED, "v": 230.0, "w": 150.0, "links": 8},
		"role": "A desk with a computer that runs the same programs as a controller, has two screens and forgets nothing. It has no modules: it sees and does everything over the data cable."},
	"wall_display": {"name": "Wall display", "group": "Electronics", "ports": [], "covers": [Vector2i(0, 1), Vector2i(0, 2)], "data": true, "el": {"type": "housing", "posts": HOUSED, "v": 230.0, "w": 200.0, "links": 8},
		"role": "Three metres of screen for a whole hall. Shows what the program of a controller or control station wants shown."},
	# ---- warehouse
	"storage_rack": {"name": "Storage rack", "group": "Logistics", "ports": [], "role": "Three shelves, one kind of thing on each, up to 100 pieces. No belt reaches it: a stacker crane does, or your hands."},
	"crane_rail": {"name": "Crane rail", "group": "Logistics", "ports": [], "role": "One metre of the aisle. Lay it straight ahead of a stacker crane, up to 24 metres, with racks or crates along both sides."},
	"stacker_crane": {"name": "Stacker crane", "group": "Electronics", "ports": [], "base": 1, "unit": true, "data": true, "el": {"type": "housing", "posts": HOUSED, "v": 400.0, "w": 3000.0, "links": 8},
		"role": "Stands at the head of its aisle and carries up to 40 pieces from one place to another. A controller gives it jobs by number, so none is done twice."},
	# ---- vehicles
	"agv_lane": {"name": "Vehicle lane", "group": "Logistics", "ports": [], "role": "One metre of floor with a wire in it that vehicles follow. Lanes join wherever they touch. One can walk over them."},
	"agv_stop": {"name": "Vehicle stop", "group": "Logistics", "ports": [], "role": "A lane with a number. Here a vehicle takes from what stands beside it, puts into it, or charges. [T] gives it the next free number."},
	"agv_charger": {"name": "Vehicle charger", "group": "Electronics", "ports": [], "el": {"type": "draw", "posts": ["L", "N"], "v": 400.0, "w": 4000.0, "into": "heat", "store": 6000.0},
		"role": "Put it beside a stop. A vehicle that stands there without an order is charged."},
	"agv_control": {"name": "Vehicle control", "group": "Electronics", "ports": [], "unit": true, "data": true, "el": {"type": "housing", "posts": HOUSED, "v": 230.0, "w": 100.0, "links": 8},
		"role": "Put it beside a lane: it speaks to every vehicle on the lanes joined to it. A controller tells it which vehicle goes to which stop."},
	# ---- railway
	"freight_port": {"name": "Freight port", "group": "Electronics", "ports": [], "gadget": "net", "unit": true, "data": true, "el": {"type": "gadget", "posts": ["+", "-"], "gives": [], "v": 10.0, "w": 0.5, "ohm": 200.0, "links": 4},
		"role": "Put it beside a loading platform. Tells a controller what the train there carries and what lies on the platform, and holds the train until it may leave."},
}

const LIGHTS: Dictionary = {
	"control_station": {"Screen": Vector3.ZERO, "Glow": Vector3.ZERO}, "wall_display": {"Screen": Vector3.ZERO},
	"stacker_crane": {"Mast": Vector3.ZERO, "Lift": Vector3.ZERO, "Fork": Vector3.ZERO, "Load": Vector3.ZERO, "Glow": Vector3.ZERO},
	"storage_rack": {"Bin0": Vector3.ZERO, "Bin1": Vector3.ZERO, "Bin2": Vector3.ZERO},
}

const STAGE_OF: Dictionary = {13: 52, 14: 54}

const STAGES: Array[Dictionary] = [
	{"name": "One cable for all", "unlocks": ["bus_node", "plc_port", "network_board"],
		"why": "A wire for every signal fills a hall with wire. One cable carries them all, if everybody waits for their turn.",
		"goals": [
			["node", "Build 2 fieldbus nodes", "placed:bus_node", 2],
			["bus", "Prove a fieldbus sensor node", "verified:BP-111", 1],
			["beat", "Prove a heartbeat watch", "verified:BP-114", 1],
			["gateway", "Prove a gateway between two cables", "verified:BP-116", 1],
			["once", "Prove how a job is done only once", "verified:BP-120", 1]]},
	{"name": "The control room", "unlocks": ["control_station", "wall_display", "large_display"],
		"why": "Everything that is known somewhere is known here. From this chair one sees the whole works.",
		"goals": [
			["station", "Build a control station", "placed:control_station", 1],
			["wall", "Build a wall display", "placed:wall_display", 1],
			["alarms", "Prove a station that hears every alarm", "verified:BP-126", 1],
			["glance", "Prove the whole works at a glance", "verified:BP-130", 1]]},
	{"name": "The warehouse", "unlocks": ["storage_rack", "crane_rail", "stacker_crane", "rack_beam", "crane_mast", "telescopic_fork"],
		"why": "What lies in a heap is lost. What lies in a rack has a number.",
		"goals": [
			["crane", "Build a stacker crane", "placed:stacker_crane", 1],
			["racks", "Build 12 storage racks", "placed:storage_rack", 12],
			["moved", "Let a crane carry 200 pieces", "crane_moved", 200],
			["book", "Prove a stock book", "verified:BP-131", 1],
			["place", "Prove how the next free place is found", "verified:BP-133", 1]]},
	{"name": "Vehicles without drivers", "unlocks": ["agv_lane", "agv_stop", "agv_charger", "agv_control", "guided_vehicle", "guide_wire", "drive_wheel", "vehicle_battery", "lane_reader"],
		"why": "A belt always goes the same way. A vehicle goes where it is needed.",
		"goals": [
			["vehicle", "Put 2 vehicles on their lanes", "placed:guided_vehicle", 2],
			["carry", "Let vehicles bring 100 pieces", "vehicle_moved", 100],
			["dispatch", "Prove how vehicles share the work", "verified:BP-138", 1],
			["charge", "Prove how they go and charge in time", "verified:BP-140", 1],
			["metres", "Let vehicles drive a kilometre", "vehicle_metres_10", 10000]]},
	{"name": "One works from many", "unlocks": ["freight_port"],
		"why": "Halls, warehouse, vehicles and railway: from now on they ask each other.",
		"goals": [
			["port", "Build a freight port at a platform", "placed:freight_port", 1],
			["train", "Prove how trains are loaded by order", "verified:BP-145", 1],
			["sites", "Prove how one site asks another", "verified:BP-147", 1],
			["two", "Prove two works that are one", "verified:BP-150", 1]]},
]
