class_name PlansNet
extends RefCounted
## BP-111 to BP-130: controllers that speak to each other, and the control room that looks at all of them. See
## PlanBook, PlcText and CellBench.

const ALL: Dictionary = {
	"BP-111": {"name": "Fieldbus sensor node", "tier": 13, "family": "network", "sort": "net", "with": ["bus_node", "data_cable", "level_sensor", "plc_cpu"], "purpose": "Reads a tank at the other end of a data cable, and knows a reading from a silence.",
		"use": ["A sensor too far away for a signal wire", "The first node of a new line"], "limits": "The last good reading stays when the node or its wire is gone, and GOOD says so. A reading is about half a second old, more on a full cable.",
		"params": {"low": [200, 50, 650, "Level that is too low"]},
		"text": """
			unit HEAD plc 1
			node IO 7
			num LEVEL
			bit GOOD
			GOOD = valid(IO) & IO.OK1
			LEVEL = IO.N_IN1 if GOOD
			SILENT on 3s if !GOOD
			show LEVEL "Tank"
			lamp GOOD "The reading is fresh"
			alarm NO_READING if SILENT "No reading from the tank"
			alarm LOW if GOOD & LEVEL < {low} "The tank is nearly empty"
			unit IO bus 7
			""",
		"tests": [["A reading", "IO.IN1=70% wait=2 LEVEL?700 GOOD?1 LOW?0 IO.IN1=4% wait=1 LEVEL?40 LOW?1"], ["A cut wire is no empty tank", "IO.IN1=70% wait=2 IO.IN1=~ wait=5 GOOD?0 LEVEL?700 LOW?0 NO_READING?1"], ["The node is gone", "IO.IN1=70% wait=2 IO.net=0 wait=6 GOOD?0 LEVEL?700 NO_READING?1 IO.net=1 wait=2 GOOD?1 NO_READING?0"]]},
	"BP-112": {"name": "Fieldbus actuator node", "tier": 13, "family": "network", "sort": "net", "with": ["bus_node", "data_cable", "solenoid_valve", "position_sensor"], "purpose": "Opens a valve at the other end of a cable and looks whether it really went.",
		"use": ["Valves and contactors far from the controller"], "limits": "The node drops its outputs when nobody has told it anything for two seconds. Being told the same twice changes nothing.",
		"params": {"quiet": [20, 10, 100, "Tenths until the node lets go"]},
		"text": """
			unit HEAD plc 1
			node IO 7
			switch OPEN "Valve open"
			bit DIFFERS
			IO.OUT1 = OPEN
			IO.N_WAIT = {quiet}
			DIFFERS = OPEN & !IO.IN1 | !OPEN & IO.IN1
			LATE on 4s if DIFFERS & valid(IO)
			lamp IO.IN1 "Open"
			alarm STUCK if LATE "The valve does not go"
			alarm GONE if !valid(IO) "The node does not answer"
			unit IO bus 7
			""",
		"tests": [["Opens and says so", "wait=1 OPEN=1 wait=1 IO.OUT1?1 IO.IN1=1 wait=5 STUCK?0 OPEN=0 wait=1 IO.OUT1?0"], ["It is stuck", "wait=1 OPEN=1 wait=6 IO.OUT1?1 STUCK?1"], ["Lost words", "wait=1 OPEN=1 IO.lose=2 wait=2 IO.OUT1?1 IO.SAFE?0"], ["Nobody speaks: it lets go", "wait=1 OPEN=1 wait=1 IO.OUT1?1 HEAD.net=0 wait={quiet/10+2} IO.OUT1?0 IO.SAFE?1 GONE?1 HEAD.net=1 wait=2 IO.OUT1?1"]]},
	"BP-113": {"name": "Remote rack", "tier": 13, "family": "network", "sort": "net", "with": ["bus_node", "data_hub", "push_button_station", "contactor"], "purpose": "Keys at one end of the hall, the motor at the other, the thinking in between. When either end is lost the motor stands and stays off.",
		"use": ["Long conveyors", "A machine with two places to stand"], "limits": "After a break somebody has to press START again. The keys are looked at a few times a second: hold them for half a second.",
		"text": """
			unit HEAD plc 1
			node DESK 7
			node HALL 8
			bit RUN
			bit ALL_HERE
			ALL_HERE = valid(DESK) & valid(HALL) & DESK.OK2
			RUN = (DESK.IN1 | RUN) & DESK.IN2 & ALL_HERE & !HALL.IN1
			HALL.OUT1 = RUN
			DESK.OUT1 = HALL.IN2
			lamp RUN "Runs"
			alarm BROKEN if !ALL_HERE "An end of the line does not answer"
			alarm HOT if HALL.IN1 "The motor protection has let go"
			unit DESK bus 7
			unit HALL bus 8
			""",
		"tests": [["Start and stop", "DESK.IN2=1 wait=2 DESK.IN1=1 wait=1 DESK.IN1=0% wait=1 HALL.OUT1?1 HALL.IN2=1 wait=1 DESK.OUT1?1 DESK.IN2=0% wait=1 HALL.OUT1?0"], ["The desk is lost", "DESK.IN2=1 wait=2 DESK.IN1=1 wait=1 DESK.IN1=0% wait=1 HALL.OUT1?1 DESK.net=0 wait=3 HALL.OUT1?0 BROKEN?1 DESK.net=1 wait=3 HALL.OUT1?0"], ["The hall is lost", "DESK.IN2=1 wait=2 DESK.IN1=1 wait=1 DESK.IN1=0% wait=1 HALL.net=0 wait=4 RUN?0 HALL.OUT1?0"], ["The stop wire is cut", "DESK.IN2=1 wait=2 DESK.IN1=1 wait=1 DESK.IN1=0% DESK.IN2=~ wait=1 RUN?0"]]},
	"BP-114": {"name": "Heartbeat watch", "tier": 13, "family": "network", "sort": "net", "with": ["plc_cpu", "data_cable", "control_station"], "purpose": "Knows who is there, who is gone, and who answers but has stopped thinking.",
		"use": ["The first page of every control room"], "limits": "A controller that was stopped by hand does not answer at all. STALE means it answers and its count stands still.",
		"params": {"late": [3, 2, 30, "Seconds without a beat"]},
		"text": """
			unit WATCH plc 1
			node PUMP 2
			node MILL 3
			num WAS_P
			num WAS_M
			num ONLINE
			bit STALE_P
			bit STALE_M
			STILL_P on {late}s if PUMP.N_BEAT == WAS_P
			STILL_M on {late}s if MILL.N_BEAT == WAS_M
			WAS_P = PUMP.N_BEAT
			WAS_M = MILL.N_BEAT
			STALE_P = valid(PUMP) & STILL_P
			STALE_M = valid(MILL) & STILL_M
			ONLINE = 0
			ONLINE = ONLINE + 1 if valid(PUMP) & !STILL_P
			ONLINE = ONLINE + 1 if valid(MILL) & !STILL_M
			show ONLINE "Controllers at work"
			alarm PUMP_GONE if !valid(PUMP) "The pump house does not answer"
			alarm MILL_GONE if !valid(MILL) "The mill does not answer"
			alarm PUMP_HANGS if STALE_P "The pump house answers, but it stands still"
			alarm MILL_HANGS if STALE_M "The mill answers, but it stands still"
			unit PUMP plc 2
			num N_BEAT
			switch HANG "Hold the beat, to try the watch"
			N_BEAT = N_BEAT + 1 if rise(SECOND) & !HANG
			unit MILL plc 3
			num N_BEAT
			switch HANG "Hold the beat, to try the watch"
			N_BEAT = N_BEAT + 1 if rise(SECOND) & !HANG
			""",
		"tests": [["Both are there", "wait=6 ONLINE?2 PUMP_GONE?0 MILL_HANGS?0"], ["One is gone", "wait=5 PUMP.net=0 wait=4 ONLINE?1 PUMP_GONE?1 PUMP_HANGS?0 PUMP.net=1 wait=3 ONLINE?2 PUMP_GONE?0"], ["One hangs", "wait=5 MILL.HANG=1 wait={late} wait=3 ONLINE?1 MILL_HANGS?1 MILL_GONE?0"], ["Late is not gone", "wait=5 PUMP.lose=2 wait=1 ONLINE?2"]]},
	"BP-115": {"name": "Address book", "tier": 13, "family": "network", "sort": "net", "with": ["bus_node", "data_cable", "plc_memory"], "purpose": "Remembers which device stood at which address. Another one there, or two at once, is an alarm and not a wrong reading.",
		"use": ["After work on the cables", "A hall with many nodes"], "limits": "Three addresses here; write more of the same lines for more. LEARN takes what stands there now as right.",
		"text": """
			unit HEAD plc 1
			node A 5
			node B 6
			node C 7
			keep list KNOWN 3
			keep bit BAD_A
			keep bit BAD_B
			keep bit BAD_C
			key LEARN "Take them as they are now"
			num HERE
			bit CONFLICT
			KNOWN clear if rise(LEARN)
			BAD_A reset if LEARN
			BAD_B reset if LEARN
			BAD_C reset if LEARN
			KNOWN[1] = A.N_ID if valid(A) & KNOWN[1] == 0
			KNOWN[2] = B.N_ID if valid(B) & KNOWN[2] == 0
			KNOWN[3] = C.N_ID if valid(C) & KNOWN[3] == 0
			BAD_A set if valid(A) & A.N_ID != KNOWN[1] & A.N_ID != 0 & !LEARN
			BAD_B set if valid(B) & B.N_ID != KNOWN[2] & B.N_ID != 0 & !LEARN
			BAD_C set if valid(C) & C.N_ID != KNOWN[3] & C.N_ID != 0 & !LEARN
			CONFLICT = BAD_A | BAD_B | BAD_C
			HERE = 0
			HERE = HERE + 1 if valid(A)
			HERE = HERE + 1 if valid(B)
			HERE = HERE + 1 if valid(C)
			show HERE "Devices that answer"
			alarm WRONG if CONFLICT "A strange device at an address, or two at one"
			unit A bus 5
			unit B bus 6
			unit C bus 7
			unit TWIN bus 6
			""",
		"tests": [["All known", "TWIN.net=0 wait=3 HERE?3 CONFLICT?0 KNOWN.1?>0"], ["Two at one address", "TWIN.net=0 wait=3 TWIN.net=1 wait=3 CONFLICT?1 BAD_B?1 BAD_A?0"], ["One was taken away", "TWIN.net=0 wait=3 C.net=0 wait=3 HERE?2 CONFLICT?0"], ["Changed and learnt", "TWIN.net=0 wait=3 B.net=0 wait=3 TWIN.net=1 wait=3 BAD_B?1 LEARN=1 LEARN=0 wait=2 CONFLICT?0 HERE?3"], ["It remembers", "TWIN.net=0 wait=3 save B.net=0 TWIN.net=1 wait=3 BAD_B?1"]]},
	"BP-116": {"name": "Gateway between two cables", "tier": 13, "family": "network", "sort": "net", "with": ["plc_cpu", "plc_port", "data_cable"], "purpose": "Stands between two cables and carries over what is on its list, changed into what the other side expects.",
		"use": ["Two halls that should not fill each other's cable", "An old line and a new one"], "limits": "Only what is named goes over. A number outside its range is not sent on; FRESH tells the other side that it hears old news.",
		"params": {"low": [1, 1, 100, "Least that can be true"], "high": [900, 600, 1000, "Most that can be true"]},
		"text": """
			unit GATE plc 1
			node NEAR 2
			node FAR 3
			num VALUE
			bit SOUND
			SOUND = valid(NEAR) & NEAR.N_TEMP >= {low} & NEAR.N_TEMP <= {high}
			VALUE = NEAR.N_TEMP * 2 + 100 if SOUND
			FAR.N_DEGREES = VALUE
			FAR.FRESH = SOUND
			lamp SOUND "Carries over"
			alarm NONSENSE if valid(NEAR) & !SOUND "What comes in cannot be true"
			unit NEAR plc 2
			set N_TEMP 0..1000 = 100 "As this side counts"
			bit X
			X = N_TEMP > 0
			unit FAR plc 3
			num N_DEGREES
			bit FRESH
			bit X
			X = FRESH
			""",
		"tests": [["Over and changed", "wait=3 FAR.N_DEGREES?300 FAR.FRESH?1 NEAR.N_TEMP=250 wait=3 FAR.N_DEGREES?600"], ["Nonsense stays outside", "wait=3 NEAR.N_TEMP=0 wait=3 FAR.N_DEGREES?300 FAR.FRESH?0 GATE.NONSENSE?1"], ["One side is dead", "wait=3 NEAR.net=0 wait=5 FAR.FRESH?0 FAR.N_DEGREES?300 GATE.NONSENSE?0"]]},
	"BP-117": {"name": "Orders in turn", "tier": 13, "family": "network", "sort": "net", "with": ["plc_cpu", "data_cable"], "purpose": "Two who talk a lot, one who can only do so much. Takes from both in turn, keeps four of each, and counts what it had to leave out.",
		"use": ["Before a machine that takes one order at a time"], "limits": "An order has a number of its own and one that is not 0. What came while its queue was full is counted and gone; the sender sees it by N_LAST.",
		"params": {"every": [1, 1, 4, "Seconds for one order"]},
		"text": """
			unit LIMIT plc 1
			node A 2
			node B 3
			list QA 4
			list QB 4
			num N_LAST
			num SEEN_A
			num SEEN_B
			num DROPPED
			num N_SENT
			bit TURN
			bit NEW_A
			bit NEW_B
			bit GO_A
			bit GO_B
			NEW_A = valid(A) & A.N_NO != SEEN_A
			NEW_B = valid(B) & B.N_NO != SEEN_B
			DROPPED = DROPPED + max(A.N_NO - SEEN_A - 1, 0) if NEW_A
			DROPPED = DROPPED + max(B.N_NO - SEEN_B - 1, 0) if NEW_B
			DROPPED = DROPPED + 1 if NEW_A & count(QA, 0) == 0
			DROPPED = DROPPED + 1 if NEW_B & count(QB, 0) == 0
			QA add A.N_WHAT if NEW_A & count(QA, 0) > 0
			QB add B.N_WHAT if NEW_B & count(QB, 0) > 0
			SEEN_A = A.N_NO if NEW_A
			SEEN_B = B.N_NO if NEW_B
			TICK on {every}s if !TICK
			GO_A = TICK & QA[1] != 0 & (!TURN | QB[1] == 0)
			GO_B = TICK & QB[1] != 0 & !GO_A
			N_LAST = QA[1] if GO_A
			N_LAST = QB[1] if GO_B
			QA drop if GO_A
			QB drop if GO_B
			N_SENT = N_SENT + 1 if GO_A | GO_B
			TURN set if GO_A
			TURN reset if GO_B
			show N_SENT "Handed on"
			show DROPPED "Left out"
			unit A plc 2
			key SEND "One more"
			num N_NO
			num N_WHAT
			N_WHAT = 100 + N_NO + 1 if rise(SEND)
			N_NO = N_NO + 1 if rise(SEND)
			unit B plc 3
			key SEND "One more"
			num N_NO
			num N_WHAT
			N_WHAT = 200 + N_NO + 1 if rise(SEND)
			N_NO = N_NO + 1 if rise(SEND)
			""",
		"tests": [["One by one", "wait=1 A.SEND^ wait=1 A.SEND^ wait={every} wait={every} wait=2 N_SENT?2 N_LAST?102 DROPPED?0"], ["Both get their turn", "wait=1 A.SEND^ wait=0.5 B.SEND^ wait=0.5 A.SEND^ wait=0.5 B.SEND^ wait={every} wait={every} wait={every} wait={every} wait=2 N_SENT?4 N_LAST?202 DROPPED?0"], ["Nothing is lost in silence", "wait=1 A.SEND^12 wait=1 DROPPED?>0 wait=20 QA.1?0"]]},
	"BP-118": {"name": "Two ways to one motor", "tier": 13, "family": "network", "sort": "net", "with": ["bus_node", "data_hub", "contactor"], "purpose": "Two nodes at two cables hold the same contactor. The second takes over when the first is silent, and never both at once.",
		"use": ["Pumps that must not stand because of a cable"], "limits": "It takes about three seconds to change over: first the silent node has to have let go by itself. It goes back after ten good seconds.",
		"text": """
			unit HEAD plc 1
			node MAIN 7
			node SPARE 8
			switch RUN "Motor"
			bit ON_SPARE
			num LINK
			GONE on 1s if !valid(MAIN)
			STEADY on 10s if valid(MAIN)
			ON_SPARE set if GONE & valid(SPARE)
			ON_SPARE reset if STEADY
			LET on 1s if !ON_SPARE & valid(MAIN)
			MAIN.OUT1 = RUN & LET
			SPARE.OUT1 = RUN & ON_SPARE & !valid(MAIN) | RUN & ON_SPARE & !LET
			LINK = 0
			LINK = 1 if valid(MAIN) & !ON_SPARE
			LINK = 2 if valid(SPARE) & ON_SPARE
			show LINK "Cable in use, 0 for none"
			alarm ONE_LEFT if !valid(MAIN) | !valid(SPARE) "Only one cable is left"
			alarm NONE if LINK == 0 "Nobody reaches the motor"
			unit MAIN bus 7
			unit SPARE bus 8
			""",
		"tests": [["The first", "RUN=1 wait=3 MAIN.OUT1?1 SPARE.OUT1?0 LINK?1"], ["It takes over", "RUN=1 wait=3 MAIN.net=0 wait=6 MAIN.OUT1?0 SPARE.OUT1?1 LINK?2 ONE_LEFT?1"], ["And back", "RUN=1 wait=3 MAIN.net=0 wait=6 MAIN.net=1 wait=5 SPARE.OUT1?1 MAIN.OUT1?0 wait=9 MAIN.OUT1?1 SPARE.OUT1?0"], ["Both gone", "RUN=1 wait=3 MAIN.net=0 SPARE.net=0 wait=5 LINK?0 NONE?1 MAIN.OUT1?0 SPARE.OUT1?0"]]},
	"BP-119": {"name": "Who may give orders", "tier": 13, "family": "network", "sort": "net", "with": ["plc_cpu", "data_cable"], "purpose": "A machine that two places want to run. Who asks first has it for as long as he keeps asking; then it is the other's turn.",
		"use": ["A crane between two halls", "Control room and the panel at the machine"], "limits": "The lease ends some seconds after the last word of its owner, so a dead controller blocks nobody. A command of someone else is not heard at all.",
		"params": {"lease": [3, 1, 60, "Seconds a lease lasts without a word"]},
		"text": """
			unit MACHINE plc 1
			node A 2
			node B 3
			num N_OWNER
			num REFUSED
			bit RUN
			HELD_A off {lease}s if valid(A) & A.WANT & N_OWNER == 1
			HELD_B off {lease}s if valid(B) & B.WANT & N_OWNER == 2
			N_OWNER = 0 if N_OWNER == 1 & !HELD_A | N_OWNER == 2 & !HELD_B
			N_OWNER = 1 if N_OWNER == 0 & valid(A) & A.WANT
			N_OWNER = 2 if N_OWNER == 0 & valid(B) & B.WANT
			RUN = N_OWNER == 1 & A.GO & valid(A) | N_OWNER == 2 & B.GO & valid(B)
			REFUSED = REFUSED + 1 if rise(A.GO & N_OWNER != 1) | rise(B.GO & N_OWNER != 2)
			show N_OWNER "Who has it"
			lamp RUN "Runs"
			unit A plc 2
			node MACHINE 1
			switch WANT "Ask for it"
			switch GO "Run"
			bit MINE
			MINE = valid(MACHINE) & MACHINE.N_OWNER == 1
			lamp MINE "It is ours"
			unit B plc 3
			node MACHINE 1
			switch WANT "Ask for it"
			switch GO "Run"
			bit MINE
			MINE = valid(MACHINE) & MACHINE.N_OWNER == 2
			lamp MINE "It is ours"
			""",
		"tests": [["First come", "wait=1 A.WANT=1 wait=1 N_OWNER?1 A.MINE?1 B.WANT=1 B.GO=1 wait=2 N_OWNER?1 RUN?0 REFUSED?1 A.GO=1 wait=1 RUN?1"], ["Given back", "wait=1 A.WANT=1 wait=1 B.WANT=1 A.WANT=0 wait={lease} wait=2 N_OWNER?2 B.MINE?1"], ["The owner dies", "wait=1 A.WANT=1 A.GO=1 wait=1 B.WANT=1 RUN?1 A.net=0 wait=3 RUN?0 wait={lease} wait=1 N_OWNER?2"], ["Back too late", "wait=1 A.WANT=1 wait=1 B.WANT=1 A.net=0 wait={lease} wait=4 A.net=1 wait=2 N_OWNER?2 A.MINE?0"]]},
	"BP-120": {"name": "A job is done once", "tier": 13, "family": "network", "sort": "net", "with": ["plc_cpu", "plc_memory", "data_cable"], "purpose": "One gives jobs, one does them. Every job has a number, and whatever gets lost on the way, no job is done twice and none is forgotten.",
		"use": ["Under every other plan with jobs in it"], "limits": "One job at a time. Both need a memory module: the numbers must outlast a loss of current.",
		"params": {"work": [3, 1, 60, "Seconds a job takes here"]},
		"text": """
			unit BOSS plc 1
			node WORK 2
			key ORDER "New job"
			keep num JOB
			num STATE
			STATE = 0
			STATE = 1 if JOB > 0 & WORK.N_ACK != JOB
			STATE = 2 if JOB > 0 & WORK.N_ACK == JOB & WORK.N_DONE != JOB
			STATE = 3 if JOB > 0 & WORK.N_DONE == JOB
			JOB = JOB + 1 if rise(ORDER) & (STATE == 0 | STATE == 3)
			WORK.N_JOB = JOB
			show JOB "Job"
			show STATE "0 none, 1 sent, 2 in work, 3 done"
			LOST on 10s if STATE == 1
			alarm NO_WORKER if LOST "Nobody takes the job"
			unit WORK plc 2
			num N_JOB
			keep num N_ACK
			keep num N_DONE
			keep num PIECES
			N_ACK = N_JOB if N_JOB > N_ACK & N_ACK == N_DONE
			READY on {work}s if N_ACK > N_DONE
			PIECES = PIECES + 1 if READY
			N_DONE = N_ACK if READY
			show PIECES "Made"
			""",
		"tests": [["Once through", "wait=1 ORDER^ wait=1 STATE?2 wait={work} wait=2 STATE?3 WORK.PIECES?1"], ["No second before the first is done", "wait=1 ORDER^ ORDER^ ORDER^ wait={work} wait=3 JOB?1 WORK.PIECES?1"], ["Lost words", "wait=1 WORK.lose=3 ORDER^ BOSS.lose=4 wait={work} wait=6 STATE?3 WORK.PIECES?1"], ["The current goes in the middle", "wait=1 ORDER^ wait={work} wait=2 WORK.PIECES?1 save wait=3 JOB?1 WORK.PIECES?1 STATE?3 ORDER^ wait={work} wait=3 WORK.PIECES?2"], ["Cut off, then back", "wait=1 WORK.net=0 ORDER^ wait=12 NO_WORKER?1 STATE?1 WORK.net=1 wait={work} wait=3 STATE?3 WORK.PIECES?1"]]},
	"BP-121": {"name": "Collector of readings", "tier": 13, "family": "monitoring", "sort": "plc", "with": ["control_station", "data_cable", "bus_node"], "purpose": "One table for the whole works: each reading with its unit, how old it is, and whether it can be believed.",
		"use": ["The heart of a control room"], "limits": "Four readings of four places here. A reading that is not fresh keeps its last value and counts its age in seconds.",
		"params": {"old": [5, 2, 60, "Seconds until a reading is old"]},
		"text": """
			node TANK 2
			node BOILER 3
			node GRID 4
			node MILL 5
			list VALUES 4
			list AGE 4
			num OLD
			num WORST
			VALUES[1] = TANK.N_LEVEL if valid(TANK)
			VALUES[2] = BOILER.N_PRESSURE if valid(BOILER)
			VALUES[3] = GRID.N_WATTS if valid(GRID)
			VALUES[4] = MILL.N_MADE if valid(MILL)
			AGE[1] = AGE[1] + 1 if rise(SECOND) & !valid(TANK)
			AGE[2] = AGE[2] + 1 if rise(SECOND) & !valid(BOILER)
			AGE[3] = AGE[3] + 1 if rise(SECOND) & !valid(GRID)
			AGE[4] = AGE[4] + 1 if rise(SECOND) & !valid(MILL)
			AGE[1] = 0 if valid(TANK)
			AGE[2] = 0 if valid(BOILER)
			AGE[3] = 0 if valid(GRID)
			AGE[4] = 0 if valid(MILL)
			WORST = most(AGE)
			OLD = 0
			OLD = OLD + 1 if AGE[1] >= {old}
			OLD = OLD + 1 if AGE[2] >= {old}
			OLD = OLD + 1 if AGE[3] >= {old}
			OLD = OLD + 1 if AGE[4] >= {old}
			num LEVEL
			num PRESSURE
			num WATTS
			num MADE
			LEVEL = VALUES[1]
			PRESSURE = VALUES[2]
			WATTS = VALUES[3]
			MADE = VALUES[4]
			page "Readings"
			show LEVEL "Tank" in "0/00"
			show PRESSURE "Boiler" in "kPa"
			show WATTS "Grid" in "W"
			show MADE "Mill" in "pieces"
			show OLD "Readings that are old"
			alarm SOME_OLD if OLD > 0 "Not every reading is fresh"
			""",
		"tests": [["All fresh", "TANK.N_LEVEL=700 BOILER.N_PRESSURE=400 GRID.N_WATTS=2300 MILL.N_MADE=12 LEVEL?700 WATTS?2300 OLD?0"], ["One goes silent", "TANK.N_LEVEL=700 TANK=~ TANK.N_LEVEL=0 wait={old} wait=2 LEVEL?700 OLD?1 SOME_OLD?1 WORST?>{old-1}"], ["Back again", "TANK.N_LEVEL=700 TANK=~ wait={old} wait=2 TANK=1 OLD?0 WORST?0"]]},
	"BP-122": {"name": "Power on a screen", "tier": 13, "family": "monitoring", "sort": "plc", "with": ["control_station", "bus_node", "current_sensor", "voltage_sensor"], "purpose": "Volts and amperes of generation and load become watts, a sum of energy and a line over the last minutes.",
		"use": ["Generators and the main line of a works"], "limits": "The sensors tell shares of their range: set RANGE_V and RANGE_A to it. What was not measured is not added up; GAPS counts those seconds.",
		"params": {"volts": [500, 10, 5000, "Volts at full reading"], "amps": [50, 1, 500, "Amperes at full reading"]},
		"text": """
			node GEN 2
			node LOAD 3
			num MADE_W
			num USED_W
			num LEFT_W
			keep num WATT_S
			keep num WH
			keep num GAPS
			list PAST 60
			bit GOOD
			GOOD = valid(GEN) & valid(LOAD) & GEN.OK1 & GEN.OK2 & LOAD.OK1
			MADE_W = GEN.N_IN1 * {volts} / 1000 * GEN.N_IN2 * {amps} / 1000 if GOOD
			USED_W = GEN.N_IN1 * {volts} / 1000 * LOAD.N_IN1 * {amps} / 1000 if GOOD
			LEFT_W = MADE_W - USED_W
			WATT_S = WATT_S + USED_W if GOOD & rise(SECOND)
			WH = WH + WATT_S / 3600 if WATT_S >= 3600
			WATT_S = WATT_S mod 3600 if WATT_S >= 3600
			GAPS = GAPS + 1 if !GOOD & rise(SECOND)
			PAST shift USED_W if rise(SECOND) & GOOD
			page "Power"
			show MADE_W "Generated" in "W"
			show USED_W "Used" in "W"
			show WH "Used in all" in "Wh"
			show GAPS "Seconds without a reading"
			trend MADE_W, USED_W "Generation and load"
			plot PAST "Load, the last minute"
			OVER on 5s if GOOD & LEFT_W < 0 - MADE_W / 10
			alarm TOO_MUCH if OVER "More is used than generated"
			alarm BLIND if !GOOD "A meter does not answer"
			""",
		"tests": [["Watts", "GEN.OK1=1 GEN.OK2=1 LOAD.OK1=1 GEN.N_IN1=500 GEN.N_IN2=400 LOAD.N_IN1=200 MADE_W?>0 BLIND?0 TOO_MUCH?0"], ["?volts=500 ?amps=50 By the numbers", "GEN.OK1=1 GEN.OK2=1 LOAD.OK1=1 GEN.N_IN1=460 GEN.N_IN2=400 LOAD.N_IN1=200 USED_W?2300 MADE_W?4600 wait=10 WH?>5 WH?<8"], ["Blind is not zero", "GEN.OK1=1 GEN.OK2=1 LOAD.OK1=1 GEN.N_IN1=460 LOAD.N_IN1=200 wait=2 LOAD=~ LOAD.N_IN1=0 wait=5 USED_W?>0 BLIND?1 GAPS?>3"], ["Too much", "GEN.OK1=1 GEN.OK2=1 LOAD.OK1=1 GEN.N_IN1=460 GEN.N_IN2=200 LOAD.N_IN1=400 wait=6 TOO_MUCH?1"]]},
	"BP-123": {"name": "Water on a screen", "tier": 13, "family": "monitoring", "sort": "plc", "with": ["control_station", "bus_node", "level_sensor", "flow_sensor"], "purpose": "Level, flow and pump of a water works on one page, with the sentence that fits: the well is dry, the pump turns and nothing comes, all is well.",
		"use": ["Pump houses that nobody stands beside"], "limits": "It only looks. The controller at the pump keeps the tank by itself, also when this one is off.",
		"params": {"low": [250, 50, 650, "Level that is low"]},
		"text": """
			node WORKS 2
			num LEVEL
			num FLOW
			num STATE
			keep num LITRES
			list PAST 60
			bit GOOD
			GOOD = valid(WORKS) & WORKS.OK1 & WORKS.OK2
			LEVEL = WORKS.N_IN1 if GOOD
			FLOW = WORKS.N_IN2 if GOOD
			NOTHING on 5s if GOOD & WORKS.IN3 & FLOW < 50
			LITRES = LITRES + FLOW / 100 if GOOD & rise(SECOND)
			PAST shift LEVEL if rise(SECOND) & GOOD
			STATE = 0
			STATE = 1 if WORKS.IN3
			STATE = 2 if NOTHING
			STATE = 3 if NOTHING & WORKS.IN4
			STATE = 9 if !GOOD
			page "Water"
			bar LEVEL 0..1000 "Tank"
			show FLOW "Flow"
			lamp WORKS.IN3 "Pump runs"
			show STATE "0 rests, 1 pumps, 2 nothing comes, 3 the well is dry, 9 unknown"
			plot PAST "Level, the last minute"
			alarm DRY if STATE == 3 "The well is dry"
			alarm NO_FLOW if STATE == 2 "The pump turns, but no water comes"
			alarm LOW if GOOD & LEVEL < {low} "The tank is low"
			alarm BLIND if !GOOD "The water works does not answer"
			""",
		"tests": [["All well", "WORKS.OK1=1 WORKS.OK2=1 WORKS.N_IN1=700 WORKS.N_IN2=400 WORKS.IN3=1 wait=6 STATE?1 LEVEL?700 LOW?0"], ["Nothing comes", "WORKS.OK1=1 WORKS.OK2=1 WORKS.N_IN1=700 WORKS.N_IN2=0 WORKS.IN3=1 wait=6 STATE?2 NO_FLOW?1 DRY?0 WORKS.IN4=1 STATE?3 DRY?1 NO_FLOW?0"], ["Unknown", "WORKS.OK1=1 WORKS.OK2=1 WORKS.N_IN1=700 wait=1 WORKS=~ STATE?9 LEVEL?700 LOW?0 BLIND?1"]]},
	"BP-124": {"name": "Steam on a screen", "tier": 13, "family": "monitoring", "sort": "plc", "with": ["control_station", "bus_node", "temperature_sensor", "pressure_sensor", "level_sensor"], "purpose": "Fire, pressure and water of a boiler. What the works does not measure is not on the page, and what it measures is never guessed.",
		"use": ["Boiler houses"], "limits": "It shows and warns. The boiler has its own controller and its own valve for too much pressure; no key here can pass by them.",
		"params": {"high": [900, 500, 980, "Pressure that is too high"], "low": [300, 100, 700, "Water that is too low"]},
		"text": """
			node BOILER 2
			num HEAT
			num PRESSURE
			num WATER
			num MOST_SEEN
			key FORGET "Begin the highest again"
			bit GOOD
			GOOD = valid(BOILER)
			HEAT = BOILER.N_IN1 if GOOD & BOILER.OK1
			PRESSURE = BOILER.N_IN2 if GOOD & BOILER.OK2
			WATER = BOILER.N_IN3 if GOOD & BOILER.OK3
			MOST_SEEN = max(MOST_SEEN, PRESSURE)
			MOST_SEEN = PRESSURE if FORGET
			page "Steam"
			bar PRESSURE 0..1000 "Pressure"
			bar WATER 0..1000 "Water"
			show HEAT "Fire"
			show MOST_SEEN "Highest pressure"
			alarm HIGH if GOOD & BOILER.OK2 & PRESSURE > {high} "The pressure is too high"
			alarm DRY if GOOD & BOILER.OK3 & WATER < {low} "The boiler needs water"
			alarm NO_PRESSURE if GOOD & !BOILER.OK2 "The pressure is not measured"
			alarm NO_WATER if GOOD & !BOILER.OK3 "The water is not measured"
			alarm BLIND if !GOOD "The boiler house does not answer"
			""",
		"tests": [["In order", "BOILER.OK1=1 BOILER.OK2=1 BOILER.OK3=1 BOILER.N_IN1=600 BOILER.N_IN2=450 BOILER.N_IN3=800 PRESSURE?450 HIGH?0 DRY?0 NO_WATER?0"], ["Too high, and remembered", "BOILER.OK1=1 BOILER.OK2=1 BOILER.OK3=1 BOILER.N_IN3=800 BOILER.N_IN2=990 HIGH?1 BOILER.N_IN2=400 HIGH?0 MOST_SEEN?990 FORGET^ MOST_SEEN?400"], ["Not measured", "BOILER.OK1=1 BOILER.OK2=0 BOILER.OK3=1 BOILER.N_IN3=800 NO_PRESSURE?1 HIGH?0"], ["Dry", "BOILER.OK2=1 BOILER.OK3=1 BOILER.N_IN3=50 DRY?1 BOILER=~ DRY?0 BLIND?1"]]},
	"BP-125": {"name": "Production on a screen", "tier": 13, "family": "monitoring", "sort": "plc", "with": ["control_station", "item_reader", "machine_interface"], "purpose": "Counts what a line really made, says how much it makes in a minute, and why it stands.",
		"use": ["Every line somebody waits for"], "limits": "The rate is that of the last full minute, in ten slices. Before the first minute is over it is too small and WARM says so.",
		"params": {"least": [6, 1, 600, "Pieces a minute it should make"]},
		"text": """
			node LINE 2
			keep num TOTAL
			num WAS
			num IN_SLICE
			num RATE
			num STATE
			list SLICES 10
			bit KNOWN
			num BEATS
			IN_SLICE = IN_SLICE + max(LINE.N_MADE - WAS, 0) if KNOWN & valid(LINE)
			TOTAL = TOTAL + max(LINE.N_MADE - WAS, 0) if KNOWN & valid(LINE)
			WAS = LINE.N_MADE if valid(LINE)
			KNOWN set if valid(LINE)
			SLICE on 6s if !SLICE
			SLICES shift IN_SLICE if SLICE
			IN_SLICE = 0 if SLICE
			BEATS = min(BEATS + 1, 10) if SLICE
			RATE = sum(SLICES)
			bit WARM
			WARM = BEATS >= 10
			STATE = 1
			STATE = 2 if !LINE.INPUT
			STATE = 3 if !LINE.SPACE
			STATE = 4 if LINE.BROKEN
			STATE = 9 if !valid(LINE)
			page "Production"
			show TOTAL "Made" in "pieces"
			show RATE "In the last minute" in "pieces"
			show LINE.N_STOCK "In stock" in "pieces"
			show STATE "1 runs, 2 no material, 3 full, 4 broken, 9 unknown"
			alarm SLOW if WARM & RATE < {least} & STATE == 1 "The line is slower than it should be"
			alarm BLOCKED if STATE == 3 "The line is full: nobody takes its pieces"
			""",
		"tests": [["What was made", "LINE.INPUT=1 LINE.SPACE=1 TOTAL?0 LINE.N_MADE=4 TOTAL?4 wait=7 RATE?4 LINE.N_MADE=10 wait=7 RATE?10 TOTAL?10"], ["A minute later", "LINE.INPUT=1 LINE.SPACE=1 LINE.N_MADE=9 wait=70 RATE?0 TOTAL?9 SLOW?1"], ["Why it stands", "LINE.INPUT=1 LINE.SPACE=0 STATE?3 BLOCKED?1 LINE.SPACE=1 LINE.INPUT=0 STATE?2 LINE=~ STATE?9"], ["Begins to count again", "LINE.N_MADE=50 TOTAL?50 LINE=~ LINE.N_MADE=60 TOTAL?50 LINE=1 TOTAL?60 LINE.N_MADE=0 TOTAL?60 LINE.N_MADE=3 TOTAL?63"]]},
	"BP-126": {"name": "Book of alarms", "tier": 13, "family": "monitoring", "sort": "plc", "with": ["control_station", "plc_memory", "signal_tower"], "purpose": "Every alarm of the works with its number, in the order they came: those that are there now, those nobody has seen, and the last twenty of all.",
		"use": ["A control room with more than one hall"], "limits": "Twenty entries, then the oldest goes. ACK marks them as seen, it repairs nothing. The horn is quiet once all are seen.",
		"text": """
			node HALL 2
			node YARD 3
			node DOOR 4
			bit HORN
			keep list BOOK 20
			num ACTIVE
			num UNSEEN
			alarm A101 if valid(HALL) & HALL.FIRE "101 Fire in the hall"
			alarm A102 if valid(HALL) & HALL.JAM "102 A jam on the line"
			alarm A201 if valid(YARD) & YARD.LOW "201 The yard is short of ore"
			alarm A901 if !valid(HALL) "901 The hall does not answer"
			alarm A902 if !valid(YARD) "902 The yard does not answer"
			BOOK shift 101 if rise(A101)
			BOOK shift 102 if rise(A102)
			BOOK shift 201 if rise(A201)
			BOOK shift 901 if rise(A901)
			BOOK shift 902 if rise(A902)
			ACTIVE = 0
			ACTIVE = ACTIVE + 1 if A101
			ACTIVE = ACTIVE + 1 if A102
			ACTIVE = ACTIVE + 1 if A201
			ACTIVE = ACTIVE + 1 if A901
			ACTIVE = ACTIVE + 1 if A902
			UNSEEN = 0
			UNSEEN = UNSEEN + 1 if A101.new
			UNSEEN = UNSEEN + 1 if A102.new
			UNSEEN = UNSEEN + 1 if A201.new
			UNSEEN = UNSEEN + 1 if A901.new
			UNSEEN = UNSEEN + 1 if A902.new
			HORN = UNSEEN > 0
			DOOR.OUT1 = HORN
			page "Alarms"
			show ACTIVE "There now"
			show UNSEEN "Not seen yet"
			plot BOOK "The last twenty"
			""",
		"tests": [["In their order", "HALL.JAM=1 HALL.FIRE=1 BOOK.1?101 BOOK.2?102 ACTIVE?2 HORN?1"], ["Seen, still there", "HALL.JAM=1 ACK=1 ACK=0 UNSEEN?0 HORN?0 ACTIVE?1"], ["Gone, not seen", "HALL.JAM=1 HALL.JAM=0 ACTIVE?0 UNSEEN?1 HORN?1 ACK=1 ACK=0 HORN?0 BOOK.1?102"], ["A hall that is silent has no fire", "HALL.FIRE=1 ACK=1 ACK=0 HALL=~ A101?0 A901?1 BOOK.1?901"], ["The book stays", "HALL.JAM=1 off=5 BOOK.2?102 HORN?1"]]},
	"BP-127": {"name": "Historian", "tier": 13, "family": "monitoring", "sort": "plc", "with": ["control_station", "plc_memory"], "purpose": "Writes down a reading at a steady pace, keeps the last hundred and twenty, and tells least, most and middle of them.",
		"use": ["What was it like last night"], "limits": "A hundred and twenty numbers and no more, so a save stays small. A moment without a reading is written as -1 and left out of the sums.",
		"params": {"pace": [10, 1, 600, "Seconds between two entries"]},
		"text": """
			node SITE 2
			keep list PAST 120 = -1
			keep num WRITTEN
			num GOOD_ONES
			num MIDDLE
			num HIGHEST
			num TOTAL
			FIRST_TIME = WRITTEN == 0 & FIRST
			bit FIRST_TIME
			keep num FILL
			PAST[FILL] = 0 - 1 if FILL >= 1 & FILL <= 120
			FILL = 0 if FILL > 120
			FILL = FILL + 1 if FILL > 0
			FILL = 1 if FIRST_TIME & FILL == 0
			TICK on {pace}s if !TICK
			PAST shift SITE.N_VALUE if TICK & valid(SITE) & FILL == 0
			PAST shift 0 - 1 if TICK & !valid(SITE) & FILL == 0
			WRITTEN = WRITTEN + 1 if TICK & FILL == 0
			GOOD_ONES = 120 - count(PAST, 0 - 1)
			TOTAL = sum(PAST) + 120 - GOOD_ONES
			MIDDLE = TOTAL / max(GOOD_ONES, 1)
			HIGHEST = most(PAST)
			page "History"
			plot PAST "Newest first, -1 for no reading"
			show MIDDLE "Middle" in "kPa"
			show HIGHEST "Highest" in "kPa"
			show GOOD_ONES "Entries that count"
			""",
		"tests": [["Writes", "wait=15 SITE.N_VALUE=100 wait={pace} wait=1 SITE.N_VALUE=300 wait={pace} wait=1 HIGHEST?300 GOOD_ONES?>1"], ["No reading is no zero", "SITE.N_VALUE=200 wait=15 wait={pace} wait=1 SITE=~ SITE.N_VALUE=0 wait={pace} wait=1 PAST.1?-1 MIDDLE?>100"], ["Stays without current", "wait=15 SITE.N_VALUE=250 wait={pace} wait=1 off=5 HIGHEST?250"]]},
	"BP-128": {"name": "Two lines compared", "tier": 13, "family": "monitoring", "sort": "plc", "with": ["control_station", "bus_node"], "purpose": "Lays two readings of the same unit over each other and tells how far they are apart, now and at worst.",
		"use": ["Is it warmer in there than out here", "Two pumps that should do the same"], "limits": "Two readings of different units have no common scale: the program is refused. Where one is missing nothing is compared, and the gap stays a gap.",
		"params": {"apart": [100, 10, 900, "Difference that is too large"]},
		"text": """
			node ONE 2
			node TWO 3
			num A
			num B
			num APART
			num WORST
			num COMPARED
			list PAST_A 60
			list PAST_B 60
			bit BOTH
			key AGAIN "Begin again"
			BOTH = valid(ONE) & valid(TWO) & ONE.OK1 & TWO.OK1
			A = ONE.N_IN1 if valid(ONE) & ONE.OK1
			B = TWO.N_IN1 if valid(TWO) & TWO.OK1
			APART = abs(A - B) if BOTH
			WORST = max(WORST, APART) if BOTH
			WORST = 0 if AGAIN
			PAST_A shift A if rise(SECOND) & BOTH
			PAST_B shift B if rise(SECOND) & BOTH
			PAST_A shift 0 - 1 if rise(SECOND) & !BOTH
			PAST_B shift 0 - 1 if rise(SECOND) & !BOTH
			COMPARED = COMPARED + 1 if rise(SECOND) & BOTH
			show A "The one" in "degrees"
			show B "The other" in "degrees"
			show WORST "Apart at worst" in "degrees"
			trend A, B "Both"
			FAR on 5s if BOTH & APART > {apart}
			alarm TOO_FAR if FAR "The two have drifted apart"
			""",
		"tests": [["Apart", "ONE.OK1=1 TWO.OK1=1 ONE.N_IN1=500 TWO.N_IN1=480 APART?20 AGAIN^ WORST?20 TOO_FAR?0"], ["Too far", "ONE.OK1=1 TWO.OK1=1 ONE.N_IN1=999 TWO.N_IN1=1 wait=6 TOO_FAR?1"], ["A gap", "ONE.OK1=1 TWO.OK1=1 ONE.N_IN1=500 TWO.N_IN1=480 AGAIN^ TWO=~ TWO.N_IN1=0 wait=3 APART?20 WORST?20 PAST_A.1?-1 PAST_B.1?-1"]]},
	"BP-129": {"name": "Set point from afar", "tier": 13, "family": "monitoring", "sort": "net", "with": ["control_station", "hmi_panel", "plc_cpu"], "purpose": "Someone in the control room wishes for another value. The machine takes it only within its limits and only when it is not run from beside it.",
		"use": ["Temperatures, speeds, levels of a hall far away"], "limits": "The room sees TAKEN only when the machine really has the value. LOCAL at the machine always wins.",
		"params": {"least": [100, 0, 400, "Least the machine takes"], "most": [800, 500, 900, "Most the machine takes"]},
		"text": """
			unit ROOM plc 1
			node MILL 2
			set WISH 0..1000 = 500 "Wish"
			key SEND "Send it"
			num N_NO
			num N_WISH
			num ANSWER
			N_WISH = WISH if rise(SEND)
			N_NO = N_NO + 1 if rise(SEND)
			MILL.N_ASKED = N_WISH
			MILL.N_NO = N_NO
			ANSWER = 0
			ANSWER = 1 if N_NO > 0 & MILL.N_SEEN != N_NO
			ANSWER = MILL.N_SAID if N_NO > 0 & MILL.N_SEEN == N_NO
			show ANSWER "1 on its way, 2 taken, 3 outside its limits, 4 run from beside it"
			show MILL.N_TARGET "What the machine goes by"
			unit MILL plc 2
			switch LOCAL "Run from here"
			num N_ASKED
			num N_NO
			num N_SEEN
			num N_SAID
			keep num N_TARGET = 300
			bit NEW
			NEW = N_NO != N_SEEN
			N_SAID = 2 if NEW
			N_SAID = 3 if NEW & (N_ASKED < {least} | N_ASKED > {most})
			N_SAID = 4 if NEW & LOCAL
			N_TARGET = N_ASKED if NEW & N_SAID == 2
			N_SEEN = N_NO if NEW
			show N_TARGET "Target"
			""",
		"tests": [["Taken", "wait=1 WISH={least+100} SEND^ wait=2 ANSWER?2 MILL.N_TARGET?{least+100}"], ["Outside", "wait=1 WISH={most+50} SEND^ wait=2 ANSWER?3 MILL.N_TARGET?300"], ["Not from here", "wait=1 MILL.LOCAL=1 WISH={least+100} SEND^ wait=2 ANSWER?4 MILL.N_TARGET?300"], ["Lost on the way", "wait=1 WISH={least+100} MILL.net=0 SEND^ wait=3 ANSWER?1 MILL.net=1 wait=2 ANSWER?2 MILL.N_TARGET?{least+100}"]]},
	"BP-130": {"name": "The whole works at a glance", "tier": 13, "family": "monitoring", "sort": "net", "with": ["control_station", "wall_display", "plc_cpu", "data_hub"], "purpose": "Three places, one line each: runs, stands, broken, or nobody knows. A place that is silent is never shown as well.",
		"use": ["The large picture on the wall"], "limits": "Each place says N_STATE by itself: 1 runs, 2 stands, 3 broken. More places are more lines of the same.",
		"text": """
			unit ROOM plc 1
			node MINE 2
			node MILL 3
			node POWER 4
			list STATES 3
			num S1
			num S2
			num S3
			num RUNNING
			num UNKNOWN
			STATES[1] = MINE.N_STATE if valid(MINE)
			STATES[2] = MILL.N_STATE if valid(MILL)
			STATES[3] = POWER.N_STATE if valid(POWER)
			STATES[1] = 9 if !valid(MINE)
			STATES[2] = 9 if !valid(MILL)
			STATES[3] = 9 if !valid(POWER)
			S1 = STATES[1]
			S2 = STATES[2]
			S3 = STATES[3]
			RUNNING = count(STATES, 1)
			UNKNOWN = count(STATES, 9)
			page "The works: 1 runs, 2 stands, 3 broken, 9 unknown"
			show S1 "Mine"
			show S2 "Mill"
			show S3 "Power house"
			show RUNNING "Places at work"
			alarm OFFLINE if UNKNOWN > 0 "A place does not answer"
			alarm BROKEN if count(STATES, 3) > 0 "A place reports a fault"
			unit MINE plc 2
			switch WORKS "Works"
			switch BREAKS "Broken"
			num N_STATE
			N_STATE = 2
			N_STATE = 1 if WORKS
			N_STATE = 3 if BREAKS
			unit MILL plc 3
			switch WORKS "Works"
			switch BREAKS "Broken"
			num N_STATE
			N_STATE = 2
			N_STATE = 1 if WORKS
			N_STATE = 3 if BREAKS
			unit POWER plc 4
			switch WORKS "Works"
			switch BREAKS "Broken"
			num N_STATE
			N_STATE = 2
			N_STATE = 1 if WORKS
			N_STATE = 3 if BREAKS
			""",
		"tests": [["All at work", "MINE.WORKS=1 MILL.WORKS=1 POWER.WORKS=1 wait=2 RUNNING?3 UNKNOWN?0 OFFLINE?0"], ["One is broken", "MINE.WORKS=1 MILL.BREAKS=1 wait=2 S2?3 BROKEN?1 RUNNING?1"], ["Silent is not well", "MINE.WORKS=1 MILL.WORKS=1 wait=2 MINE.net=0 wait=3 S1?9 OFFLINE?1 RUNNING?1 MINE.net=1 wait=2 S1?1 OFFLINE?0"]]},
}
