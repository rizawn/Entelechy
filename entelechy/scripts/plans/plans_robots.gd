class_name PlansRobots
extends RefCounted
## BP-096 to BP-110: programs for robots and cells of robots, controllers and machines. Each is the same text a player
## writes, tried by the same rules. See PlanBook, RobotText and CellBench.

const ALL: Dictionary = {
	"BP-096": {"name": "Cartesian pick and place", "tier": 12, "family": "robots", "sort": "robot", "with": ["cartesian_robot", "electric_gripper", "crate"], "purpose": "Carries a lot of pieces from one place to another, one by one.",
		"use": ["The first program for the first robot", "Emptying a tray onto a belt"], "limits": "10 kg and 2.6 m ahead, 1.6 m to each side, only from above. Without room at the tray it waits with the piece in its hand. When LEFT is 0 it waits for a new number.",
		"params": {"lot": [5, 1, 200, "Pieces in a lot"]},
		"text": """
			arm cartesian
			use electric_gripper
			place FEEDER any 2 -1
			place TRAY any 2 1
			input RUN 1
			output BUSY 1
			num LEFT = {lot}
			home
			NEXT:
			wait RUN & LEFT > 0
			on BUSY
			pick FEEDER any
			put TRAY
			off BUSY
			set LEFT = LEFT - 1
			go NEXT""",
		"tests": [["Carries the lot and stops", "TRAY.room=200 FEEDER.room=300 FEEDER=copper_plate*{lot+3} RUN=1 wait={lot*12+20} TRAY?{lot} FEEDER?3 LEFT?0 BUSY?0"], ["Waits without RUN", "FEEDER=copper_plate*3 wait=20 TRAY?0 FEEDER?3 BUSY?0"],
			["?lot>1 Nothing is lost at a full tray", "TRAY.room=1 FEEDER=copper_plate*4 RUN=1 wait=40 TRAY?1 HELD?copper_plate FEEDER?2"]]},
	"BP-097": {"name": "SCARA assembly cell", "tier": 12, "family": "robots", "sort": "cell", "with": ["scara_robot", "assembly_station", "tool_rack", "vacuum_gripper", "assembly_tool"], "purpose": "One quick arm fetches the parts, changes its tool and puts them together.",
		"use": ["Small parts for boards", "Everything an assembler makes, without an assembler"], "limits": "6 kg, 2.1 m around. It uses exactly what the recipe asks. When a part is missing longer than the time allowed it stops with a fault and keeps what it holds.",
		"params": {"patience": [60, 10, 600, "Seconds it waits for a part"]},
		"text": """
			unit STATION machine robot_assemble_cooled_regulator
			unit ARM robot
			arm scara
			use vacuum_gripper
			place REGULATORS any 1 -1
			place SINKS any 2 0
			place PADS any 0 -2
			place STATION assembly_station 1 1
			place RACK tool_rack 0 2
			place FINISHED any 1 0
			input RUN 1
			output READY 1
			num MADE
			home
			NEXT:
			on READY
			wait RUN
			off READY
			change vacuum_gripper at RACK
			pick REGULATORS voltage_regulator x 2 for {patience}s
			put STATION
			pick SINKS heat_sink for {patience}s
			put STATION
			pick PADS thermal_pad for {patience}s
			put STATION
			change assembly_tool at RACK
			work STATION for {patience}s
			change vacuum_gripper at RACK
			pick STATION cooled_regulator for {patience}s
			put FINISHED
			set MADE = MADE + 1
			go NEXT
			RECOVER:
			home
			go NEXT""",
		"tests": [["Puts one together", "RACK=assembly_tool REGULATORS=voltage_regulator*4 SINKS=heat_sink*2 PADS=thermal_pad*2 ARM.RUN=1 wait=8 ARM.RUN=0 wait=80 FINISHED?cooled_regulator REGULATORS?2 SINKS?1 PADS?1 ARM.READY?1 ARM.MADE?1"],
			["A missing part is a fault, not a guess", "RACK=assembly_tool REGULATORS=voltage_regulator*2 ARM.RUN=1 wait={patience+30} ARM?fault FINISHED?0"]]},
	"BP-098": {"name": "Four-axis palletizer", "tier": 12, "family": "robots", "sort": "robot", "with": ["palletizer_robot", "heavy_gripper", "pallet"], "purpose": "Stacks what a belt brings onto two pallets in turn, in rows and layers.",
		"use": ["The end of every line", "Loading for the railway"], "limits": "80 kg with its load, 3 m around, tool always down. FULL1 or FULL2 stays on until somebody took the pallet's pieces away and pressed TAKEN.",
		"params": {"row": [4, 1, 10, "Pieces in a row"], "rows": [2, 1, 8, "Rows in a layer"], "layers": [2, 1, 4, "Layers"]}, "rule": [["row*rows*layers<=160", "A pallet holds 160 pieces"]],
		"text": """
			arm fouraxis
			use heavy_gripper
			place BELT belt 2 0
			place PALLET1 pallet 0 -2
			place PALLET2 pallet 0 2
			input RUN 1
			input TAKEN 2
			output FULL1 1
			output FULL2 2
			num DONE1
			num DONE2
			home
			NEXT:
			repeat {row*rows*layers}
			wait RUN
			pick BELT any
			put PALLET1
			set DONE1 = DONE1 + 1
			end
			on FULL1
			repeat {row*rows*layers}
			wait RUN
			pick BELT any
			put PALLET2
			set DONE2 = DONE2 + 1
			end
			on FULL2
			wait TAKEN
			off FULL1
			off FULL2
			set DONE1 = 0
			set DONE2 = 0
			go NEXT""",
		"tests": [["Fills the first pallet", "PALLET1.room=200 BELT.room=9999 BELT.is=belt BELT=cement_sack*{row*rows*layers+1} RUN=1 wait={row*rows*layers*12+10} PALLET1?{row*rows*layers} FULL1?1 FULL2?0"],
			["Then the second, and waits", "PALLET1.room=200 PALLET2.room=200 BELT.room=9999 BELT.is=belt BELT=cement_sack*{row*rows*layers*2+5} RUN=1 wait={row*rows*layers*24+20} PALLET2?{row*rows*layers} FULL2?1 BELT?5 TAKEN=1 wait=1 FULL1?0"]]},
	"BP-099": {"name": "Six-axis orientation cell", "tier": 12, "family": "robots", "sort": "robot", "with": ["sixaxis_robot", "electric_gripper"], "purpose": "Turns every piece the right way in the air before it goes into the machine through its door.",
		"use": ["Machines that want a part one way round", "Reaching in from the side"], "limits": "20 kg, 2.4 m around. An arm that would have to bend further than its joints go says so when the program is written.",
		"params": {"turn": [90, -180, 180, "Degrees the piece is turned"]},
		"text": """
			arm sixaxis
			use electric_gripper
			place BELT any 1 -1
			place MACHINE machine 2 0
			place REJECT any 0 -1
			point ABOVE 1.2 0 1.4
			point TURNED 1.2 0 1.4 tilt 90 turn {turn}
			input READY 1
			output LOADED 1
			home
			NEXT:
			wait READY
			pick BELT any
			move ABOVE
			move TURNED
			put MACHINE for 10s else REFUSED
			pulse LOADED
			go NEXT
			REFUSED:
			move ABOVE
			put REJECT
			go NEXT""",
		"tests": [["Turns and loads", "MACHINE.is=machine BELT=steel_plate*2 READY=1 wait=30 MACHINE?2 BELT?0"], ["What the machine refuses goes aside", "MACHINE.is=machine MACHINE.room=0 BELT=steel_plate READY=1 wait=40 REJECT?1 MACHINE?0"]]},
	"BP-100": {"name": "Gantry material transfer", "tier": 12, "family": "robots", "sort": "robot", "with": ["gantry_robot", "heavy_gripper", "zone_marker"], "purpose": "Lifts heavy things over a road and only when the road is free.",
		"use": ["Machine casings between two halls", "Everything too heavy for an arm"], "limits": "120 kg. The zone is only kept free of other robots that claim the same number, not of people.",
		"params": {"zone": [1, 1, 99, "Number of the zone marker"]},
		"text": """
			arm gantry
			use heavy_gripper
			place FROM any 1 -1
			place TO any 4 1
			zone ROAD {zone}
			input RUN 1
			output MOVES 1
			num MOVED
			home
			NEXT:
			wait RUN
			pick FROM any
			on MOVES
			claim ROAD
			put TO
			free ROAD
			off MOVES
			set MOVED = MOVED + 1
			go NEXT""",
		"tests": [["Carries heavy machines", "FROM=lathe*2 RUN=1 wait=60 TO?lathe*2 MOVED?2 MOVES?0"], ["Holds on without current", "FROM=lathe RUN=1 wait=5 HELD?lathe power=0 wait=10 HELD?lathe TO?0 lost?0"]]},
	"BP-101": {"name": "Gripper change station", "tier": 12, "family": "robots", "sort": "robot", "with": ["sixaxis_robot", "tool_rack", "electric_gripper", "vacuum_gripper"], "purpose": "Takes the right tool for each of two kinds of pieces and brings the other back.",
		"use": ["One robot for plates and castings", "Cells that make more than one thing"], "limits": "A tool is changed only with an empty hand and only if it lies in the rack; otherwise it stops with a fault. Each change costs about four seconds.",
		"text": """
			arm sixaxis
			place RACK tool_rack 0 -2
			place SHEETS any 1 -1
			place BLOCKS any 1 1
			place OUT any 2 0
			input WANT_SHEET 1
			input WANT_BLOCK 2
			output BUSY 1
			num CHANGES
			home
			NEXT:
			off BUSY
			wait WANT_SHEET | WANT_BLOCK
			on BUSY
			if WANT_SHEET
			change vacuum_gripper at RACK
			pick SHEETS any for 10s else NEXT
			else
			change electric_gripper at RACK
			pick BLOCKS any for 10s else NEXT
			end
			put OUT
			set CHANGES = CHANGES + 1
			go NEXT""",
		"tests": [["Changes between the two", "tool=electric_gripper RACK=vacuum_gripper SHEETS=steel_sheet BLOCKS=steel_ingot WANT_SHEET=1 wait=9 TOOL?vacuum_gripper RACK?electric_gripper WANT_SHEET=0 wait=8 OUT?steel_sheet WANT_BLOCK=1 wait=16 TOOL?electric_gripper OUT?steel_ingot"],
			["No tool, no work", "RACK=0 WANT_SHEET=1 SHEETS=steel_sheet wait=10 ARM?fault SHEETS?1"]]},
	"BP-102": {"name": "Vacuum pick monitor", "tier": 12, "family": "robots", "sort": "robot", "with": ["scara_robot", "vacuum_gripper"], "purpose": "Knows whether it really holds what it should, tries again, and says so when it does not work.",
		"use": ["Thin sheets that stick together", "Places where nobody watches"], "limits": "A vacuum holds two seconds without current, then the piece falls and LOST tells it. What fell lies at the foot of the robot.",
		"params": {"tries": [3, 1, 9, "Tries before the alarm"]},
		"text": """
			arm scara
			use vacuum_gripper
			place STACK any 1 -1
			place OUT any 1 1
			input RUN 1
			output ALARM 1
			output HAS_IT 2
			num TRIES
			num FELL
			home
			NEXT:
			off HAS_IT
			set TRIES = 0
			wait RUN
			AGAIN:
			if TRIES >= {tries}
			on ALARM
			wait !RUN
			off ALARM
			go NEXT
			end
			set TRIES = TRIES + 1
			pick STACK any for 3s else AGAIN
			on HAS_IT
			put OUT
			go NEXT
			RECOVER:
			if LOST
			set FELL = FELL + 1
			end
			home
			if HOLDS
			put OUT
			end
			go NEXT""",
		"tests": [["Carries while there is something", "STACK=steel_sheet*3 RUN=1 wait={tries*3+25} OUT?3 ALARM?1"], ["Says when nothing comes", "RUN=1 wait={tries*3+5} ALARM?1 RUN=0 wait=1 ALARM?0"],
			["A lost piece is counted, not forgotten", "STACK=steel_sheet RUN=1 wait=2 HELD?steel_sheet power=0 wait=3 HELD?0 lost?1 power=1 reset^ wait=1 FELL?1 OUT?0"]]},
	"BP-103": {"name": "Robot homing routine", "tier": 12, "family": "robots", "sort": "robot", "with": ["cartesian_robot"], "purpose": "Finds its home slowly before anything else, and tells the others when it knows where it is.",
		"use": ["The beginning of every program", "After each loss of current"], "limits": "Without a home nothing else is allowed to move. When the home switch does not answer for ten seconds it stops with a fault. Looking for home goes at a third of the speed.",
		"params": {"round": [3, 1, 50, "Times it checks its home again"]},
		"text": """
			arm cartesian
			point CORNER1 0.6 -1.4 1.4
			point CORNER2 2.4 1.4 1.4
			input RUN 1
			output KNOWS 1
			num CHECKS
			off KNOWS
			home
			on KNOWS
			wait RUN
			repeat {round}
			move CORNER1
			move CORNER2
			home
			set CHECKS = CHECKS + 1
			end
			stop
			RECOVER:
			off KNOWS
			home
			on KNOWS""",
		"tests": [["Finds home and says so", "wait=10 KNOWS?1 HOMED?1 RUN=1 wait={round*14+5} CHECKS?{round} ARM?done"], ["Moves nowhere without a home switch", "power=0 wait=1 home=0 power=1 reset^ wait=12 ARM?fault KNOWS?0"],
			["Forgets where it is without current", "wait=10 KNOWS?1 power=0 wait=2 HOMED?0 KNOWS?0 power=1 reset^ wait=10 HOMED?1 KNOWS?1"]]},
	"BP-104": {"name": "Robot collision-zone interlock", "tier": 12, "family": "robots", "sort": "cell", "with": ["plc_cpu", "plc_inputs", "plc_outputs", "cartesian_robot"], "purpose": "A controller lets only one of two arms into the room they share, and by turns.",
		"use": ["Two robots over one belt", "Robots of two halls that cannot see each other's zones"], "limits": "The controller only gives leave; the arm waits for it. If the controller stops, both signals are low and no arm goes in again.",
		"params": {"pause": [5, 1, 10, "Tenths of a second between two arms"]},
		"text": """
			unit LINE plc
			in WANT1 1.1
			in WANT2 1.2
			in INSIDE1 1.3
			in INSIDE2 1.4
			out MAY1 2.1
			out MAY2 2.2
			bit LAST2
			bit FREE
			FREE = !INSIDE1 & !INSIDE2 & !MAY1 & !MAY2
			CLEAR on {pause*100}ms if FREE
			MAY1 set if CLEAR & WANT1 & (LAST2 | !WANT2)
			MAY2 set if CLEAR & WANT2 & !MAY1
			LAST2 set if INSIDE2
			LAST2 reset if INSIDE1
			MAY1 reset if fall(INSIDE1) | !WANT1 & !INSIDE1
			MAY2 reset if fall(INSIDE2) | !WANT2 & !INSIDE2
			unit ONE robot
			arm cartesian
			use electric_gripper
			place MINE any 1 1
			place MIDDLE any 2 0
			input MAY 1
			output WANT 1
			output INSIDE 2
			home
			NEXT:
			pick MINE any
			on WANT
			wait MAY
			on INSIDE
			put MIDDLE
			home
			off INSIDE
			off WANT
			wait !MAY
			go NEXT
			unit TWO robot
			arm cartesian
			use electric_gripper
			place OTHERS any 1 1
			place MIDDLE any 2 0
			input MAY 1
			output WANT 1
			output INSIDE 2
			home
			NEXT:
			pick OTHERS any
			on WANT
			wait MAY
			on INSIDE
			put MIDDLE
			home
			off INSIDE
			off WANT
			wait !MAY
			go NEXT
			wire ONE.WANT LINE.WANT1
			wire ONE.INSIDE LINE.INSIDE1
			wire TWO.WANT LINE.WANT2
			wire TWO.INSIDE LINE.INSIDE2
			wire LINE.MAY1 ONE.MAY
			wire LINE.MAY2 TWO.MAY""",
		"tests": [["Both get their turn", "MINE=copper_plate*3 OTHERS=iron_plate*3 wait=140 MIDDLE?copper_plate*3+iron_plate*3"],
			["Never both inside", "MINE=copper_plate*3 OTHERS=iron_plate*3 wait=2 ONE.INSIDE?1 TWO.INSIDE?0 LINE.MAY2?0 wait={pause/10+5} TWO.INSIDE?1 ONE.INSIDE?0 LINE.MAY1?0"]]},
	"BP-105": {"name": "Robot waypoint sequence", "tier": 12, "family": "robots", "sort": "robot", "with": ["sixaxis_robot", "teach_pendant"], "purpose": "Goes along a row of taught points, straight or the quick way, as often as told.",
		"use": ["Carrying something around a corner", "Showing what an arm can reach"], "limits": "Between two points it goes the shortest way for its joints; \"line\" goes straight but slower. A point it cannot reach is refused when the program is loaded.",
		"params": {"times": [3, 1, 99, "Rounds"], "straight": [1, 0, 1, "The last part of the way", ["the quick way", "straight"]]},
		"text": """
			arm sixaxis
			point P1 1.4 -1 1.5
			point P2 1.6 0 1.7 tilt 45
			point P3 1.4 1 1.5
			point P4 1.2 0 1.2
			input RUN 1
			output AT_END 1
			num ROUNDS
			home
			wait RUN
			repeat {times}
			move P1
			move P2
			move P3
			?straight==1 line P4
			?straight==0 move P4
			set ROUNDS = ROUNDS + 1
			end
			home
			on AT_END""",
		"tests": [["Goes round and comes home", "RUN=1 wait={times*12+20} ROUNDS?{times} AT_END?1 ARM?done"], ["Waits to be told", "wait=10 ROUNDS?0 ARM?works"]]},
	"BP-106": {"name": "Robot PCB placement program", "tier": 12, "family": "robots", "sort": "cell", "with": ["scara_robot", "assembly_station", "vacuum_gripper", "assembly_tool", "tool_rack"], "purpose": "Puts the parts of a board onto it, each exactly once, and solders it.",
		"use": ["Input boards for controllers", "Boards in small numbers without a placing machine"], "limits": "Every part on the board came out of a feeder: what is counted as used is gone there. A missing part stops it before the board is soldered.",
		"text": """
			unit BENCH machine robot_assemble_input_board
			unit ARM robot
			arm scara
			use vacuum_gripper
			place BOARDS any 1 -1
			place CHIPS any 2 0
			place GATES any 0 -2
			place PASTE any 0 -1
			place BENCH assembly_station 1 1
			place RACK tool_rack 0 2
			place OUT any 1 0
			output SHORT 1
			num PLACED
			home
			NEXT:
			pick BOARDS copper_clad_board
			put BENCH
			pick PASTE solder_paste for 20s else LACKS
			put BENCH
			pick CHIPS isolator_chip x 4 for 20s else LACKS
			put BENCH
			set PLACED = PLACED + 4
			pick GATES ic_schmitt x 2 for 20s else LACKS
			put BENCH
			set PLACED = PLACED + 2
			change assembly_tool at RACK
			work BENCH for 20s else LACKS
			change vacuum_gripper at RACK
			pick BENCH input_board
			put OUT
			go NEXT
			LACKS:
			on SHORT
			fail "a part is missing\"""",
		"tests": [["Every part is used once", "RACK=assembly_tool BOARDS=copper_clad_board CHIPS=isolator_chip*8 GATES=ic_schmitt*4 PASTE=solder_paste*2 wait=90 OUT?input_board CHIPS?4 GATES?2 PASTE?1 BOARDS?0 ARM.PLACED?6 BENCH?0 BENCH.in?0"],
			["Stops before it solders rubbish", "RACK=assembly_tool BOARDS=copper_clad_board CHIPS=isolator_chip*4 PASTE=solder_paste wait=60 ARM?fault OUT?0"]]},
	"BP-107": {"name": "Robot inspection cell", "tier": 12, "family": "robots", "sort": "cell", "with": ["inspection_robot", "camera_tool", "scara_robot", "fixture_table"], "purpose": "One arm looks, the other sorts: good to the left, everything else to the right.",
		"use": ["Boards before they are built in", "Goods for a customer who counts"], "limits": "The camera knows whether it is the right thing and, for a board, whether its design passed its tests. It does not measure.",
		"text": """
			unit EYE robot
			arm inspection
			use camera_tool
			place TABLE any 1 0
			input LOOK 1
			output SEEN 1
			output FINE 2
			home
			NEXT:
			wait LOOK
			look TABLE microcontroller
			if GOOD
			on FINE
			else
			off FINE
			end
			on SEEN
			wait !LOOK
			off SEEN
			go NEXT
			unit HAND robot
			arm scara
			use electric_gripper
			place SOURCE any 1 -1
			place TABLE any 1 0
			place PASS any 1 1
			place REJECT any 0 2
			point AWAY 0.4 -1 1.2
			input SEEN 1
			input FINE 2
			output LOOK 1
			num PASSED
			num BAD
			home
			NEXT:
			pick SOURCE any
			put TABLE
			move AWAY
			on LOOK
			wait SEEN for 30s
			if FINE
			pick TABLE any
			put PASS
			set PASSED = PASSED + 1
			else
			pick TABLE any
			put REJECT
			set BAD = BAD + 1
			end
			off LOOK
			wait !SEEN
			go NEXT
			wire HAND.LOOK EYE.LOOK
			wire EYE.SEEN HAND.SEEN
			wire EYE.FINE HAND.FINE""",
		"tests": [["Sorts by what it sees", "SOURCE=microcontroller*2+ic_and HAND.BAD?0 wait=90 PASS?microcontroller*2 REJECT?ic_and HAND.PASSED?2 HAND.BAD?1 TABLE?0"]]},
	"BP-108": {"name": "Robot machine tending", "tier": 12, "family": "robots", "sort": "cell", "with": ["sixaxis_robot", "heavy_gripper", "machine_interface", "industrial_press"], "purpose": "Loads a machine through its door and empties it, never while it works.",
		"use": ["A press that runs through the night", "Every machine with a door"], "limits": "It asks the machine interface before each reach. While RUN is high the arm stays outside. When finished pieces cannot leave, the next ones do not go in.",
		"params": {"batch": [2, 1, 10, "Pieces loaded at a time"]},
		"text": """
			unit PRESS machine mounting_rail
			unit ARM robot
			arm sixaxis
			use heavy_gripper
			place RAW any 1 -1
			place PRESS machine 2 0
			place OUT any 1 1
			point OUTSIDE 1 0 1.5
			input RUNS 1
			input HAS_WORK 2
			output HOLD 1
			num LOADS
			home
			NEXT:
			wait !RUNS & !HAS_WORK
			on HOLD
			wait !RUNS
			repeat {batch}
			pick RAW steel_sheet for 5s else ENOUGH
			put PRESS
			end
			set LOADS = LOADS + 1
			ENOUGH:
			move OUTSIDE
			off HOLD
			pause 1s
			wait !HAS_WORK & !RUNS
			on HOLD
			pause 200ms
			EMPTY:
			pick PRESS mounting_rail x 4 for 500ms else CLEAN
			put OUT
			go EMPTY
			CLEAN:
			move OUTSIDE
			off HOLD
			go NEXT
			wire PRESS.RUN ARM.RUNS
			wire PRESS.INPUT ARM.HAS_WORK
			wire ARM.HOLD PRESS.STOP""",
		"tests": [["Loads, waits, empties", "RAW=steel_sheet*{batch} OUT.room=400 wait={batch*30+60} RAW?0 OUT?{batch*4} PRESS?0"], ["Keeps out while it works", "PRESS=steel_sheet*20 RAW=steel_sheet*9 wait=3 ARM.LOADS?0 RAW?9"]]},
	"BP-109": {"name": "Robot recovery routine", "tier": 12, "family": "robots", "sort": "robot", "with": ["cartesian_robot", "electric_gripper", "push_button_station"], "purpose": "After a loss of current it goes home, brings back what it still holds, and goes on.",
		"use": ["Every hall whose current fails now and then", "Cells that run alone at night"], "limits": "It never moves by itself after a fault: somebody has to press RESET. A piece is in its hand, at its old place or at its new one, never in two of them.",
		"text": """
			arm cartesian
			use electric_gripper
			place FROM any 2 -1
			place TO any 2 1
			input RUN 1
			input RESET 2
			output OK 1
			output HELP 2
			num MOVED
			num SAVED
			home
			NEXT:
			on OK
			wait RUN
			pick FROM any
			put TO for 20s else NO_ROOM
			set MOVED = MOVED + 1
			go NEXT
			NO_ROOM:
			back
			on HELP
			pause 5s
			off HELP
			go NEXT
			RECOVER:
			home
			if HOLDS
			back
			set SAVED = SAVED + 1
			end
			go NEXT""",
		"tests": [["Brings back what it held", "FROM=copper_plate*3 RUN=1 wait=6 HELD?copper_plate power=0 wait=2 ARM?fault OK?0 power=1 RESET=1 RUN=0 RESET=0 wait=14 FROM?3 TO?0 HELD?0 SAVED?1 OK?1"],
			["Goes on after it", "FROM=copper_plate*3 RUN=1 wait=6 power=0 wait=2 power=1 RESET=1 RESET=0 wait=70 TO?3 FROM?0 lost?0"], ["Does not move by itself", "FROM=copper_plate RUN=1 wait=6 power=0 wait=2 power=1 wait=10 ARM?fault HELD?copper_plate"],
			["No room at the end", "TO.room=0 FROM=copper_plate RUN=1 wait=33 FROM?1 HELP?1"]]},
	"BP-110": {"name": "Integrated controller and robot production cell", "tier": 12, "family": "robots", "sort": "cell", "with": ["plc_cpu", "plc_inputs", "plc_outputs", "hmi_panel", "scara_robot", "sixaxis_robot", "assembly_station"], "purpose": "A whole cell: a controller that leads, an arm that builds, another that brings and stacks.",
		"use": ["Cooled regulators from parts to pallet", "The pattern for every cell after it"], "limits": "Stops after the piece it is working on. Every part is in a store, a hand, a machine or finished. After a restart of the world it goes on where it was.",
		"params": {"lot": [3, 1, 20, "Pieces in a lot"]},
		"text": """
			unit LINE plc
			in READY 1.1
			in DONE 1.2
			in STACKED 1.3
			out BUILD 2.1
			out TAKE 2.2
			key START "Start a lot"
			key HALT "Stop after this piece"
			num MADE
			bit RUN
			bit WAITS
			RUN set if START & READY
			MADE = 0 if rise(START) & !RUN
			RUN reset if HALT | MADE >= {lot}
			BUILD set if RUN & READY & !WAITS & !TAKE
			BUILD reset if !READY
			TAKE set if DONE
			WAITS set if DONE
			MADE = MADE + 1 if rise(STACKED)
			TAKE reset if STACKED
			WAITS reset if STACKED
			alarm SLOW if RUN & T_SLOW "A piece takes too long"
			T_SLOW on 120s if RUN & !STACKED
			show MADE "Made of this lot"
			lamp RUN "Works"
			unit STATION machine robot_assemble_cooled_regulator
			unit BUILDER robot
			arm scara
			use vacuum_gripper
			place PARTS any 1 -1
			place STATION assembly_station 1 1
			place RACK tool_rack 0 2
			input GO 1
			input GONE 2
			output READY 1
			output DONE 2
			home
			NEXT:
			on READY
			wait GO
			off READY
			change vacuum_gripper at RACK
			pick PARTS voltage_regulator x 2
			put STATION
			pick PARTS heat_sink
			put STATION
			pick PARTS thermal_pad
			put STATION
			change assembly_tool at RACK
			work STATION
			change vacuum_gripper at RACK
			on DONE
			wait GONE
			off DONE
			go NEXT
			unit STACKER robot
			arm sixaxis
			use electric_gripper
			place STATION assembly_station 1 -1
			place PALLET any 1 1
			input GO 1
			output STACKED 1
			home
			NEXT:
			wait GO
			pick STATION cooled_regulator
			put PALLET
			on STACKED
			wait !GO
			off STACKED
			go NEXT
			wire BUILDER.READY LINE.READY
			wire BUILDER.DONE LINE.DONE
			wire STACKER.STACKED LINE.STACKED
			wire LINE.BUILD BUILDER.GO
			wire LINE.TAKE STACKER.GO
			wire STACKER.STACKED BUILDER.GONE""",
		"tests": [["Makes a lot and stops", "RACK=assembly_tool PARTS.room=2000 PARTS=voltage_regulator*{lot*2}+heat_sink*{lot}+thermal_pad*{lot} wait=5 LINE.START^ wait={lot*45+30} PALLET?cooled_regulator*{lot} PARTS?0 LINE.MADE?{lot} LINE.RUN?0"],
			["Goes on after saving", "RACK=assembly_tool PARTS=voltage_regulator*2+heat_sink+thermal_pad wait=5 LINE.START^ wait=8 save wait=60 PALLET?cooled_regulator PARTS?0"],
			["Stops after the piece", "RACK=assembly_tool PARTS.room=2000 PARTS=voltage_regulator*8+heat_sink*4+thermal_pad*4 wait=5 LINE.START^ wait=8 LINE.HALT^ wait=70 PALLET?1 LINE.RUN?0"]]},
}
