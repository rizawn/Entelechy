class_name PlansJobs
extends RefCounted
## BP-191 to BP-203: jobs of machine tools, from a bar or a block to a part that is measured. See PlanBook, CncText and
## CncCore. Tools wear by what they cut; a worn one cuts too little and in the end it breaks.

const ALL: Dictionary = {
	"BP-191": {"name": "CNC lathe turning job", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_lathe", "turning_tool", "steel_stock"], "purpose": "A round part of your diameter and length out of a bar.",
		"use": ["Shafts and pins"], "limits": "The jaws hold the last 12 mm of the bar, so it has to be that much longer. Material is taken from the stock before the first cut; a job that is broken off leaves a misfit part and no material back.",
		"params": {"d": [30, 8, 100, "Diameter, mm"], "length": [100, 20, 500, "Length, mm"]}, "rule": [["length<d*12+1", "So thin and long it would bend under the tool"]],
		"text": """
			unit L lathe
			bar steel {d+2} {length+17}
			make shaft steel diameter={d} length={length}
			tol 0.10
			tool 1 turning_tool
			clamp
			T1
			face 1
			turn {d} {length+4}
			cut {length}
			release
			""",
		"tests": [["A part comes out and stock is used", "STOCK=steel_stock*40 L.START^ wait=200 OUT?1 STOCK?<40 L.GOOD?1 L.ALARM?0"], ["No material", "STOCK=0 L.START^ wait=5 L.ALARM?1 OUT?0"], ["A blunt tool: the part is wrong", "STOCK=steel_stock*40 L.T1=800 L.START^ wait=200 OUT?misfit_part*1 L.BAD?1"], ["The tool breaks", "STOCK=steel_stock*40 L.T1=999.9 L.START^ wait=100 L.ALARM?4 OUT?0 L.RESET=1 BIN?misfit_part*1"],
			["The current goes in the cut", "STOCK=steel_stock*40 L.START^ wait=5 L.POWER=0 wait=1 L.POWER=1 L.ALARM?6 L.RESET=1 BIN?misfit_part*1 OUT?0"]]},
	"BP-192": {"name": "CNC facing job", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_mill", "end_mill", "steel_stock"], "purpose": "Takes the top of a block down to the thickness that is wanted, flat all over.",
		"use": ["The first cut of nearly every part"], "limits": "At most 10 mm at once and never more than half of what is there. The outline has to be cut as well, for the block is larger than the part.",
		"params": {"w": [80, 20, 300, "Width, mm"], "h": [60, 20, 300, "Height, mm"], "t": [15, 6, 50, "Thickness, mm"], "off": [3, 1, 5, "Taken off, mm"]},
		"text": """
			unit M mill
			block steel {w+4} {h+4} {t+off}
			make plate steel width={w} height={h} thickness={t} holes=0
			tool 1 end_mill
			clamp
			T1
			face {off}
			outline {w} {h} {t}
			release
			""",
		"tests": [["Flat and as thick as wanted", "STOCK=steel_stock*99 M.START^ wait=900 OUT?1 M.GOOD?1"], ["It says what it is doing", "STOCK=steel_stock*99 M.START^ wait=4 M.SPIN?1 M.TOOL?1 M.CLAMP?1 M.STEP?3"], ["The door is opened", "STOCK=steel_stock*99 M.START^ wait=4 M.GUARD=0 M.ALARM?8 M.SPIN?0"]]},
	"BP-193": {"name": "CNC drilling job", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_mill", "twist_drill", "end_mill", "machine_plate"], "purpose": "A plate with four holes that lie where the drawing says.",
		"use": ["Everything that is bolted on"], "limits": "A drill goes twelve times as deep as it is wide. A hole that would cut the edge or leave the plate is refused before the first chip falls.",
		"params": {"w": [120, 60, 300, "Width, mm"], "h": [80, 60, 300, "Height, mm"], "t": [10, 4, 40, "Thickness, mm"], "d": [9, 5, 20, "Hole, mm"], "edge": [15, 15, 25, "From the edge, mm"]}, "rule": [["d*3<edge*4+1", "Too close to the edge"]],
		"text": """
			unit M mill
			block steel {w+4} {h+4} {t+2}
			make plate steel width={w} height={h} thickness={t} holes=4 hole={d} edge={edge}
			tool 1 end_mill
			tool 2 twist_drill
			clamp
			T1
			face 2
			outline {w} {h} {t}
			T2
			hole {edge} {edge} {d} {t}
			hole {w-edge} {edge} {d} {t}
			hole {edge} {h-edge} {d} {t}
			hole {w-edge} {h-edge} {d} {t}
			release
			""",
		"tests": [["Four holes in their places", "STOCK=steel_stock*99 M.START^ wait=900 OUT?1 M.GOOD?1"], ["The drill is missing: it stops before the hole", "STOCK=steel_stock*99 M.T2=-1 M.START^ wait=900 M.ALARM?3 M.SPIN?0 OUT?0"], ["Held and let go on", "STOCK=steel_stock*99 M.START^ wait=5 M.STOP=1 wait=5 M.RUN?0 M.STOP=0 M.START^ wait=900 OUT?1"]]},
	"BP-194": {"name": "CNC milling profile job", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_mill", "end_mill", "steel_stock", "polymer_stock"], "purpose": "Cuts the outline of a part out of a block: corners or round.",
		"use": ["Discs for gears", "Plates of any size"], "limits": "The outline has to lie inside the block. What is around it becomes chips; steel chips can be melted down again.",
		"params": {"d": [90, 20, 250, "Size, mm"], "t": [12, 4, 50, "Thickness, mm"], "mat": [0, 0, 2, "Material", ["Steel", "Bronze", "Polymer"]], "bore": [20, 8, 60, "Bore, mm"]}, "rule": [["bore+10<d", "The bore leaves no ring"], ["t<bore*12", "The drill does not go that deep"]],
		"text": """
			unit M mill
			?mat=0 bar steel {d+4} {t+2}
			?mat=1 bar bronze {d+4} {t+2}
			?mat=2 bar polymer {d+4} {t+2}
			?mat=0 make spacer steel diameter={d} bore={bore} length={t}
			?mat=1 make spacer bronze diameter={d} bore={bore} length={t}
			?mat=2 make spacer polymer diameter={d} bore={bore} length={t}
			tool 1 end_mill
			tool 2 twist_drill
			clamp
			T1
			face 2
			outline round {d} {t}
			T2
			hole {d/2} {d/2} {bore} {t}
			release
			""",
		"tests": [["Round, and with its bore", "STOCK=steel_stock*50+bronze_stock*50+polymer_stock*50 M.START^ wait=900 OUT?1 M.GOOD?1"], ["Two in a row", "STOCK=steel_stock*50+bronze_stock*50+polymer_stock*50 M.START=1 wait=2000 OUT?>1"], ["No room for it", "OUT=copper_plate*40 STOCK=steel_stock*50+bronze_stock*50+polymer_stock*50 M.START^ wait=900 M.ALARM?7 OUT=0 M.RESET=1 M.ALARM?0 wait=1 OUT?1"]]},
	"BP-195": {"name": "CNC pocket job", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_mill", "end_mill", "press_die"], "purpose": "A pocket in the middle of a plate, as deep as you want but not through.",
		"use": ["Dies", "Seats for bearings and boards"], "limits": "The tool has to get in: at least 4 mm wide and at most four times as deep as wide. A millimetre stays as its bottom.",
		"params": {"w": [100, 40, 300, "Plate width, mm"], "h": [80, 40, 300, "Plate height, mm"], "t": [30, 6, 60, "Thickness, mm"], "wall": [15, 3, 60, "Wall, mm"], "deep": [15, 1, 50, "Depth, mm"]}, "rule": [["deep+1<t", "It would go through the bottom"], ["wall*2+8<h", "No room for the tool"], ["wall*2+8<w", "No room for the tool"], ["h-wall-wall*4>deep", "Too deep for so narrow a pocket"], ["w-wall-wall*4>deep", "Too deep for so narrow a pocket"]],
		"text": """
			unit M mill
			block steel {w+4} {h+4} {t+2}
			make plate steel width={w} height={h} thickness={t} holes=0
			with pocket {wall} {wall} {w-wall-wall} {h-wall-wall} {deep}
			tool 1 end_mill
			clamp
			T1
			face 2
			outline {w} {h} {t}
			pocket {wall} {wall} {w-wall-wall} {h-wall-wall} {deep}
			release
			""",
		"tests": [["The pocket is there", "STOCK=steel_stock*99 M.START^ wait=1900 OUT?1 M.GOOD?1"], ["Saved in the middle and gone on", "STOCK=steel_stock*99 M.START^ wait=6 save wait=1900 OUT?1 M.GOOD?1"], ["Chips cost work", "STOCK=steel_stock*99 M.START^ wait=1900 M.KJ?>50"]]},
	"BP-196": {"name": "CNC slot job", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_mill", "end_mill"], "purpose": "A slot along a plate, for a slide or a key.",
		"use": ["Guides", "Adjustable mounts"], "limits": "The slot has to lie inside the part, and the tool is as wide as the slot: not below 4 mm.",
		"params": {"w": [120, 40, 300, "Plate width, mm"], "h": [60, 30, 200, "Plate height, mm"], "t": [16, 5, 40, "Thickness, mm"], "long": [80, 10, 280, "Slot length, mm"], "wide": [10, 4, 40, "Slot width, mm"], "deep": [8, 1, 30, "Depth, mm"]}, "rule": [["long+4<w", "It runs out of the part"], ["wide+4<h", "It runs out of the part"], ["deep+1<t", "It would go through"], ["deep<wide*4+1", "Too deep for so narrow a tool"]],
		"text": """
			unit M mill
			block steel {w+4} {h+4} {t+2}
			make plate steel width={w} height={h} thickness={t} holes=0
			with slot {w-long/2} {h-wide/2} {long} {wide} {deep}
			tool 1 end_mill
			clamp
			T1
			face 2
			outline {w} {h} {t}
			slot {w-long/2} {h-wide/2} {long} {wide} {deep}
			release
			""",
		"tests": [["The slot is there", "STOCK=steel_stock*99 M.START^ wait=900 OUT?1 M.GOOD?1"], ["Without cutting fluid a tool lasts a third", "STOCK=steel_stock*99 M.COOL=0 M.START^ wait=900 M.T1?>3"], ["No tool", "STOCK=steel_stock*99 M.T1=-1 M.START^ wait=5 M.ALARM?3"]]},
	"BP-197": {"name": "CNC gear cutting job", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_mill", "gear_cutter", "precision_gear"], "purpose": "From a bar to a finished gear: disc, bore, teeth.",
		"use": ["Gears of your own", "Precision gears without a milling machine"], "limits": "The disc has to be exactly module times teeth and two, and the cutter of the same module. Each gap is one cut: many small teeth take longer than the material suggests.",
		"params": {"teeth": [24, 14, 60, "Teeth"], "module": [2, 1, 5, "Module, mm"], "bore": [20, 6, 60, "Bore, mm"], "width": [20, 5, 40, "Width, mm"]}, "rule": [["teeth*module>module*7+bore", "The bore leaves no ring below the teeth"], ["width<module*20+1", "Too wide for its module"], ["width<bore*12", "The drill does not go that deep"], ["teeth+2*module<240", "Too large for the drill and the table"]],
		"text": """
			unit M mill
			bar steel {teeth+2*module+2} {width+2}
			make gear steel teeth={teeth} module={module} width={width} bore={bore}
			tool 1 end_mill
			tool 2 twist_drill
			tool 3 gear_cutter
			clamp
			T1
			face 2
			outline round {teeth+2*module} {width}
			T2
			hole {teeth+2*module/2} {teeth+2*module/2} {bore} {width}
			T3
			teeth {teeth} {module}
			release
			""",
		"tests": [["A gear", "STOCK=steel_stock*99 M.START^ wait=1900 OUT?1 M.GOOD?1"], ["The cutter is blunt", "STOCK=steel_stock*99 M.T3=900 M.START^ wait=1900 OUT?misfit_part*1"], ["Three tools, one after the other", "STOCK=steel_stock*99 M.START^ wait=3 M.TOOL?1 wait=1900 OUT?1"]]},
	"BP-198": {"name": "CNC tool change routine", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_lathe", "tool_magazine", "plc_cpu"], "purpose": "Changes tools with a standing spindle, and calls for a new one before the old one breaks.",
		"use": ["Any job with more than one tool"], "limits": "A tool is changed in two seconds. The controller counts wear by itself: it stops the next start when a tool is worn beyond its limit, not the cut that is running.",
		"params": {"limit": [600, 100, 900, "Worn, in thousandths"]},
		"text": """
			unit L lathe
			bar steel 42 57
			make spacer steel diameter=40 bore=16 length=40
			tool 1 turning_tool
			tool 2 twist_drill
			clamp
			T1
			face 1
			turn 40 44
			T2
			drill 16 42
			T1
			cut 40
			release
			unit C plc
			in GO 1.1
			in WEAR1 3.1 analog
			in WEAR2 3.2 analog
			out START 2.1
			out NEW_TOOL 2.2
			in READY 1.2
			NEW_TOOL = WEAR1 > {limit} | WEAR2 > {limit}
			START = GO & READY & !NEW_TOOL
			wire C.START L.START
			wire L.READY C.READY
			wire L.T1 C.WEAR1
			wire L.T2 C.WEAR2
			""",
		"tests": [["Two tools, one part", "STOCK=steel_stock*20 C.GO=1 wait=1 C.GO=0 wait=100 OUT?1 L.GOOD?1"], ["It stands while it changes", "STOCK=steel_stock*20 C.GO=1 wait=1.6 L.SPIN?0 wait=1 L.TOOL?1"], ["A worn one: it asks before it starts", "STOCK=steel_stock*20 L.T2={limit+50} C.GO=1 wait=5 C.NEW_TOOL?1 L.RUN?0 L.T2=0 wait=1 C.NEW_TOOL?0 L.RUN?1"], ["The place is empty", "STOCK=steel_stock*20 L.T2=-1 C.GO=1 wait=60 L.ALARM?3 L.SPIN?0 OUT?0"]]},
	"BP-199": {"name": "CNC workholding routine", "tier": 17, "family": "tools", "sort": "job", "with": ["cnc_mill", "hydraulic_clamp", "oil_valve", "hydraulic_unit"], "purpose": "No cut before the clamp says it holds, and no moment longer than it does.",
		"use": ["Machine tools with a clamp of their own circuit"], "limits": "The clamp says tight only when it has met something and presses. After four seconds without it, or when it lets go in the cut, the machine stops and the piece is lost.",
		"params": {"bar": [120, 60, 180, "Pressure, bar"]},
		"text": """
			unit M mill
			block steel 84 64 17
			make plate steel width=80 height=60 thickness=15 holes=0
			tool 1 end_mill
			clamp
			T1
			face 2
			outline 80 60 15
			release
			unit H oil 50
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK {bar} bar
			valve V P TANK A B spring
			cylinder JAW A B 50 28 100 mm
			wall JAW 60 mm
			wire M.CLAMP H.V.A
			wire H.JAW.TIGHT M.CLAMPED
			""",
		"tests": [["It clamps, cuts and lets go", "STOCK=steel_stock*20 H.PUMP=1 wait=1 M.START^ wait=200 OUT?1 M.GOOD?1 H.JAW.TIGHT?0"], ["No oil: no cut", "STOCK=steel_stock*20 H.PUMP=0 wait=1 M.START^ wait=8 M.ALARM?2 M.SPIN?0"], ["The oil fails in the cut", "STOCK=steel_stock*20 H.PUMP=1 wait=1 M.START^ wait=8 M.SPIN?1 H.PUMP=0 H.RV.SET=5 wait=2 M.ALARM?2 M.SPIN?0 OUT?0"]]},
	"BP-200": {"name": "CNC inspection routine", "tier": 17, "family": "tools", "sort": "job", "with": ["measuring_station", "measuring_probe", "cnc_lathe", "robot_cartesian"], "purpose": "Every part is felt: good ones go on, bad ones into a bin, and the lathe learns that its tool is worn.",
		"use": ["Behind every machine tool"], "limits": "A machine does not know that its part is wrong until something measures it. The probe in the machine stops the job at once; the station finds what the probe missed.",
		"params": {"tol": [10, 2, 50, "Tolerance, hundredths of a mm"]},
		"text": """
			unit L lathe
			bar steel 42 57
			make shaft steel diameter=40 length=40
			tol 0.{tol/10}{tol-tol/10*10}
			to TRAY
			tool 1 turning_tool
			clamp
			T1
			face 1
			turn 40 44
			cut 40
			release
			unit G gauge
			make shaft steel diameter=40 length=40
			from TRAY
			to GOOD
			bad WASTE
			check
			""",
		"tests": [["A good one", "STOCK=steel_stock*20 G.START=1 L.START^ wait=100 GOOD?1 WASTE?0 G.PASS?1"], ["A bad one", "STOCK=steel_stock*20 G.START=1 L.T1=900 L.START^ wait=100 GOOD?0 WASTE?1 G.REJECT?1"], ["Another kind of part", "TRAY=copper_plate G.START=1 wait=10 WASTE?copper_plate*1 GOOD?0"]]},
	"BP-201": {"name": "Additive bracket job", "tier": 17, "family": "tools", "sort": "job", "with": ["polymer_printer", "print_wire"], "purpose": "Prints an angle, as full inside as it has to be.",
		"use": ["Light brackets", "The first piece, before a hundred are cut"], "limits": "It takes the wire the drawing needs, no more and no less, and about two seconds for each cubic centimetre. Half full saves a third of the wire and bears less.",
		"params": {"w": [60, 40, 200, "Width, mm"], "h": [50, 40, 200, "Height, mm"], "t": [6, 3, 20, "Thickness, mm"], "fill": [40, 10, 100, "Full inside, %"]},
		"text": """
			unit P printer
			wire
			make bracket polymer width={w} height={h} thickness={t} holes=2 hole=6 edge=12
			print {fill}
			""",
		"tests": [["A bracket out of wire", "STOCK=print_wire*40 P.START^ wait=900 OUT?1 STOCK?<40 P.KJ?>5"], ["Not enough wire: it does not begin", "STOCK=print_wire*1 P.START^ wait=5 P.ALARM?1 OUT?0 STOCK?1"], ["A short failure does no harm", "STOCK=print_wire*40 P.START^ wait=5 P.POWER=0 wait=10 P.POWER=1 wait=900 OUT?1 P.GOOD?1"]]},
	"BP-202": {"name": "Additive housing job", "tier": 17, "family": "tools", "sort": "job", "with": ["polymer_printer", "print_wire", "polymer_casing"], "purpose": "A box with walls of your thickness for a board of your size.",
		"use": ["Housings for controllers and sensors"], "limits": "After half a minute without current the plate is cold and the print comes loose: that piece is lost. Give a printer a battery, or print small.",
		"params": {"l": [100, 60, 200, "Length, mm"], "w": [80, 40, 200, "Width, mm"], "h": [50, 40, 150, "Height, mm"], "wall": [3, 2, 8, "Wall, mm"]},
		"text": """
			unit P printer
			wire
			make housing polymer length={l} width={w} height={h} wall={wall}
			print 60
			""",
		"tests": [["A box", "STOCK=print_wire*99 P.START^ wait=1900 OUT?1 P.GOOD?1"], ["Too long without current", "STOCK=print_wire*99 P.START^ wait=5 P.POWER=0 wait=40 P.POWER=1 wait=1 P.ALARM?6 P.RESET=1 BIN?misfit_part*1 OUT?0"], ["Saved in the middle", "STOCK=print_wire*99 P.START^ wait=20 save wait=1900 OUT?1"]]},
	"BP-203": {"name": "Additive prototype jig", "tier": 17, "family": "tools", "sort": "job", "with": ["polymer_printer", "measuring_station", "cnc_mill"], "purpose": "A plate with holes that shows where to drill, printed and then measured before anybody trusts it.",
		"use": ["Jigs for small runs"], "limits": "It has the same holes as the part it is for; if the drawing of the jig changes, the station sends it back. Polymer wears: it is good for a hundred parts, not for ten thousand.",
		"params": {"w": [120, 60, 200, "Width, mm"], "h": [80, 60, 200, "Height, mm"], "d": [9, 5, 20, "Hole, mm"]},
		"text": """
			unit P printer
			wire
			make plate polymer width={w} height={h} thickness=8 holes=4 hole={d} edge=20
			to TRAY
			print 80
			unit G gauge
			make plate polymer width={w} height={h} thickness=8 holes=4 hole={d} edge=20
			from TRAY
			check
			""",
		"tests": [["Printed and found good", "STOCK=print_wire*40 G.START=1 P.START^ wait=900 OUT?1 G.PASS?1"], ["Something else on the table", "TRAY=copper_plate G.START=1 wait=10 BIN?copper_plate*1 OUT?0 G.REJECT?1"], ["The printer lost its zero", "STOCK=print_wire*40 P.ZERO=60 G.START=1 P.START^ wait=900 OUT?0 BIN?misfit_part*1"]]},
}
