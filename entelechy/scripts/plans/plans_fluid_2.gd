class_name PlansFluid2
extends RefCounted
## The book of `plans_fluid.gd` goes on here.

const ALL: Dictionary = {
	"BP-172": {"name": "Pneumatic sorting cell", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_gate", "air_valve", "item_reader", "plc_cpu"], "purpose": "Sends the chosen kind to the right and everything else to the left, and moves the gate only when nothing passes.",
		"use": ["Two kinds on one belt"], "limits": "The kind is known by the reader before the gate. While the gate is on its way nothing passes it, so nothing goes to the wrong side; without air it stays where it was and the belt has to wait.",
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 50 l
			gauge G P
			valve V P AIR A B spring
			cylinder ROD A B 32 12 200 mm
			gate D ROD BELT LEFT RIGHT
			unit READER store 1
			unit PLC plc
			in BAR 1.1 analog
			in MINE 1.2
			in HOME 1.3
			in END 1.4
			switch ON "On"
			out AIR_ON 2.1
			out OVER 2.2
			out PASS 2.3
			AIR_ON = ON
			OVER = MINE & ON
			PASS = ON & BAR > 40% & (MINE & END | !MINE & HOME)
			STUCK on 5s if ON & BAR > 40% & !PASS
			alarm GATE if STUCK "The gate does not move"
			wire A.G PLC.BAR
			wire READER.ANY PLC.MINE
			wire A.ROD.HOME PLC.HOME
			wire A.ROD.END PLC.END
			wire PLC.AIR_ON A.C
			wire PLC.OVER A.V.A
			wire PLC.PASS A.D
			""",
		"tests": [["The others go left", "BELT=copper_plate*3 ON=1 A.T.BAR=6 wait=10 LEFT?copper_plate*3 RIGHT?0"], ["Mine go right", "READER=iron_ore BELT=iron_ore*3 ON=1 A.T.BAR=6 wait=10 RIGHT?iron_ore*3 LEFT?0"], ["One after the other", "BELT=copper_plate*2 ON=1 A.T.BAR=6 wait=10 LEFT?2 READER=iron_ore BELT=iron_ore*2 wait=5 RIGHT?iron_ore*2 LEFT?copper_plate*2"], ["No air: nothing passes", "BELT=copper_plate*3 wait=10 LEFT?0 RIGHT?0 BELT?3"]]},
	"BP-173": {"name": "Pneumatic assembly fixture", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_clamp", "air_valve", "assembly_station", "plc_cpu"], "purpose": "Holds the parts, lets a machine put them together, and opens when it is done.",
		"use": ["Boards in their housings", "Anything that must not move while it is worked on"], "limits": "The machine gets leave only while the clamp is tight, and loses it at once when the air fails. The clamp opens after the last piece.",
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 50 l
			valve V P AIR A B spring
			cylinder ARM A B 63 20 60 mm
			wall ARM 40 mm
			unit JOB machine machine_plate
			unit PLC plc
			in TIGHT 1.1
			in THERE 1.2
			in RUNS 1.3
			switch ON "On"
			out AIR_ON 2.1
			out CLOSE 2.2
			out WORK 2.3
			AIR_ON = ON
			REST on 1s if !RUNS & !THERE
			CLOSE = ON & !REST
			WORK = ON & TIGHT
			LATE on 60s if CLOSE & !TIGHT
			alarm NO_GRIP if LATE "The clamp does not get tight: is there air?"
			wire A.ARM.TIGHT PLC.TIGHT
			wire JOB.INPUT PLC.THERE
			wire JOB.RUN PLC.RUNS
			wire PLC.AIR_ON A.C
			wire PLC.CLOSE A.V.A
			wire PLC.WORK JOB.ENABLE
			""",
		"tests": [["Held and done", "JOB=steel_plate*2 ON=1 A.T.BAR=6 wait=60 JOB.out?machine_plate*2 wait=3 A.ARM.HOME?1"], ["Not before it is tight", "JOB=steel_plate*2 ON=1 wait=1 JOB.out?0 PLC.WORK?0"], ["No air, no work", "JOB=steel_plate*2 A.C.SPEED=0 ON=1 wait=62 JOB.out?0 NO_GRIP?1"]]},
	"BP-174": {"name": "Pneumatic leak monitor", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["flow_transmitter", "pressure_transmitter", "plc_cpu"], "purpose": "Listens at night, when all machines stand, how much air still flows.",
		"use": ["Finding out why the compressor never rests"], "limits": "It can only tell when nobody draws air on purpose: QUIET has to be high. It knows how much is lost, not where. Without a reading it says that instead of nothing.",
		"params": {"most": [20, 5, 50, "Leaks at most, litres a minute"]},
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 100 l
			meter M P Q 500 l/min
			line USE Q AIR 300 l/min
			leak HOLE Q 60 l/min
			unit PLC plc
			in FLOW 1.1 analog
			in QUIET 1.2
			num LITRES
			LITRES = FLOW / 2
			bit BAD
			SURE on 10s if QUIET & valid(FLOW)
			BAD set if SURE & LITRES > {most}
			BAD reset if SURE & LITRES <= {most}
			show LITRES "Litres a minute"
			alarm LEAK if BAD "Air is lost while all stand"
			alarm BLIND if !valid(FLOW) "The flow is not known"
			wire A.M PLC.FLOW
			""",
		"tests": [["Tight", "A.USE=0 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?0 LITRES?0"], ["A hole", "A.USE=0 A.HOLE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?1"], ["Work is no leak", "A.USE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=0 wait=15 LEAK?0"], ["Mended", "A.USE=0 A.HOLE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?1 A.HOLE=0 wait=5 LEAK?0"], ["No reading", "PLC.FLOW=~ wait=1 BLIND?1"]]},
	"BP-175": {"name": "Pneumatic sequence", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_clamp", "air_pusher", "air_valve", "plc_cpu"], "purpose": "Clamp, press, press back, open: each step waits until the one before has really happened.",
		"use": ["Any row of movements with air"], "limits": "It goes by switches at the ends, not by time. When the pressure falls the row stands where it is, with the clamp shut, and goes on when the pressure is back; when a step takes too long it stops and says which.",
		"params": {"late": [8, 2, 60, "Longest step, seconds"]},
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 50 l
			gauge G P
			check CV P PC 300 l/min
			vessel KEEP PC 5 l
			valve V1 PC AIR A1 B1 spring
			valve V2 P AIR A2 B2 shut
			cylinder CLAMP A1 B1 63 20 60 mm
			wall CLAMP 40 mm
			cylinder RAM A2 B2 50 20 200 mm
			unit PLC plc
			in BAR 1.1 analog
			in TIGHT 1.2
			in OPEN 1.3
			in OUT_ 1.4
			in HOME 1.5
			key GO "Go"
			switch ON "On"
			out AIR_ON 2.1
			out CLOSE 2.2
			out PUSH 2.3
			out PULL 2.4
			bit WANT_OUT
			bit WANT_BACK
			num DONE
			AIR_ON = ON
			sequence ROW if GO & BAR > 45% & HOME & OPEN reset if ACK
			step GRIP do CLOSE then PRESS when TIGHT fail after {late}s
			step PRESS do CLOSE, WANT_OUT then RAISE when OUT_ fail after {late}s
			step RAISE do CLOSE, WANT_BACK then LET when HOME fail after {late}s
			step LET then end when OPEN fail after {late}s
			PUSH = WANT_OUT & BAR > 40%
			PULL = WANT_BACK & BAR > 40%
			DONE = DONE + 1 if fall(CLOSE) & !ROW.fault
			show DONE "Rounds"
			alarm STANDS if ROW.fault "A step took too long"
			alarm WEAK if ON & BAR < 40% "The pressure is too low"
			wire A.G PLC.BAR
			wire A.CLAMP.TIGHT PLC.TIGHT
			wire A.CLAMP.HOME PLC.OPEN
			wire A.RAM.END PLC.OUT_
			wire A.RAM.HOME PLC.HOME
			wire PLC.AIR_ON A.C
			wire PLC.CLOSE A.V1.A
			wire PLC.PUSH A.V2.A
			wire PLC.PULL A.V2.B
			""",
		"tests": [["One round", "ON=1 A.T.BAR=6 wait=2 GO^ wait=8 DONE?1 A.RAM.HOME?1 A.CLAMP.HOME?1"], ["Not without pressure", "wait=2 GO^ wait=3 DONE?0 A.CLAMP.MM?<2"], ["The ram is stuck", "ON=1 A.T.BAR=6 wait=2 A.RAM.LOAD=5 GO^ wait={late+4} STANDS?1 DONE?0"], ["Three rounds", "ON=1 A.T.BAR=6 wait=2 GO^ wait=8 GO^ wait=8 GO^ wait=8 DONE?3"], ["It is saved in the middle", "ON=1 A.T.BAR=6 wait=2 GO^ wait=0.5 save wait=1 A.BALANCE?<1"]]},
}
