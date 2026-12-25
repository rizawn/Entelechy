class_name PlansPlc
extends RefCounted
## BP-071 to BP-095: programs for the modular controller, with the modules they need, settings and tests. Each is the
## same text a player writes and is read, tried and loaded by the same rules. See PlanBook and PlcText.

const ALL: Dictionary = {
	"BP-071": {"name": "Digital input rack", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_cpu", "plc_supply", "plc_inputs", "plc_outputs"], "purpose": "Eight switched inputs made steady, counted and shown.",
		"use": ["The first program for a new rack", "Finds the wire that chatters"], "limits": "Everything is read once a round: a pulse shorter than a round can be missed, use a counter module for those. Without current at its module an input is low. BAD: more than so many changes in ten seconds at one input.",
		"params": {"calm": [2, 1, 20, "Steady for, tenths of a second"], "most": [20, 4, 99, "Changes in ten seconds"]},
		"text": """
			@i<8 in FIELD{i} 1.{i+1}
			@i<8 out GOOD{i} 2.{i+1}
			num CHANGES
			bit BAD
			@i<8 UP{i} on {calm*10}ms if FIELD{i}
			@i<8 DOWN{i} on {calm*10}ms if !FIELD{i}
			@i<8 GOOD{i} set if UP{i}
			@i<8 GOOD{i} reset if DOWN{i}
			@i<8 CHANGES = CHANGES + 1 if rise(FIELD{i}) | fall(FIELD{i})
			ROUND on 10s if !ROUND
			CHANGES = 0 if ROUND
			BAD set if CHANGES > {most}
			BAD reset if ACK
			lamp BAD "An input chatters"
			show CHANGES "Changes in ten seconds\"""",
		"tests": [["Passes on what is steady", "wait=0.5 FIELD0=1 wait=3 GOOD0?1 GOOD1?0 FIELD0=0 wait=3 GOOD0?0"], ["Chatters", "wait=0.5 FIELD3^{most} BAD?1 FIELD3=0 wait=11 CHANGES?0 BAD?1 ACK=1 BAD?0"]]},
	"BP-072": {"name": "Digital output rack", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_outputs", "plc_relays", "operator_panel"], "purpose": "Eight outputs that are only on while all is well, and a way to try each by hand.",
		"use": ["Trying the wires of a new cabinet", "One switch that puts a hall to rest"], "limits": "An output gives 10 V through 100 ohm: enough for a signal, not for a motor. Load goes over a relay module, 10 A for a contact. If the controller stops or its current is gone, every output is off.",
		"text": """
			in ENABLE 1.1
			in FAULT 1.2
			@i<8 out OUT{i} 2.{i+1}
			out HEALTHY 3.1
			num IMAGE
			set BY_HAND 0..255 = 0 "Try these outputs"
			switch TRY "Try by hand"
			bit SAFE
			SAFE = ENABLE & !FAULT
			HEALTHY = SAFE
			IMAGE = 0
			IMAGE = BY_HAND if TRY
			@i<8 OUT{i} = SAFE & IMAGE / {2^i} mod 2 == 1
			lamp SAFE "Released\"""",
		"tests": [["By hand, one after the other", "ENABLE=1 TRY=1 BY_HAND=5 OUT0?1 OUT1?0 OUT2?1 BY_HAND=128 OUT7?1 OUT0?0"], ["A fault clears them", "ENABLE=1 TRY=1 BY_HAND=255 OUT3?1 FAULT=1 OUT3?0 HEALTHY?0 FAULT=0 OUT3?1 ENABLE=0 OUT3?0"], ["After a power cut", "ENABLE=1 TRY=1 BY_HAND=255 OUT3?1 ENABLE=0 off=2 OUT3?0"]]},
	"BP-073": {"name": "Analog input rack", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_analog_in", "level_sensor", "pressure_sensor", "hmi_panel"], "purpose": "Four readings, smoothed, each with a sign whether it can be trusted.",
		"use": ["Tank, pressure, heat and current on one panel"], "limits": "1 to 9 V are 0 to 100%. Below half a volt the wire is cut: the reading is not used and VALID goes low. Smoothing makes it slower: a jump is there to nine tenths after two and a half times the setting.",
		"params": {"smooth": [4, 1, 20, "Smoothing, tenths of a second"]},
		"text": """
			@i<4 in RAW{i} 1.{i+1} analog
			@i<4 num V{i}
			@i<4 num SUM{i}
			out VALID 2.1
			@i<4 SUM{i} = SUM{i} + RAW{i} - SUM{i} / {smooth} if valid(RAW{i})
			@i<4 V{i} = SUM{i} / {smooth}
			VALID = valid(RAW0) & valid(RAW1) & valid(RAW2) & valid(RAW3)
			@i<4 show V{i} "Channel {i+1}"
			alarm CUT if !VALID "A reading is missing\"""",
		"tests": [["Follows", "RAW0=50% RAW1=0% RAW2=100% RAW3=25% wait={smooth} V0?50% V1?0% V2?100% V3?25% VALID?1"], ["Keeps the last when a wire is cut", "RAW0=50% wait={smooth} V0?50% RAW0=~ wait=2 V0?50% VALID?0 CUT?1 RAW0=60% wait={smooth} V0?60% VALID?1"]]},
	"BP-074": {"name": "Analog output rack", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_analog_out", "motor_drive", "governor_drive"], "purpose": "Two set points that move no faster than a machine can follow.",
		"use": ["A motor drive that starts softly", "The speed of a turbine"], "limits": "Channel 1 gives 0 to 10 V for a motor drive, channel 2 gives 1 to 9 V for a governor drive. Without ENABLE both go to nothing at once.",
		"params": {"step": [20, 2, 200, "Change in a tenth of a second, thousandths"], "most": [100, 10, 100, "Never more than, percent"]},
		"text": """
			in ENABLE 1.1
			out DRIVE 2.1 analog
			out SPEED 2.2 signal
			set WANT_A 0..1000 = 500 "Drive"
			set WANT_B 0..1000 = 500 "Governor"
			num A
			num B
			A = min(A + {step} * SCAN, min(WANT_A, {most}%))
			A = max(A - 2 * {step} * SCAN, WANT_A) if A > WANT_A
			B = min(B + {step} * SCAN, min(WANT_B, {most}%))
			B = max(B - 2 * {step} * SCAN, WANT_B) if B > WANT_B
			A = 0 if !ENABLE
			B = 0 if !ENABLE
			DRIVE = A
			SPEED = B
			show A "Drive gets"
			show B "Governor gets\"""",
		"tests": [["?most=100 Goes there and stays", "ENABLE=1 WANT_A=400 wait={400/step/10+2} DRIVE?400 WANT_A=100 wait={400/step/10+2} DRIVE?100"], ["Not more than it may", "ENABLE=1 WANT_A=1000 WANT_B=1000 wait={1000/step/10+2} DRIVE?{most}% SPEED?{most}%"], ["Off at once", "ENABLE=1 wait=3 DRIVE?>10 ENABLE=0 DRIVE?0 SPEED?0"]]},
	"BP-075": {"name": "Start and stop station", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_inputs", "plc_relays", "speed_sensor", "contactor"], "purpose": "Start, stop, and a look whether the machine really runs.",
		"use": ["The ladder everybody begins with"], "limits": "STOP is wired the other way round: it is high while all is well, so a cut wire stops. FEEDBACK has to come in the time set or the start is given up. Its own fuse and overload relay stay where they are.",
		"params": {"wait": [3, 1, 30, "Has to turn within, seconds"]},
		"text": """
			in START 1.1
			in STOP_OK 1.2
			in FEEDBACK 1.3
			out RUN 2.1
			bit FAILED
			RUN = (START | RUN) & STOP_OK & !FAILED
			LATE on {wait}s if RUN & !FEEDBACK
			FAILED set if LATE
			FAILED reset if ACK & !START
			alarm NO_TURN if FAILED "It was told to run and does not"
			lamp RUN "Runs\"""",
		"tests": [["Holds itself", "STOP_OK=1 START^ RUN?1 FEEDBACK=1 wait={wait+1} RUN?1 STOP_OK=0 RUN?0 STOP_OK=1 RUN?0"], ["Both pressed: stop wins", "STOP_OK=0 START=1 RUN?0"], ["It does not turn", "STOP_OK=1 START^ RUN?1 wait={wait+1} RUN?0 NO_TURN?1 START^ RUN?0 ACK=1 ACK=0 START^ RUN?1"], ["After a power cut", "STOP_OK=1 FEEDBACK=1 START^ RUN?1 off=1 RUN?0"]]},
	"BP-076": {"name": "Timer sequence", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_inputs", "plc_outputs", "machine_interface"], "purpose": "Three stages, each for its time and only when the machine says it is ready.",
		"use": ["Fill, stir, empty", "Preheat, press, cool"], "limits": "A stage ends when its time is up and READY of it is high. If READY does not come within the limit the sequence stops and says so. A power cut ends it.",
		"params": {"a": [3, 1, 120, "Stage 1, seconds"], "b": [5, 1, 120, "Stage 2, seconds"], "c": [2, 1, 120, "Stage 3, seconds"], "late": [20, 5, 600, "Longest wait after that, seconds"]},
		"text": """
			in START 1.1
			in HALT 1.2
			@i<3 in READY{i+1} 1.{i+3}
			@i<3 out OUT{i+1} 2.{i+1}
			out DONE 2.4
			sequence RUN if rise(START) stop if HALT reset if ACK
			step ONE do OUT1 then TWO when READY1 & RUN.time >= {a}s fail after {a+late}s
			step TWO do OUT2 then THREE when READY2 & RUN.time >= {b}s fail after {b+late}s
			step THREE do OUT3 then OVER when READY3 & RUN.time >= {c}s fail after {c+late}s
			step OVER do DONE then end when RUN.time >= 1s
			alarm STUCK if RUN.fault "A stage did not become ready"
			show RUN "Stage\"""",
		"tests": [["In order", "READY1=1 READY2=1 READY3=1 START^ RUN?ONE OUT1?1 wait={a+0} wait=0.2 RUN?TWO OUT1?0 OUT2?1 wait={b+0} wait=0.2 RUN?THREE OUT3?1 wait={c+0} wait=0.3 DONE?1 wait=1.2 RUN?rest DONE?0"], ["Waits for the machine, then gives up", "READY1=0 START^ wait={a+late-1} RUN?ONE wait=2 RUN?rest STUCK?1 START^ RUN?rest ACK=1 ACK=0 START^ RUN?ONE"], ["Halt, power cut", "START^ RUN?ONE HALT=1 RUN?rest OUT1?0 HALT=0 START^ RUN?ONE off=1 RUN?rest"]]},
	"BP-077": {"name": "Counter of fast events", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_counter", "proximity_sensor", "machine_interface"], "purpose": "Counts pieces that come faster than the program goes round.",
		"use": ["Boards out of an assembler", "Pieces on a fast belt"], "limits": "The counter module counts by itself, up to five a second, and hands over the sum; a big program may take several tenths for a round and still loses none. The sum of the module begins again at 0 after 65535, the program does not mind.",
		"params": {"goal": [100, 1, 9999, "Reached at"]},
		"text": """
			in PULSES 1.1 count
			in RESET 2.1
			out REACHED 3.1
			keep num TOTAL
			keep num LAST
			keep bit KNOWN
			num NEW
			NEW = PULSES - LAST
			NEW = NEW + 65536 if NEW < 0
			NEW = 0 if !KNOWN | !valid(PULSES)
			LAST = PULSES if valid(PULSES)
			KNOWN set if valid(PULSES)
			TOTAL = TOTAL + NEW
			TOTAL = 0 if RESET
			REACHED = TOTAL >= {goal}
			show TOTAL "Pieces\"""",
		"tests": [["Many in one round", "PULSES=10 PULSES=14 TOTAL?4 PULSES=20 TOTAL?10"], ["Round the end", "PULSES=65530 PULSES=65534 TOTAL?4 PULSES=3 TOTAL?9"], ["Goal, reset, module without current", "PULSES=5 PULSES={goal+5} REACHED?1 RESET=1 TOTAL?0 RESET=0 PULSES=~ wait=1 TOTAL?0 PULSES={goal+7} TOTAL?2"], ["Keeps over a power cut", "PULSES=5 PULSES=9 TOTAL?4 off=3 TOTAL?4"]]},
	"BP-078": {"name": "Limits of a reading", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_analog_in", "hmi_panel", "signal_tower"], "purpose": "Low, high, much too high, and no reading at all: four different things.",
		"use": ["Pressure of a boiler", "Level of a tank"], "limits": "An alarm goes when the value is back by the margin. Seen is not gone: ACK stops the horn, the lamp stays while it lasts. This warns; a safety valve protects.",
		"params": {"low": [20, 1, 90, "Low, percent"], "high": [80, 5, 95, "High, percent"], "top": [92, 6, 99, "Much too high, percent"], "margin": [3, 1, 10, "Margin, percent"]}, "rule": [["low<high", "Low has to be below high"], ["high<top", "High has to be below much too high"]],
		"text": """
			in VALUE 1.1 analog
			out LOW 2.1
			out HIGH 2.2
			out TRIP 2.3
			out HORN 2.4
			LOW set if valid(VALUE) & VALUE < {low}%
			LOW reset if VALUE > {low+margin}% | !valid(VALUE)
			HIGH set if valid(VALUE) & VALUE > {high}%
			HIGH reset if VALUE < {high-margin}% | !valid(VALUE)
			TRIP set if VALUE > {top}% | !valid(VALUE)
			TRIP reset if valid(VALUE) & VALUE < {high}% & ACK
			alarm A_LOW if LOW "Too low"
			alarm A_HIGH if HIGH "Too high"
			alarm A_TRIP if TRIP "Stopped: much too high or no reading"
			HORN = A_LOW.new | A_HIGH.new | A_TRIP.new
			show VALUE "Reading\"""",
		"tests": [["Up", "VALUE=50% ACK^ HORN?0 VALUE={high+1}% HIGH?1 HORN?1 ACK=1 ACK=0 HORN?0 HIGH?1 VALUE={high-1}% HIGH?1 VALUE={high-margin-1}% HIGH?0"], ["Down", "VALUE=50% VALUE={low-1}% LOW?1 VALUE={low+1}% LOW?1 VALUE={low+margin+1}% LOW?0"], ["Much too high stays", "VALUE=50% VALUE={top+1}% TRIP?1 VALUE=50% TRIP?1 ACK=1 TRIP?0"], ["No reading", "VALUE=50% VALUE=~ TRIP?1 LOW?0 HIGH?0"]]},
	"BP-079": {"name": "Fault that stays", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_inputs", "plc_relays", "plc_memory"], "purpose": "A fault holds a machine until it is gone and somebody has reset it, also over a power cut.",
		"use": ["Overload relays of a hall", "Doors and covers"], "limits": "Six faults. Reset does nothing while one of them is still there. Without a memory module it forgets when the current goes, and starts held to be on the safe side.",
		"text": """
			@i<6 in FAULT{i} 1.{i+1}
			in RESET 1.7
			in READY 1.8
			out INHIBIT 2.1
			out BLINK 2.2
			keep bit HELD
			keep num CAUSE
			bit ANY
			ANY = FAULT0 | FAULT1 | FAULT2 | FAULT3 | FAULT4 | FAULT5
			@i<6 CAUSE = {i+1} if FAULT{i} & CAUSE == 0
			HELD set if ANY | FIRST
			HELD reset if rise(RESET) & !ANY
			CAUSE = 0 if !HELD
			INHIBIT = HELD | !READY
			BLINK = HELD & (ANY | SECOND)
			show CAUSE "First fault\"""",
		"tests": [["Reset only when it is gone", "READY=1 INHIBIT?1 RESET^ INHIBIT?0 FAULT2=1 INHIBIT?1 CAUSE?3 RESET^ INHIBIT?1 FAULT2=0 INHIBIT?1 RESET^ INHIBIT?0"], ["The first counts", "READY=1 RESET^ FAULT4=1 FAULT1=1 CAUSE?5"], ["Held RESET is no reset", "READY=1 RESET=1 FAULT0=1 FAULT0=0 INHIBIT?1 RESET=0 RESET=1 INHIBIT?0"], ["Over a power cut", "READY=1 RESET^ FAULT1=1 FAULT1=0 off=5 INHIBIT?1 CAUSE?2"]]},
	"BP-080": {"name": "By hand or by itself", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_inputs", "plc_outputs", "hmi_panel"], "purpose": "Who may tell a machine what to do: the panel or the program, never both.",
		"use": ["Every machine that has to be looked after"], "limits": "Changing over stops the machine first, so nothing starts by surprise. STOP beats both.",
		"text": """
			in AUTO_WANTS 1.1
			in STOP 1.2
			out REQUEST 2.1
			switch AUTO "By itself"
			key GO "Start by hand"
			key HALT "Stop by hand"
			bit HAND
			bit REST
			CHANGED pulse 1s if rise(AUTO) | fall(AUTO)
			HAND = (GO | HAND) & !HALT & !AUTO & !STOP & !CHANGED
			REST = STOP | CHANGED
			REQUEST = !REST & (AUTO & AUTO_WANTS | HAND)
			lamp REQUEST "Asked to run\"""",
		"tests": [["By hand", "GO^ REQUEST?1 AUTO_WANTS=1 HALT^ REQUEST?0"], ["By itself", "AUTO=1 wait=2 REQUEST?0 AUTO_WANTS=1 REQUEST?1 GO^ AUTO_WANTS=0 REQUEST?0"], ["Changing over stops", "GO^ REQUEST?1 AUTO=1 REQUEST?0 wait=2 REQUEST?0 AUTO=0 wait=2 REQUEST?0"], ["Stop", "AUTO=1 AUTO_WANTS=1 wait=2 REQUEST?1 STOP=1 REQUEST?0"]]},
	"BP-081": {"name": "Choice of product", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_inputs", "plc_outputs", "item_reader", "machine_interface"], "purpose": "Chooses one of up to four products, only one that is allowed and only while the machine is empty.",
		"use": ["Which of four machines or lines works"], "limits": "ALLOWED0 to 3 come from switches or from other machines. A product that is not allowed is refused and says so. The choice does not change while READY is low.",
		"text": """
			@i<4 in ALLOWED{i} 1.{i+1}
			in READY 1.5
			@i<4 out MAKE{i} 2.{i+1}
			set PRODUCT 0..4 = 0 "Product, 0 for none"
			num NOW
			bit REFUSED
			bit MAY
			MAY = PRODUCT == 0 | PRODUCT == 1 & ALLOWED0 | PRODUCT == 2 & ALLOWED1 | PRODUCT == 3 & ALLOWED2 | PRODUCT == 4 & ALLOWED3
			NOW = PRODUCT if MAY & READY
			REFUSED = !MAY
			@i<4 MAKE{i} = NOW == {i+1} & ALLOWED{i}
			lamp REFUSED "Not allowed"
			show NOW "Makes\"""",
		"tests": [["Changes when empty", "READY=1 ALLOWED0=1 ALLOWED2=1 PRODUCT=1 MAKE0?1 READY=0 PRODUCT=3 MAKE0?1 MAKE2?0 READY=1 MAKE2?1 MAKE0?0"], ["Refused", "READY=1 ALLOWED0=1 PRODUCT=1 PRODUCT=2 REFUSED?1 MAKE1?0 MAKE0?1"], ["Permission goes", "READY=1 ALLOWED0=1 PRODUCT=1 MAKE0?1 ALLOWED0=0 MAKE0?0"]]},
	"BP-082": {"name": "Handshake with a machine", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_inputs", "plc_outputs", "machine_interface"], "purpose": "One order, one start, one answer. An order is never done twice because a signal came twice.",
		"use": ["Orders to a robot or a press"], "limits": "ORDER is a number that goes up with each new order. The machine answers DONE once for each. If READY or DONE does not come in time the order is kept and FAILED is raised; RETRY gives the same order again.",
		"params": {"late": [30, 2, 600, "Has to be done within, seconds"]},
		"text": """
			in READY 1.1
			in DONE 1.2
			in RETRY 1.3
			in REQUEST 1.4
			out START 2.1
			out BUSY 2.2
			out FAILED 2.3
			keep num ORDER
			keep num FINISHED
			num WAITING
			ORDER = ORDER + 1 if rise(REQUEST) & ORDER - FINISHED < 9
			WAITING = ORDER - FINISHED
			sequence JOB if WAITING > 0 & READY & !FAILED reset if rise(RETRY)
			step CALL do START, BUSY then WORK when !READY fail after 5s
			step WORK do BUSY then CLOSE when rise(DONE) fail after {late}s
			step CLOSE then end when JOB.time > 0
			FINISHED = FINISHED + 1 if rise(CLOSE)
			FAILED set if JOB.fault
			FAILED reset if rise(RETRY)
			show ORDER "Orders"
			show FINISHED "Done"
			alarm LATE if FAILED "The machine does not answer\"""",
		"tests": [["One after the other", "READY=1 REQUEST^2 ORDER?2 START?1 READY=0 START?0 DONE^ wait=0.5 FINISHED?1 BUSY?0 READY=1 wait=0.3 START?1 READY=0 DONE^ wait=0.5 FINISHED?2 READY=1 wait=1 START?0"], ["An answer too many", "READY=1 DONE^3 FINISHED?0 REQUEST^ READY=0 DONE=1 wait=1 DONE=0 DONE^ wait=0.5 FINISHED?1"], ["No answer, once more", "READY=1 REQUEST^ READY=0 wait={late+1} FAILED?1 FINISHED?0 READY=1 RETRY^ wait=0.5 START?1 FAILED?0 READY=0 DONE^ wait=0.5 FINISHED?1"], ["Power cut while it works", "READY=1 REQUEST^ READY=0 off=2 FINISHED?0 READY=1 wait=0.5 START?1"]]},
	"BP-083": {"name": "Belt in zones", "tier": 11, "family": "control", "sort": "plc", "with": ["proximity_sensor", "machine_interface", "electric_conveyor"], "purpose": "Four pieces of belt that only hand on when the next one is free: nothing ever pushes.",
		"use": ["A buffer before a slow machine"], "limits": "A sensor at the end of each zone, a machine interface at each belt. A zone runs while it is empty or the one after it is free.",
		"text": """
			@i<4 in PIECE{i} 1.{i+1}
			in NEXT_READY 1.5
			in STOP 1.6
			@i<4 out RUN{i} 2.{i+1}
			out FULL 2.5
			RUN3 = !STOP & (!PIECE3 | NEXT_READY)
			RUN2 = !STOP & (!PIECE2 | !PIECE3 & RUN3)
			RUN1 = !STOP & (!PIECE1 | !PIECE2 & RUN2)
			RUN0 = !STOP & (!PIECE0 | !PIECE1 & RUN1)
			FULL = PIECE0 & PIECE1 & PIECE2 & PIECE3
			lamp FULL "Full\"""",
		"tests": [["Fills from the end", "NEXT_READY=0 RUN0?1 RUN3?1 PIECE3=1 RUN3?0 RUN2?1 PIECE2=1 RUN2?0 PIECE1=1 RUN1?0 PIECE0=1 RUN0?0 FULL?1"], ["Moves up one by one", "PIECE0=1 PIECE1=1 PIECE2=1 PIECE3=1 NEXT_READY=1 RUN3?1 RUN2?0 PIECE3=0 RUN2?1 RUN1?0"], ["Stop", "STOP=1 RUN0?0 RUN1?0 RUN2?0 RUN3?0"]]},
	"BP-084": {"name": "Two lanes into one", "tier": 11, "family": "control", "sort": "plc", "with": ["proximity_sensor", "machine_interface"], "purpose": "Lets pieces of up to three lanes onto one belt in turns.",
		"use": ["Three furnaces onto one belt"], "limits": "One lane is let go until its piece has left it. The others follow in turn, so no lane waits for ever; one with nothing to give is passed over. A lane whose piece does not move is skipped after the time set.",
		"params": {"late": [5, 2, 60, "Skipped after, seconds"]},
		"text": """
			@i<3 in LANE{i} 1.{i+1}
			in ROOM 1.4
			@i<3 out GO{i} 2.{i+1}
			out STUCK 2.4
			num TURN
			num NOW
			num BEFORE
			bit FREE
			TOO_LONG on {late}s if NOW > 0 & NOW == BEFORE & !TOO_LONG
			BEFORE = NOW
			NOW = 0 if TOO_LONG | NOW == 1 & !LANE0 | NOW == 2 & !LANE1 | NOW == 3 & !LANE2
			FREE = NOW == 0 & ROOM
			NOW = 1 if FREE & LANE0 & (TURN == 0 | TURN == 1 & !LANE1 & !LANE2 | TURN == 2 & !LANE2)
			NOW = 2 if FREE & LANE1 & NOW == 0 & (TURN == 1 | TURN == 2 & !LANE2 & !LANE0 | TURN == 0 & !LANE0)
			NOW = 3 if FREE & LANE2 & NOW == 0 & (TURN == 2 | TURN == 0 & !LANE0 & !LANE1 | TURN == 1 & !LANE1)
			TURN = NOW mod 3 if NOW > 0
			@i<3 GO{i} = NOW == {i+1}
			STUCK set if TOO_LONG
			STUCK reset if ACK
			lamp STUCK "A lane does not move\"""",
		"tests": [["In turns", "ROOM=1 LANE0=1 LANE1=1 LANE2=1 GO0?1 GO1?0 LANE0=0 wait=0.3 GO1?1 LANE0=1 LANE1=0 wait=0.3 GO2?1 LANE2=0 wait=0.3 GO0?1"], ["No room", "ROOM=0 LANE1=1 GO1?0 ROOM=1 GO1?1"], ["One does not move", "ROOM=1 LANE0=1 LANE1=1 GO0?1 wait={late+1} GO1?1 STUCK?1"]]},
	"BP-085": {"name": "Indexed table", "tier": 11, "family": "control", "sort": "plc", "with": ["indexing_table", "plc_inputs", "plc_outputs"], "purpose": "Turns a round table by one place, locks it, and only then lets anybody work.",
		"use": ["A round table with four fixtures"], "limits": "MOVE and LOCK go to the table, AT_PLACE and LOCKED come from it. ALL_CLEAR is high while nobody reaches in. A table that does not arrive in time stops the lot.",
		"params": {"late": [8, 2, 60, "Has to arrive within, seconds"]},
		"text": """
			in INDEX 1.1
			in AT_PLACE 1.2
			in LOCKED 1.3
			in ALL_CLEAR 1.4
			out MOVE 2.1
			out LOCK 2.2
			out WORK 2.3
			keep num PLACE
			sequence TURN if rise(INDEX) & ALL_CLEAR reset if ACK
			step OPEN then ROLL when !LOCKED fail after 3s
			step ROLL do MOVE then SHUT when !AT_PLACE fail after 3s
			step SHUT then HOLD when AT_PLACE fail after {late}s
			step HOLD then end when LOCKED fail after 3s
			LOCK = TURN == 0 & !TURN.fault | HOLD
			PLACE = (PLACE + 1) mod 4 if fall(HOLD) & !TURN.fault
			WORK = TURN == 0 & LOCKED & AT_PLACE & !TURN.fault
			alarm JAM if TURN.fault "The table did not arrive"
			show PLACE "Place\"""",
		"tests": [["One place on", "AT_PLACE=1 LOCKED=1 ALL_CLEAR=1 WORK?1 INDEX^ WORK?0 LOCK?0 LOCKED=0 MOVE?1 AT_PLACE=0 MOVE?0 AT_PLACE=1 LOCK?1 WORK?0 LOCKED=1 wait=0.3 WORK?1 PLACE?1"], ["Somebody reaches in", "AT_PLACE=1 LOCKED=1 ALL_CLEAR=0 INDEX^ WORK?1 LOCK?1"], ["Does not arrive", "AT_PLACE=1 LOCKED=1 ALL_CLEAR=1 INDEX^ LOCKED=0 AT_PLACE=0 wait={late+1} JAM?1 WORK?0 PLACE?0"]]},
	"BP-086": {"name": "Assembly in two stages", "tier": 11, "family": "control", "sort": "plc", "with": ["machine_interface", "level_sensor"], "purpose": "The second stage only starts on what the first has finished, and the first stops when too much lies between.",
		"use": ["Frames, then machines", "Boards, then controllers"], "limits": "DONE1 and DONE2 are pulses of a machine interface. BETWEEN counts what lies between the two. Parts that lack only make a stage wait.",
		"params": {"most": [5, 1, 99, "At most so many between"], "needs": [1, 1, 20, "Stage 2 takes so many of them"]}, "rule": [["needs<=most", "Stage 2 could never start"]],
		"text": """
			in PARTS1 1.1
			in PARTS2 1.2
			in DONE1 1.3
			in DONE2 1.4
			in STOP 1.5
			out STAGE1 2.1
			out STAGE2 2.2
			keep num BETWEEN
			keep num FINISHED
			BETWEEN = BETWEEN + 1 if rise(DONE1)
			FINISHED = FINISHED + 1 if rise(DONE2)
			BETWEEN = max(BETWEEN - {needs}, 0) if rise(DONE2)
			STAGE1 = !STOP & PARTS1 & BETWEEN < {most}
			STAGE2 = !STOP & PARTS2 & BETWEEN >= {needs}
			show BETWEEN "Between"
			show FINISHED "Finished\"""",
		"tests": [["First things first", "PARTS1=1 PARTS2=1 STAGE1?1 STAGE2?0 DONE1^{needs} STAGE2?1 DONE2^ BETWEEN?0 FINISHED?1 STAGE2?0"], ["Too much between", "PARTS1=1 PARTS2=0 DONE1^{most} STAGE1?0 STAGE2?0"], ["Parts lack, stop, power cut", "PARTS1=0 PARTS2=1 DONE1^{needs} STAGE1?0 STAGE2?1 STOP=1 STAGE2?0 off=1 BETWEEN?{needs}"]]},
	"BP-087": {"name": "Change of product", "tier": 11, "family": "control", "sort": "plc", "with": ["machine_interface", "proximity_sensor", "route_gate"], "purpose": "Before another product begins the line runs empty, so nothing gets mixed.",
		"use": ["One line for two kinds of plate"], "limits": "The feed stops first, then the line runs on until it was empty for the time set. Only then does ACTIVE change. An order for the product that is running changes nothing.",
		"params": {"clear": [4, 1, 60, "Empty for, seconds"]},
		"text": """
			in WANT_B 1.1
			in LINE_BUSY 1.2
			in STOP 1.3
			out FEED_A 2.1
			out FEED_B 2.2
			out LINE 2.3
			out CHANGING 2.4
			keep bit ACTIVE_B
			EMPTY on {clear}s if !LINE_BUSY & CHANGING
			CHANGING = WANT_B & !ACTIVE_B | !WANT_B & ACTIVE_B
			ACTIVE_B set if EMPTY & WANT_B
			ACTIVE_B reset if EMPTY & !WANT_B
			FEED_A = !STOP & !ACTIVE_B & !CHANGING
			FEED_B = !STOP & ACTIVE_B & !CHANGING
			LINE = !STOP
			lamp CHANGING "Runs empty\"""",
		"tests": [["Runs empty first", "LINE_BUSY=1 FEED_A?1 WANT_B=1 FEED_A?0 FEED_B?0 LINE?1 wait={clear+2} FEED_B?0 LINE_BUSY=0 wait={clear+1} FEED_B?1 FEED_A?0"], ["Changed its mind", "WANT_B=1 WANT_B=0 wait=0.3 FEED_A?1 CHANGING?0"], ["Power cut", "WANT_B=1 wait={clear+1} FEED_B?1 off=1 wait=0.3 FEED_B?1"]]},
	"BP-088": {"name": "Reject station", "tier": 11, "family": "control", "sort": "plc", "with": ["item_reader", "route_gate"], "purpose": "What the reader does not know as good goes the other way.",
		"use": ["Boards that did not pass", "Foreign pieces on a belt"], "limits": "GOOD_CLASS is CLASS0 of an item reader set to the good piece. GOOD_ROUTE and BAD_ROUTE go to ROUTE0 and ROUTE1 of a gate. When the way for bad ones is full the piece waits: nothing bad ever goes on.",
		"params": {"many": [3, 1, 20, "Alarm after so many bad ones in a row"]},
		"text": """
			in VALID 1.1
			in GOOD_CLASS 1.2
			in GOOD_ROOM 1.3
			in BAD_ROOM 1.4
			out GOOD_ROUTE 2.1
			out BAD_ROUTE 2.2
			out ALARM 2.3
			keep num GOOD
			keep num BAD
			num ROW
			LOOKED on 200ms if VALID
			GOOD_ROUTE = LOOKED & GOOD_CLASS & GOOD_ROOM
			BAD_ROUTE = LOOKED & !GOOD_CLASS & BAD_ROOM
			GOOD = GOOD + 1 if rise(GOOD_ROUTE)
			BAD = BAD + 1 if rise(BAD_ROUTE)
			ROW = ROW + 1 if fall(BAD_ROUTE)
			ROW = 0 if GOOD_ROUTE | ACK
			ALARM = ROW >= {many}
			show GOOD "Good"
			show BAD "Bad"
			alarm FULL if LOOKED & !GOOD_CLASS & !BAD_ROOM "No room for bad pieces\"""",
		"tests": [["Good and bad", "GOOD_ROOM=1 BAD_ROOM=1 GOOD_CLASS=1 VALID=1 wait=2.5 GOOD_ROUTE?1 BAD_ROUTE?0 VALID=0 GOOD_CLASS=0 VALID=1 wait=2.5 BAD_ROUTE?1 GOOD_ROUTE?0 GOOD?1 BAD?1"], ["Bad way full", "GOOD_ROOM=1 BAD_ROOM=0 VALID=1 GOOD_CLASS=0 wait=3 BAD_ROUTE?0 GOOD_ROUTE?0 FULL?1"]]},
	"BP-089": {"name": "Maintenance counter", "tier": 11, "family": "control", "sort": "plc", "with": ["plc_memory", "machine_interface", "hmi_panel"], "purpose": "Counts strokes and hours of a machine and says when it is due for a look.",
		"use": ["Presses, crushers, lathes"], "limits": "Counts pulses of DONE and the time RUN is high. Keeps both without current if a memory module is there. DONE_KEY sets it back and counts how often that was done.",
		"params": {"strokes": [500, 10, 9999, "Due after strokes"], "minutes": [60, 1, 600, "Due after minutes"]},
		"text": """
			in RUN 1.1
			in STROKE 1.2
			out DUE 2.1
			key DONE_KEY "Looked after"
			keep num STROKES
			keep num TENTHS
			keep num TIMES
			num MINUTES
			STROKES = STROKES + 1 if rise(STROKE)
			TENTHS = TENTHS + SCAN if RUN
			TIMES = TIMES + 1 if rise(DONE_KEY)
			STROKES = 0 if DONE_KEY
			TENTHS = 0 if DONE_KEY
			MINUTES = TENTHS / 600
			DUE = STROKES >= {strokes} | MINUTES >= {minutes}
			show STROKES "Strokes"
			show MINUTES "Minutes"
			show TIMES "Looked after"
			lamp DUE "Due\"""",
		"tests": [["?strokes<1000 By strokes", "STROKE^{strokes-1} DUE?0 STROKE^ DUE?1 DONE_KEY^ DUE?0 STROKES?0 TIMES?1"], ["?minutes<9 By time", "RUN=1 wait={minutes*60+2} DUE?1"], ["Keeps over a power cut", "STROKE^7 off=2 STROKES?7"]]},
	"BP-090": {"name": "Water works", "tier": 11, "family": "fluids", "sort": "plc", "with": ["level_sensor", "flow_sensor", "position_sensor", "solenoid_valve", "electric_pump"], "purpose": "A source, a tank, two pumps and a valve: always water, never a pump that runs dry.",
		"use": ["The water of a whole works"], "limits": "The valve opens first and says so, then a pump runs. The second helps when the tank is very low. No flow for the time set while a pump runs: pumps off, alarm, a new try after a rest. Pumps hang on relay contacts.",
		"params": {"low": [40, 10, 80, "Fill below, percent"], "high": [85, 20, 95, "Full at, percent"], "dry": [6, 2, 60, "No water after, seconds"], "rest": [30, 5, 600, "Rest, seconds"]}, "rule": [["low<high", "Fill below has to be under full"]],
		"text": """
			in SOURCE 1.1 analog
			in TANK 1.2 analog
			in FLOW 1.3 analog
			in VALVE_OPEN 2.1
			out VALVE 3.1
			out PUMP1 3.2
			out PUMP2 3.3
			bit WANT
			bit SAFE
			num LAST_TANK
			WANT set if valid(TANK) & TANK < {low}%
			WANT reset if TANK > {high}% | !valid(TANK)
			SAFE = valid(SOURCE) & SOURCE > 10% & !RESTING
			VALVE = WANT & SAFE
			PUMP1 = VALVE & VALVE_OPEN & !DRY
			PUMP2 = PUMP1 & TANK < {low/2}%
			DRY on {dry}s if VALVE & VALVE_OPEN & (FLOW < 5% | !valid(FLOW))
			RESTING off {rest}s if DRY
			alarm NO_WATER if RESTING "A pump runs and no water comes"
			alarm NO_READING if !valid(TANK) | !valid(SOURCE) "A level cannot be read"
			show TANK "Tank"
			show SOURCE "Source"
			lamp PUMP1 "Pump 1"
			lamp PUMP2 "Pump 2\"""",
		"tests": [["Fills", "SOURCE=80% FLOW=40% TANK={low-2}% VALVE?1 PUMP1?0 VALVE_OPEN=1 PUMP1?1 PUMP2?0 TANK={high-1}% PUMP1?1 TANK={high+1}% PUMP1?0 VALVE?0"], ["Very low: two pumps", "SOURCE=80% FLOW=40% VALVE_OPEN=1 TANK={low/2-2}% PUMP1?1 PUMP2?1"], ["No water comes", "SOURCE=80% FLOW=0% VALVE_OPEN=1 TANK={low-2}% PUMP1?1 wait={dry+1} PUMP1?0 NO_WATER?1 wait={rest+0} FLOW=40% wait=2 PUMP1?1"], ["Source empty, sensor cut", "SOURCE=5% TANK={low-2}% VALVE_OPEN=1 FLOW=40% PUMP1?0 SOURCE=80% PUMP1?1 TANK=~ PUMP1?0 NO_READING?1"]]},
	"BP-091": {"name": "Start of a boiler", "tier": 11, "family": "thermal", "sort": "plc", "with": ["industrial_boiler", "level_sensor", "pressure_sensor", "steam_solenoid_valve", "machine_interface"], "purpose": "Water, then fire, then pressure, then steam to the works, each only when the last is there.",
		"use": ["Starting a power house from cold"], "limits": "FUEL holds the arm that brings fuel, FEED the feed pump, STEAM the main valve. Water too low at any time stops the fuel at once. Safety valve and float of the boiler do their work without it.",
		"params": {"water": [60, 30, 90, "Water before the fire, percent"], "steam": [70, 20, 85, "Pressure before the works, percent"], "late": [300, 30, 900, "Longest for one step, seconds"]},
		"text": """
			in LEVEL 1.1 analog
			in PRESSURE 1.2 analog
			in START 2.1
			in STOP 2.2
			out FEED 3.1
			out FUEL 3.2
			out STEAM 3.3
			out ON_LINE 3.4
			bit SAFE
			SAFE = valid(LEVEL) & valid(PRESSURE) & LEVEL > 25% & PRESSURE < 95%
			sequence UP if rise(START) stop if STOP | !valid(LEVEL) reset if ACK
			step WATER then FIRE when LEVEL >= {water}% fail after {late}s
			step FIRE then OPEN when PRESSURE >= {steam}% fail after {late}s
			step OPEN do ON_LINE
			FEED set if UP > 0 & LEVEL < {water}%
			FEED reset if UP == 0 | LEVEL > {water+8}%
			FUEL = (FIRE | OPEN) & SAFE & PRESSURE < 90%
			STEAM = OPEN & PRESSURE > {steam/2}%
			alarm FAILED if UP.fault "The start took too long"
			alarm DRY if UP > 0 & LEVEL < 25% "Too little water"
			show LEVEL "Water"
			show PRESSURE "Pressure"
			show UP "Step\"""",
		"tests": [["From cold", "LEVEL=15% PRESSURE=0% START^ UP?WATER FEED?1 FUEL?0 LEVEL={water+1}% UP?FIRE FUEL?1 STEAM?0 PRESSURE={steam+1}% UP?OPEN STEAM?1 ON_LINE?1"], ["Too little water", "LEVEL={water+1}% PRESSURE={steam+1}% START^ wait=0.5 UP?OPEN FUEL?1 LEVEL=20% FUEL?0 DRY?1 FEED?1"], ["Takes too long", "LEVEL=15% PRESSURE=0% START^ wait={late+1} FAILED?1 FUEL?0"], ["Stop, reading lost", "LEVEL={water+1}% PRESSURE=50% START^ wait=0.3 FUEL?1 STOP=1 FUEL?0 STOP=0 START^ wait=0.3 FUEL?1 LEVEL=~ FUEL?0 UP?rest"]]},
	"BP-092": {"name": "Two cooling pumps in turn", "tier": 11, "family": "thermal", "sort": "plc", "with": ["temperature_sensor", "electric_pump", "flow_sensor", "plc_memory"], "purpose": "Both pumps get old at the same pace, and when one fails the other takes over.",
		"use": ["Condenser of a turbine", "Cooling of crystal growers"], "limits": "The pumps change after the time set and when one of them brings no water for five seconds. When neither does, FAILED: the machine that is cooled has to be stopped.",
		"params": {"on": [50, 10, 90, "Cools above, percent"], "off": [40, 5, 85, "Until below, percent"], "swap": [60, 1, 600, "Change after, minutes"]}, "rule": [["off<on", "Off has to be below on"]],
		"text": """
			in HEAT 1.1 analog
			in FLOW 1.2 analog
			out PUMP1 2.1
			out PUMP2 2.2
			out FAILED 2.3
			keep num TENTHS
			keep bit SECOND_ONE
			bit COOL
			bit CHANGE
			bit BAD1
			bit BAD2
			COOL set if HEAT > {on}% | !valid(HEAT)
			COOL reset if valid(HEAT) & HEAT < {off}%
			TENTHS = TENTHS + SCAN if COOL
			NO_FLOW on 5s if COOL & FLOW < 5% & !CHANGE
			BAD1 set if NO_FLOW & !SECOND_ONE
			BAD2 set if NO_FLOW & SECOND_ONE
			BAD1 reset if ACK
			BAD2 reset if ACK
			CHANGE = TENTHS >= {swap*600} | NO_FLOW
			TENTHS = 0 if CHANGE
			SECOND_ONE = !SECOND_ONE & (CHANGE | BAD1) | SECOND_ONE & !CHANGE & !BAD2 | BAD1 & !BAD2
			PUMP1 = COOL & !SECOND_ONE & !BAD1
			PUMP2 = COOL & SECOND_ONE & !BAD2
			FAILED = BAD1 & BAD2
			alarm P1 if BAD1 "Pump 1 brings no water"
			alarm P2 if BAD2 "Pump 2 brings no water"
			show HEAT "Heat\"""",
		"tests": [["Cools", "FLOW=50% HEAT={on+1}% PUMP1?1 PUMP2?0 HEAT={off-1}% PUMP1?0"], ["Pump 1 fails", "FLOW=0% HEAT={on+1}% PUMP1?1 wait=5.5 FLOW=50% wait=0.3 PUMP1?0 PUMP2?1 P1?1 FAILED?0"], ["Both fail", "FLOW=0% HEAT={on+1}% wait=12 FAILED?1 PUMP1?0 PUMP2?0"], ["?swap<5 In turns", "FLOW=50% HEAT={on+1}% PUMP1?1 wait={swap*60+1} PUMP2?1 PUMP1?0"], ["Reading lost: cools", "FLOW=50% HEAT=0% PUMP1?0 HEAT=~ PUMP1?1"]]},
	"BP-093": {"name": "Loads one after the other", "tier": 11, "family": "energy", "sort": "plc", "with": ["current_sensor", "voltage_sensor", "contactor", "plc_relays"], "purpose": "After a power cut the machines come back one by one, and only as many as the current is enough for.",
		"use": ["A hall behind one generator"], "limits": "Each load is let in when the voltage is good and the used share leaves room for it. The last one goes first when it gets too much. LOAD is a current sensor at the main line.",
		"params": {"room": [70, 20, 90, "Next one below, percent"], "most": [90, 30, 99, "Too much above, percent"], "gap": [4, 3, 60, "Between two, seconds"]}, "rule": [["room<most", "The first limit has to be below the second"]],
		"text": """
			in VOLTS 1.1 analog
			in LOAD 1.2 analog
			@i<4 in WANT{i} 2.{i+1}
			@i<4 out LET{i} 3.{i+1}
			num ON
			bit GOOD
			num ASKED
			GOOD = valid(VOLTS) & valid(LOAD) & VOLTS > 40%
			CALM on {gap}s if GOOD & LOAD < {room}% & !CALM
			HEAVY on 1s if GOOD & LOAD > {most}% & !HEAVY
			ON = min(ON + 1, 4) if CALM
			ON = max(ON - 1, 0) if HEAVY
			ON = 0 if !GOOD
			@i<4 LET{i} = GOOD & WANT{i} & ON > {i}
			show LOAD "Load"
			show ON "Released\"""",
		"tests": [["One by one", "VOLTS=80% LOAD=10% [i<4 WANT{i}=1] LET0?0 wait={gap+1} LET0?1 LET1?0 wait={gap+0} LET1?1 wait={gap*2+1} LET3?1"], ["Too much", "VOLTS=80% LOAD=10% [i<4 WANT{i}=1] wait={gap*4+3} LET3?1 LOAD={most+1}% wait=1.5 LET3?0 LET2?1 LOAD={room+1}% wait={gap*2} LET3?0"], ["Current gone", "VOLTS=80% LOAD=10% WANT0=1 wait={gap+1} LET0?1 VOLTS=0% LET0?0 VOLTS=80% LET0?0 wait={gap+1} LET0?1"]]},
	"BP-094": {"name": "Panel for a machine", "tier": 11, "family": "monitoring", "sort": "plc", "with": ["hmi_panel", "machine_interface"], "purpose": "Everything about one machine on a screen: what it does, what is wrong, and four keys.",
		"use": ["Beside every press and furnace"], "limits": "What is asked for goes through the rules of the program; the panel by itself moves nothing. Is the panel off, the machine goes on as it was told. SET_BATCH outside its limits is not taken.",
		"text": """
			in RUNNING 1.1
			in M_FAULT 1.2
			in INPUT 1.3
			in SPACE 1.4
			in DONE 1.5
			out ENABLE 2.1
			out HOLD 2.2
			key GO "Start"
			key HALT "Stop"
			switch BATCH_ON "Stop after a batch"
			set SET_BATCH 1..500 = 20 "Pieces in a batch"
			bit ON
			keep num MADE
			num BATCH
			num STATE
			MADE = MADE + 1 if rise(DONE)
			BATCH = BATCH + 1 if rise(DONE)
			BATCH = 0 if rise(GO) & !ON
			ON = (GO | ON) & !HALT & !M_FAULT & !(BATCH_ON & BATCH >= SET_BATCH)
			ENABLE = ON
			HOLD = !ON
			STATE = 0
			STATE = 1 if ON & RUNNING
			STATE = 2 if ON & !INPUT
			STATE = 3 if ON & !SPACE
			STATE = 4 if M_FAULT
			show STATE "0 off, 1 runs, 2 no material, 3 full, 4 fault"
			show MADE "Made"
			show BATCH "In this batch"
			lamp RUNNING "Runs"
			alarm BROKEN if M_FAULT "The machine reports a fault"
			alarm EMPTY if ON & !INPUT "No material\"""",
		"tests": [["Start and stop", "INPUT=1 SPACE=1 GO^ ENABLE?1 RUNNING=1 STATE?1 HALT^ ENABLE?0 HOLD?1 STATE?0"], ["A batch", "INPUT=1 SPACE=1 SET_BATCH=3 BATCH_ON=1 GO^ DONE^3 ENABLE?0 BATCH?3 GO^ ENABLE?1 BATCH?0"], ["Wrong number", "SET_BATCH=9999 SET_BATCH?500"], ["What is wrong", "INPUT=0 SPACE=1 GO^ STATE?2 EMPTY?1 M_FAULT=1 STATE?4 ENABLE?0"]]},
	"BP-095": {"name": "Alarms that have to be seen", "tier": 11, "family": "monitoring", "sort": "plc", "with": ["hmi_panel", "signal_tower"], "purpose": "Six faults, each with its words, a horn until somebody has looked, a lamp until it is over.",
		"use": ["The board at the door of a hall"], "limits": "Seen is not gone: ACK never clears a fault. What came and went before anybody looked still waits to be seen. The horn may be silenced for a while by the setting, the lamp may not.",
		"params": {"quiet": [0, 0, 1, "The horn", ["until it is seen", "for ten seconds only"]]},
		"text": """
			@i<6 in F{i} 1.{i+1}
			in KEY 1.7
			out LAMP 2.1
			out HORN 2.2
			bit NEW
			keep num COUNT
			@i<6 alarm FAULT{i+1} if F{i} "Fault {i+1}"
			NEW = FAULT1.new & !KEY | FAULT2.new & !KEY | FAULT3.new & !KEY | FAULT4.new & !KEY | FAULT5.new & !KEY | FAULT6.new & !KEY
			ACK_OUT pulse 200ms if rise(KEY)
			?quiet=0 HORN = NEW
			?quiet=1 LOUD pulse 10s if rise(NEW)
			?quiet=1 HORN = NEW & LOUD
			LAMP = NEW & SECOND | !NEW & (FAULT1 | FAULT2 | FAULT3 | FAULT4 | FAULT5 | FAULT6)
			COUNT = COUNT + 1 if rise(NEW)
			show COUNT "Times it rang\"""",
		"tests": [["Seen, over", "F2=1 HORN?1 ACK=1 ACK=0 HORN?0 LAMP?1 FAULT3?1 F2=0 LAMP?0"], ["Gone before it was seen", "F1=1 F1=0 wait=1 HORN?1 FAULT2?0 ACK=1 ACK=0 HORN?0"], ["?quiet=1 Ten seconds", "F1=1 HORN?1 wait=11 HORN?0 NEW?1"]]},
}
