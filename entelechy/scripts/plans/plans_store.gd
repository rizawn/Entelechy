class_name PlansStore
extends RefCounted
## BP-131 to BP-150: warehouses, vehicles, trains, and works that ask each other for things. See PlanBook, CellBench,
## CraneCore and FleetCore.

## A job of the crane is safe to say twice: the program only counts on when N_DONE has come back.
const ALL: Dictionary = {
	"BP-131": {"name": "Stock book", "tier": 14, "family": "warehouse", "sort": "net", "with": ["stacker_crane", "storage_rack", "plc_memory", "control_station"], "purpose": "Counts what lies in the racks place by place and compares it with what the book says. The racks are right, the book is corrected, and the difference is written down.",
		"use": ["Once a night, or after somebody took things by hand"], "limits": "It reads places, it moves nothing. While it counts it keeps the old sum. A place holds one kind only.",
		"text": """
			unit BOOK plc 1
			node CRANE 8
			item IRON iron_plate
			key COUNT "Count now"
			keep num STOCK
			num SUM
			num PLACE
			num MISSING
			num COUNTS
			bit BUSY
			BUSY set if rise(COUNT) & valid(CRANE)
			PLACE = 1 if rise(COUNT) & valid(CRANE)
			SUM = 0 if rise(COUNT) & valid(CRANE)
			CRANE.N_LOOK = PLACE
			SETTLED on 600ms if BUSY & CRANE.N_LOOK == PLACE & !SETTLED
			SUM = SUM + CRANE.N_COUNT if SETTLED & CRANE.N_ITEM == IRON
			LAST_ONE = PLACE >= CRANE.N_PLACES
			bit LAST_ONE
			MISSING = STOCK - SUM if SETTLED & LAST_ONE
			STOCK = SUM if SETTLED & LAST_ONE
			COUNTS = COUNTS + 1 if SETTLED & LAST_ONE
			BUSY reset if SETTLED & LAST_ONE | !valid(CRANE)
			PLACE = PLACE + 1 if SETTLED & !LAST_ONE
			show STOCK "Iron plates in the racks"
			show MISSING "Fewer than the book said"
			lamp BUSY "Counts"
			alarm DIFFERS if MISSING != 0 & COUNTS > 1 "The book and the racks did not agree"
			unit CRANE crane 8 6
			""",
		"tests": [["Counts", "CRANE.2=iron_plate*30 CRANE.5=iron_plate*12 CRANE.3=copper_plate*9 wait=2 COUNT^ wait=12 BUSY?0 STOCK?42"], ["Somebody took some", "CRANE.2=iron_plate*30 wait=2 COUNT^ wait=12 STOCK?30 CRANE.2=0 COUNT^ wait=12 STOCK?0 MISSING?30 DIFFERS?1"], ["The crane is silent", "CRANE.2=iron_plate*30 wait=2 COUNT^ wait=12 CRANE.net=0 wait=3 COUNT^ wait=5 STOCK?30 BUSY?0"]]},
	"BP-132": {"name": "Nothing is promised twice", "tier": 14, "family": "warehouse", "sort": "plc", "with": ["plc_memory", "control_station"], "purpose": "Two lines ask for plates. What one was promised the other does not get, and what nobody comes for is free again.",
		"use": ["A store that more than one line takes from"], "limits": "It promises, it does not carry. Partly is not done: an order gets all of it or waits. The promise ends after its time.",
		"params": {"time": [60, 5, 600, "Seconds a promise lasts"]},
		"text": """
			node STORE 2
			node A 3
			node B 4
			keep num FOR_A
			keep num FOR_B
			num FREE
			bit A_NEW
			bit B_NEW
			A_NEW = valid(A) & A.N_WANTS > 0 & FOR_A == 0
			B_NEW = valid(B) & B.N_WANTS > 0 & FOR_B == 0
			FREE = STORE.N_COUNT - FOR_A - FOR_B if valid(STORE)
			FOR_A = A.N_WANTS if A_NEW & valid(STORE) & FREE >= A.N_WANTS
			FREE = STORE.N_COUNT - FOR_A - FOR_B if valid(STORE)
			FOR_B = B.N_WANTS if B_NEW & valid(STORE) & FREE >= B.N_WANTS
			OVER_A on {time}s if FOR_A > 0
			OVER_B on {time}s if FOR_B > 0
			FOR_A = 0 if OVER_A | valid(A) & A.TOOK | valid(A) & A.N_WANTS == 0
			FOR_B = 0 if OVER_B | valid(B) & B.TOOK | valid(B) & B.N_WANTS == 0
			FREE = STORE.N_COUNT - FOR_A - FOR_B if valid(STORE)
			A.N_GETS = FOR_A
			B.N_GETS = FOR_B
			show FREE "Free to promise"
			show FOR_A "Promised to the first"
			show FOR_B "Promised to the second"
			alarm SHORT if A_NEW & FOR_A == 0 | B_NEW & FOR_B == 0 "Somebody waits for more"
			""",
		"tests": [["The second waits", "STORE.N_COUNT=50 A.N_WANTS=30 FOR_A?30 FREE?20 B.N_WANTS=30 FOR_B?0 SHORT?1 FREE?20"], ["Both fit", "STORE.N_COUNT=70 A.N_WANTS=30 B.N_WANTS=30 FOR_A?30 FOR_B?30 FREE?10 SHORT?0"], ["Given up", "STORE.N_COUNT=50 A.N_WANTS=30 B.N_WANTS=30 FOR_B?0 A.N_WANTS=0 wait=1 FOR_A?0 FOR_B?30"], ["?time=60 Nobody comes", "STORE.N_COUNT=30 A.N_WANTS=30 FOR_A?30 A=~ wait=61 FOR_A?0 FREE?30"], ["Kept without current", "STORE.N_COUNT=50 A.N_WANTS=30 FOR_A?30 off=3 FOR_A?30"]]},
	"BP-133": {"name": "The next free place", "tier": 14, "family": "warehouse", "sort": "net", "with": ["stacker_crane", "storage_rack"], "purpose": "Finds the place for what has come: beside its own kind where there is room, else the first empty one.",
		"use": ["In front of every program that puts things away"], "limits": "Empty means empty now. With two who ask at once use the promises of BP-132 as well.",
		"text": """
			unit CLERK plc 1
			node CRANE 8
			item IRON iron_plate
			num PLACE
			num ROOM
			bit FULL
			CRANE.N_OF = IRON
			CRANE.N_LOOK = CRANE.N_WHERE
			ROOM = 0
			ROOM = CRANE.N_ROOM if valid(CRANE) & CRANE.N_WHERE > 0 & CRANE.N_ITEM == IRON
			PLACE = 0
			PLACE = CRANE.N_FREE if valid(CRANE)
			PLACE = CRANE.N_WHERE if ROOM > 0
			FULL = valid(CRANE) & PLACE == 0
			show PLACE "Put it at"
			show CRANE.N_HAS "There already"
			alarm NO_ROOM if FULL "No place is free"
			alarm BLIND if !valid(CRANE) "The crane does not answer"
			unit CRANE crane 8 3
			""",
		"tests": [["The first empty one", "CRANE.1=copper_plate*5 wait=2 PLACE?2"], ["Beside its kind", "CRANE.1=copper_plate*5 CRANE.3=iron_plate*5 wait=2 PLACE?3"], ["Its place is full", "CRANE.1=iron_plate*100 CRANE.2=copper_plate*5 wait=2 PLACE?3"], ["No room at all", "CRANE.1=copper_plate*5 CRANE.2=copper_plate*5 CRANE.3=copper_plate*5 wait=2 PLACE?0 FULL?1"], ["Silent", "CRANE.1=copper_plate*5 wait=2 CRANE.net=0 wait=3 PLACE?0 FULL?0 BLIND?1"]]},
	"BP-134": {"name": "Fetching in order", "tier": 14, "family": "warehouse", "sort": "net", "with": ["stacker_crane", "storage_rack", "crane_rail"], "purpose": "Fetches ordered plates from the racks to the exit, as many trips as it takes, and never sends the crane where nothing lies.",
		"use": ["Racks that feed a line"], "limits": "One kind here. An order that is larger than the stock brings what there is and then waits, and SHORT says so.",
		"text": """
			unit CLERK plc 1
			node CRANE 8
			item IRON iron_plate
			set AMOUNT 1..200 = 20 "Plates"
			key ORDER "Fetch them"
			keep num OPEN
			keep num JOB
			bit SENT
			bit OVER
			OPEN = OPEN + AMOUNT if rise(ORDER)
			CRANE.N_OF = IRON
			OVER = SENT & valid(CRANE) & CRANE.N_DONE == JOB
			OPEN = max(OPEN - CRANE.N_MOVED, 0) if OVER
			SENT reset if OVER
			REST on 500ms if !SENT & valid(CRANE)
			num NEXT
			NEXT = 0
			NEXT = CRANE.N_WHERE if REST & OPEN > 0
			JOB = CRANE.N_DONE + 1 if NEXT > 0
			CRANE.N_FROM = NEXT_KEEP
			num NEXT_KEEP
			NEXT_KEEP = NEXT if NEXT > 0
			CRANE.N_TO = 1
			num MANY
			MANY = min(OPEN, 40) if NEXT > 0
			CRANE.N_MANY = MANY
			SENT set if NEXT > 0
			READY on 600ms if SENT
			num TELL
			TELL = JOB if READY
			CRANE.N_JOB = TELL
			show OPEN "Still to fetch"
			alarm SHORT if REST & OPEN > 0 & CRANE.N_WHERE == 0 "There is not enough in the racks"
			alarm BROKEN if CRANE.FAULT "The crane reports a fault"
			unit EXIT store 200
			unit CRANE crane 8 12 1=EXIT
			""",
		"tests": [["Two trips", "CRANE.4=iron_plate*50 CRANE.5=copper_plate*50 wait=2 AMOUNT=60 ORDER^ wait=60 EXIT?iron_plate*50 OPEN?10 SHORT?1 CRANE.5?copper_plate*50"], ["Just enough", "CRANE.8=iron_plate*50 wait=2 AMOUNT=20 ORDER^ wait=40 EXIT?iron_plate*20 CRANE.8?iron_plate*30 OPEN?0 SHORT?0"], ["Cut off on the way", "CRANE.8=iron_plate*50 wait=2 AMOUNT=20 ORDER^ wait=4 CRANE.net=0 wait=20 CRANE.net=1 wait=20 EXIT?iron_plate*20 OPEN?0 CRANE.8?iron_plate*30"], ["Saved on the way", "CRANE.8=iron_plate*50 wait=2 AMOUNT=20 ORDER^ wait=6 save wait=30 EXIT?iron_plate*20 CRANE.8?iron_plate*30"]]},
	"BP-135": {"name": "Putting away", "tier": 14, "family": "warehouse", "sort": "net", "with": ["stacker_crane", "storage_rack", "crane_rail"], "purpose": "What comes to the entrance is carried to its place in the racks: beside its own kind, or where it is empty. What finds no place stays at the entrance.",
		"use": ["The other half of BP-134"], "limits": "The crane takes the first kind that lies at the entrance. If the racks are full it does not start, so nothing is carried about for nothing.",
		"text": """
			unit CLERK plc 1
			node CRANE 8
			keep num JOB
			bit SENT
			num STEP
			num KIND
			num THERE
			num PLACE
			keep num STORED
			WAITED on 700ms if STEP == WAS & !WAITED
			SURE on 1500ms if STEP == 2 & WAS == 2
			STEP = 1 if STEP == 0 & valid(CRANE)
			CRANE.N_LOOK = LOOK
			num LOOK
			LOOK = 1 if STEP <= 1
			LOOK = CRANE.N_WHERE if STEP == 2
			KIND = CRANE.N_ITEM if STEP == 1 & WAITED
			THERE = CRANE.N_COUNT if STEP == 1 & WAITED
			CRANE.N_OF = KIND
			PLACE = 0 if STEP == 2 & WAS == 1
			PLACE = CRANE.N_FREE if STEP == 2
			PLACE = CRANE.N_WHERE if STEP == 2 & CRANE.N_WHERE > 0 & CRANE.N_LOOK == CRANE.N_WHERE & CRANE.N_ROOM > 0
			CRANE.N_FROM = 1
			CRANE.N_TO = PLACE
			CRANE.N_MANY = 40
			num TELL
			OVER = STEP == 4 & valid(CRANE) & CRANE.N_DONE == JOB
			bit OVER
			STORED = STORED + CRANE.N_MOVED if OVER
			STEP = 0 if OVER
			STEP = 0 if STEP == 1 & WAITED & THERE == 0
			num WAS
			WAS = STEP
			STEP = 2 if WAS == 1 & WAITED & THERE > 0 & KIND != 0
			STEP = 3 if WAS == 2 & SURE & PLACE > 0
			STEP = 0 if WAS == 2 & SURE & PLACE == 0
			JOB = CRANE.N_DONE + 1 if WAS == 3 & WAITED & valid(CRANE)
			TELL = JOB if WAS == 3 & WAITED & valid(CRANE)
			STEP = 4 if WAS == 3 & WAITED & valid(CRANE)
			CRANE.N_JOB = TELL
			show STORED "Put away"
			NO_PLACE on 5s if THERE > 0 & PLACE == 0
			alarm FULL if NO_PLACE "The racks have no place for it"
			unit ENTRANCE store 60
			unit CRANE crane 8 6 1=ENTRANCE
			""",
		"tests": [["To an empty place", "ENTRANCE=iron_plate*30 wait=30 ENTRANCE?0 CRANE.2?iron_plate*30 STORED?30"], ["Beside its kind", "CRANE.5=iron_plate*10 ENTRANCE=iron_plate*30 wait=30 CRANE.5?iron_plate*40 CRANE.2?0"], ["Two kinds", "ENTRANCE=iron_plate*20 wait=20 ENTRANCE=copper_plate*20 wait=25 CRANE.2?iron_plate*20 CRANE.3?copper_plate*20"], ["No place", "CRANE.2=stone*5 CRANE.3=stone*5 CRANE.4=stone*5 CRANE.5=stone*5 CRANE.6=stone*5 ENTRANCE=iron_plate*20 wait=15 ENTRANCE?iron_plate*20 FULL?1"]]},
	"BP-136": {"name": "Ordering in time", "tier": 14, "family": "warehouse", "sort": "plc", "with": ["control_station", "plc_memory"], "purpose": "Orders more before the racks are empty, and knows what is on its way, so that it does not order the same thing over and over.",
		"use": ["Between the stock book and the line that makes the plates"], "limits": "What does not come within its time is taken for lost: an alarm, and it may be ordered again.",
		"params": {"least": [40, 5, 400, "Order when fewer are left"], "lot": [60, 5, 500, "How many at once"], "late": [120, 10, 3000, "Seconds until it is late"]},
		"text": """
			node STORE 2
			node MAKER 3
			keep num ON_WAY
			keep num ORDERS
			num WAS
			bit KNOWN
			num CAME
			CAME = 0
			CAME = max(STORE.N_COUNT - WAS, 0) if KNOWN & valid(STORE)
			WAS = STORE.N_COUNT if valid(STORE)
			KNOWN set if valid(STORE)
			ON_WAY = max(ON_WAY - CAME, 0)
			LOST on {late}s if ON_WAY > 0 & CAME == 0
			ON_WAY = 0 if LOST
			bit ASK
			ASK = valid(STORE) & STORE.N_COUNT + ON_WAY < {least}
			ORDERS = ORDERS + 1 if ASK
			ON_WAY = ON_WAY + {lot} if ASK
			MAKER.N_ORDER = ORDERS
			MAKER.N_LOT = {lot}
			show STORE.N_COUNT "There"
			show ON_WAY "On its way"
			show ORDERS "Orders so far"
			REMEMBER off 60s if LOST
			alarm LATE if REMEMBER "An order did not come"
			""",
		"tests": [["One order, not two", "STORE.N_COUNT={least} wait=5 STORE.N_COUNT=1 wait=5 ORDERS?>0 ON_WAY?>4"], ["?least=40 ?lot=60 ?late=120 By the numbers", "STORE.N_COUNT=100 wait=1 ON_WAY?0 ORDERS?1 STORE.N_COUNT=30 wait=5 ORDERS?2 ON_WAY?60 wait=5 ORDERS?2"], ["It comes", "STORE.N_COUNT=1 wait=1 STORE.N_COUNT=700 wait=1 ON_WAY?0"], ["It does not come", "wait=1 STORE.N_COUNT=1 wait={late} wait=2 LATE?1 ON_WAY?{lot}"]]},
	"BP-137": {"name": "Packing an order", "tier": 14, "family": "warehouse", "sort": "net", "with": ["stacker_crane", "storage_rack", "crane_rail"], "purpose": "Collects different things for one order at one table, and says it is whole only when all of it lies there.",
		"use": ["Building sites that want bars and plates together"], "limits": "Two kinds here. If one is missing the order stays open and SHORT names it; what already lies at the table stays there.",
		"text": """
			unit CLERK plc 1
			node CRANE 8
			item IRON iron_plate
			item COPPER copper_plate
			set N_IRON 0..40 = 10 "Iron plates"
			set N_COPPER 0..40 = 10 "Copper plates"
			key START "Pack it"
			keep list WANT 2
			keep list KINDS 2
			keep num ROW
			keep num JOB
			num STEP
			num TELL
			num FROM
			num WAS
			num TOLD
			bit WHOLE
			KINDS[1] = IRON
			KINDS[2] = COPPER
			WANT[1] = N_IRON if rise(START) & ROW == 0
			WANT[2] = N_COPPER if rise(START) & ROW == 0
			ROW = 1 if rise(START) & ROW == 0
			WHOLE = ROW > 2
			WAITED on 700ms if STEP == WAS & !WAITED
			WAS = STEP
			CRANE.N_OF = KIND
			num KIND
			KIND = KINDS[ROW] if ROW >= 1 & ROW <= 2
			FROM = CRANE.N_WHERE if WAS == 1
			CRANE.N_FROM = FROM
			CRANE.N_TO = 1
			num MANY
			MANY = max(min(WANT[ROW], 40), 1) if ROW >= 1 & ROW <= 2
			CRANE.N_MANY = MANY
			CRANE.N_JOB = TELL
			STEP = 1 if WAS == 0 & WAITED & ROW >= 1 & ROW <= 2
			STEP = 2 if WAS == 1 & WAITED & FROM > 0 & valid(CRANE)
			JOB = CRANE.N_DONE + 1 if WAS == 2 & WAITED & valid(CRANE)
			TELL = JOB if WAS == 2 & WAITED & valid(CRANE)
			STEP = 3 if WAS == 2 & WAITED & valid(CRANE)
			bit OVER
			OVER = WAS == 3 & valid(CRANE) & CRANE.N_DONE == JOB
			WANT[ROW] = max(WANT[ROW] - CRANE.N_MOVED, 0) if OVER & ROW >= 1 & ROW <= 2
			STEP = 0 if OVER
			SKIP = ROW >= 1 & ROW <= 2 & STEP == 0
			bit SKIP
			num LEFT_
			LEFT_ = 1
			LEFT_ = WANT[ROW] if ROW >= 1 & ROW <= 2
			ROW = ROW + 1 if SKIP & LEFT_ == 0
			STEP = 0 if LEFT_ == 0
			lamp WHOLE "The order is whole"
			show ROW "At line"
			MISSING on 4s if WAS == 1 & FROM == 0
			alarm SHORT if MISSING "One thing of the order is not in the racks"
			key TAKEN "It was taken away"
			ROW = 0 if TAKEN & WHOLE
			unit TABLE store 80
			unit CRANE crane 8 9 1=TABLE
			""",
		"tests": [["Whole", "CRANE.4=copper_plate*30 CRANE.7=iron_plate*30 wait=1 START^ wait=60 WHOLE?1 TABLE?iron_plate*10,copper_plate*10 TAKEN^ ROW?0"], ["One is missing", "CRANE.7=iron_plate*30 wait=1 START^ wait=50 WHOLE?0 SHORT?1 TABLE?iron_plate*10 CRANE.4=copper_plate*30 wait=30 WHOLE?1"]]},
	"BP-138": {"name": "Loading gate", "tier": 14, "family": "warehouse", "sort": "net", "with": ["stacker_crane", "agv_control", "agv_stop"], "purpose": "A vehicle leaves the racks only with a full load and only when it is told that the other end has room.",
		"use": ["Between the warehouse and a building site"], "limits": "One vehicle, one kind. It waits as long as it must; nothing is set down beside the way.",
		"text": """
			unit GATE plc 1
			node AGV 9
			node SITE 5
			set LOT 1..40 = 20 "Pieces in a load"
			switch GOES "Deliver"
			keep num TRIPS
			num STEP
			num WAS
			num CMD
			num NO
			num GO
			num DO
			WAITED on 700ms if STEP == WAS & !WAITED
			WAS = STEP
			OVER = valid(AGV) & AGV.N_DONE1 == NO & WAITED
			bit OVER
			STEP = 1 if WAS == 0 & WAITED & GOES & valid(AGV)
			STEP = 3 if WAS == 2 & OVER & AGV.N_LOAD1 >= LOT & valid(SITE) & SITE.N_FREE >= LOT
			STEP = 1 if WAS == 2 & OVER & AGV.N_LOAD1 < LOT
			STEP = 5 if WAS == 4 & OVER & AGV.N_LOAD1 == 0
			STEP = 3 if WAS == 4 & OVER & AGV.N_LOAD1 > 0
			TRIPS = TRIPS + 1 if WAS == 4 & STEP == 5
			STEP = 0 if WAS == 6 & OVER
			GO = 1 if STEP == 1 | STEP == 5
			GO = 2 if STEP == 3
			DO = 1 if STEP == 1
			DO = 2 if STEP == 3
			DO = 0 if STEP == 5
			NO = AGV.N_DONE1 + 1 if STEP == 1 | STEP == 3 | STEP == 5
			STEP = STEP + 1 if STEP == 1 | STEP == 3 | STEP == 5
			AGV.N_GO1 = GO
			AGV.N_DO1 = DO
			AGV.N_MANY1 = LOT
			SOON on 600ms if CMD != NO
			CMD = NO if SOON
			AGV.N_CMD1 = CMD
			show TRIPS "Loads delivered"
			alarm NO_ROOM if WAS == 2 & AGV.N_LOAD1 >= LOT & valid(SITE) & SITE.N_FREE < LOT "The other end has no room"
			alarm STUCK if AGV.N_FAULT1 == 2 | AGV.N_FAULT1 == 3 "The vehicle does not get on"
			unit RACKS store 200
			unit YARD store 60
			unit SITE plc 5
			set N_FREE 0..200 = 40 "Room"
			bit X
			X = N_FREE > 0
			unit AGV fleet 9 1 1-2:6 1=RACKS 2=YARD
			""",
		"tests": [["A full load", "RACKS=iron_plate*50 wait=1 GOES=1 wait=40 YARD?iron_plate*20 TRIPS?1"], ["No room", "RACKS=iron_plate*50 SITE.N_FREE=5 wait=1 GOES=1 wait=30 YARD?0 AGV.deck1?iron_plate*20 NO_ROOM?1 SITE.N_FREE=40 wait=30 YARD?iron_plate*20"], ["Not enough yet", "RACKS=iron_plate*8 wait=1 GOES=1 wait=30 YARD?0 AGV.deck1?iron_plate*8 RACKS=iron_plate*50 wait=30 YARD?iron_plate*20"]]},
	"BP-139": {"name": "A vehicle finds its way", "tier": 14, "family": "vehicles", "sort": "net", "with": ["agv_control", "agv_lane", "agv_stop", "guided_vehicle"], "purpose": "Drives a vehicle from stop to stop to wherever it is wanted, with a table of ways, and goes round when a lane is shut.",
		"use": ["Under every other plan with vehicles in it"], "limits": "The table is for a ring of four stops: 1 to 2 to 3 to 4 and back to 1. For other lanes write another table.",
		"text": """
			unit ROUTE plc 1
			node AGV 9
			set TARGET 1..4 = 1 "Where to"
			num STEP
			num GO
			num NO
			num CMD
			num FAILS
			bit OVER
			bit THERE
			bit OTHER_WAY
			WAITED on 700ms if !WAITED
			OVER = valid(AGV) & AGV.N_DONE1 == NO & CMD == NO & WAITED
			THERE = valid(AGV) & AGV.N_AT1 == TARGET
			OTHER_WAY = !OTHER_WAY if OVER & STEP == 1 & AGV.N_FAULT1 == 1
			FAILS = FAILS + 1 if OVER & STEP == 1 & AGV.N_FAULT1 == 1
			FAILS = 0 if THERE
			STEP = 0 if OVER
			GO = AGV.N_AT1 mod 4 + 1 if STEP == 0 & WAITED & !THERE & !OTHER_WAY & AGV.N_AT1 > 0
			GO = (AGV.N_AT1 + 2) mod 4 + 1 if STEP == 0 & WAITED & !THERE & OTHER_WAY & AGV.N_AT1 > 0
			NO = AGV.N_DONE1 + 1 if STEP == 0 & WAITED & !THERE & AGV.N_AT1 > 0 & FAILS < 6
			STEP = 1 if STEP == 0 & NO != CMD
			SOON on 600ms if CMD != NO
			CMD = NO if SOON
			AGV.N_GO1 = GO
			AGV.N_DO1 = 0
			AGV.N_CMD1 = CMD
			lamp THERE "It is there"
			show AGV.N_AT1 "At stop"
			alarm NO_WAY if FAILS >= 6 "No way leads there"
			alarm FLAT if AGV.N_FAULT1 == 3 "Its battery is empty"
			unit AGV fleet 9 1 1-2 2-3 3-4 4-1
			""",
		"tests": [["Round to the third", "wait=1 TARGET=3 wait=20 THERE?1 AGV.N_AT1?3"], ["A lane is shut", "wait=1 AGV.block=2-3 TARGET=3 wait=45 THERE?1 AGV.N_AT1?3"], ["Silence is not arrival", "wait=1 AGV.net=0 wait=3 TARGET=3 wait=15 THERE?0 AGV.net=1 wait=25 THERE?1"]]},
	"BP-140": {"name": "Only one in the crossing", "tier": 14, "family": "vehicles", "sort": "net", "with": ["agv_control", "agv_stop", "guided_vehicle"], "purpose": "Two vehicles, one narrow lane both ways. Who has it goes through; the other waits outside, and the lane is given back when it is empty.",
		"use": ["Narrow lanes", "Crossings"], "limits": "The lane is given to one vehicle and held until that one reports from the far side. A vehicle that goes flat inside keeps it: that is an alarm, not a reason to send the other.",
		"text": """
			unit GUARD plc 1
			node AGV 9
			key SWAP "Change sides"
			num OWNER
			num NO1
			num NO2
			num CMD1
			num CMD2
			num DONE_
			bit WANT1
			bit WANT2
			WANT1 set if rise(SWAP)
			WANT2 set if rise(SWAP)
			WAITED on 700ms if !WAITED
			OWNER = 1 if OWNER == 0 & WANT1 & valid(AGV) & AGV.N_AT1 == 1
			NO1 = AGV.N_DONE1 + 1 if OWNER == 1 & WANT1 & NO1 == CMD1 & WAITED
			WANT1 reset if OWNER == 1 & NO1 != CMD1
			OUT1 = OWNER == 1 & valid(AGV) & AGV.N_DONE1 == NO1 & CMD1 == NO1 & !WANT1 & AGV.N_AT1 == 3
			bit OUT1
			OWNER = 0 if OUT1
			OWNER = 2 if OWNER == 0 & WANT2 & !WANT1 & valid(AGV) & AGV.N_AT1 != 2 & AGV.N_AT1 != 0
			NO2 = AGV.N_DONE2 + 1 if OWNER == 2 & WANT2 & NO2 == CMD2 & WAITED
			WANT2 reset if OWNER == 2 & NO2 != CMD2
			OUT2 = OWNER == 2 & valid(AGV) & AGV.N_DONE2 == NO2 & CMD2 == NO2 & !WANT2 & AGV.N_AT2 == 1
			bit OUT2
			OWNER = 0 if OUT2
			DONE_ = DONE_ + 1 if OUT1 | OUT2
			SOON1 on 600ms if CMD1 != NO1
			SOON2 on 600ms if CMD2 != NO2
			CMD1 = NO1 if SOON1
			CMD2 = NO2 if SOON2
			AGV.N_GO1 = 3
			AGV.N_GO2 = 1
			AGV.N_CMD1 = CMD1
			AGV.N_CMD2 = CMD2
			show OWNER "Who has the lane"
			show DONE_ "Times through"
			LONG on 60s if OWNER != 0
			alarm HELD if LONG | AGV.N_FAULT1 == 3 | AGV.N_FAULT2 == 3 "The lane does not get free"
			unit AGV fleet 9 2 1-2:8 1-3:8
			""",
		"tests": [["One after the other", "wait=1 SWAP^ wait=4 OWNER?1 CMD2?0 wait=8 DONE_?1 OWNER?2 AGV.N_AT1?3 AGV.N_FAULT2?0"], ["Flat inside", "wait=1 AGV.batt1=0.05% SWAP^ wait=30 HELD?1 OWNER?1 CMD2?0"]]},
	"BP-141": {"name": "At the dock", "tier": 14, "family": "vehicles", "sort": "net", "with": ["agv_control", "agv_stop", "bus_node", "position_sensor"], "purpose": "A vehicle unloads only when it really stands at the dock and the gate there is open; the gate closes only when it has left.",
		"use": ["Doors, lifts, tables that move"], "limits": "The gate says by a sensor that it is open. No answer means no unloading.",
		"text": """
			unit DOCK plc 1
			node AGV 9
			node GATE 7
			key DELIVER "Deliver"
			num STEP
			num WAS
			num NO
			num CMD
			num GO
			num DO
			bit OVER
			WAITED on 700ms if STEP == WAS & !WAITED
			WAS = STEP
			OVER = valid(AGV) & AGV.N_DONE1 == NO & CMD == NO & WAITED
			STEP = 1 if WAS == 0 & rise(DELIVER) & valid(AGV)
			STEP = 3 if WAS == 2 & OVER & AGV.N_AT1 == 2
			STEP = 4 if WAS == 3 & WAITED & valid(GATE) & GATE.IN1
			STEP = 6 if WAS == 5 & OVER & AGV.N_LOAD1 == 0
			STEP = 0 if WAS == 7 & OVER & AGV.N_AT1 == 1
			GO = 2 if STEP == 1 | STEP == 4
			GO = 1 if STEP == 6
			DO = 0 if STEP == 1 | STEP == 6
			DO = 2 if STEP == 4
			NO = AGV.N_DONE1 + 1 if STEP == 1 | STEP == 4 | STEP == 6
			STEP = STEP + 1 if STEP == 1 | STEP == 4 | STEP == 6
			SOON on 600ms if CMD != NO
			CMD = NO if SOON
			AGV.N_GO1 = GO
			AGV.N_DO1 = DO
			AGV.N_CMD1 = CMD
			GATE.OUT1 = STEP >= 3
			show STEP "0 rests, 2 on its way, 3 waits for the gate, 5 unloads, 7 goes back"
			SLOW on 10s if STEP == 3
			alarm GATE_STUCK if SLOW "The gate does not open"
			unit PLACE store 60
			unit GATE bus 7
			unit AGV fleet 9 1 1-2:6 2=PLACE
			""",
		"tests": [["Through the gate", "AGV.deck1=iron_plate*10 wait=1 DELIVER^ wait=12 STEP?3 GATE.OUT1?1 PLACE?0 GATE.IN1=1 wait=25 PLACE?iron_plate*10 STEP?0 wait=1 GATE.OUT1?0"], ["The gate is stuck", "AGV.deck1=iron_plate*10 wait=1 DELIVER^ wait=25 PLACE?0 GATE_STUCK?1 AGV.deck1?iron_plate*10"], ["The gate is silent", "AGV.deck1=iron_plate*10 GATE.IN1=1 wait=1 GATE.net=0 DELIVER^ wait=20 PLACE?0 STEP?3"]]},
	"BP-142": {"name": "Battery first", "tier": 14, "family": "vehicles", "sort": "net", "with": ["agv_control", "agv_charger", "guided_vehicle"], "purpose": "Sends a vehicle to its charger in time and lets it go again only when it is well filled. Work waits.",
		"use": ["Every vehicle that works all night"], "limits": "LOW must leave enough to reach the charger: the plan cannot measure that way, you can.",
		"params": {"low": [300, 150, 600, "Battery that sends it to the charger"], "high": [800, 700, 980, "Battery that lets it go"]},
		"text": """
			unit CARE plc 1
			node AGV 9
			switch WORK "There is work"
			bit CHARGES
			num GO
			num NO
			num CMD
			num TRIPS
			bit REST
			WAITED on 700ms if !WAITED
			REST = valid(AGV) & AGV.N_DONE1 == NO & CMD == NO & WAITED
			CHARGES set if valid(AGV) & AGV.N_BATT1 < {low}
			CHARGES reset if valid(AGV) & AGV.N_BATT1 >= {high}
			GO = 0
			GO = 2 if REST & WORK & !CHARGES & AGV.N_AT1 == 1
			GO = 1 if REST & AGV.N_AT1 == 2
			GO = 0 if REST & AGV.N_AT1 == 2 & !CHARGES & !WORK
			TRIPS = TRIPS + 1 if GO == 2
			num TARGET
			TARGET = GO if GO > 0
			NO = AGV.N_DONE1 + 1 if GO > 0
			SOON on 600ms if CMD != NO
			CMD = NO if SOON
			AGV.N_GO1 = TARGET
			AGV.N_CMD1 = CMD
			lamp CHARGES "It charges, work waits"
			show AGV.N_BATT1 "Battery"
			show TRIPS "Trips"
			alarm FLAT if AGV.N_FAULT1 == 3 "It ran flat on the way"
			unit AGV fleet 9 1 1-2:5 1=CHARGE
			""",
		"tests": [["Work", "AGV.batt1=90% wait=1 WORK=1 wait=30 TRIPS?>1 CHARGES?0"], ["To the charger", "AGV.batt1=10% wait=1 WORK=1 wait=5 CHARGES?1 TRIPS?0 AGV.N_AT1?1 wait=60 CHARGES?1 AGV.batt1=99% wait=10 CHARGES?0 TRIPS?>0"], ["It really charges", "AGV.batt1=10% wait=60 AGV.N_BATT1?>400"]]},
}
