class_name JobBook
extends RefCounted
## Things everybody knows that machine tools can make, each with the job that makes it. Their recipes
## (EraEightRecipes "cnc_...") take what CncText.needs() says; time, work and wear come from the cuts, see CncCore.

const AT: Dictionary = {"lathe": "cnc_lathe", "mill": "cnc_mill", "printer": "polymer_printer"}

const ALL: Dictionary = {
	"piston_rod": ["lathe", "bar steel 22 217\nmake shaft steel diameter=20 length=200\ntool 1 turning_tool\nclamp\nT1\nface 1\nturn 20 204\ncut 200\nrelease"],
	"spindle": ["lathe", "bar steel 42 217\nmake spacer steel diameter=40 bore=20 length=200\ntool 1 turning_tool\ntool 2 twist_drill\nclamp\nT1\nface 1\nturn 40 204\nT2\ndrill 20 202\nT1\ncut 200\nrelease"],
	"crown_body": ["lathe", "bar steel 62 57\nmake spacer steel diameter=60 bore=20 length=40\ntool 1 turning_tool\ntool 2 twist_drill\nclamp\nT1\nface 1\nturn 60 44\nT2\ndrill 20 42\nT1\ncut 40\nrelease"],
	"bronze_bushing": ["lathe", "bar bronze 32 47\nmake spacer bronze diameter=30 bore=20 length=30\ntool 1 turning_tool\ntool 2 twist_drill\nclamp\nT1\nface 1\nturn 30 34\nT2\ndrill 20 32\nT1\ncut 30\nrelease"],
	"pipe_flange": ["mill", "bar steel 122 14\nmake flange steel diameter=120 bore=40 circle=90 holes=6 hole=11 thickness=12\ntool 1 end_mill\ntool 2 twist_drill\nclamp\nT1\nface 2\noutline round 120 12\nT2\nhole 60 60 40 12\ncircle 6 90 11 12\nrelease"],
	"precision_gear": ["mill", "bar steel 54 22\nmake gear steel teeth=24 module=2 width=20 bore=20\ntool 1 end_mill\ntool 2 twist_drill\ntool 3 gear_cutter\nclamp\nT1\nface 2\noutline round 52 20\nT2\nhole 26 26 20 20\nT3\nteeth 24 2\nrelease"],
	"machine_plate": ["mill", "block steel 204 124 12\nmake plate steel width=200 height=120 thickness=10 holes=4 hole=9 edge=20\ntool 1 end_mill\ntool 2 twist_drill\nclamp\nT1\nface 2\noutline 200 120 10\nT2\nhole 20 20 9 10\nhole 180 20 9 10\nhole 20 100 9 10\nhole 180 100 9 10\nrelease"],
	"press_die": ["mill", "block steel 124 84 42\nmake plate steel width=120 height=80 thickness=40 holes=4 hole=11 edge=12\nwith pocket 30 24 60 32 20\ntool 1 end_mill\ntool 2 twist_drill\nclamp\nT1\nface 2\noutline 120 80 40\npocket 30 24 60 32 20\nT2\nhole 12 12 11 40\nhole 108 12 11 40\nhole 12 68 11 40\nhole 108 68 11 40\nrelease"],
	"polymer_casing": ["printer", "wire\nmake housing polymer length=100 width=80 height=50 wall=3\nprint 60"],
}

static var _drawn: Dictionary = {}


static func text_of(item: String) -> String:
	return ALL[item][1]


## item -> its drawing, see CncText.drawing().
static func drawn() -> Dictionary:
	if _drawn.is_empty():
		for id: String in ALL:
			_drawn[id] = CncText.read(ALL[id][1], ALL[id][0]).drawing()
	return _drawn


## What a job makes is called in the works: something everybody knows, or a part of one's own.
static func item_of(c: CncText) -> String:
	for id: String in drawn():
		if drawn()[id] == c.drawing():
			return id
	return "part"

