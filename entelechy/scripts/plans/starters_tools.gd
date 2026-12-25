class_name StartersTools
extends RefCounted
## The first programs for what carries and for machine tools: cranes, vehicles, trains, signals, lathes, mills, printers
## and machines of one's own. See Starters.

const CABLE: String = "A controller with its supply on the same data cable, and the address set at the device with [T]"
const SILENT: String = "Does the device not answer, no new order is given and the alarm says so. "
const CRANE: Dictionary = {"plc_cpu": {}, "stacker_crane": {}}
const AGV: Dictionary = {"plc_cpu": {}, "agv_control": {}}
const PORT: Dictionary = {"plc_cpu": {}, "freight_port": {}}
const SIGNAL: Dictionary = {"plc_cpu": {}, "rail_signal": {}}
const JOB_NEEDS: Array = ["Current at the machine", "The tools of the list in its magazine", "Its material in the machine or on a belt into it"]
const JOB_FAILS: String = "It stops with a number and says why: no material, a tool missing, worn or broken, current gone in the cut. A piece that was begun is lost then, and the machine waits for a reset."

const ALL: Dictionary = {
	# ------------------------------------------------ stacker crane
	"ST-K1": {"name": "Carry from one place to another", "lang": "plc", "level": 1, "for": CRANE, "does": "One key, one trip: so many pieces from one place of the crane to another.",
		"needs": [CABLE], "gives": ["One job of the crane for each press"], "fails": SILENT + "Nothing at the first place or no room at the second: the crane brings back what it holds and the alarm comes.",
		"params": {"at": [8, 1, 250, "Address of the crane"], "from": [2, 1, 99, "From place"], "to": [1, 1, 99, "To place"], "many": [20, 1, 40, "Pieces"]}, "rule": [["from!=to", "Both places are the same"]],
		"text": """
			node CRANE {at}
			set FROM 1..99 = {from} "From place"
			set TO 1..99 = {to} "To place"
			set MANY 1..40 = {many} "Pieces"
			key CARRY "Carry it"
			keep num JOB                // every order has a number of its own
			bit SENT                    // an order is out and has not come back
			num TELL
			bit OVER
			OVER = SENT & valid(CRANE) & CRANE.N_DONE == JOB
			SENT reset if OVER
			bit BEGIN
			BEGIN = rise(CARRY) & !SENT & valid(CRANE)
			JOB = CRANE.N_DONE + 1 if BEGIN
			SENT set if BEGIN
			CRANE.N_FROM = FROM
			CRANE.N_TO = TO
			CRANE.N_MANY = MANY
			ARRIVED on 600ms if SENT     // the places have to be there before the number of the order
			TELL = JOB if ARRIVED
			CRANE.N_JOB = TELL
			lamp SENT "On its way"
			show CRANE.N_MOVED "Carried last"
			alarm SILENT if !valid(CRANE) "The crane does not answer"
			alarm FAILED if valid(CRANE) & CRANE.FAULT "The last order did not work"
			""",
		"yard": "unit GOAL store 400\nunit CRANE crane 8 12 1=GOAL", "bench": {"at": 8, "to": 1},
		"tests": [["One trip", "CRANE.{from}=iron_plate*50 wait=2 CARRY^ wait=40 GOAL?iron_plate*{many} CRANE.{from}?iron_plate*{50-many} SENT?0"], ["Nothing there", "wait=2 CARRY^ wait=40 GOAL?0 FAILED?1"], ["Cut off on the way", "CRANE.{from}=iron_plate*50 wait=2 CARRY^ wait=2 CRANE.net=0 wait=20 SILENT?1 CRANE.net=1 wait=30 GOAL?iron_plate*{many} SENT?0"]]},
	"ST-K2": {"name": "Empty a place", "lang": "plc", "level": 2, "for": CRANE, "does": "Goes on carrying as long as something lies at the first place, trip after trip, and rests when it is empty.",
		"needs": [CABLE], "gives": ["Jobs of the crane"], "fails": SILENT + "No room at the second place: the crane brings the pieces back and tries again; nothing is lost.",
		"params": {"at": [8, 1, 250, "Address of the crane"], "from": [1, 1, 99, "From place"], "to": [2, 1, 99, "To place"]}, "rule": [["from!=to", "Both places are the same"]],
		"text": """
			node CRANE {at}
			switch AUTO "Runs by itself"
			keep num JOB
			keep num SUM
			bit SENT
			num TELL
			bit OVER
			OVER = SENT & valid(CRANE) & CRANE.N_DONE == JOB
			SUM = SUM + CRANE.N_MOVED if OVER
			SENT reset if OVER
			CRANE.N_LOOK = {from}       // it tells what lies there
			REST on 1s if !SENT & valid(CRANE)
			bit BEGIN
			BEGIN = AUTO & REST & CRANE.N_COUNT > 0
			JOB = CRANE.N_DONE + 1 if BEGIN
			SENT set if BEGIN
			CRANE.N_FROM = {from}
			CRANE.N_TO = {to}
			CRANE.N_MANY = 40           // as much as it can hold
			ARRIVED on 600ms if SENT
			TELL = JOB if ARRIVED
			CRANE.N_JOB = TELL
			show SUM "Carried" in "pieces"
			alarm SILENT if !valid(CRANE) "The crane does not answer"
			alarm FAILED if valid(CRANE) & CRANE.FAULT "The last order did not work"
			""",
		"yard": "unit INBOX store 400\nunit CRANE crane 8 12 1=INBOX", "bench": {"at": 8, "from": 1},
		"tests": [["Until it is empty", "INBOX=iron_plate*60 wait=2 AUTO=1 wait=70 INBOX?0 SUM?60"], ["Not switched on", "INBOX=iron_plate*9 wait=20 INBOX?iron_plate*9"]]},
	"ST-K3": {"name": "Fetch by kind", "lang": "plc", "level": 3, "for": CRANE, "plan": "BP-134", "unit": "CLERK", "does": "Fetches so many plates to place 1, wherever in the racks they lie.",
		"needs": [CABLE, "Racks at the rail of the crane, and a crate or belt at its place 1"], "gives": ["Jobs of the crane"], "fails": SILENT + "Not enough in the racks: it brings what there is, waits and says so. For another kind write its name in the line that begins with item."},
	# ------------------------------------------------ vehicles
	"ST-V1": {"name": "Send a vehicle", "lang": "plc", "level": 1, "for": AGV, "does": "One key sends the first vehicle to a stop and lets it load, unload or just stand there.",
		"needs": [CABLE, "Lanes with stops, and a vehicle on them"], "gives": ["One order of the vehicle for each press"], "fails": SILENT + "No way to the stop or an empty battery: the alarm says which.",
		"params": {"at": [9, 1, 250, "Address of the control"], "to": [2, 1, 99, "To stop"], "act": [0, 0, 2, "There", ["Stand", "Load", "Unload"]], "many": [20, 1, 40, "Pieces to load"]},
		"text": """
			node AGV {at}
			set TO 1..99 = {to} "To stop"
			set ACT 0..2 = {act} "0 stand, 1 load, 2 unload"
			key SEND "Send it"
			keep num ORDER              // every order has a number of its own
			bit SENT
			num TELL
			bit OVER
			OVER = SENT & valid(AGV) & AGV.N_DONE1 == ORDER
			SENT reset if OVER
			bit BEGIN
			BEGIN = rise(SEND) & !SENT & valid(AGV)
			ORDER = AGV.N_DONE1 + 1 if BEGIN
			SENT set if BEGIN
			AGV.N_GO1 = TO
			AGV.N_DO1 = ACT
			AGV.N_MANY1 = {many}
			ARRIVED on 600ms if SENT     // where to has to be there before the number of the order
			TELL = ORDER if ARRIVED
			AGV.N_CMD1 = TELL
			lamp SENT "On its way"
			show AGV.N_AT1 "At stop"
			show AGV.N_LOAD1 "Carries"
			alarm SILENT if !valid(AGV) "The vehicles do not answer"
			alarm NO_WAY if AGV.N_FAULT1 == 1 "No way leads there"
			alarm FLAT if AGV.N_FAULT1 == 3 "Its battery is empty"
			""",
		"yard": "unit DOCK store 400\nunit AGV fleet 9 1 1-{to}:8 {to}=DOCK", "bench": {"at": 9, "to": 2},
		"tests": [["It goes there", "wait=1 AGV.deck1=iron_plate*{many} SEND^ wait=30 AGV.N_AT1?{to} SENT?0"], ["?act=2 It unloads", "wait=1 AGV.deck1=iron_plate*{many} SEND^ wait=60 DOCK?iron_plate*{many}"], ["No such stop", "wait=1 TO=98 SEND^ wait=20 AGV.N_AT1?1 NO_WAY?1 SENT?0"]]},
	"ST-V2": {"name": "To and fro", "lang": "plc", "level": 2, "for": AGV, "does": "The first vehicle loads at one stop and unloads at the other, again and again. It never drives away empty.",
		"needs": [CABLE, "Lanes with two stops, a store beside each, and a vehicle"], "gives": ["Orders of the vehicle"], "fails": SILENT + "Nothing to load: it waits at the first stop. No room: it waits at the second one with its load. What it does next depends on what it carries, so it finds its way again after a power cut.",
		"params": {"at": [9, 1, 250, "Address of the control"], "a": [1, 1, 99, "Load at stop"], "b": [2, 1, 99, "Unload at stop"], "many": [20, 1, 40, "Pieces in a load"]}, "rule": [["a!=b", "Both stops are the same"]],
		"text": """
			node AGV {at}
			switch AUTO "Runs by itself"
			keep num ORDER
			keep num TRIPS
			bit SENT
			num TELL
			num ACT                     // 1 load, 2 unload
			bit OVER
			OVER = SENT & valid(AGV) & AGV.N_DONE1 == ORDER
			TRIPS = TRIPS + 1 if OVER & ACT == 2 & AGV.N_LOAD1 == 0
			SENT reset if OVER
			REST on 700ms if !SENT & valid(AGV)
			bit BEGIN
			BEGIN = AUTO & REST
			ACT = 1 if BEGIN & AGV.N_LOAD1 == 0
			ACT = 2 if BEGIN & AGV.N_LOAD1 > 0
			ORDER = AGV.N_DONE1 + 1 if BEGIN
			SENT set if BEGIN
			num GOAL
			GOAL = {a} if ACT == 1
			GOAL = {b} if ACT == 2
			AGV.N_GO1 = GOAL
			AGV.N_DO1 = ACT
			AGV.N_MANY1 = {many}
			ARRIVED on 600ms if SENT
			TELL = ORDER if ARRIVED
			AGV.N_CMD1 = TELL
			show TRIPS "Loads brought"
			show AGV.N_BATT1 "Battery, thousandths"
			alarm SILENT if !valid(AGV) "The vehicles do not answer"
			alarm NO_WAY if AGV.N_FAULT1 == 1 "No way leads there"
			alarm FLAT if AGV.N_FAULT1 == 3 "Its battery is empty"
			""",
		"yard": "unit FROM_HERE store 400\nunit TO_THERE store 400\nunit AGV fleet 9 1 {a}-{b}:6 {a}=FROM_HERE {b}=TO_THERE", "bench": {"at": 9, "a": 1},
		"tests": [["Two loads", "FROM_HERE=iron_plate*{many*2} wait=1 AUTO=1 wait={many*2+50} TO_THERE?iron_plate*{many*2} FROM_HERE?0 TRIPS?2"], ["Nothing to load: it waits", "wait=1 AUTO=1 wait=20 AGV.N_AT1?{a} TO_THERE?0 FROM_HERE=iron_plate*{many} wait={many+30} TO_THERE?iron_plate*{many}"], ["Not switched on", "FROM_HERE=iron_plate*40 wait=15 FROM_HERE?iron_plate*40"]]},
	"ST-V3": {"name": "Bring what is called for", "lang": "plc", "level": 3, "for": AGV, "does": "Two workshops call, one vehicle brings each of them a load out of the depot, in the order they called.",
		"needs": [CABLE, "Lanes with three stops: a store at the first, a workshop at each of the others"], "gives": ["Orders of the vehicle"], "fails": SILENT + "Up to six calls wait in a list. Is the depot empty the vehicle waits there. With a memory module the calls are still there after a power cut.",
		"params": {"at": [9, 1, 250, "Address of the control"], "depot": [1, 1, 99, "Stop of the depot"], "b": [2, 1, 99, "First workshop"], "c": [3, 1, 99, "Second workshop"], "many": [10, 1, 40, "Pieces in a load"]}, "rule": [["depot!=b", "Two stops are the same"], ["depot!=c", "Two stops are the same"], ["b!=c", "Two stops are the same"]],
		"text": """
			node AGV {at}
			key CALL_B "Bring some to the first"
			key CALL_C "Bring some to the second"
			keep list CALLS 6           // the stops that called, the oldest first
			keep num TO                 // whom it works for, 0 for nobody
			keep num ORDER
			keep num SERVED
			bit SENT
			num TELL
			num ACT
			CALLS add {b} if rise(CALL_B)
			CALLS add {c} if rise(CALL_C)
			bit OVER
			OVER = SENT & valid(AGV) & AGV.N_DONE1 == ORDER
			bit BROUGHT
			BROUGHT = OVER & ACT == 2 & AGV.N_LOAD1 == 0
			SERVED = SERVED + 1 if BROUGHT
			TO = 0 if BROUGHT
			SENT reset if OVER
			REST on 700ms if !SENT & valid(AGV)
			bit NEXT
			NEXT = REST & TO == 0 & CALLS[1] > 0
			TO = CALLS[1] if NEXT
			CALLS drop if NEXT
			bit BEGIN
			BEGIN = REST & TO > 0
			ACT = 1 if BEGIN & AGV.N_LOAD1 == 0
			ACT = 2 if BEGIN & AGV.N_LOAD1 > 0
			ORDER = AGV.N_DONE1 + 1 if BEGIN
			SENT set if BEGIN
			num GOAL
			GOAL = {depot} if ACT == 1
			GOAL = TO if ACT == 2
			AGV.N_GO1 = GOAL
			AGV.N_DO1 = ACT
			AGV.N_MANY1 = {many}
			ARRIVED on 600ms if SENT
			TELL = ORDER if ARRIVED
			AGV.N_CMD1 = TELL
			show SERVED "Calls answered"
			num FOLLOWS
			FOLLOWS = CALLS[1]
			show FOLLOWS "Next for stop"
			alarm SILENT if !valid(AGV) "The vehicles do not answer"
			alarm NO_WAY if AGV.N_FAULT1 == 1 "No way leads there"
			alarm FLAT if AGV.N_FAULT1 == 3 "Its battery is empty"
			""",
		"yard": "unit DEPOT store 400\nunit SHOP_B store 400\nunit SHOP_C store 400\nunit AGV fleet 9 1 {depot}-{b}:6 {depot}-{c}:6 {depot}=DEPOT {b}=SHOP_B {c}=SHOP_C", "bench": {"at": 9, "depot": 1},
		"tests": [["Each gets its own", "DEPOT=iron_plate*{many*3} wait=1 CALL_C^ CALL_B^ CALL_C^ wait={many*3+90} SHOP_B?iron_plate*{many} SHOP_C?iron_plate*{many*2} DEPOT?0 SERVED?3"], ["Nobody calls", "DEPOT=iron_plate*20 wait=15 DEPOT?iron_plate*20"]]},
	# ------------------------------------------------ trains
	"ST-T1": {"name": "Load until it is worth it", "lang": "plc", "level": 1, "for": PORT, "plan": "BP-145", "unit": "OFFICE", "does": "Holds a train at the platform until enough is in it, or until it has waited long enough.",
		"needs": [CABLE, "The freight port beside a station with a store"], "gives": ["HOLD, GO and the direction of the port"], "fails": SILENT + "A train that carries nothing is not sent."},
	"ST-T2": {"name": "Unload until it is empty", "lang": "plc", "level": 1, "for": PORT, "plan": "BP-146", "unit": "OFFICE", "does": "Empties a train into the store and holds it while the store has no room.",
		"needs": [CABLE, "The freight port beside a station with a store"], "gives": ["HOLD, GO and the direction of the port"], "fails": SILENT + "After the longest wait the train leaves with the rest, and the alarm says so."},
	"ST-T3": {"name": "Leave by the clock", "lang": "plc", "level": 2, "for": PORT, "does": "Loads, and lets a train go at fixed times, full or not.",
		"needs": [CABLE, "The freight port beside a station with a store"], "gives": ["HOLD, GO and the direction of the port"], "fails": SILENT + "Is no train there at its time the time is simply over; the next one waits for the next time.",
		"params": {"at": [10, 1, 250, "Address of the port"], "every": [120, 20, 3000, "A train every so many seconds"]},
		"text": """
			node PORT {at}
			num CLOCK                   // seconds since the last departure
			bit TICK
			TICK = rise(SECOND)         // SECOND goes up and down once a second, in every controller
			CLOCK = CLOCK + 1 if TICK
			CLOCK = 0 if CLOCK >= {every}
			bit GO
			GO = valid(PORT) & PORT.TRAIN & CLOCK < 10      // ten seconds in which it may leave
			PORT.HOLD = !GO
			PORT.GO = GO
			PORT.N_MODE = 0             // 0 fills the wagons, 1 empties them
			num LEFT
			LEFT = {every} - CLOCK
			show LEFT "Seconds to the next"
			show PORT.N_CARGO "In the train"
			alarm SILENT if !valid(PORT) "The port does not answer"
			""",
		"yard": "unit MINE store 400\nunit PORT port 10 MINE", "bench": {"at": 10},
		"tests": [["It waits for its time", "MINE=iron_ore*200 wait=14 PORT.TRAIN=1 wait=4 PORT.TRAIN?1 wait={every+6} PORT.TRAIN?0 PORT.wagon?>0"], ["Then the next", "MINE=iron_ore*9 wait=14 PORT.TRAIN=1 wait={every-4} PORT.TRAIN?0 PORT.wagon?iron_ore*9"]]},
	# ------------------------------------------------ signals
	"ST-L1": {"name": "Free or not", "lang": "plc", "level": 1, "for": SIGNAL, "does": "The arm of a signal says clear while nothing stands at the sensor behind it.",
		"needs": ["A controller with its supply and a relay module, on a data cable", "A fieldbus node with a proximity sensor over the track at input 1", "The signal at relay 1.1 with 24 V"], "gives": ["1.1 CLEAR to the signal"], "fails": "No answer, a cut wire or no current: the signal says stop.",
		"params": {"at": [7, 1, 250, "Address of the node"]},
		"text": """
			node TRACK {at}
			out CLEAR 1.1
			SURE on 2s if valid(TRACK) & TRACK.OK1 & !TRACK.IN1     // two quiet seconds, for there are gaps between wagons
			CLEAR = SURE
			lamp CLEAR "Clear"
			alarm BLIND if !valid(TRACK) | !TRACK.OK1 "Nobody sees the track"
			""",
		"tests": [["A train passes", "TRACK.OK1=1 wait=3 CLEAR?1 TRACK.IN1=1 CLEAR?0 TRACK.IN1=0 wait=1 CLEAR?0 wait=2 CLEAR?1"], ["A cut wire", "TRACK.OK1=1 wait=3 CLEAR?1 TRACK.OK1=0 CLEAR?0 BLIND?1"], ["No answer", "TRACK.OK1=1 wait=3 TRACK=~ CLEAR?0"]]},
	"ST-L2": {"name": "One train in a section", "lang": "plc", "level": 2, "for": SIGNAL, "does": "A train that comes in shuts the section behind it, and opens it again when its last wagon has left.",
		"needs": ["A controller with its supply, a relay and a memory module, on a data cable", "A fieldbus node with a proximity sensor at the beginning of the section at input 1 and one at its end at input 2", "The signal at relay 1.1 with 24 V"], "gives": ["1.1 CLEAR to the signal"], "fails": "No answer, a cut wire or no current: the signal says stop. That a train is in there is kept through a power cut. It is made for one direction.",
		"params": {"at": [7, 1, 250, "Address of the node"]},
		"text": """
			node TRACK {at}
			out CLEAR 1.1
			keep bit INSIDE
			key FREE "I have looked: it is empty"
			LEAVES off 2s if TRACK.IN2      // gaps between the wagons do not count
			INSIDE set if valid(TRACK) & TRACK.IN1
			INSIDE reset if fall(LEAVES) & !TRACK.IN1 | rise(FREE)
			CLEAR = !INSIDE & valid(TRACK) & TRACK.OK1 & TRACK.OK2
			lamp INSIDE "A train is in there"
			alarm BLIND if !valid(TRACK) | !TRACK.OK1 | !TRACK.OK2 "Nobody sees the track"
			""",
		"tests": [["In and out", "TRACK.OK1=1 TRACK.OK2=1 CLEAR?1 TRACK.IN1=1 CLEAR?0 TRACK.IN1=0 wait=20 CLEAR?0 TRACK.IN2=1 wait=1 CLEAR?0 TRACK.IN2=0 wait=1 CLEAR?0 wait=2 CLEAR?1"], ["Blind means stop", "TRACK.OK1=1 TRACK.OK2=1 CLEAR?1 TRACK.OK2=0 CLEAR?0 BLIND?1"], ["Freed by hand", "TRACK.OK1=1 TRACK.OK2=1 TRACK.IN1=1 TRACK.IN1=0 CLEAR?0 FREE^ CLEAR?1"]]},
	"ST-L3": {"name": "Single track from both ends", "lang": "plc", "level": 3, "for": SIGNAL, "does": "Two trains want over the same piece of track from both ends. Who comes first goes first; never do both signals say clear.",
		"needs": ["A controller with its supply, a relay and a memory module, on a data cable", "A fieldbus node: input 1 and 2 are sensors in front of the two signals, input 3 and 4 the two ends of the single track", "The signals at relays 1.1 and 1.2 with 24 V"], "gives": ["1.1 CLEAR_A and 1.2 CLEAR_B to the two signals"], "fails": "No answer, a cut wire or no current: both say stop.",
		"params": {"at": [7, 1, 250, "Address of the node"]},
		"text": """
			node TRACK {at}
			out CLEAR_A 1.1
			out CLEAR_B 1.2
			keep num HAS                // whose track it is: 0 nobody's, 1 from A, 2 from B
			keep bit INSIDE
			key FREE "I have looked: it is empty"
			bit SEES
			SEES = valid(TRACK) & TRACK.OK1 & TRACK.OK2 & TRACK.OK3 & TRACK.OK4
			HAS = 1 if SEES & HAS == 0 & TRACK.IN1
			HAS = 2 if SEES & HAS == 0 & TRACK.IN2
			INSIDE set if SEES & (HAS == 1 & TRACK.IN3 | HAS == 2 & TRACK.IN4)
			OUT_A off 2s if TRACK.IN4       // from A it leaves at the end of B
			OUT_B off 2s if TRACK.IN3
			bit GONE
			GONE = INSIDE & (HAS == 1 & fall(OUT_A) | HAS == 2 & fall(OUT_B)) | rise(FREE)
			HAS = 0 if GONE
			INSIDE reset if GONE
			CLEAR_A = SEES & HAS == 1 & !INSIDE
			CLEAR_B = SEES & HAS == 2 & !INSIDE
			lamp INSIDE "A train is on it"
			alarm BLIND if !SEES "Nobody sees the track"
			""",
		"tests": [["First come, first served", "TRACK.OK1=1 TRACK.OK2=1 TRACK.OK3=1 TRACK.OK4=1 TRACK.IN1=1 CLEAR_A?1 CLEAR_B?0 TRACK.IN2=1 CLEAR_A?1 CLEAR_B?0 TRACK.IN1=0 TRACK.IN3=1 CLEAR_A?0 CLEAR_B?0 TRACK.IN3=0 wait=5 TRACK.IN4=1 TRACK.IN4=0 wait=1 CLEAR_B?0 wait=2 CLEAR_B?1 CLEAR_A?0"],
			["Both at once", "TRACK.OK1=1 TRACK.OK2=1 TRACK.OK3=1 TRACK.OK4=1 TRACK.IN1=1 TRACK.IN2=1 CLEAR_A?1 CLEAR_B?0"], ["Blind means stop", "TRACK.OK1=1 TRACK.OK2=1 TRACK.OK3=1 TRACK.OK4=1 TRACK.IN1=1 CLEAR_A?1 TRACK.OK4=0 CLEAR_A?0 BLIND?1"]]},
	# ------------------------------------------------ machine tools
	"ST-N1": {"name": "Turn a shaft", "lang": "job", "level": 1, "for": {"cnc_lathe": {}}, "plan": "BP-191", "does": "One tool: face the end, turn the bar down, cut the part off.", "needs": JOB_NEEDS, "gives": ["A shaft of your measures"], "fails": JOB_FAILS},
	"ST-N2": {"name": "Turn and drill", "lang": "job", "level": 2, "for": {"cnc_lathe": {}}, "plan": "BP-198", "unit": "L", "alone": [["One part", "STOCK=steel_stock*20 L.START^ wait=100 OUT?1 L.GOOD?1"], ["No material", "STOCK=0 L.START^ wait=5 L.ALARM?1 OUT?0"]], "does": "Two tools: the machine stands still while it changes from one to the other.", "needs": JOB_NEEDS, "gives": ["A spacer with a bore"], "fails": JOB_FAILS},
	"ST-N3": {"name": "Rough first, then fine", "lang": "job", "level": 3, "for": {"cnc_lathe": {}}, "does": "Takes most of the material in one pass and the last of it in a second one, for a part that has to be measured finely.",
		"needs": JOB_NEEDS, "gives": ["A shaft within five hundredths"], "fails": JOB_FAILS, "params": {"d": [30, 12, 90, "Diameter, mm"], "length": [100, 20, 400, "Length, mm"]}, "rule": [["length<d*10+1", "So thin and long it would bend under the tool"]],
		"text": """
			unit L lathe
			bar steel {d+6} {length+17}
			make shaft steel diameter={d} length={length}
			tol 0.05                    // so much may it be off, in mm
			tool 1 turning_tool
			clamp
			T1
			face 1
			turn {d+2} {length+4}       // the rough pass
			turn {d} {length+4}         // the fine one
			cut {length}
			release
			""",
		"tests": [["A good one", "STOCK=steel_stock*60 L.START^ wait=600 OUT?1 L.GOOD?1 L.ALARM?0"], ["No material", "STOCK=0 L.START^ wait=5 L.ALARM?1 OUT?0"], ["Two in a row", "STOCK=steel_stock*200 L.START=1 wait=1200 OUT?>1"]]},
	"ST-N4": {"name": "Plate with four holes", "lang": "job", "level": 1, "for": {"cnc_mill": {}}, "plan": "BP-193", "does": "Mills a plate flat and to size, then drills four holes where the drawing says.", "needs": JOB_NEEDS, "gives": ["A plate with holes"], "fails": JOB_FAILS},
	"ST-N5": {"name": "Round with a bore", "lang": "job", "level": 2, "for": {"cnc_mill": {}}, "plan": "BP-194", "does": "Follows an outline around a disc and drills its middle. Steel, bronze or polymer.", "needs": JOB_NEEDS, "gives": ["A disc with a bore"], "fails": JOB_FAILS},
	"ST-N6": {"name": "Cut a gear", "lang": "job", "level": 3, "for": {"cnc_mill": {}}, "plan": "BP-197", "does": "Three tools: outline, bore, then every gap between the teeth by itself.", "needs": JOB_NEEDS, "gives": ["A gear"], "fails": JOB_FAILS},
	"ST-N7": {"name": "Print a bracket", "lang": "job", "level": 1, "for": {"polymer_printer": {}}, "plan": "BP-201", "does": "Prints an angle with two holes, as full inside as it has to be.", "needs": ["Current at the printer", "Print wire in it"], "gives": ["A bracket"], "fails": "No wire: it does not begin. Half a minute without current: the print comes loose and is lost."},
	"ST-N8": {"name": "Print a housing", "lang": "job", "level": 2, "for": {"polymer_printer": {}}, "plan": "BP-202", "does": "Prints a box with walls of your thickness.", "needs": ["Current at the printer", "Print wire in it"], "gives": ["A housing"], "fails": "No wire: it does not begin. Half a minute without current: the print comes loose and is lost."},
	"ST-N9": {"name": "Print a drilling jig", "lang": "job", "level": 3, "for": {"polymer_printer": {}}, "plan": "BP-203", "unit": "P", "alone": [["One jig", "STOCK=print_wire*99 P.START^ wait=1500 TRAY?1"]], "does": "Prints a plate with holes that shows where to drill, and lays it on the tray of a measuring station.", "needs": ["Current at the printer", "Print wire in it", "A measuring station behind it that is set to this part, if it is to be checked"], "gives": ["A jig on TRAY"], "fails": "No wire: it does not begin. Half a minute without current: the print comes loose and is lost."},
	# ------------------------------------------------ machines of one's own
	"ST-O1": {"name": "Belt that brings so many", "lang": "machine", "level": 1, "for": {"machine_stand": {}}, "plan": "BP-208", "does": "A belt with a motor, a gearbox and a small controller: one signal, so many things.", "needs": ["Build it at the assembly bench, then put it on the stand", "Current at the stand", "A signal at IN1"], "gives": ["OUT1 when it is ready"], "fails": "Nothing on the belt: it waits and does not count."},
	"ST-O2": {"name": "Out and back by a screw", "lang": "machine", "level": 2, "for": {"machine_stand": {}}, "plan": "BP-205", "does": "Goes out while IN1 is on, back when it is off, and stops at both ends.", "needs": ["Build it at the assembly bench, then put it on the stand", "Current at the stand", "A signal at IN1"], "gives": ["OUT1 when it is out", "OUT2 when its motor saved itself"], "fails": "Too heavy: the motor switches itself off and OUT2 says so. Without current it stays where it is."},
	"ST-O3": {"name": "A press of its own", "lang": "machine", "level": 3, "for": {"machine_stand": {}}, "plan": "BP-206", "does": "Pump, cylinder and controller in one frame: a panel for every sheet.", "needs": ["Build it at the assembly bench, then put it on the stand", "Current at the stand", "Sheets in it and a signal at IN1"], "gives": ["Panels"], "fails": "Without enough pressure the ram stands on the piece and the controller calls."},
}
