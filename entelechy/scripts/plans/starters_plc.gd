class_name StartersPlc
extends RefCounted
## The first programs of a controller, and those with which it leads drills, belts, machines, cranes, vehicles, trains and
## screens. See Starters, PlcText.

const WIRED: String = "A controller with its supply, an input and an output module"
const CABLE: String = "A controller with its supply on the same data cable, and the address set at the device with [T]"
const CUT: String = "A cut wire reads low: it does not start. Without current every output is off. "
const SILENT: String = "Does the device not answer, nothing is ordered and the alarm says so. "
const CPU: Dictionary = {"plc_cpu": {}}
const DRILLS: Dictionary = {"plc_cpu": {}, "smart_drill": {}, "plc_drill": {}, "multi_drill": {}, "cnc_rig": {}, "extraction_station": {}}
const DIGGERS: Dictionary = {"plc_cpu": {}, "grading_rig": {}, "earthmover": {}}
const PUMP: Dictionary = {"plc_cpu": {}, "concrete_pump": {}}

const ALL: Dictionary = {
	# ------------------------------------------------ the controller by itself
	"ST-P1": {"name": "Start and stop", "lang": "plc", "level": 1, "for": CPU, "does": "START switches a machine on and it stays on, STOP or a fault switches it off. STOP always wins.",
		"needs": [WIRED, "Buttons at 1.1 START and 1.2 STOP; STOP is high while nobody presses it", "FAULT of the machine at 1.3"], "gives": ["2.1 RUN to ENABLE of a machine interface or to a contactor", "2.2 its lamp"], "fails": CUT + "After a power cut it waits for START.",
		"text": """
			in START 1.1                // slot 1, channel 1
			in STOP_OK 1.2              // high while nobody presses STOP: so a cut wire stops too
			in FAULT 1.3
			out RUN 2.1
			out LAMP 2.2
			RUN = (START | RUN) & STOP_OK & !FAULT    // | is or, & is and, ! is not. RUN keeps itself on
			LAMP = RUN
			lamp RUN "Runs"
			""",
		"tests": [["It stays on", "STOP_OK=1 START^ RUN?1 LAMP?1 STOP_OK=0 RUN?0 STOP_OK=1 RUN?0"], ["Both pressed: stop wins", "STOP_OK=0 START=1 RUN?0"], ["A fault", "STOP_OK=1 START^ FAULT=1 RUN?0 FAULT=0 RUN?0"], ["After a power cut", "STOP_OK=1 START^ RUN?1 off=1 RUN?0"]]},
	"ST-P2": {"name": "A belt that waits", "lang": "plc", "level": 2, "for": CPU, "does": "Lets a belt run while something comes and there is room behind it, and stops it when nothing has come for a while.",
		"needs": [WIRED, "A proximity sensor in front of the belt at 1.1", "FULL of the store or machine behind it at 1.2"], "gives": ["2.1 BELT to ENABLE of the machine interface at the belt"], "fails": CUT + "Is the store behind it full, the belt stands and nothing is lost.",
		"params": {"rest": [10, 1, 120, "Seconds it runs on after the last piece"]},
		"text": """
			in PIECE 1.1
			in FULL 1.2
			out BELT 2.1
			switch AUTO "Runs by itself"      // nothing moves before somebody turns this on
			BUSY off {rest}s if PIECE         // stays on for so long after the last piece
			BELT = AUTO & BUSY & !FULL
			lamp BELT "Belt runs"
			alarm BLOCKED if PIECE & FULL "The store behind the belt is full"
			""",
		"tests": [["Runs while something comes", "AUTO=1 BELT?0 PIECE=1 BELT?1 PIECE=0 BELT?1 wait={rest+1} BELT?0"], ["Full behind it", "AUTO=1 PIECE=1 BELT?1 FULL=1 BELT?0 BLOCKED?1 FULL=0 BELT?1"], ["Not switched on", "PIECE=1 BELT?0"]]},
	"ST-P3": {"name": "Keep a tank full", "lang": "plc", "level": 2, "for": CPU, "does": "Fills a tank up to one mark and does not begin again before it has sunk to the other, so the pump does not flutter.",
		"needs": ["A controller with its supply, an analog input and a relay module", "A level sensor at 1.1"], "gives": ["2.1 PUMP to the contactor of a pump"], "fails": "A broken sensor or a cut wire: the pump stands and the alarm comes. Without current it stands as well.",
		"params": {"low": [30, 5, 80, "Begin below, %"], "high": [90, 20, 95, "Stop at, %"]}, "rule": [["low+5<high", "The two marks are too close"]],
		"text": """
			in LEVEL 1.1 analog
			out PUMP 2.1
			switch AUTO "Runs by itself"
			set LOW 0..1000 = {low*10} "Begin below"     // 1000 is full
			set HIGH 0..1000 = {high*10} "Stop at"
			PUMP set if AUTO & valid(LEVEL) & LEVEL < LOW
			PUMP reset if !AUTO | !valid(LEVEL) | LEVEL >= HIGH
			bar LEVEL 0..1000 "Tank"
			lamp PUMP "Pump"
			alarm BLIND if !valid(LEVEL) "The level sensor gives nothing"
			""",
		"tests": [["Between the marks all stays", "AUTO=1 LEVEL={low-2}% PUMP?1 LEVEL={low+2}% PUMP?1 LEVEL={high+1}% PUMP?0 LEVEL={low+2}% PUMP?0 LEVEL={low-2}% PUMP?1"], ["The sensor breaks", "AUTO=1 LEVEL={low-2}% PUMP?1 LEVEL=~ PUMP?0 BLIND?1"], ["Not switched on", "LEVEL=1% PUMP?0"]]},
	"ST-P4": {"name": "Keep a tank full, in structured text", "lang": "plc", "level": 2, "for": CPU, "does": "The same as \"Keep a tank full\", written with IF and names under VAR. It counts how often the pump has started as well.",
		"needs": ["A controller with its supply, an analog input and a relay module", "A level sensor at 1.1"], "gives": ["2.1 PUMP to the contactor of a pump"], "fails": "A broken sensor or a cut wire: the pump stands and the alarm comes. Without current it stands as well.",
		"params": {"low": [30, 5, 80, "Begin below, %"], "high": [90, 20, 95, "Stop at, %"]}, "rule": [["low+5<high", "The two marks are too close"]],
		"text": """
			PROGRAM Tank
			VAR
			  LEVEL AT %IW1.1 : INT;        (* 1000 is full *)
			  PUMP AT %QX2.1 : BOOL;
			  STARTS : INT;
			END_VAR
			# switch AUTO "Runs by itself"
			# bar LEVEL 0..1000 "Tank"
			# lamp PUMP "Pump"
			# show STARTS "Starts"
			# alarm BLIND if !valid(LEVEL) "The level sensor gives nothing"
			IF NOT AUTO OR BLIND OR LEVEL >= {high*10} THEN
			  PUMP := FALSE;
			ELSIF LEVEL < {low*10} THEN
			  PUMP := TRUE;                 // between the marks nothing is written: it stays as it was
			END_IF;
			IF RISE(PUMP) THEN
			  STARTS := STARTS + 1;
			END_IF;
			END_PROGRAM
			""",
		"tests": [["Between the marks all stays", "AUTO=1 LEVEL={low-2}% PUMP?1 LEVEL={low+2}% PUMP?1 LEVEL={high+1}% PUMP?0 LEVEL={low+2}% PUMP?0 LEVEL={low-2}% PUMP?1 STARTS?2"], ["The sensor breaks", "AUTO=1 LEVEL={low-2}% PUMP?1 LEVEL=~ PUMP?0 BLIND?1"], ["Not switched on", "LEVEL=1% PUMP?0"]]},
	# ------------------------------------------------ drills
	"ST-D1": {"name": "Drill without a break", "lang": "plc", "level": 1, "for": DRILLS, "does": "Lets a drill dig while there is ore, current and room, and says what is missing when it stands.",
		"needs": [CABLE], "gives": ["ENABLE of the drill"], "fails": SILENT + "Is the belt full the drill waits by itself; is the ground used up it says so.",
		"params": {"at": [5, 1, 250, "Address of the drill"]},
		"text": """
			node DRILL {at}             // the drill, by its address on the data cable
			switch DIG "Dig"
			DRILL.ENABLE = DIG & valid(DRILL)
			show DRILL.N_RATE "Now" in "a minute"
			show DRILL.N_LEFT "Left in the ground"
			lamp DRILL.RUN "Digs"
			alarm SILENT if !valid(DRILL) "The drill does not answer"
			alarm BLOCKED if DRILL.FULL "There is no room for its ore"
			alarm BROKEN if DRILL.FAULT "The ground is used up, or its crown is missing"
			""",
		"tests": [["On and off", "DRILL.ENABLE?0 DIG=1 DRILL.ENABLE?1 DIG=0 DRILL.ENABLE?0"], ["It does not answer", "DIG=1 DRILL=~ SILENT?1 DRILL.ENABLE?0"], ["What is wrong", "DRILL.FULL=1 BLOCKED?1 DRILL.FAULT=1 BROKEN?1"]]},
	"ST-D2": {"name": "Drill what the store needs", "lang": "plc", "level": 2, "for": DRILLS, "does": "Digs until the store in front of the drill has enough, and begins again when it has sunk to the lower mark.",
		"needs": [CABLE, "A crate at the end of the belt in front of the drill"], "gives": ["ENABLE of the drill"], "fails": SILENT + "No crate at the end of the belt: it does not dig, for nobody could count.",
		"params": {"at": [5, 1, 250, "Address of the drill"], "low": [50, 0, 4000, "Begin again at"], "high": [150, 10, 5000, "Enough"]}, "rule": [["low<high", "The lower mark has to be the lower one"]],
		"text": """
			node DRILL {at}
			switch AUTO "Runs by itself"
			set LOW 0..5000 = {low} "Begin again at"
			set HIGH 1..5000 = {high} "Enough"
			bit DIG
			DIG set if AUTO & valid(DRILL) & DRILL.N_STOCK >= 0 & DRILL.N_STOCK <= LOW
			DIG reset if !AUTO | !valid(DRILL) | DRILL.N_STOCK < 0 | DRILL.N_STOCK >= HIGH
			DRILL.ENABLE = DIG
			show DRILL.N_STOCK "In the store"
			lamp DIG "Digs"
			alarm SILENT if !valid(DRILL) "The drill does not answer"
			alarm NO_STORE if valid(DRILL) & DRILL.N_STOCK < 0 "No crate at the end of its belt"
			""",
		"tests": [["Between the marks", "AUTO=1 DRILL.N_STOCK={low} DIG?1 DRILL.N_STOCK={high-1} DIG?1 DRILL.N_STOCK={high} DIG?0 DRILL.N_STOCK={low+1} DIG?0 DRILL.N_STOCK={low} DIG?1"], ["No crate", "AUTO=1 DRILL.N_STOCK=-1 DIG?0 NO_STORE?1"], ["It does not answer", "AUTO=1 DRILL.N_STOCK=0 DIG?1 DRILL=~ DIG?0 SILENT?1"]]},
	"ST-D3": {"name": "Drill a lot", "lang": "plc", "level": 3, "for": DRILLS, "does": "Brings up as many pieces as you ask for, counts what really came, and stops.",
		"needs": [CABLE], "gives": ["ENABLE of the drill", "MADE, what came up of this lot"], "fails": SILENT + "It counts on after a silence. A run that has begun is finished, so a few more than asked for can come. With a memory module the lot goes on after a power cut.",
		"params": {"at": [5, 1, 250, "Address of the drill"], "lot": [100, 1, 100000, "Pieces"]},
		"text": """
			node DRILL {at}
			set LOT 1..100000 = {lot} "Pieces"
			key GO "Bring them up"
			keep num BEGAN              // what the counter of the drill showed at the beginning
			keep num MADE
			keep bit BUSY
			BEGAN = DRILL.N_MADE if rise(GO) & valid(DRILL)
			BUSY set if rise(GO) & valid(DRILL)
			MADE = DRILL.N_MADE - BEGAN if BUSY & valid(DRILL)
			BUSY reset if MADE >= LOT
			DRILL.ENABLE = BUSY & valid(DRILL)
			show MADE "Came up" in "pieces"
			lamp BUSY "Digs"
			alarm SILENT if !valid(DRILL) "The drill does not answer"
			""",
		"tests": [["So many and no more", "DRILL.N_MADE=40 GO^ DRILL.ENABLE?1 DRILL.N_MADE={40+lot-1} BUSY?1 DRILL.N_MADE={40+lot} BUSY?0 DRILL.ENABLE?0 MADE?{lot}"], ["Another lot", "GO^ DRILL.N_MADE={lot} BUSY?0 GO^ BUSY?1 MADE?0 DRILL.N_MADE={lot*2} BUSY?0"], ["A silence in between", "GO^ DRILL=~ DRILL.ENABLE?0 DRILL=1 BUSY?1 DRILL.ENABLE?1"]]},
	# ------------------------------------------------ ground and concrete
	"ST-G1": {"name": "Level a square", "lang": "plc", "level": 1, "for": DIGGERS, "does": "Lets an excavator cut and fill until its square is level, and says how much is still to do.",
		"needs": [CABLE, "The level set at the excavator, or from here"], "gives": ["ENABLE and N_SET of the excavator"], "fails": SILENT + "It stops by itself at its level and never goes below it.",
		"params": {"at": [5, 1, 250, "Address of the excavator"], "set": [0, 0, 8, "Level: 0 its foot, 1 to 4 below, 5 to 8 above"]},
		"text": """
			node DIGGER {at}
			switch DIG "Dig"
			set TO 0..8 = {set} "Level"        // 0 at its foot; 1, 2, 3, 4 are 0.5, 1, 2, 3 m below it; 5 to 8 as much above
			DIGGER.N_SET = TO
			DIGGER.ENABLE = DIG & valid(DIGGER)
			show DIGGER.N_LEFT "Still above the level" in "m3"
			lamp DIGGER.RUN "Digs"
			bit LEVEL
			LEVEL = valid(DIGGER) & DIGGER.N_LEFT <= 0
			lamp LEVEL "All is level"
			alarm SILENT if !valid(DIGGER) "The excavator does not answer"
			""",
		"tests": [["On and off", "DIGGER.N_LEFT=90 DIG=1 DIGGER.ENABLE?1 DIGGER.N_SET?{set} LEVEL?0 DIG=0 DIGGER.ENABLE?0"], ["Done", "DIG=1 DIGGER.N_LEFT=0 LEVEL?1"], ["It does not answer", "DIG=1 DIGGER=~ SILENT?1 DIGGER.ENABLE?0"]]},
	"ST-G2": {"name": "Dig while the soil has a place", "lang": "plc", "level": 2, "for": DIGGERS, "does": "Rests while the store in front of the excavator is full, so that no soil is tipped away, and goes on when there is room.",
		"needs": [CABLE, "A crate at the end of the belt in front of the excavator"], "gives": ["ENABLE of the excavator"], "fails": SILENT + "No crate at the end of the belt: it does not dig, for nobody could count.",
		"params": {"at": [5, 1, 250, "Address of the excavator"], "low": [100, 0, 4000, "Go on at"], "high": [400, 10, 5000, "Rest at"]}, "rule": [["low<high", "The lower mark has to be the lower one"]],
		"text": """
			node DIGGER {at}
			switch AUTO "Runs by itself"
			set LOW 0..5000 = {low} "Go on at"
			set HIGH 1..5000 = {high} "Rest at"
			bit DIG
			DIG set if AUTO & valid(DIGGER) & DIGGER.N_STOCK >= 0 & DIGGER.N_STOCK <= LOW
			DIG reset if !AUTO | !valid(DIGGER) | DIGGER.N_STOCK < 0 | DIGGER.N_STOCK >= HIGH
			DIGGER.ENABLE = DIG
			show DIGGER.N_STOCK "Soil in the store"
			lamp DIG "Digs"
			alarm SILENT if !valid(DIGGER) "The excavator does not answer"
			alarm NO_STORE if valid(DIGGER) & DIGGER.N_STOCK < 0 "No crate at the end of its belt"
			""",
		"tests": [["Between the marks", "AUTO=1 DIGGER.N_STOCK={low} DIG?1 DIGGER.N_STOCK={high-1} DIG?1 DIGGER.N_STOCK={high} DIG?0 DIGGER.N_STOCK={low+1} DIG?0 DIGGER.N_STOCK={low} DIG?1"], ["No crate", "AUTO=1 DIGGER.N_STOCK=-1 DIG?0 NO_STORE?1"], ["It does not answer", "AUTO=1 DIGGER.N_STOCK=0 DIG?1 DIGGER=~ DIG?0 SILENT?1"]]},
	"ST-G3": {"name": "Slowly at the end", "lang": "plc", "level": 3, "for": DIGGERS, "does": "Digs at full speed as long as there is much to do, goes to half speed for the last part, and spares current.",
		"needs": [CABLE], "gives": ["ENABLE and SLOW of the excavator"], "fails": SILENT + "Without current it stands and goes on by itself afterwards.",
		"params": {"at": [5, 1, 250, "Address of the excavator"], "last": [60, 1, 5000, "Half speed for the last m3"]},
		"text": """
			node DIGGER {at}
			switch DIG "Dig"
			set LAST 1..5000 = {last} "Half speed for the last"
			DIGGER.ENABLE = DIG & valid(DIGGER) & DIGGER.N_LEFT > 0
			DIGGER.SLOW = DIGGER.N_LEFT <= LAST
			show DIGGER.N_LEFT "Still above the level" in "m3"
			show DIGGER.N_RATE "Now" in "m3 a minute"
			lamp DIGGER.RUN "Digs"
			alarm SILENT if !valid(DIGGER) "The excavator does not answer"
			""",
		"tests": [["Fast, then slow, then done", "DIG=1 DIGGER.N_LEFT={last+1} DIGGER.ENABLE?1 DIGGER.SLOW?0 DIGGER.N_LEFT={last} DIGGER.SLOW?1 DIGGER.ENABLE?1 DIGGER.N_LEFT=0 DIGGER.ENABLE?0"], ["Not switched on", "DIGGER.N_LEFT=50 DIGGER.ENABLE?0"], ["It does not answer", "DIG=1 DIGGER.N_LEFT=50 DIGGER.ENABLE?1 DIGGER=~ DIGGER.ENABLE?0 SILENT?1"]]},
	"ST-F1": {"name": "Pump concrete", "lang": "plc", "level": 1, "for": PUMP, "does": "Lets a concrete pump work while there is formwork to fill, and says what is missing when it stands.",
		"needs": [CABLE], "gives": ["ENABLE of the pump"], "fails": SILENT + "No formwork left: the pump waits by itself and nothing is lost.",
		"params": {"at": [5, 1, 250, "Address of the pump"]},
		"text": """
			node PUMP {at}
			switch POUR "Pour"
			PUMP.ENABLE = POUR & valid(PUMP)
			show PUMP.N_STOCK "In its hopper"
			lamp PUMP.RUN "Pumps"
			alarm SILENT if !valid(PUMP) "The pump does not answer"
			alarm NO_HOSE if PUMP.FAULT "No hose leads to a pouring boom"
			alarm NO_ROOM if PUMP.FULL "No formwork takes any more"
			""",
		"tests": [["On and off", "PUMP.ENABLE?0 POUR=1 PUMP.ENABLE?1 POUR=0 PUMP.ENABLE?0"], ["It does not answer", "POUR=1 PUMP=~ SILENT?1 PUMP.ENABLE?0"], ["What is wrong", "PUMP.FAULT=1 NO_HOSE?1 PUMP.FULL=1 NO_ROOM?1"]]},
	"ST-F2": {"name": "Pump whole loads", "lang": "plc", "level": 2, "for": PUMP, "does": "Waits until the hopper of the pump holds a good load, pumps it out and waits for the next, so the pump does not start for every piece.",
		"needs": [CABLE], "gives": ["ENABLE of the pump"], "fails": SILENT + "What is in the hopper stays there.",
		"params": {"at": [5, 1, 250, "Address of the pump"], "load": [40, 2, 80, "Begin with"]},
		"text": """
			node PUMP {at}
			switch AUTO "Runs by itself"
			set LOAD 2..80 = {load} "Begin with"
			bit GO
			GO set if AUTO & valid(PUMP) & PUMP.N_STOCK >= LOAD
			GO reset if !AUTO | !valid(PUMP) | PUMP.N_STOCK <= 0
			PUMP.ENABLE = GO
			show PUMP.N_STOCK "In its hopper"
			lamp GO "Pumps"
			alarm SILENT if !valid(PUMP) "The pump does not answer"
			""",
		"tests": [["A load at a time", "AUTO=1 PUMP.N_STOCK={load-1} GO?0 PUMP.N_STOCK={load} GO?1 PUMP.N_STOCK=1 GO?1 PUMP.N_STOCK=0 GO?0"], ["It does not answer", "AUTO=1 PUMP.N_STOCK={load} GO?1 PUMP=~ GO?0 SILENT?1"], ["Not switched on", "PUMP.N_STOCK={load} GO?0"]]},
	"ST-F3": {"name": "Pour so many", "lang": "plc", "level": 3, "for": PUMP, "does": "Pumps as many pieces as a floor needs, counts what really went through, and stops.",
		"needs": [CABLE], "gives": ["ENABLE of the pump", "MADE, what went through for this floor"], "fails": SILENT + "It counts on after a silence. With a memory module the pour goes on after a power cut.",
		"params": {"at": [5, 1, 250, "Address of the pump"], "lot": [50, 1, 10000, "Pieces"]},
		"text": """
			node PUMP {at}
			set LOT 1..10000 = {lot} "Pieces"
			key GO "Pour them"
			keep num BEGAN              // what the counter of the pump showed at the beginning
			keep num MADE
			keep bit BUSY
			BEGAN = PUMP.N_MADE if rise(GO) & valid(PUMP)
			BUSY set if rise(GO) & valid(PUMP)
			MADE = PUMP.N_MADE - BEGAN if BUSY & valid(PUMP)
			BUSY reset if MADE >= LOT
			PUMP.ENABLE = BUSY & valid(PUMP)
			show MADE "Poured" in "pieces"
			lamp BUSY "Pumps"
			alarm SILENT if !valid(PUMP) "The pump does not answer"
			""",
		"tests": [["So many and no more", "PUMP.N_MADE=40 GO^ PUMP.ENABLE?1 PUMP.N_MADE={40+lot-1} BUSY?1 PUMP.N_MADE={40+lot} BUSY?0 PUMP.ENABLE?0 MADE?{lot}"], ["Another floor", "GO^ PUMP.N_MADE={lot} BUSY?0 GO^ BUSY?1 MADE?0 PUMP.N_MADE={lot*2} BUSY?0"], ["A silence in between", "GO^ PUMP=~ PUMP.ENABLE?0 PUMP=1 BUSY?1 PUMP.ENABLE?1"]]},
	# ------------------------------------------------ machines
	"ST-M1": {"name": "Work while there is work", "lang": "plc", "level": 1, "for": {"plc_cpu": {}, "machine_interface": {}}, "does": "Lets a machine work while it has material and room.",
		"needs": [WIRED, "INPUT, SPACE and FAULT of a machine interface at 1.1, 1.2 and 1.3"], "gives": ["2.1 GO to its ENABLE"], "fails": CUT + "Told to stop, the machine finishes the run it is in and takes nothing new.",
		"text": """
			in MATERIAL 1.1
			in ROOM 1.2
			in FAULT 1.3
			out GO 2.1
			switch AUTO "Runs by itself"
			GO = AUTO & MATERIAL & ROOM & !FAULT
			lamp GO "Works"
			alarm EMPTY if AUTO & !MATERIAL "It has no material"
			alarm FULL if AUTO & !ROOM "Nobody takes what it makes"
			alarm BROKEN if FAULT "It has a fault"
			""",
		"tests": [["All is there", "AUTO=1 MATERIAL=1 ROOM=1 GO?1 MATERIAL=0 GO?0 EMPTY?1 MATERIAL=1 GO?1 ROOM=0 GO?0 FULL?1"], ["A fault", "AUTO=1 MATERIAL=1 ROOM=1 FAULT=1 GO?0 BROKEN?1"], ["Not switched on", "MATERIAL=1 ROOM=1 GO?0"]]},
	"ST-M2": {"name": "Make a lot", "lang": "plc", "level": 2, "for": {"plc_cpu": {}, "machine_interface": {}}, "does": "Counts the runs of a machine and stops it when the number you asked for is made.",
		"needs": ["A controller with its supply, a counter module, an input and an output module", "DONE of a machine interface at 1.1", "INPUT and SPACE at 2.1 and 2.2"], "gives": ["3.1 GO to its ENABLE"], "fails": CUT + "A run that has begun is finished and counted.",
		"params": {"lot": [20, 1, 10000, "Pieces"], "each": [1, 1, 40, "Pieces from one run"]},
		"text": """
			in RUNS 1.1 count           // counts the pulses of DONE
			in MATERIAL 2.1
			in ROOM 2.2
			out GO 3.1
			set LOT 1..10000 = {lot} "Pieces"
			key START "Begin"
			key HALT "Break off"
			keep num BEGAN
			keep num MADE
			keep bit BUSY
			BEGAN = RUNS if rise(START) & valid(RUNS)
			BUSY set if rise(START) & valid(RUNS)
			MADE = (RUNS - BEGAN) * {each} if BUSY & valid(RUNS)     // one run gives {each}
			BUSY reset if MADE >= LOT | HALT
			GO = BUSY & MATERIAL & ROOM
			show MADE "Made" in "pieces"
			lamp BUSY "Works"
			alarm EMPTY if BUSY & !MATERIAL "It has no material"
			""",
		"tests": [["So many and no more", "RUNS=3 MATERIAL=1 ROOM=1 START^ GO?1 RUNS={lot/each+3} wait=0.1 MADE?{lot/each*each}"], ["?each=1 It stops", "RUNS=3 MATERIAL=1 ROOM=1 START^ GO?1 RUNS={2+lot} GO?1 RUNS={3+lot} GO?0 BUSY?0"], ["Broken off", "RUNS=0 MATERIAL=1 ROOM=1 START^ HALT^ GO?0"], ["Material runs out", "RUNS=0 MATERIAL=0 ROOM=1 START^ GO?0 EMPTY?1 MATERIAL=1 GO?1"]]},
	"ST-M3": {"name": "Two machines in a row", "lang": "plc", "level": 3, "for": {"plc_cpu": {}, "machine_interface": {}}, "does": "The first machine only makes as much as the second one uses up: a sensor at the store between them tells.",
		"needs": ["A controller with its supply, an input, an analog input and an output module", "INPUT and SPACE of both interfaces at 1.1 to 1.4", "A level sensor at the crate between them at 2.1"], "gives": ["3.1 MAKES and 3.2 USES to the two ENABLE"], "fails": CUT + "Does the sensor break, the first machine stops and the second uses up what lies there.",
		"params": {"high": [60, 10, 95, "Enough between them, %"]},
		"text": """
			in MATERIAL1 1.1
			in ROOM1 1.2
			in MATERIAL2 1.3
			in ROOM2 1.4
			in BETWEEN 2.1 analog
			out MAKES 3.1
			out USES 3.2
			switch AUTO "Runs by itself"
			bit MORE
			MORE set if valid(BETWEEN) & BETWEEN < {high*10-100}
			MORE reset if !valid(BETWEEN) | BETWEEN >= {high*10}
			MAKES = AUTO & MORE & MATERIAL1 & ROOM1
			USES = AUTO & MATERIAL2 & ROOM2
			bar BETWEEN 0..1000 "Between them"
			lamp MAKES "First"
			lamp USES "Second"
			alarm BLIND if !valid(BETWEEN) "The sensor between them gives nothing"
			""",
		"tests": [["The first waits for the second", "AUTO=1 MATERIAL1=1 ROOM1=1 MATERIAL2=1 ROOM2=1 BETWEEN=0% MAKES?1 USES?1 BETWEEN={high}% MAKES?0 USES?1 BETWEEN={high-5}% MAKES?0 BETWEEN={high-11}% MAKES?1"], ["The sensor breaks", "AUTO=1 MATERIAL1=1 ROOM1=1 MATERIAL2=1 ROOM2=1 BETWEEN=0% BETWEEN=~ MAKES?0 USES?1 BLIND?1"]]},
	# ------------------------------------------------ sorting
	"ST-S1": {"name": "Sort by kind", "lang": "plc", "level": 1, "for": {"plc_cpu": {}, "route_gate": {}}, "does": "What the item reader knows as its class 1 goes straight on, all else to the left.",
		"needs": [WIRED, "An item reader behind the gate: VALID at 1.1, CLASS0 at 1.2", "READY2 and READY1 of the gate at 1.3 and 1.4"], "gives": ["2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate"], "fails": CUT + "Has a way no room the piece waits at the gate; it never goes the wrong way.",
		"text": """
			in VALID 1.1                // something lies at the gate and is known
			in KIND 1.2
			in ROOM_AHEAD 1.3
			in ROOM_LEFT 1.4
			out ROUTE0 2.1              // ROUTE is a number of two bits: 1 left, 2 ahead, 3 right, 0 wait
			out ROUTE1 2.2
			SEEN on 200ms if VALID      // the reader needs a moment
			ROUTE1 = SEEN & KIND & ROOM_AHEAD
			ROUTE0 = SEEN & !KIND & ROOM_LEFT
			alarm WAITS if SEEN & (KIND & !ROOM_AHEAD | !KIND & !ROOM_LEFT) "The way for this piece is full"
			""",
		"tests": [["Two kinds", "ROOM_AHEAD=1 ROOM_LEFT=1 KIND=1 VALID=1 wait=0.5 ROUTE1?1 ROUTE0?0 VALID=0 KIND=0 VALID=1 wait=0.5 ROUTE1?0 ROUTE0?1"], ["Never the wrong way", "ROOM_AHEAD=0 ROOM_LEFT=1 KIND=1 VALID=1 wait=0.5 ROUTE1?0 ROUTE0?0 WAITS?1 ROOM_AHEAD=1 ROUTE1?1"]]},
	"ST-S2": {"name": "Left and right in turn", "lang": "plc", "level": 2, "for": {"plc_cpu": {}, "route_gate": {}}, "does": "Sends one piece to the left, the next to the right.",
		"needs": [WIRED, "An item reader behind the gate: VALID at 1.1", "READY1 and READY3 of the gate at 1.2 and 1.3"], "gives": ["2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate"], "fails": CUT + "Is the way full whose turn it is, the piece waits, so both get the same.",
		"text": """
			in VALID 1.1
			in ROOM_LEFT 1.2
			in ROOM_RIGHT 1.3
			out ROUTE0 2.1
			out ROUTE1 2.2
			keep bit RIGHT              // whose turn it is
			SEEN on 200ms if VALID
			ROUTE0 = SEEN & (RIGHT & ROOM_RIGHT | !RIGHT & ROOM_LEFT)     // 1 is left, 3 is right: both have this bit
			ROUTE1 = SEEN & RIGHT & ROOM_RIGHT
			bit WENT
			WENT = fall(ROUTE0)         // the piece is gone
			RIGHT = !RIGHT if WENT
			lamp RIGHT "The next one goes right"
			""",
		"tests": [["In turn", "ROOM_LEFT=1 ROOM_RIGHT=1 VALID=1 wait=0.5 ROUTE0?1 ROUTE1?0 VALID=0 VALID=1 wait=0.5 ROUTE0?1 ROUTE1?1 VALID=0 VALID=1 wait=0.5 ROUTE1?0 ROUTE0?1"], ["It waits for its turn", "ROOM_LEFT=0 ROOM_RIGHT=1 VALID=1 wait=1 ROUTE0?0 ROUTE1?0 ROOM_LEFT=1 ROUTE0?1"]]},
	"ST-S3": {"name": "The best way first", "lang": "plc", "level": 2, "for": {"plc_cpu": {}, "route_gate": {}}, "does": "Everything goes straight on. Only when that way is full does it go to the right.",
		"needs": [WIRED, "An item reader behind the gate: VALID at 1.1", "READY2 and READY3 of the gate at 1.2 and 1.3"], "gives": ["2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate"], "fails": CUT + "Are both ways full the piece waits.",
		"text": """
			in VALID 1.1
			in ROOM_AHEAD 1.2
			in ROOM_RIGHT 1.3
			out ROUTE0 2.1
			out ROUTE1 2.2
			keep num AROUND
			SEEN on 200ms if VALID
			ROUTE1 = SEEN & (ROOM_AHEAD | ROOM_RIGHT)      // 2 is ahead, 3 is right
			ROUTE0 = SEEN & !ROOM_AHEAD & ROOM_RIGHT
			AROUND = AROUND + 1 if rise(ROUTE0)
			show AROUND "Went the second way"
			alarm FULL if SEEN & !ROOM_AHEAD & !ROOM_RIGHT "Both ways are full"
			""",
		"tests": [["Ahead while there is room", "ROOM_AHEAD=1 ROOM_RIGHT=1 VALID=1 wait=0.5 ROUTE1?1 ROUTE0?0"], ["Around", "ROOM_AHEAD=0 ROOM_RIGHT=1 VALID=1 wait=0.5 ROUTE1?1 ROUTE0?1 AROUND?1"], ["Both full", "VALID=1 wait=0.5 ROUTE1?0 ROUTE0?0 FULL?1"]]},
	# ------------------------------------------------ screens
	"ST-H1": {"name": "Keys and lamps", "lang": "plc", "level": 1, "for": {"plc_cpu": {}, "hmi_panel": {}}, "does": "A page with two keys and a lamp: what a panel is for.",
		"needs": ["The panel in the row of a controller, or on 10 V beside it", "An output module"], "gives": ["1.1 RUN"], "fails": "Is the panel taken away the machine goes on as it was; the controller decides, not the screen.",
		"text": """
			out RUN 1.1
			page "Machine"
			key START "Start"
			key STOP "Stop"
			RUN = (START | RUN) & !STOP
			lamp RUN "Runs"
			""",
		"tests": [["Start and stop", "START^ RUN?1 STOP^ RUN?0"], ["Both at once", "START=1 STOP=1 RUN?0"]]},
	"ST-H2": {"name": "A reading and its mark", "lang": "plc", "level": 2, "for": {"plc_cpu": {}, "hmi_panel": {}}, "does": "Shows a reading as a bar and a line over time, with a mark one can move and an alarm above it.",
		"needs": ["The panel in the row of a controller", "An analog input module with any sensor at 1.1"], "gives": ["Nothing is switched"], "fails": "A broken sensor gives its own alarm and no false number.",
		"params": {"high": [80, 5, 100, "Too high above, %"]},
		"text": """
			in READING 1.1 analog
			set MARK 0..1000 = {high*10} "Too high above"
			page "Reading"
			bar READING 0..1000 "Now"
			trend READING, MARK "The last minutes"
			alarm HIGH if valid(READING) & READING > MARK "Too high"
			alarm BLIND if !valid(READING) "The sensor gives nothing"
			""",
		"tests": [["Above the mark", "READING={high-1}% HIGH?0 READING={high+2}% HIGH?1"], ["Broken", "READING=~ HIGH?0 BLIND?1"]]},
	"ST-H3": {"name": "Alarms that have to be seen", "lang": "plc", "level": 2, "for": {"plc_cpu": {}, "hmi_panel": {}}, "plan": "BP-095", "does": "Alarms stay on the page until somebody has seen them.",
		"needs": ["The panel in the row of a controller", "What is watched at the inputs"], "gives": ["A lamp or a horn"], "fails": CUT},
	# ------------------------------------------------ control rooms
	"ST-C1": {"name": "Do the machines run", "lang": "plc", "level": 1, "for": {"control_station": {}, "wall_display": {}}, "does": "One line for each of three machines: runs, stands, broken, or nobody knows.",
		"needs": ["The control station on a data cable", "Three fieldbus nodes with RUN of a machine at input 1 and FAULT at input 2"], "gives": ["Nothing is switched"], "fails": "Who does not answer is shown as unknown, never as running.",
		"params": {"a": [2, 1, 250, "Address of the first"], "b": [3, 1, 250, "Address of the second"], "c": [4, 1, 250, "Address of the third"]}, "rule": [["a!=b", "Two have the same address"], ["b!=c", "Two have the same address"], ["a!=c", "Two have the same address"]],
		"text": """
			node ONE {a}
			node TWO {b}
			node THREE {c}
			num S1
			num S2
			num S3
			S1 = 2
			S1 = 1 if ONE.IN1
			S1 = 3 if ONE.IN2
			S1 = 9 if !valid(ONE)
			S2 = 2
			S2 = 1 if TWO.IN1
			S2 = 3 if TWO.IN2
			S2 = 9 if !valid(TWO)
			S3 = 2
			S3 = 1 if THREE.IN1
			S3 = 3 if THREE.IN2
			S3 = 9 if !valid(THREE)
			page "1 runs, 2 stands, 3 broken, 9 unknown"
			show S1 "First machine"
			show S2 "Second machine"
			show S3 "Third machine"
			alarm BROKEN if S1 == 3 | S2 == 3 | S3 == 3 "A machine has a fault"
			alarm SILENT if S1 == 9 | S2 == 9 | S3 == 9 "A machine does not answer"
			""",
		"tests": [["What it shows", "ONE.IN1=1 TWO.IN2=1 S1?1 S2?3 S3?2 BROKEN?1 SILENT?0"], ["Silent is not well", "ONE.IN1=1 ONE=~ S1?9 SILENT?1"]]},
	"ST-C2": {"name": "Water and energy", "lang": "plc", "level": 2, "for": {"control_station": {}, "wall_display": {}}, "does": "Tank, flow and load as bars and lines over time, with a warning before the tank is empty.",
		"needs": ["The control station on a data cable", "A fieldbus node with a level sensor at input 1, a flow sensor at 2 and a current sensor at 3"], "gives": ["Nothing is switched"], "fails": "A sensor that gives nothing is an alarm. The lines keep what was measured last.",
		"params": {"at": [2, 1, 250, "Address of the node"], "low": [20, 5, 90, "Warn below, %"]},
		"text": """
			node IO {at}
			num LEVEL
			num FLOW
			num LOAD
			list DAY 60
			num COUNTED
			bit TICK
			COUNTED = COUNTED + 1 if rise(SECOND)     // SECOND goes up and down once a second, in every controller
			TICK = COUNTED >= 10
			COUNTED = 0 if TICK
			LEVEL = IO.N_IN1 if valid(IO) & IO.OK1
			FLOW = IO.N_IN2 if valid(IO) & IO.OK2
			LOAD = IO.N_IN3 if valid(IO) & IO.OK3
			DAY shift LEVEL if TICK     // every ten seconds: the last ten minutes
			page "Water and energy"
			bar LEVEL 0..1000 "Tank"
			bar FLOW 0..1000 "Flow"
			bar LOAD 0..1000 "Load"
			trend LEVEL, FLOW "The last minutes"
			plot DAY "Tank, ten minutes"
			alarm LOW if valid(IO) & IO.OK1 & LEVEL < {low*10} "The tank is nearly empty"
			alarm BLIND if !valid(IO) | !IO.OK1 | !IO.OK2 | !IO.OK3 "A sensor gives nothing"
			""",
		"tests": [["What it shows", "IO.OK1=1 IO.OK2=1 IO.OK3=1 IO.N_IN1=700 IO.N_IN3=300 LEVEL?700 LOAD?300 LOW?0 BLIND?0 IO.N_IN1={low*10-1} LOW?1"], ["A sensor breaks", "IO.OK1=1 IO.OK2=1 IO.OK3=1 IO.N_IN1=700 LEVEL?700 IO.OK1=0 IO.N_IN1=0 LEVEL?700 BLIND?1 LOW?0"]]},
	"ST-C3": {"name": "What the works makes", "lang": "plc", "level": 3, "for": {"control_station": {}, "wall_display": {}}, "plan": "BP-125", "does": "Counts what a line made, how much in a minute, what is in store, and why it stands.",
		"needs": ["The control station on a data cable", "The controller of the line at address 2 with N_MADE, N_STOCK, INPUT, SPACE and BROKEN"], "gives": ["Nothing is switched"], "fails": "Without an answer the line is shown as unknown and nothing is counted."},
}
