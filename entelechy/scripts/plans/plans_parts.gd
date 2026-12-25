class_name PlansParts
extends RefCounted
## BP-176 to BP-190: parts made to measure, what they bear and what they fit. See PlanBook and PartCore.

const STUFFS: Array = ["Steel", "Bronze", "Polymer"]

const ALL: Dictionary = {
	"BP-176": {"name": "Parametric spur gear", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "gear_cutter", "cnc_mill"], "purpose": "A gear for your number of teeth, size of tooth, bore and material, with the wheel it runs with.",
		"use": ["Any ratio between two shafts", "The gears of a gearbox"], "limits": "Two gears mesh only when their module is the same, and their shafts lie half the sum of their pitch circles apart. A polymer gear runs quietly and bears a fifth of a steel one. Fewer than twelve teeth cannot be cut.",
		"params": {"teeth": [18, 12, 60, "Teeth"], "other": [36, 12, 120, "Teeth of the wheel"], "module": [2, 1, 6, "Module, mm"], "bore": [15, 6, 60, "Bore, mm"], "mat": [0, 0, 2, "Material", STUFFS]}, "rule": [["teeth*module>module*7+bore", "The bore leaves no ring below the teeth"], ["other*module>module*7+bore", "The bore leaves no ring in the wheel"]],
		"text": """
			?mat=0 gear PINION steel teeth={teeth} module={module} width={module*10} bore={bore}
			?mat=1 gear PINION bronze teeth={teeth} module={module} width={module*10} bore={bore}
			?mat=2 gear PINION polymer teeth={teeth} module={module} width={module*10} bore={bore}
			gear WHEEL steel teeth={other} module={module} width={module*10} bore={bore}
			shaft IN steel diameter={bore} length=100
			join PINION WHEEL
			join PINION IN
			turn PINION WHEEL
			""",
		"tests": [["It can be made and fits", "OK?1 PINION.PIECES?>0 PINION.KG?>0"], ["The wheel turns the other way, by the teeth", "PINION.RPM={other*10} WHEEL.RPM?-{teeth*10}"], ["Its shafts are half the sum apart", "PINION.CENTRE?{teeth+other*module/2}~0.5"],
			["Another module does not mesh", "WHEEL.MODULE={module+1} OK?0"], ["Another bore does not go on the shaft", "PINION.BORE={bore+1} OK?0"], ["Too few teeth", "PINION.TEETH=9 PINION.OK?0"], ["Power goes on, a little is lost", "PINION.RPM=1000 PINION.NM=1 EFF?>95 EFF?<99"]]},
	"BP-177": {"name": "Parametric shaft", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "cnc_lathe"], "purpose": "A shaft of your length and thickness, and the greatest torque it bears.",
		"use": ["Between a motor and what it drives"], "limits": "What it bears grows with the third power of its thickness: twice as thick bears eight times as much. Longer than sixty times its thickness it would whip.",
		"params": {"d": [25, 6, 100, "Diameter, mm"], "length": [400, 20, 2000, "Length, mm"], "mat": [0, 0, 2, "Material", STUFFS]}, "rule": [["length<d*60+1", "So thin and long it would whip"]],
		"text": """
			?mat=0 shaft SHAFT steel diameter={d} length={length}
			?mat=1 shaft SHAFT bronze diameter={d} length={length}
			?mat=2 shaft SHAFT polymer diameter={d} length={length}
			gear G steel teeth=60 module=6 width=40 bore={d}
			join G SHAFT
			turn SHAFT G
			""",
		"tests": [["It fits the gear on it", "OK?1 SHAFT.PIECES?>0"], ["Below what it bears", "SHAFT.RPM=100 SHAFT.NM={d*d*d/2000} SAFE?>1"], ["Twisted off", "SHAFT.NM=200000 SAFE?<1"], ["Thicker than the bore", "SHAFT.DIAMETER={d+1} OK?0"], ["Thin as a wire", "SHAFT.LENGTH=2000 SHAFT.DIAMETER=20 SHAFT.OK?0"]]},
	"BP-178": {"name": "Parametric coupling", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "cnc_lathe"], "purpose": "Joins two shafts, also of different thickness, up to the torque it is rated for.",
		"use": ["Motor to gearbox"], "limits": "It is never stronger than a shaft of its smaller bore. Its rating is a promise: above it the coupling is what gives way, so choose it a little below what must not break.",
		"params": {"a": [24, 6, 100, "First bore, mm"], "b": [20, 6, 100, "Second bore, mm"], "nm": [60, 1, 2000, "Rated, N*m"]}, "rule": [["nm*100<a*a*a+1", "The first bore does not bear that"], ["nm*100<b*b*b+1", "The second bore does not bear that"]],
		"text": """
			shaft A steel diameter={a} length=200
			shaft B steel diameter={b} length=200
			coupling JOINT steel bore={a} other={b} rating={nm}
			join A JOINT
			join JOINT B
			turn A B
			""",
		"tests": [["Both shafts fit", "OK?1"], ["What goes in comes out", "A.RPM=1450 A.NM={nm} B.RPM?1450 B.NM?{nm} SAFE?1~0.01"], ["More than it is rated for", "A.NM={nm*2} SAFE?<1"], ["A shaft of another size", "B.DIAMETER={b+1} OK?0"], ["A rating its bore cannot bear", "JOINT.RATING=5000 JOINT.BORE=20 JOINT.OK?0"]]},
	"BP-179": {"name": "Parametric pulley", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "polymer_stock", "cnc_lathe"], "purpose": "Two pulleys for one belt: the ratio is that of their diameters.",
		"use": ["Quiet drives over some distance"], "limits": "The groove has to be as wide as the belt, and the pulley at least five times as thick as the belt is wide, or the belt breaks from bending. Both turn the same way.",
		"params": {"d": [80, 50, 300, "Small, mm"], "big": [160, 50, 600, "Large, mm"], "bore": [20, 6, 60, "Bore, mm"], "profile": [1, 0, 3, "Belt", ["10 mm", "13 mm", "17 mm", "22 mm"]]}, "rule": [["bore*2<d+1", "The bore leaves nothing below the groove"], ["profile<3|d>109", "So wide a belt needs at least 110 mm"], ["profile<2|d>84", "So wide a belt needs at least 85 mm"], ["profile<1|d>64", "So wide a belt needs at least 65 mm"], ["profile<3|big>109", "The large one is too small for so wide a belt"], ["profile<2|big>84", "The large one is too small for so wide a belt"], ["profile<1|big>64", "The large one is too small for so wide a belt"]],
		"text": """
			?profile=0 pulley P steel diameter={d} bore={bore} profile=10
			?profile=0 pulley Q steel diameter={big} bore={bore} profile=10
			?profile=0 belt B polymer length={d+big*3} profile=10
			?profile=1 pulley P steel diameter={d} bore={bore} profile=13
			?profile=1 pulley Q steel diameter={big} bore={bore} profile=13
			?profile=1 belt B polymer length={d+big*3} profile=13
			?profile=2 pulley P steel diameter={d} bore={bore} profile=17
			?profile=2 pulley Q steel diameter={big} bore={bore} profile=17
			?profile=2 belt B polymer length={d+big*3} profile=17
			?profile=3 pulley P steel diameter={d} bore={bore} profile=22
			?profile=3 pulley Q steel diameter={big} bore={bore} profile=22
			?profile=3 belt B polymer length={d+big*3} profile=22
			join P B
			join B Q
			turn P Q
			""",
		"tests": [["The belt fits both", "OK?1"], ["The ratio of the diameters", "P.RPM={big*10} Q.RPM?{d*10}~1"], ["A groove for another belt", "Q.PROFILE=12 OK?0"], ["Too small for its belt", "P.PROFILE=22 P.DIAMETER=60 P.OK?0"]]},
	"BP-180": {"name": "Parametric belt", "tier": 16, "family": "parts", "sort": "part", "with": ["polymer_stock", "belt"], "purpose": "A V-belt of your length: how far apart it holds the shafts, what it pulls and how much it slips.",
		"use": ["Finding the belt for two pulleys that stand there already"], "limits": "It slips two in a hundred at what it is rated for, and more when more is asked. Half as much again as it is rated for and it goes through altogether. Two belts side by side pull twice as hard and need two grooves.",
		"params": {"length": [1200, 400, 6000, "Length, mm"], "d": [100, 70, 300, "Driving, mm"], "big": [200, 70, 600, "Driven, mm"], "count": [1, 1, 6, "Belts"]}, "rule": [["d+big*11<length*4", "Too short to go round both"]],
		"text": """
			pulley P steel diameter={d} bore=20 profile=13 grooves={count}
			pulley Q steel diameter={big} bore=20 profile=13 grooves={count}
			belt B polymer length={length} profile=13 count={count}
			join P B
			join B Q
			turn P Q
			""",
		"tests": [["It holds the shafts apart", "OK?1 B.CENTRE?>{d+big/2}"], ["Without a load it does not slip", "P.RPM=1000 Q.RPM?{d*1000/big}~1"], ["With its load it slips a little", "P.RPM=1000 P.NM={d*count/8} Q.RPM?>{d*970/big} Q.RPM?<{d*1000/big-1}"], ["Far too much: it goes through", "P.RPM=1000 P.NM={d*count} Q.RPM?0"],
			["Too short", "B.LENGTH=300 OK?0"], ["More belts than grooves", "B.COUNT={count+1} OK?0"]]},
	"BP-181": {"name": "Parametric bearing housing", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "industrial_bearing", "cnc_mill"], "purpose": "Holds a shaft and is bolted to something: bore, holes and what it may carry.",
		"use": ["Both ends of a shaft"], "limits": "Class 1 carries 2 kN, class 2 carries 8 kN, class 3 carries 25 kN. The bolts need room beside the bearing.",
		"params": {"bore": [25, 10, 100, "Bore, mm"], "mount": [100, 50, 380, "Between its bolts, mm"], "class": [1, 1, 3, "Load class"]}, "rule": [["mount>bore*2+17", "The bolts would sit in the bearing"]],
		"text": """
			bearing HOUSING steel bore={bore} mount={mount} hole=9 class={class}
			shaft SHAFT steel diameter={bore} length=300
			plate BASE steel width={mount+40} height=100 thickness=12 holes=4 hole=9 edge=20
			bolt SCREW steel thread=8 length=40
			join HOUSING SHAFT
			join HOUSING BASE
			join SCREW HOUSING
			""",
		"tests": [["Shaft, plate and bolts fit", "OK?1"], ["It carries what its class says", "HOUSING.N=1900 HOUSING.SAFE?>1"], ["Too heavy for any class", "HOUSING.N=26000 HOUSING.SAFE?<1"], ["Another shaft", "SHAFT.DIAMETER={bore+2} OK?0"], ["Holes that do not meet the plate", "HOUSING.MOUNT={mount+6} OK?0"], ["Bolts too close to the bearing", "HOUSING.MOUNT={bore+20} HOUSING.OK?0"]]},
	"BP-182": {"name": "Parametric bracket", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "cnc_mill", "polymer_printer"], "purpose": "An angle with holes: how wide, how thick, how many bolts, and what it carries.",
		"use": ["Holding a sensor", "A shelf for a motor"], "limits": "Twice as thick carries four times as much. A hole needs three quarters of its width to the edge and half its width to the next one.",
		"params": {"width": [80, 40, 300, "Width, mm"], "height": [60, 40, 300, "Height, mm"], "thick": [6, 2, 20, "Thickness, mm"], "holes": [4, 1, 8, "Holes"], "mat": [0, 0, 2, "Material", STUFFS]}, "rule": [["holes<5|width>70", "So many holes need at least 71 mm"], ["holes<7|width>95", "So many holes need at least 96 mm"]],
		"text": """
			?mat=0 bracket ANGLE steel width={width} height={height} thickness={thick} holes={holes} hole=9 edge=12
			?mat=1 bracket ANGLE bronze width={width} height={height} thickness={thick} holes={holes} hole=9 edge=12
			?mat=2 bracket ANGLE polymer width={width} height={height} thickness={thick} holes={holes} hole=9 edge=12
			bolt SCREW steel thread=8 length={thick+12}
			join SCREW ANGLE
			""",
		"tests": [["It can be made and bolted on", "OK?1 ANGLE.PIECES?>0"], ["A light load", "ANGLE.N=5 ANGLE.SAFE?>1"], ["Bent", "ANGLE.N=60000 ANGLE.SAFE?<1"], ["A hole over the edge", "ANGLE.EDGE=5 ANGLE.OK?0"], ["Holes into each other", "ANGLE.HOLES=8 ANGLE.WIDTH=60 ANGLE.OK?0"], ["Bolts too short", "SCREW.LENGTH=8 OK?0"]]},
	"BP-183": {"name": "Parametric flange", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "pipe_flange", "cnc_lathe"], "purpose": "Two discs that are bolted together: the circle of their holes is what has to agree.",
		"use": ["Motor to gearbox", "Pipes and machines that must come apart again"], "limits": "Same circle, same number, same size of holes: then they meet, whatever else differs. It carries by the friction the bolts make.",
		"params": {"d": [160, 80, 400, "Diameter, mm"], "circle": [120, 50, 370, "Circle of holes, mm"], "holes": [6, 3, 16, "Holes"], "bore": [50, 10, 300, "Bore, mm"]}, "rule": [["circle+22<d+1", "The holes run out of the edge"], ["bore+22<circle+1", "The holes run into the bore"], ["holes*6<circle", "So many holes do not fit on the circle"]],
		"text": """
			flange ONE steel diameter={d} bore={bore} circle={circle} holes={holes} hole=11 thickness=14
			flange TWO steel diameter={d} bore={bore} circle={circle} holes={holes} hole=11 thickness=14
			bolt SCREW steel thread=10 length=45
			join ONE TWO
			join SCREW ONE
			join SCREW TWO
			""",
		"tests": [["They meet", "OK?1 ONE.MOST?>0"], ["Another circle", "TWO.CIRCLE={circle-2} OK?0"], ["One hole more", "TWO.HOLES={holes+1} OK?0"], ["Holes over the edge", "ONE.CIRCLE={d} ONE.OK?0"], ["Holes into the bore", "ONE.BORE={circle} ONE.OK?0"]]},
	"BP-184": {"name": "Parametric spacer", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "polymer_stock", "cnc_lathe"], "purpose": "A sleeve that keeps two things on a shaft apart.",
		"use": ["Between two bearings"], "limits": "It may have a millimetre of play on its shaft, not more and never less than none. Most of the bar it is cut from becomes chips when its wall is thin.",
		"params": {"d": [40, 10, 200, "Outside, mm"], "bore": [25, 6, 120, "Bore, mm"], "length": [30, 1, 300, "Length, mm"], "mat": [0, 0, 2, "Material", STUFFS]}, "rule": [["bore+1<d", "Its wall is at least a millimetre"]],
		"text": """
			?mat=0 spacer SLEEVE steel diameter={d} bore={bore} length={length}
			?mat=1 spacer SLEEVE bronze diameter={d} bore={bore} length={length}
			?mat=2 spacer SLEEVE polymer diameter={d} bore={bore} length={length}
			shaft SHAFT steel diameter={bore} length=300
			join SLEEVE SHAFT
			""",
		"tests": [["It slides on", "OK?1"], ["What it takes and what is left", "SLEEVE.STOCK?>0 SLEEVE.CHIPS?>0 SLEEVE.PIECES?>0"], ["A millimetre of play is allowed", "SLEEVE.BORE={bore+1} SLEEVE.DIAMETER={bore+20} OK?1"], ["Too wide", "SLEEVE.BORE={bore+2} SLEEVE.DIAMETER={bore+20} OK?0"], ["No wall left", "SLEEVE.BORE={d} SLEEVE.OK?0"]]},
	"BP-185": {"name": "Parametric fastener", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "steel_bolt", "cnc_lathe"], "purpose": "A bolt for a plate and a thread: which one goes through, which one holds, and how much.",
		"use": ["Choosing bolts for a load"], "limits": "It has to reach through the plate and as deep into the thread as it is thick. The hole is at most two millimetres wider than the bolt.",
		"params": {"thread": [4, 0, 7, "Thread", ["4 mm", "5 mm", "6 mm", "8 mm", "10 mm", "12 mm", "16 mm", "20 mm"]], "length": [50, 30, 200, "Length, mm"]},
		"text": """
			?thread=0 bolt SCREW steel thread=4 length={length}
			?thread=1 bolt SCREW steel thread=5 length={length}
			?thread=2 bolt SCREW steel thread=6 length={length}
			?thread=3 bolt SCREW steel thread=8 length={length}
			?thread=4 bolt SCREW steel thread=10 length={length}
			?thread=5 bolt SCREW steel thread=12 length={length}
			?thread=6 bolt SCREW steel thread=16 length={length}
			?thread=7 bolt SCREW steel thread=20 length={length}
			?thread=0 plate TOP steel width=200 height=200 thickness=8 holes=4 hole=5 edge=40
			?thread=1 plate TOP steel width=200 height=200 thickness=8 holes=4 hole=6 edge=40
			?thread=2 plate TOP steel width=200 height=200 thickness=8 holes=4 hole=7 edge=40
			?thread=3 plate TOP steel width=200 height=200 thickness=8 holes=4 hole=9 edge=40
			?thread=4 plate TOP steel width=200 height=200 thickness=8 holes=4 hole=11 edge=40
			?thread=5 plate TOP steel width=200 height=200 thickness=8 holes=4 hole=13 edge=40
			?thread=6 plate TOP steel width=200 height=200 thickness=8 holes=4 hole=17 edge=40
			?thread=7 plate TOP steel width=200 height=200 thickness=8 holes=4 hole=21 edge=40
			join SCREW TOP
			""",
		"tests": [["It goes through and holds", "OK?1 SCREW.N=1000 SCREW.SAFE?>1"], ["Torn", "SCREW.N=200000 SCREW.SAFE?<1"], ["Too short", "TOP.THICKNESS=60 SCREW.LENGTH=60 OK?0"], ["A hole far too wide", "TOP.HOLE=30 OK?0"], ["No such thread", "SCREW.THREAD=7 SCREW.OK?0"]]},
	"BP-186": {"name": "Parametric plate", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "machine_plate", "cnc_mill"], "purpose": "A plate with holes in even rows, none of them outside it.",
		"use": ["Base of a machine", "Lid of a housing"], "limits": "Holes lie in the corners first and then along two sides, at the same distance from the edge.",
		"params": {"width": [200, 60, 800, "Width, mm"], "height": [120, 60, 800, "Height, mm"], "thick": [10, 2, 40, "Thickness, mm"], "holes": [4, 0, 12, "Holes"], "hole": [9, 5, 22, "Hole, mm"]}, "rule": [["hole*holes+40<width+1", "So many holes do not fit into the width"]],
		"text": """
			plate PLATE steel width={width} height={height} thickness={thick} holes={holes} hole={hole} edge=20
			""",
		"tests": [["Every hole is inside", "OK?1 PLATE.PIECES?>0"], ["Holes over the edge", "PLATE.HOLES=4 PLATE.EDGE=4 PLATE.HOLE=9 OK?0"], ["Holes beyond the middle", "PLATE.HOLES=4 PLATE.EDGE=300 PLATE.WIDTH=100 OK?0"], ["A hole takes something away", "PLATE.HOLES=4 PLATE.HOLE=20 PLATE.CHIPS?>0"]]},
	"BP-187": {"name": "Parametric frame", "tier": 16, "family": "parts", "sort": "part", "with": ["frame_rail", "machine_plate", "steel_bolt"], "purpose": "A beam with places to bolt things on, and the load it carries over your span.",
		"use": ["Frame of a machine", "Bridge over a belt"], "limits": "Twice the span carries half as much; twice the profile eight times. What is bolted on has to have its holes where the mounts are.",
		"params": {"span": [1000, 200, 3000, "Span, mm"], "profile": [0, 0, 3, "Profile", ["40 mm", "60 mm", "80 mm", "100 mm"]], "mounts": [6, 2, 12, "Mounts"], "load": [500, 10, 20000, "Load, N"]}, "rule": [["span>mounts*50", "The mounts would be too close to each other"], ["span*load<2000000|profile>0", "Too weak: a thicker profile"], ["span*load<8000000|profile>1", "Too weak: a thicker profile"], ["span*load<20000000|profile>2", "Too weak: a thicker profile"], ["span*load<40000000", "Too weak"]],
		"text": """
			?profile=0 frame BEAM steel span={span} profile=40 mounts={mounts} thread=8
			?profile=1 frame BEAM steel span={span} profile=60 mounts={mounts} thread=8
			?profile=2 frame BEAM steel span={span} profile=80 mounts={mounts} thread=8
			?profile=3 frame BEAM steel span={span} profile=100 mounts={mounts} thread=8
			bolt SCREW steel thread=8 length=25
			join SCREW BEAM
			""",
		"tests": [["It carries your load", "OK?1 BEAM.N={load} BEAM.SAFE?>1"], ["Bent", "BEAM.N=2000000 BEAM.SAFE?<1"], ["Another thread", "SCREW.THREAD=10 OK?0"], ["Mounts on top of each other", "BEAM.SPAN=100 BEAM.MOUNTS=12 BEAM.OK?0"]]},
	"BP-188": {"name": "Parametric lead screw", "tier": 16, "family": "parts", "sort": "part", "with": ["ball_screw", "linear_rail", "cnc_lathe"], "purpose": "Turning becomes going: a pitch each turn, with the force and the way it has.",
		"use": ["Feed of a machine", "A gate that has to stay where it is"], "limits": "A fine pitch pushes hard and slowly, a steep one the other way round. A long thin screw bends away before it breaks. The nut goes as far as the shorter of screw and guide lets it.",
		"params": {"d": [20, 8, 60, "Diameter, mm"], "pitch": [5, 1, 20, "Pitch, mm"], "length": [600, 100, 2500, "Length, mm"], "rpm": [300, 10, 1500, "Turns a minute"]}, "rule": [["pitch<d+1", "A thread is not steeper than it is thick"], ["length<d*50+1", "So thin and long it would bend away"], ["length>d*2+80", "Too short to go anywhere"]],
		"text": """
			screw SPINDLE steel diameter={d} pitch={pitch} length={length}
			guide RAIL steel length={length} class=2 carriage=60
			shaft MOTOR steel diameter={d} length=100
			coupling JOINT steel bore={d} other={d} rating=1
			join MOTOR JOINT
			join JOINT SPINDLE
			join SPINDLE RAIL
			turn MOTOR SPINDLE
			""",
		"tests": [["A pitch each turn", "OK?1 MOTOR.RPM={rpm} SPINDLE.MMS?{rpm*pitch/60}~1"], ["It pushes", "MOTOR.NM=1 SPINDLE.PUSH?>50"], ["It has a way to go", "SPINDLE.TRAVEL?>0 SPINDLE.TRAVEL?<{length}"], ["Too steep", "SPINDLE.PITCH={d+1} SPINDLE.OK?0"], ["Bent away", "SPINDLE.LENGTH=3000 SPINDLE.N=400000 SPINDLE.SAFE?<1"]]},
	"BP-189": {"name": "Parametric linear guide", "tier": 16, "family": "parts", "sort": "part", "with": ["linear_rail", "frame_rail"], "purpose": "Lets a carriage go in one line and stops it at both ends.",
		"use": ["Axis of a machine", "Under a gripper"], "limits": "It goes as far as the rail is longer than the carriage. Class 1 carries 2 kN, class 2 carries 8 kN, class 3 carries 25 kN.",
		"params": {"length": [500, 100, 3000, "Length, mm"], "class": [1, 1, 3, "Load class"], "carriage": [60, 20, 300, "Carriage, mm"]}, "rule": [["carriage+20<length", "The carriage has nowhere to go"]],
		"text": """
			guide RAIL steel length={length} class={class} carriage={carriage}
			frame BEAM steel span={length} profile=60 mounts=2 thread=8
			join RAIL BEAM
			""",
		"tests": [["It lies on its beam", "OK?1"], ["Its way ends at both ends", "RAIL.TRAVEL?{length-carriage}"], ["It carries what its class says", "RAIL.N=1900 RAIL.SAFE?>1"], ["Too heavy", "RAIL.N=26000 RAIL.SAFE?<1"], ["Longer than its beam", "BEAM.SPAN={length-50} OK?0"], ["A carriage as long as the rail", "RAIL.CARRIAGE={length} RAIL.OK?0"]]},
	"BP-190": {"name": "Parametric gearbox", "tier": 16, "family": "parts", "sort": "part", "with": ["steel_stock", "industrial_bearing", "cnc_mill", "cnc_lathe"], "purpose": "Two pairs of gears on three shafts in one housing: the ratio is the product of both.",
		"use": ["Slow and strong from a fast motor"], "limits": "Each pair loses two in a hundred. The last shaft carries the most torque and has to be the thickest. After two pairs it turns the same way as the motor.",
		"params": {"z1": [16, 12, 40, "First gear, teeth"], "z2": [48, 12, 100, "Second gear, teeth"], "z3": [20, 12, 40, "Third gear, teeth"], "z4": [48, 12, 80, "Fourth gear, teeth"], "module": [2, 1, 3, "Module, mm"], "nm": [10, 1, 40, "Torque of the motor, N*m"]},
		"rule": [["module*z1>module*7+15", "The first gear is too small for its shaft"], ["module*z3>module*7+20", "The third gear is too small for its shaft"], ["module*z2>module*7+20", "The second gear is too small for its shaft"], ["z2*nm<z1*80+1", "Too much for the middle shaft"], ["module*z4>module*7+30", "The fourth gear is too small for its shaft"]],
		"text": """
			shaft IN steel diameter=15 length=120
			shaft MID steel diameter=20 length=120
			shaft OUT steel diameter=30 length=160
			gear A steel teeth={z1} module={module} width={module*15} bore=15
			gear B steel teeth={z2} module={module} width={module*15} bore=20
			gear C steel teeth={z3} module={module} width={module*20} bore=20
			gear D steel teeth={z4} module={module} width={module*20} bore=30
			bearing BI steel bore=15 mount=80
			bearing BM steel bore=20 mount=80
			bearing BO steel bore=30 mount=80
			housing CASE steel length=400 width=160 height={z2+z4+20*module+30}
			join IN A
			join A B
			join B MID
			join MID C
			join C D
			join D OUT
			join BI IN
			join BM MID
			join BO OUT
			join BI CASE
			join BM CASE
			join BO CASE
			join B CASE
			join D CASE
			turn IN OUT
			""",
		"tests": [["Everything fits into its case", "OK?1"], ["The ratio of both pairs", "IN.RPM={z2*z4} OUT.RPM?{z1*z3}~0.5"], ["Four in a hundred are lost", "IN.RPM=1000 IN.NM={nm} EFF?>95 EFF?<97"], ["It bears your motor", "IN.RPM=1000 IN.NM={nm} SAFE?>1"], ["Teeth break", "IN.NM=4000 SAFE?<1"], ["A wrong wheel does not mesh", "D.MODULE={module+1} OK?0"], ["A shaft of another size", "OUT.DIAMETER=28 OK?0"], ["A wheel higher than its case", "CASE.HEIGHT=60 OK?0"]]},
}
