class_name PlansStore2
extends RefCounted
## The book of `plans_store.gd` goes on here.

const ALL: Dictionary = {
	"BP-143": {"name": "Two vehicles, one charger", "tier": 14, "family": "vehicles", "sort": "net", "with": ["agv_charger", "agv_control", "current_sensor"], "purpose": "Gives the charger to the vehicle that needs it most, one at a time, and none while the works has no current to spare.",
		"use": ["More vehicles than chargers"], "limits": "The one that charges keeps the place until it is filled. An empty battery is a fault: it has to be carried.",
		"params": {"low": [400, 200, 700, "Battery that asks for the charger"], "high": [700, 500, 980, "Battery that is enough"]},
		"text": """
			unit CARE plc 1
			node AGV 9
			switch SPARE "There is current to spare"
			num OWNER
			num GO1
			num GO2
			num NO1
			num NO2
			num CMD1
			num CMD2
			WAITED on 700ms if !WAITED
			bit R1
			bit R2
			R1 = valid(AGV) & AGV.N_DONE1 == NO1 & CMD1 == NO1 & WAITED
			R2 = valid(AGV) & AGV.N_DONE2 == NO2 & CMD2 == NO2 & WAITED
			OWNER = 0 if OWNER == 1 & AGV.N_BATT1 >= {high} & AGV.N_AT1 == 1
			OWNER = 0 if OWNER == 2 & AGV.N_BATT2 >= {high} & AGV.N_AT2 == 2
			OWNER = 1 if OWNER == 0 & R1 & SPARE & AGV.N_BATT1 < {low} & AGV.N_BATT1 <= AGV.N_BATT2 & AGV.N_AT2 == 2
			OWNER = 2 if OWNER == 0 & R2 & SPARE & AGV.N_BATT2 < {low} & AGV.N_AT1 == 1
			GO1 = 0
			GO1 = 3 if R1 & OWNER == 1 & AGV.N_AT1 == 1 & AGV.N_BATT1 < {high}
			GO1 = 1 if R1 & AGV.N_AT1 == 3 & AGV.N_BATT1 >= {high}
			GO2 = 0
			GO2 = 3 if R2 & OWNER == 2 & AGV.N_AT2 == 2 & AGV.N_BATT2 < {high}
			GO2 = 2 if R2 & AGV.N_AT2 == 3 & AGV.N_BATT2 >= {high}
			num T1
			num T2
			T1 = GO1 if GO1 > 0
			T2 = GO2 if GO2 > 0
			NO1 = AGV.N_DONE1 + 1 if GO1 > 0
			NO2 = AGV.N_DONE2 + 1 if GO2 > 0
			SOON1 on 600ms if CMD1 != NO1
			SOON2 on 600ms if CMD2 != NO2
			CMD1 = NO1 if SOON1
			CMD2 = NO2 if SOON2
			AGV.N_GO1 = T1
			AGV.N_GO2 = T2
			AGV.N_CMD1 = CMD1
			AGV.N_CMD2 = CMD2
			show OWNER "Who has the charger"
			alarm FLAT if AGV.N_FAULT1 == 3 | AGV.N_FAULT2 == 3 "A battery is empty"
			unit AGV fleet 9 2 1-3:5 2-3:5 3=CHARGE
			""",
		"tests": [["The emptier one first", "AGV.batt1=20% AGV.batt2=10% wait=1 SPARE=1 wait=10 OWNER?2 AGV.N_AT2?3 AGV.N_AT1?1"], ["Then the other", "AGV.batt1=20% AGV.batt2=10% wait=1 SPARE=1 wait=10 AGV.batt2=99% wait=20 OWNER?1 AGV.N_AT2?2 AGV.N_AT1?3"], ["No current to spare", "AGV.batt1=20% AGV.batt2=10% wait=10 OWNER?0 AGV.N_AT2?2"]]},
	"BP-144": {"name": "Fleet office", "tier": 14, "family": "vehicles", "sort": "net", "with": ["agv_control", "guided_vehicle", "control_station"], "purpose": "Two vehicles and a list of places that want something. Each place gets one vehicle, a free one with enough battery, and none gets two.",
		"use": ["Workshops that call for material"], "limits": "It hands out the work; the way is for BP-139. Each vehicle has its own lanes here, so none stands in another's way.",
		"params": {"least": [200, 100, 400, "Battery that is enough for a trip"]},
		"text": """
			unit OFFICE plc 1
			node AGV 9
			key CALL_A "Bring some to A"
			key CALL_B "Bring some to B"
			keep list CALLS 6
			num V1
			num V2
			num NO1
			num NO2
			num CMD1
			num CMD2
			num SERVED
			bit F1
			bit F2
			WAITED on 700ms if !WAITED
			CALLS add 1 if rise(CALL_A)
			CALLS add 2 if rise(CALL_B)
			bit R1
			bit R2
			R1 = valid(AGV) & AGV.N_DONE1 == NO1 & CMD1 == NO1 & WAITED
			R2 = valid(AGV) & AGV.N_DONE2 == NO2 & CMD2 == NO2 & WAITED
			SERVED = SERVED + 1 if R1 & V1 > 0
			SERVED = SERVED + 1 if R2 & V2 > 0
			V1 = 0 if R1
			V2 = 0 if R2
			F1 = R1 & CALLS[1] > 0 & AGV.N_BATT1 >= {least}
			V1 = CALLS[1] if F1
			NO1 = AGV.N_DONE1 + 1 if F1
			CALLS drop if F1
			F2 = R2 & CALLS[1] > 0 & AGV.N_BATT2 >= {least}
			V2 = CALLS[1] if F2
			NO2 = AGV.N_DONE2 + 1 if F2
			CALLS drop if F2
			num G1
			num G2
			G1 = 3 if F1 & V1 == 1
			G1 = 4 if F1 & V1 == 2
			G2 = 5 if F2 & V2 == 1
			G2 = 6 if F2 & V2 == 2
			SOON1 on 600ms if CMD1 != NO1
			SOON2 on 600ms if CMD2 != NO2
			CMD1 = NO1 if SOON1
			CMD2 = NO2 if SOON2
			AGV.N_GO1 = G1
			AGV.N_GO2 = G2
			AGV.N_DO1 = 2
			AGV.N_DO2 = 2
			AGV.N_CMD1 = CMD1
			AGV.N_CMD2 = CMD2
			show SERVED "Calls answered"
			show V1 "First vehicle: 1 to A, 2 to B"
			show V2 "Second vehicle"
			alarm NOBODY if CALLS[6] > 0 "Too many calls wait"
			unit A store 60
			unit B store 60
			unit AGV fleet 9 2 1-3:6 1-4:6 3-4:6 2-5:6 2-6:6 5-6:6 3=A 5=A 4=B 6=B
			""",
		"tests": [["Two calls, two vehicles", "AGV.deck1=iron_plate*10 AGV.deck2=iron_plate*10 wait=1 CALL_A^ CALL_B^ wait=25 A?iron_plate*10 B?iron_plate*10 SERVED?2"], ["One call, one vehicle", "AGV.deck1=iron_plate*10 AGV.deck2=iron_plate*10 wait=1 CALL_B^ wait=25 B?iron_plate*10 SERVED?1 AGV.N_AT2?2"], ["A weak battery stays", "AGV.batt1=5% AGV.deck1=iron_plate*10 AGV.deck2=iron_plate*10 wait=1 CALL_A^ wait=25 A?iron_plate*10 AGV.N_AT1?1"]]},
	"BP-145": {"name": "The train leaves when it is worth it", "tier": 14, "family": "railway", "sort": "net", "with": ["freight_port", "rail_station", "electric_locomotive"], "purpose": "Holds a train at the platform until enough is in it, or until it has waited long enough.",
		"use": ["Ore that should not travel in ones and twos"], "limits": "A train that carries nothing at all is not sent, however long it stands.",
		"params": {"least": [50, 5, 200, "Pieces that are worth a trip"], "long": [60, 10, 900, "Seconds it waits at most"]},
		"text": """
			unit OFFICE plc 1
			node PORT 10
			bit FULL
			bit GO
			FULL = PORT.N_CARGO >= {least} | PORT.TRAIN & PORT.N_ROOM == 0
			PATIENCE on {long}s if valid(PORT) & PORT.TRAIN
			GO = valid(PORT) & PORT.TRAIN & (FULL | PATIENCE & PORT.N_CARGO > 0)
			PORT.HOLD = !GO
			PORT.GO = GO
			PORT.N_MODE = 0
			keep num SENT
			SENT = SENT + 1 if fall(PORT.TRAIN) & valid(PORT)
			show PORT.N_CARGO "In the train"
			show SENT "Trains sent"
			alarm NOTHING if PATIENCE & PORT.N_CARGO == 0 "A train waits and there is nothing for it"
			unit MINE store 200
			unit PORT port 10 MINE
			""",
		"tests": [["Full enough", "MINE=iron_ore*200 wait=1 PORT.TRAIN=1 wait=30 PORT.TRAIN?0 PORT.wagon?>{least-1} SENT?1"], ["Long enough", "MINE=iron_ore*4 wait=1 PORT.TRAIN=1 wait=5 PORT.TRAIN?1 wait={long} PORT.TRAIN?0 PORT.wagon?4"], ["Nothing there", "wait=1 PORT.TRAIN=1 wait={long} wait=5 PORT.TRAIN?1 NOTHING?1"]]},
	"BP-146": {"name": "Unloading to a full store", "tier": 14, "family": "railway", "sort": "net", "with": ["freight_port", "rail_station", "plc_link"], "purpose": "Empties a train into the store and holds it while the store has no room, so no half-full train goes back.",
		"use": ["The other end of BP-145"], "limits": "Is the train wanted elsewhere, give MOST_WAIT a value: then it leaves with the rest and says so.",
		"params": {"wait": [120, 10, 3000, "Seconds it waits for room at most"]},
		"text": """
			unit OFFICE plc 1
			node PORT 10
			bit EMPTY
			bit GO
			EMPTY = PORT.TRAIN & PORT.N_CARGO == 0
			PATIENCE on {wait}s if valid(PORT) & PORT.TRAIN & PORT.N_FREE == 0
			GO = valid(PORT) & PORT.TRAIN & (EMPTY | PATIENCE)
			PORT.N_MODE = 1
			PORT.HOLD = !GO
			PORT.GO = GO
			keep num BROUGHT_BACK
			BROUGHT_BACK = BROUGHT_BACK + 1 if rise(PATIENCE)
			show PORT.N_CARGO "Still in the train"
			show PORT.N_FREE "Room in the store"
			alarm WAITS if PORT.TRAIN & PORT.N_FREE == 0 "The train waits for room"
			alarm UNFINISHED if BROUGHT_BACK > 0 "A train left with something in it"
			unit STORE store 60
			unit PORT port 10 STORE
			""",
		"tests": [["Empty, then off", "PORT.wagon=iron_ore*30 wait=2 PORT.TRAIN=1 wait=8 PORT.TRAIN?0 STORE?iron_ore*30 PORT.wagon?0"], ["No room", "PORT.wagon=iron_ore*90 wait=2 PORT.TRAIN=1 wait=9 STORE?iron_ore*60 PORT.TRAIN?1 WAITS?1 STORE=0 wait=6 PORT.TRAIN?0 STORE?iron_ore*30"], ["It cannot wait for ever", "PORT.wagon=iron_ore*90 wait=2 PORT.TRAIN=1 wait={wait} wait=9 PORT.TRAIN?0 PORT.wagon?iron_ore*30 UNFINISHED?1"]]},
	"BP-147": {"name": "One site asks another", "tier": 14, "family": "network", "sort": "net", "with": ["plc_cpu", "plc_memory", "data_hub", "electric_locomotive"], "purpose": "A building site asks for material, the store sends it, the site counts what came. Asked, sent and come are three numbers, and none is made up.",
		"use": ["Two works with a railway between them"], "limits": "The numbers travel by cable, the material by train: a request alone brings nothing. What was sent and never came is shown as missing.",
		"params": {"lot": [30, 5, 100, "Pieces it asks for at once"], "least": [20, 1, 200, "Asks when fewer are left"]}, "rule": [["lot>=least", "One lot has to be enough, or it asks again and again"]],
		"text": """
			unit SITE plc 1
			node STORE 2
			set HERE 0..500 = 100 "Pieces here"
			keep num ASKED
			keep num CAME
			num WAS
			bit KNOWN
			num ON_WAY
			num MISSING
			CAME = CAME + max(HERE - WAS, 0) if KNOWN
			WAS = HERE
			KNOWN set if !KNOWN
			ON_WAY = ASKED - CAME
			ASKED = ASKED + {lot} if HERE + ON_WAY < {least}
			STORE.N_ASKED = ASKED
			STORE.N_CAME = CAME
			MISSING = STORE.N_SENT - CAME if valid(STORE)
			show ASKED "Asked for"
			show CAME "Came"
			show MISSING "On the way"
			LONG on 300s if MISSING > 0
			alarm LOST if LONG "Something was sent and does not come"
			alarm ALONE if !valid(STORE) "The store does not answer"
			unit STORE plc 2
			num N_ASKED
			num N_CAME
			keep num N_SENT
			set STOCK 0..1000 = 200 "Pieces in the store"
			key LOADED "A lot was loaded"
			num OPEN
			OPEN = max(N_ASKED - N_SENT, 0)
			N_SENT = N_SENT + min(OPEN, STOCK) if rise(LOADED)
			show OPEN "To be sent"
			alarm EMPTY if OPEN > STOCK "There is not enough in the store"
			""",
		"tests": [["Asked once", "wait=1 HERE=0 wait=3 ASKED?{lot} STORE.OPEN?{lot} wait=5 ASKED?{lot}"], ["Sent and come", "wait=1 HERE=0 wait=2 STORE.LOADED^ wait=2 MISSING?{lot} HERE={lot} wait=2 CAME?{lot} MISSING?0"], ["Not enough", "wait=1 STORE.STOCK=2 HERE=0 wait=2 STORE.EMPTY?1 STORE.LOADED^ wait=2 MISSING?2"], ["Cut off", "wait=1 STORE.net=0 HERE=0 wait=4 ALONE?1 ASKED?{lot} STORE.OPEN?0 STORE.net=1 wait=2 STORE.OPEN?{lot}"]]},
	"BP-148": {"name": "Current for two sites", "tier": 14, "family": "energy", "sort": "net", "with": ["plc_cpu", "bus_node", "contactor", "battery_rack"], "purpose": "One line feeds two sites. When there is too little, the less important one lets go of its load by itself, and comes back slowly.",
		"use": ["Two works on one power house"], "limits": "Each site opens its own contactor. A site that hears nothing keeps only what must run.",
		"params": {"low": [440, 300, 480, "Reading of the line that is too low"], "high": [470, 460, 600, "Reading that is enough again"], "slow": [5, 2, 60, "Seconds before a load comes back"]},
		"text": """
			unit GRID plc 1
			node LINE 7
			node MINE 2
			node TOWN 3
			num N_LEVEL
			bit BAD
			bit FINE
			BAD = valid(LINE) & LINE.OK1 & LINE.N_IN1 < {low}
			FINE = valid(LINE) & LINE.OK1 & LINE.N_IN1 > {high}
			DOWN on 1s if BAD & !DOWN
			UP on {slow}s if FINE & !UP
			N_LEVEL = min(N_LEVEL + 1, 2) if DOWN
			N_LEVEL = max(N_LEVEL - 1, 0) if UP
			N_LEVEL = 2 if !valid(LINE)
			MINE.N_CUT = N_LEVEL
			TOWN.N_CUT = N_LEVEL
			show N_LEVEL "Loads that are off"
			alarm SHORT if N_LEVEL > 0 "There is not enough current"
			unit LINE bus 7
			unit MINE plc 2
			node GRID 1
			num N_CUT
			out LOAD 1.1
			out MUST 1.2
			MUST = SECOND | !SECOND
			LOAD = valid(GRID) & N_CUT < 1
			lamp LOAD "The drills may run"
			unit TOWN plc 3
			node GRID 1
			num N_CUT
			out LOAD 1.1
			out MUST 1.2
			MUST = SECOND | !SECOND
			LOAD = valid(GRID) & N_CUT < 2
			lamp LOAD "The lights are on"
			""",
		"tests": [["Enough", "LINE.IN1={high/10+1}% wait={slow} wait={slow} wait={slow} wait=3 MINE.LOAD?1 TOWN.LOAD?1"], ["Too little", "LINE.IN1={high/10+1}% wait={slow} wait={slow} wait={slow} wait=3 LINE.IN1=20% wait=1.5 MINE.LOAD?0 TOWN.LOAD?1 wait=3 TOWN.LOAD?0 MINE.MUST?1"], ["Cut off", "LINE.IN1={high/10+1}% wait={slow} wait={slow} wait={slow} wait=3 TOWN.net=0 wait=4 TOWN.LOAD?0 TOWN.MUST?1 MINE.LOAD?1"]]},
	"BP-149": {"name": "One order, two halls", "tier": 14, "family": "production", "sort": "net", "with": ["plc_cpu", "plc_memory", "control_station", "machine_interface"], "purpose": "Splits an order between two halls by what each can do, and gives to the other what one cannot finish.",
		"use": ["Two presses in two halls"], "limits": "Made is counted where it is made. If both halls stand, the order waits and says so.",
		"text": """
			unit OFFICE plc 1
			node ONE 2
			node TWO 3
			set AMOUNT 1..500 = 20 "Pieces"
			key ORDER "Make them"
			keep num WANTED
			keep num MADE_1
			keep num MADE_2
			num OPEN
			bit HERE_1
			bit HERE_2
			WANTED = WANTED + AMOUNT if rise(ORDER)
			MADE_1 = ONE.N_MADE if valid(ONE)
			MADE_2 = TWO.N_MADE if valid(TWO)
			OPEN = max(WANTED - MADE_1 - MADE_2, 0)
			HERE_1 = valid(ONE) & ONE.READY
			HERE_2 = valid(TWO) & TWO.READY
			num TO_1
			num TO_2
			TO_1 = 0
			TO_2 = 0
			TO_1 = OPEN if HERE_1 & !HERE_2
			TO_2 = OPEN if HERE_2 & !HERE_1
			TO_1 = (OPEN + 1) / 2 if HERE_1 & HERE_2
			TO_2 = OPEN / 2 if HERE_1 & HERE_2
			ONE.N_TARGET = MADE_1 + TO_1
			TWO.N_TARGET = MADE_2 + TO_2
			show OPEN "Still to make"
			show MADE_1 "Made in the first hall"
			show MADE_2 "Made in the second hall"
			alarm NOBODY if OPEN > 0 & !HERE_1 & !HERE_2 "Neither hall can make it"
			unit ONE plc 2
			switch READY "Ready"
			num N_TARGET
			keep num N_MADE
			TICK on 1s if READY & N_MADE < N_TARGET & !TICK
			N_MADE = N_MADE + 1 if TICK
			unit TWO plc 3
			switch READY "Ready"
			num N_TARGET
			keep num N_MADE
			TICK on 1s if READY & N_MADE < N_TARGET & !TICK
			N_MADE = N_MADE + 1 if TICK
			""",
		"tests": [["Both", "ONE.READY=1 TWO.READY=1 wait=1 ORDER^ wait=18 OPEN?0 ONE.N_MADE?>8 TWO.N_MADE?>8"], ["One stops", "ONE.READY=1 TWO.READY=1 wait=1 ORDER^ wait=5 TWO.READY=0 wait=30 OPEN?0 ONE.N_MADE?>12"], ["One is cut off and comes back", "ONE.READY=1 TWO.READY=1 wait=1 ORDER^ wait=5 TWO.net=0 wait=8 TWO.net=1 wait=20 OPEN?0"], ["Nobody", "wait=1 ORDER^ wait=2 NOBODY?1 OPEN?20"]]},
	"BP-150": {"name": "Two works that are one", "tier": 14, "family": "production", "sort": "net", "with": ["control_station", "freight_port", "stacker_crane", "storage_rack", "bus_node", "plc_cpu", "data_hub"], "purpose": "A mine sends ore by train, a crane puts it away, a press takes it from the racks, and one room sees all of it. Cut the cable and each side goes on by itself as far as it safely can.",
		"use": ["The largest plan of this shelf: read BP-134, BP-146 and BP-114 first"], "limits": "The press may run on what lies at its door even when the room is dead. No program moves anything that is not there.",
		"text": """
			unit ROOM plc 1
			node YARD 2
			num ONLINE
			num STOCK
			STOCK = YARD.N_STOCK if valid(YARD)
			ONLINE = 0
			ONLINE = 1 if valid(YARD)
			set LEAST 0..80 = 40 "Ore that should lie at the press"
			YARD.N_LEAST = LEAST
			page "Two works"
			show STOCK "Ore in the racks"
			show YARD.N_AT_PRESS "Ore at the press"
			alarm YARD_GONE if !valid(YARD) "The yard does not answer"
			alarm SHORT if ONLINE == 1 & STOCK == 0 "No ore in the racks"
			unit YARD plc 2
			node CRANE 8
			node PORT 10
			item ORE iron_ore
			num N_LEAST = 20
			num N_STOCK
			num N_AT_PRESS
			num STEP
			num WAS
			num LOOK
			num FROM
			num TO
			num TELL
			keep num JOB
			num AT_GATE
			bit OVER
			PORT.N_MODE = 1
			PORT.HOLD = valid(PORT) & PORT.N_CARGO > 0
			PORT.GO = valid(PORT) & PORT.TRAIN & PORT.N_CARGO == 0
			WAITED on 700ms if STEP == WAS & !WAITED
			WAS = STEP
			CRANE.N_OF = ORE
			CRANE.N_LOOK = LOOK
			LOOK = 1 if WAS == 0
			LOOK = 2 if WAS == 1
			AT_GATE = CRANE.N_COUNT if WAS == 0 & WAITED & valid(CRANE)
			N_AT_PRESS = CRANE.N_COUNT if WAS == 1 & WAITED & valid(CRANE)
			N_STOCK = CRANE.N_HAS if valid(CRANE)
			STEP = 1 if WAS == 0 & WAITED & valid(CRANE)
			STEP = 2 if WAS == 1 & WAITED & valid(CRANE)
			FROM = 0 if WAS == 1
			TO = 0 if WAS == 1
			FROM = 1 if WAS == 2 & AT_GATE > 0
			TO = CRANE.N_FREE if WAS == 2 & AT_GATE > 0
			TO = CRANE.N_WHERE if WAS == 2 & AT_GATE > 0 & CRANE.N_WHERE > 0
			TO = 2 if WAS == 2 & N_AT_PRESS < N_LEAST & (AT_GATE > 0 | CRANE.N_WHERE > 0)
			FROM = CRANE.N_WHERE if WAS == 2 & N_AT_PRESS < N_LEAST & AT_GATE == 0
			STEP = 3 if WAS == 2 & WAITED & FROM > 0 & TO > 0
			STEP = 0 if WAS == 2 & WAITED & (FROM == 0 | TO == 0)
			CRANE.N_FROM = FROM
			CRANE.N_TO = TO
			CRANE.N_MANY = 20
			CRANE.N_JOB = TELL
			JOB = CRANE.N_DONE + 1 if WAS == 3 & WAITED & valid(CRANE)
			TELL = JOB if WAS == 3 & WAITED & valid(CRANE)
			STEP = 4 if WAS == 3 & WAITED & valid(CRANE)
			OVER = WAS == 4 & valid(CRANE) & CRANE.N_DONE == JOB
			STEP = 0 if OVER
			alarm CRANE_GONE if !valid(CRANE) "The crane does not answer"
			alarm TRAIN_WAITS if PORT.TRAIN & PORT.N_FREE == 0 "A train waits for room"
			unit GATE store 40
			unit PRESS store 80
			unit PORT port 10 GATE
			unit CRANE crane 8 8 1=GATE 2=PRESS
			""",
		"tests": [["From the train to the press", "PORT.wagon=iron_ore*60 wait=2 PORT.TRAIN=1 wait=110 PORT.TRAIN?0 PORT.wagon?0 GATE?0 PRESS?>30"], ["The room is dead, the works goes on", "PORT.wagon=iron_ore*40 wait=3 ROOM.net=0 PORT.TRAIN=1 wait=90 GATE?0 PRESS?>19"], ["The crane is silent, nothing is lost", "PORT.wagon=iron_ore*20 wait=2 PORT.TRAIN=1 wait=5 CRANE.net=0 wait=15 YARD.CRANE_GONE?1 CRANE.net=1 wait=40 PRESS?iron_ore*20"], ["Room sees it", "CRANE.5=iron_ore*50 PRESS=iron_ore*80 wait=12 STOCK?50 YARD.net=0 wait=4 YARD_GONE?1 STOCK?50"]]},
}
