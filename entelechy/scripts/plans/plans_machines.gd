class_name PlansMachines
extends RefCounted
## BP-204 to BP-210: machines put together from drives, circuits, machine tools, robots and controllers. A closed plan
## can be built at the assembly bench out of what is in it, and works on a machine stand. See PlanBook and CellBench.

const ALL: Dictionary = {
	"BP-204": {"name": "Custom motor-gearbox unit", "tier": 18, "family": "machines", "sort": "machine", "with": ["machine_bench", "machine_stand", "drive_kit", "precision_gear"], "purpose": "A motor, a ratio and a shaft: what it turns and what it bears.",
		"use": ["Anything that wants to turn slowly and strongly"], "limits": "A ratio of ten gives ten times the torque at a tenth of the speed, less what the gears lose. Asked for more than two and a half times its torque it stands, gets hot and switches itself off.",
		"params": {"kw": [2, 1, 11, "Motor, kW"], "ratio": [10, 1, 60, "Ratio, 1 to"]},
		"text": """
			unit D drive
			motor M {kw} kW 1450 rpm
			gearbox 1:{ratio} 94 %
			shaft
			wire STAND.IN1 D.M
			wire STAND.IN2 D.M.REV
			wire D.RUNS STAND.OUT1
			wire D.TRIP STAND.OUT2
			""",
		"tests": [["Its speed is that of the motor by the ratio", "STAND.IN1=1 wait=3 D.RPM?{1450/ratio}~{80/ratio+1} STAND.OUT1?1"], ["Under its load a little slower", "D.LOAD={kw*6*ratio} STAND.IN1=1 wait=5 D.RPM?<{1450/ratio} D.RPM?>{1200/ratio-1} D.TRIP?0"], ["What goes in is work or heat", "D.LOAD={kw*5*ratio} STAND.IN1=1 wait=20 D.KJ_OUT?>{kw*10} D.KJ_HEAT?>1"],
			["Backwards", "STAND.IN2=1 STAND.IN1=1 wait=3 D.RPM?<0"], ["Far too much: it stands and saves itself", "D.LOAD={kw*60*ratio} STAND.IN1=1 wait=3 D.RPM?0 wait=60 STAND.OUT2?1"], ["No current", "STAND.IN1=1 wait=3 STAND.power=0 wait=5 D.RPM?0"]]},
	"BP-205": {"name": "Custom linear actuator", "tier": 18, "family": "machines", "sort": "machine", "with": ["machine_bench", "machine_stand", "drive_kit", "ball_screw", "linear_rail", "plc_cpu"], "purpose": "Goes out and back by a screw, stops at both ends and stays where it is without current.",
		"use": ["A gate", "A stop on a belt"], "limits": "Force and speed share the power of the motor through the pitch. The controller switches the motor off at its end; if it did not, the nut would stand against it until the motor saves itself.",
		"params": {"pitch": [5, 1, 20, "Pitch, mm"], "way": [400, 50, 1500, "Way, mm"], "load": [500, 0, 5000, "Load, N"]}, "rule": [["load*pitch<25001", "Too much for this motor: a finer pitch"]],
		"text": """
			unit D drive
			motor M 0.75 kW 1450 rpm
			gearbox 1:3 95 %
			screw {pitch} mm {way} mm
			unit C plc
			in GO_OUT 1.1
			in HOME 1.2
			in AT_END 1.3
			in TRIP 1.4
			out MOTOR 2.1
			out BACK 2.2
			out OUT_THERE 2.3
			MOTOR = ((GO_OUT & !AT_END) | (!GO_OUT & !HOME)) & !TRIP
			BACK = !GO_OUT
			OUT_THERE = AT_END
			wire STAND.IN1 C.GO_OUT
			wire D.HOME C.HOME
			wire D.END C.AT_END
			wire D.TRIP C.TRIP
			wire C.MOTOR D.M
			wire C.BACK D.M.REV
			wire C.OUT_THERE STAND.OUT1
			wire C.TRIP STAND.OUT2
			""",
		"tests": [["Out, and it stops there", "D.LOAD={load} STAND.IN1=1 wait={way*8/pitch/10+4} D.END?1 STAND.OUT1?1 D.MMS?0~0.5 D.TRIP?0"], ["Back again", "STAND.IN1=1 wait={way*8/pitch/10+4} STAND.IN1=0 wait={way*8/pitch/10+4} D.HOME?1 D.MMS?0~0.5"], ["It stays without current", "STAND.IN1=1 wait=1 STAND.power=0 wait=1 D.MMS?0 D.MM?>1 STAND.power=1 wait={way*8/pitch/10+4} D.END?1"],
			["Too heavy: it does not go", "D.LOAD=400000 STAND.IN1=1 wait=3 D.MM?<1 wait=60 D.TRIP?1 STAND.OUT2?1"]]},
	"BP-206": {"name": "Custom hydraulic press", "tier": 18, "family": "machines", "sort": "machine", "with": ["machine_bench", "machine_stand", "press_frame", "hydraulic_unit", "hydraulic_cylinder", "plc_cpu"], "purpose": "Frame, pump, cylinder and controller in one: panels out of sheets, one after the other.",
		"use": ["A press where there is no room for a hall of pipes"], "limits": "It makes what its cylinder has the force for and nothing else. Without enough pressure the ram stands on the piece and the controller calls for help.",
		"params": {"bore": [125, 80, 200, "Bore, mm"], "bar": [160, 60, 190, "Pressure, bar"]}, "rule": [["bore*bore*bar>1500000", "Not enough force for a panel"]],
		"text": """
			unit H oil 60
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK {bar} bar
			valve V P TANK A B idle
			cylinder RAM A B {bore} {bore/2} 200 mm
			wall RAM 150 mm
			press TABLE RAM IN OUT pressed_panel
			unit C plc
			in GO 1.1
			in PART 1.2
			in HOME 1.3
			in MET 1.4
			in DONE 1.5
			out PUMP 2.1
			out DOWN 2.2
			out UP 2.3
			out STUCK 2.4
			bit BUSY
			BUSY set if GO & PART & HOME & !STUCK
			BUSY reset if DONE | SLOW
			SLOW on 60s if BUSY
			PUMP = GO | !HOME
			DOWN = BUSY & !DONE
			UP = !BUSY & !HOME
			STUCK set if SLOW
			STUCK reset if !GO
			wire STAND.IN1 C.GO
			wire H.TABLE.PART C.PART
			wire H.RAM.HOME C.HOME
			wire H.RAM.MET C.MET
			wire H.TABLE.DONE C.DONE
			wire C.PUMP H.PUMP
			wire C.DOWN H.V.A
			wire C.UP H.V.B
			wire C.BUSY STAND.OUT1
			wire C.STUCK STAND.OUT2
			""",
		"tests": [["Three sheets, three panels", "IN=steel_sheet*3 STAND.IN1=1 wait=170 OUT?pressed_panel*3 IN?0 STAND.OUT2?0"], ["Nothing under it: it rests", "STAND.IN1=1 wait=10 H.RAM.HOME?1 STAND.OUT1?0"], ["Not enough pressure: it says so", "IN=steel_sheet H.RV.SET=20 STAND.IN1=1 wait=90 OUT?0 STAND.OUT2?1"], ["Saved in the stroke", "IN=steel_sheet STAND.IN1=1 wait=3 save wait=60 OUT?pressed_panel*1"]]},
	"BP-207": {"name": "Custom pneumatic pick cell", "tier": 18, "family": "machines", "sort": "machine", "with": ["machine_bench", "machine_stand", "air_compressor", "air_jaws", "air_cylinder", "plc_cpu"], "purpose": "Its own compressor, an arm that slides and jaws that close: takes things over, one by one.",
		"use": ["Between two belts that do not meet"], "limits": "It waits until there is enough air to hold on to a piece. Without air the jaws open; what they held lies on the floor.",
		"params": {"way": [600, 200, 1200, "Way, mm"]},
		"text": """
			unit A air
			compressor COMP AIR P 250 l/min 8 bar 2.2 kW
			vessel T P 20 l
			gauge G P
			valve ARM_V P AIR A B spring
			valve3 JAW_V P AIR G
			cylinder ARM A B 32 12 {way} mm
			jaws HAND G ARM IN OUT 4 bar
			unit C plc
			in GO 1.1
			in HOME 1.2
			in THERE 1.3
			in HELD 1.4
			in BAR 3.1 analog
			out COMP 2.1
			out CARRY 2.2
			out GRIP 2.3
			bit ENOUGH
			ENOUGH set if BAR > 60%
			ENOUGH reset if BAR < 45%
			COMP set if BAR < 65%
			COMP reset if BAR > 75%
			REST off 1s if THERE
			GRIP set if GO & HOME & ENOUGH & !REST
			GRIP reset if THERE
			CARRY = HELD & (GRIP | !HOME)
			wire STAND.IN1 C.GO
			wire A.ARM.HOME C.HOME
			wire A.ARM.END C.THERE
			wire A.HAND.HELD C.HELD
			wire A.G C.BAR
			wire C.COMP A.COMP
			wire C.CARRY A.ARM_V.A
			wire C.GRIP A.JAW_V.A
			wire C.CARRY STAND.OUT1
			wire C.ENOUGH STAND.OUT2
			""",
		"tests": [["It takes three over", "IN=copper_plate*3 A.T.BAR=7 STAND.IN1=1 wait=60 OUT?copper_plate*3 IN?0 A.FELL?0"], ["From an empty tank it fills first", "IN=copper_plate STAND.IN1=1 wait=5 OUT?0 STAND.OUT2?0 wait=80 OUT?1"], ["Nothing there: it waits", "A.T.BAR=7 STAND.IN1=1 wait=10 A.ARM.HOME?1 OUT?0"], ["The current goes on the way: the jaws open", "IN=copper_plate A.T.BAR=7 STAND.IN1=1 wait=0.4 A.HAND.HELD?1 STAND.power=0 wait=5 A.HAND.HELD?0 OUT?0"]]},
	"BP-208": {"name": "Custom precision conveyor drive", "tier": 18, "family": "machines", "sort": "machine", "with": ["machine_bench", "machine_stand", "drive_kit", "conveyor", "plc_cpu"], "purpose": "A belt that brings exactly as many things as were asked for, at the speed that was asked for.",
		"use": ["Before a machine that wants one at a time", "Counting"], "limits": "It counts what leaves the belt. Things lie forty centimetres apart, so its speed says how many come in a minute; where the end is full the belt keeps them.",
		"params": {"many": [5, 1, 20, "Things at a time"], "ratio": [15, 5, 60, "Ratio, 1 to"], "speed": [100, 30, 100, "Speed, %"]},
		"text": """
			unit D drive
			motor M 0.75 kW 1450 rpm
			gearbox 1:{ratio} 94 %
			belt 100 mm 2 m IN OUT
			unit C plc
			in GO 1.1
			in COUNT 5.1 count
			out MOTOR 2.1
			out READY 2.2
			out SPEED 4.1 signal
			num UNTIL
			bit RUN
			UNTIL = COUNT + {many} if rise(GO)
			RUN set if rise(GO)
			RUN reset if COUNT >= UNTIL
			MOTOR = RUN
			SPEED = {speed}%
			READY = !RUN
			wire STAND.IN1 C.GO
			wire D.COUNT C.COUNT
			wire C.MOTOR D.M
			wire C.SPEED D.M.SPEED
			wire C.READY STAND.OUT1
			""",
		"tests": [["As many as were asked for", "IN=copper_plate*{many*2} STAND.IN1=1 wait={many*ratio/10+40} STAND.IN1=0 OUT?{many} STAND.OUT1?1 D.RUNS?0"], ["And again", "IN=copper_plate*{many*2} STAND.IN1=1 wait={many*ratio/10+40} STAND.IN1=0 wait=1 STAND.IN1=1 wait={many*ratio/10+40} OUT?{many*2}"], ["Its speed is that of drum and ratio", "STAND.IN1=1 wait=3 D.RPM?{1450/ratio*speed/100}~{100/ratio+2}"],
			["Nothing comes: it waits and does not count", "STAND.IN1=1 wait=20 OUT?0 STAND.OUT1?0"]]},
	"BP-209": {"name": "Custom CNC machine cell", "tier": 18, "family": "machines", "sort": "machine", "with": ["machine_bench", "machine_stand", "cnc_mill", "measuring_station", "hydraulic_unit", "hydraulic_cylinder", "plc_cpu"], "purpose": "Spindle, axes, a clamp with its own oil and a controller: plates with holes, piece after piece, each one measured.",
		"use": ["A machine tool for one part"], "limits": "It only does what is written in it: a cut that leaves the block, a hole deeper than the drill or a tool that is not there stop it before anything is spoiled. A part that is out of measure goes into the bin.",
		"params": {"w": [100, 60, 200, "Width, mm"], "h": [80, 60, 200, "Height, mm"], "t": [10, 5, 30, "Thickness, mm"]},
		"text": """
			unit M mill
			block steel {w+4} {h+4} {t+2}
			make plate steel width={w} height={h} thickness={t} holes=4 hole=9 edge=15
			from IN
			to TRAY
			tool 1 end_mill
			tool 2 twist_drill
			clamp
			T1
			face 2
			outline {w} {h} {t}
			T2
			hole 15 15 9 {t}
			hole {w-15} 15 9 {t}
			hole 15 {h-15} 9 {t}
			hole {w-15} {h-15} 9 {t}
			release
			unit G gauge
			make plate steel width={w} height={h} thickness={t} holes=4 hole=9 edge=15
			from TRAY
			to OUT
			bad BIN
			check
			unit H oil 50
			pump PUMP TANK P 10 l/min 200 bar 4 kW
			relief RV P TANK 100 bar
			valve V P TANK A B spring
			cylinder JAW A B 50 28 100 mm
			wall JAW 60 mm
			unit C plc
			in GO 1.1
			in READY 1.2
			in ALARM 3.1 analog
			out START 2.1
			out PUMP 2.2
			out FAULT 2.3
			out MEASURE 2.4
			PUMP = GO | !READY
			START = GO & READY & !FAULT
			FAULT = ALARM > 0 & ALARM != 1
			MEASURE = GO
			wire STAND.IN1 C.GO
			wire STAND.IN2 M.RESET
			wire M.READY C.READY
			wire M.ALARM C.ALARM
			wire C.START M.START
			wire C.MEASURE G.START
			wire C.PUMP H.PUMP
			wire M.CLAMP H.V.A
			wire H.JAW.TIGHT M.CLAMPED
			wire M.RUN STAND.OUT1
			wire C.FAULT STAND.OUT2
			""",
		"tests": [["A part out of a block", "IN=steel_stock*8 STAND.IN1=1 wait=600 OUT?>0 BIN?0 STAND.OUT2?0"], ["No material: no part, and no fault", "STAND.IN1=1 wait=10 OUT?0 STAND.OUT2?0"], ["The drill is missing: it refuses", "IN=steel_stock*40 M.T2=-1 STAND.IN1=1 wait=600 M.ALARM?3 STAND.OUT2?1 OUT?0"], ["Worn tools: the part is found out", "IN=steel_stock*8 M.T1=900 STAND.IN1=1 wait=600 OUT?0 BIN?>0"], ["No oil: no cut", "IN=steel_stock*40 H.TANK=0 STAND.IN1=1 wait=20 M.ALARM?2 STAND.OUT2?1 M.SPIN?0"]]},
	"BP-210": {"name": "Custom machine manufacturing cell", "tier": 18, "family": "machines", "sort": "machine", "with": ["machine_bench", "machine_stand", "cnc_mill", "palletizer_robot", "plc_cpu"], "purpose": "A mill makes the plates, a robot brings them, and at the assembly bench stands the next machine.",
		"use": ["Machines that make machines"], "limits": "It makes the plates itself; rails, bolts, contacts and the switch box have to be brought to the bench. Nothing is made while the last machine still stands there.",
		"text": """
			unit M mill
			block steel 204 124 12
			make plate steel width=200 height=120 thickness=10 holes=4 hole=9 edge=20
			from IN
			to TRAY
			tool 1 end_mill
			tool 2 twist_drill
			clamp
			T1
			face 2
			outline 200 120 10
			T2
			hole 20 20 9 10
			hole 180 20 9 10
			hole 20 100 9 10
			hole 180 100 9 10
			release
			unit BENCH machine machine_stand
			unit ARM robot
			arm fouraxis
			use heavy_gripper
			place TRAY any 2 -1
			place BENCH any 2 1
			place OUT any 2 0
			input GO 1
			home
			NEXT:
			wait GO
			pick TRAY machine_plate for 5s else CLEAR
			put BENCH
			go NEXT
			CLEAR:
			pick BENCH machine_stand for 2s else NEXT
			put OUT
			go NEXT
			unit C plc
			in GO 1.1
			in READY 1.2
			in ALARM 3.1 analog
			out START 2.1
			out ROBOT 2.2
			out FAULT 2.3
			START = GO & READY
			ROBOT = GO
			FAULT = ALARM > 1
			wire STAND.IN1 C.GO
			wire M.READY C.READY
			wire M.ALARM C.ALARM
			wire C.START M.START
			wire C.ROBOT ARM.GO
			wire C.FAULT STAND.OUT2
			wire BENCH.RUN STAND.OUT1
			""",
		"tests": [["A second machine", "IN=steel_stock*8 BENCH=frame_rail*8+electrical_enclosure+coined_contact*8+steel_bolt*16 STAND.IN1=1 wait=900 OUT?machine_stand*1 IN?0"]]},
}
