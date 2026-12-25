class_name PlansNet2
extends RefCounted
## The book of `plans_net.gd` goes on here.

const ALL: Dictionary = {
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
