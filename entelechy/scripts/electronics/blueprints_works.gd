class_name BlueprintsWorks
extends RefCounted
## BP-063 to BP-070: stores, orders, railway and the lamps that show it all. See BlueprintBook.

const ALL: Dictionary = {
	"BP-063": {"name": "Store control", "tier": 10, "stage": 7, "family": "production", "with": ["level_sensor", "machine_interface"], "purpose": "Fills a store when it runs low and gives out of it only above a reserve.",
		"use": ["A crate of plates between two halls", "Keeps the last steel for the boiler, not for the boards"],
		"limits": "Works from how full a store is; put a level sensor against the crate. When both are asked for at once your setting decides. Without a reading neither goes in nor out.",
		"params": {"low": [4, 1, 8, "Fills below, tenths"], "high": [8, 2, 9, "Full at, tenths"], "least": [2, 1, 7, "Reserve, tenths"], "both": [0, 0, 2, "Wanted at once", ["both go on", "filling waits", "giving waits"]]}, "rule": [["low<high", "Filling has to start below full"]],
		"make": """
			in STOCK@1 DEMAND@2 ENABLE@3
			out FILL@4 RELEASE@5 EMPTY@6 FULL@7 VALID@8
			r:100k DEMAND -
			BP-018(low={low},high={high},mode=0) STOCK ENABLE want VALID . FULL
			BP-018(low={least},high={least+1},mode=1) STOCK ENABLE enough v2 under .
			and under v2 EMPTY
			and DEMAND enough may
			?both=1 not may nm
			?both=1 and want nm FILL
			?both!=1 join FILL want
			?both=2 not want nw
			?both=2 and may nw RELEASE
			?both!=2 join RELEASE may""",
		"tests": [["Between empty and full", "steps", "ENABLE=1 DEMAND=0 STOCK={low*10-5}% wait=0.5 FILL?1 RELEASE?0 STOCK={low+high*5}% wait=0.2 FILL?1 STOCK={high*10+5}% wait=0.2 FILL?0 FULL?1 DEMAND=1 RELEASE?1 STOCK={least*10-5}% wait=0.2 RELEASE?0 EMPTY?1"],
			["?low=4 ?least=2 Both at once", "steps", "ENABLE=1 DEMAND=1 STOCK=95% wait=0.5 RELEASE?1 STOCK=35% wait=0.2 FILL?{both+1%2} RELEASE?{2-both+1/2}"],
			["Sensor cut off", "steps", "ENABLE=1 DEMAND=1 STOCK=95% wait=0.5 RELEASE?1 STOCK=~ wait=0.2 RELEASE?0 FILL?0 VALID?0"]]},
	"BP-064": {"name": "Material request", "tier": 10, "stage": 7, "family": "production", "with": ["machine_interface", "item_reader", "operator_panel"], "purpose": "Orders what is missing and remembers what is on its way, so that nothing is ordered twice.",
		"use": ["Plates from the other hall", "Wagons of coal, one for each request"],
		"limits": "STOCK is a number of lots, from BP-014 or BP-019. Each pulse at REQUEST is one lot; each pulse at ARRIVED takes one off TRANSIT. It asks until STOCK and TRANSIT together make the target, one lot at a time. A lot that is lost on the way is waited for until RESET. A lot has to be counted into STOCK when it arrives, not later.",
		"params": {"target": [8, 1, 15, "Lots wanted"], "pace": [0, 0, 3, "One request every", ["0.5 s", "1 s", "2 s", "4 s"]]},
		"make": """
			@i<4 in STOCK{i}@{i+1}
			in ARRIVED@5 ENABLE@6 RESET@7
			out REQUEST@8
			@i<4 out TRANSIT{i}@{i+9}
			r:100k ARRIVED -
			r:100k ENABLE -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			or RESET fresh clear
			?pace=0 clock#2 c0
			?pace=1 clock#1 c0
			?pace=2 clock#0 c0
			?pace=3 clock#0 cc
			?pace=3 not half nh
			?pace=3 dff nh cc clear half .
			?pace=3 join c0 half
			// asked for, less what came: what is on its way
			BP-014(n=4,make=4) CLOCK=REQUEST ENABLE=+ RESET=clear [i<4 COUNT{i}=q{i}]
			schmitt ARRIVED a0
			schmitt a0 a1
			BP-014(n=4,make=4) CLOCK=a1 ENABLE=some RESET=clear [i<4 COUNT{i}=g{i}]
			BP-032(n=4,make=3) BIN=- [i<4 A{i}=q{i} B{i}=g{i} DIFF{i}=TRANSIT{i}]
			BP-004(n=4,make=3) TRANSIT0 TRANSIT1 TRANSIT2 TRANSIT3 some
			BP-007(n=4,make=4) CARRY_IN=- CARRY_OUT=s4 [i<4 A{i}=STOCK{i} B{i}=TRANSIT{i} SUM{i}=s{i}]
			dip#{target} [i<4 {i+1}=+ {i+1}'=t{i}]
			@i<4 r:10k t{i} -
			BP-008(n=4,make=4) LESS=less [i<4 A{i}=s{i} B{i}=t{i}]
			not s4 small
			BP-003(n=3,make=3) less small ENABLE want
			// decided while the clock is low, given while it is high
			not c0 nc
			dff want nc clear yes .
			and yes c0 REQUEST""",
		"tests": [["?pace=0 ?target>3 As many as are missing", "steps", "ENABLE=1 STOCK=2 wait={target/2+4} TRANSIT?{target-2} wait=2 TRANSIT?{target-2} ARRIVED^ STOCK=3 wait=1.5 TRANSIT?{target-3} REQUEST?0"],
			["?pace=0 ?target>3 Used up", "steps", "ENABLE=1 STOCK={target} wait=2 TRANSIT?0 STOCK={target-1} wait=2 TRANSIT?1 STOCK={target-2} wait=2 TRANSIT?2 ENABLE=0 STOCK=0 wait=2 TRANSIT?2"],
			["?pace=0 Nothing on its way, nothing arrives", "steps", "ENABLE=0 STOCK=0 wait=0.5 ARRIVED^3 TRANSIT?0"], ["?pace=0 ?target>1 Reset, power cut", "steps", "ENABLE=1 STOCK={target-1} wait=2 TRANSIT?1 RESET=1 TRANSIT?0 ENABLE=0 RESET=0 wait=1 TRANSIT?0"]],
		"rule": [["target>1", "One lot is no store: ask for two at least"]]},
	"BP-065": {"name": "Several lines", "tier": 10, "stage": 7, "family": "production", "with": ["machine_interface", "operator_panel"], "purpose": "Runs as many of three lines as are needed, and takes another one when one of them cannot.",
		"use": ["Three presses, of which one is usually enough", "Two assemblers and one to spare"],
		"limits": "DEMAND is how many lines are to run, 0 to 3. READY of a line is low when it has no material or its output is full. SHORT: fewer can run than are wanted. Line 0 comes first.",
		"make": """
			in DEMAND0@1 DEMAND1@2
			@i<3 in READY{i}@{i+3}
			@i<3 in FAULT{i}@{i+6}
			@i<3 out LINE{i}@{i+9}
			out SHORT@12
			@i<3 r:100k READY{i} -
			@i<3 r:100k FAULT{i} -
			r:100k DEMAND0 -
			r:100k DEMAND1 -
			@i<3 not FAULT{i} f{i}
			@i<3 and READY{i} f{i} a{i}
			or DEMAND0 DEMAND1 one
			and DEMAND0 DEMAND1 three
			join two DEMAND1
			and a0 one LINE0
			// line 1: when fewer than wanted run before it
			not a0 n0
			and n0 one p1
			or p1 two w1
			and a1 w1 LINE1
			and a0 a1 both
			nor a0 a1 none
			and none one q1
			not both nb
			and two nb q2
			BP-004(n=3,make=3) q1 q2 three w2
			and a2 w2 LINE2
			BP-006(make=3) LINE0 LINE1 x cy
			BP-006(make=3) x LINE2 s0 cz
			or cy cz s1
			BP-008(n=2,make=3) s0 s1 DEMAND0 DEMAND1 . . SHORT""",
		"tests": [["Every case", "table", "LINE0 = READY0 & !FAULT0 & (DEMAND > 0); LINE1 = READY1 & !FAULT1 & (DEMAND > (READY0 & !FAULT0)); LINE2 = READY2 & !FAULT2 & (DEMAND > (READY0 & !FAULT0) + (READY1 & !FAULT1)); SHORT = DEMAND > (READY0 & !FAULT0) + (READY1 & !FAULT1) + (READY2 & !FAULT2)"]]},
	"BP-066": {"name": "Queue of orders", "tier": 10, "stage": 7, "family": "production", "with": ["operator_panel", "machine_interface"], "purpose": "Up to eight orders wait in a row; whoever is free takes the first.",
		"use": ["Orders from a panel to an assembler", "Pieces that need the same machine in the order they came"],
		"limits": "JOB is the kind of an order, 0 to 7. PUT and TAKE count when they rise: held down they count once. A ninth order is refused while FULL is high, and TAKE does nothing to an empty row, so a doubled answer takes nothing away. CLEAR throws all away. The row lives in chips: without current it is gone.",
		"make": """
			@i<3 in JOB{i}@{i+1}
			in PUT@4 TAKE@5 CLEAR@6
			@i<3 out NEXT{i}@{i+7}
			out VALID@10 FULL@11
			r:100k PUT -
			r:100k TAKE -
			r:100k CLEAR -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			or CLEAR fresh zero
			clock#8 c
			dff PUT c zero x .
			dff x c zero y ny
			dff y c zero z nz
			dff TAKE c zero u .
			dff u c zero v nv
			// first the place is chosen, then it is written, then the row is longer
			not FULL room
			BP-003(n=3,make=3) x nz room look
			BP-003(n=3,make=3) y nz room put
			not c nc
			and put nc we
			BP-003(n=3,make=3) u nv VALID take
			BP-014(n=4,make=4) CLOCK=c ENABLE=put RESET=zero [i<4 COUNT{i}=w{i}]
			BP-014(n=4,make=4) CLOCK=c ENABLE=take RESET=zero [i<4 COUNT{i}=r{i}]
			@i<4 xor w{i} r{i} d{i}
			BP-004(n=3,make=3) d0 d1 d2 e
			not e same
			and same d3 FULL
			or e d3 VALID
			BP-009(n=3,make=3) SELECT=look [i<3 A{i}=r{i} B{i}=w{i} Y{i}=a{i}]
			ic_memory A3=- WE=we OE=+ D3=- [i<3 A{i}=a{i} D{i}=JOB{i} Q{i}=o{i}]
			@i<3 latch o{i} hold k{i}
			not look hold
			@i<3 and k{i} VALID NEXT{i}""",
		"tests": [["First come, first served", "steps", "wait=0.3 VALID?0 JOB=5 PUT^ wait=0.1 VALID?1 NEXT?5 JOB=2 PUT^ JOB=7 PUT^ wait=0.1 NEXT?5 TAKE^ wait=0.1 NEXT?2 TAKE^ wait=0.1 NEXT?7 TAKE^ wait=0.1 VALID?0 NEXT?0"],
			["Full, and once more", "steps", "wait=0.3 [i<8 JOB={7-i} PUT^ wait=0.03] FULL?1 NEXT?7 JOB=0 PUT^ wait=0.1 FULL?1 [i<8 NEXT?{7-i} TAKE^ wait=0.1] VALID?0 FULL?0"],
			["Answers too many", "steps", "wait=0.3 TAKE^3 wait=0.1 VALID?0 JOB=3 PUT^ wait=0.1 NEXT?3 TAKE=1 wait=0.5 VALID?0 JOB=4 PUT^ wait=0.1 VALID?1 NEXT?4 wait=0.5 VALID?1"],
			["Thrown away, power cut", "steps", "wait=0.3 JOB=3 PUT^ PUT^ wait=0.1 VALID?1 CLEAR^ VALID?0 JOB=6 PUT^ wait=0.1 NEXT?6 off=1 wait=0.3 VALID?0"]]},
	# ---- railway
	"BP-067": {"name": "Occupied track", "tier": 10, "stage": 7, "family": "railway", "with": ["proximity_sensor", "rail"], "purpose": "Watches a section of track with a sensor at each end: from the first car that comes in until the last has left at the other end.",
		"use": ["Before BP-068, which works the signals", "A crossing that rings while a train is near"],
		"limits": "Two proximity sensors, each against a rail. A train may be longer than the section. One that turns back and leaves where it came in keeps it occupied until RESET: better a false stop than a false go. It also counts as occupied when a sensor is cut off, and after a power cut until RESET is pressed.",
		"make": """
			in SENSOR_A@1 SENSOR_B@2 RESET@3
			out OCCUPIED@4 CLEAR@5 VALID@6
			r:22k SENSOR_A -
			r:22k SENSOR_B -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			rp:10k + h
			rp:10k h -
			rp:20k + z
			rp:1k z -
			opamp a h SENSOR_A
			opamp b h SENSOR_B
			opamp av z SENSOR_A
			opamp bv z SENSOR_B
			and av bv VALID
			clock#7 c
			dff a c fresh a1 na1
			dff b c fresh b1 nb1
			dff a1 c fresh a2 .
			dff b1 c fresh b2 .
			// which end it came in by
			and a1 empty fa
			and b1 empty fb
			not fa nfa
			and fb nfa ib
			BP-011(wins=1) fa out FROM_A .
			BP-011(wins=1) ib out FROM_B .
			and b2 nb1 lb
			and a2 na1 la
			BP-003(n=3,make=3) FROM_A lb na1 ta
			BP-003(n=3,make=3) FROM_B la nb1 tb
			nor a1 b1 quiet
			BP-003(n=3,make=3) RESET quiet VALID by
			BP-004(n=3,make=3) ta tb by left
			dff left c fresh out .
			BP-004(n=3,make=3) a1 b1 fresh in
			BP-011(wins=0) in out busy empty
			not VALID blind
			or busy blind OCCUPIED
			not OCCUPIED CLEAR""",
		"tests": [["Through and out", "steps", "SENSOR_A=0% SENSOR_B=0% wait=0.4 OCCUPIED?1 RESET^ wait=0.1 CLEAR?1 SENSOR_A=100% wait=0.1 OCCUPIED?1 SENSOR_A=0% wait=1 OCCUPIED?1 SENSOR_B=100% wait=0.3 OCCUPIED?1 SENSOR_B=0% wait=0.1 CLEAR?1"],
			["The other way, a long train", "steps", "SENSOR_A=0% SENSOR_B=0% wait=0.4 RESET^ wait=0.1 SENSOR_B=100% wait=0.2 SENSOR_A=100% wait=0.2 SENSOR_B=0% wait=0.1 OCCUPIED?1 SENSOR_A=0% wait=0.1 CLEAR?1 SENSOR_A=100% wait=0.1 SENSOR_A=0% wait=0.1 OCCUPIED?1"],
			["Turns back", "steps", "SENSOR_A=0% SENSOR_B=0% wait=0.4 RESET^ wait=0.1 SENSOR_A=100% wait=0.2 SENSOR_A=0% wait=0.2 SENSOR_A=100% wait=0.2 SENSOR_A=0% wait=0.2 OCCUPIED?1 RESET^ wait=0.1 CLEAR?1"],
			["Sensor cut off", "steps", "SENSOR_A=0% SENSOR_B=0% wait=0.4 RESET^ wait=0.1 CLEAR?1 SENSOR_B=~ wait=0.1 OCCUPIED?1 VALID?0 RESET^ OCCUPIED?1 SENSOR_B=0% wait=0.1 VALID?1 CLEAR?1"]]},
	"BP-068": {"name": "Signals of a single track", "tier": 10, "stage": 7, "family": "railway", "with": ["rail_signal", "rail_switch", "position_sensor"], "purpose": "Two trains want over the same piece of track from both ends: only one signal ever shows clear.",
		"use": ["A passing place", "The way in and out of a station"],
		"limits": "A rail signal shows clear only while it has its 24 V: lead them over K1 for side A and K2 for side B. Without current, without a reading or with a switch set the other way both show danger. The signal that is clear falls back as soon as the train is on the track; the next is decided when the track is free again. ROUTE_A and ROUTE_B tell that the switches lie right for that side.",
		"make": """
			in ASK_A@1 ASK_B@2 OCCUPIED@3 VALID@4 ROUTE_A@5 ROUTE_B@6 STOP@7
			out SIGNAL_A@8 SIGNAL_B@9 DANGER@10
			r:100k ASK_A -
			r:100k ASK_B -
			r:100k OCCUPIED +
			r:100k VALID -
			r:100k ROUTE_A -
			r:100k ROUTE_B -
			r:100k STOP +
			r:100k + p
			ce:1u p -
			schmitt p fresh
			clock#8 c
			not VALID nv
			BP-004(n=4,make=3) OCCUPIED nv STOP fresh clear
			// turns: who went last waits when both ask
			not SIGNAL_A na
			not SIGNAL_B nb
			or SIGNAL_A last_a sa
			and sa nb da
			dff da c fresh last_a .
			nand last_a ASK_B way_a
			or way_a SIGNAL_A may_a
			BP-003(n=4,make=3) ASK_A ROUTE_A nb may_a go_a
			not go_a no_a
			BP-003(n=4,make=3) ASK_B ROUTE_B na no_a go_b
			dff go_a c clear SIGNAL_A .
			dff go_b c clear SIGNAL_B .
			nor SIGNAL_A SIGNAL_B DANGER
			BP-020(kind=1) SIGNAL_A
			BP-020(kind=1) SIGNAL_B""",
		"tests": [["One side", "steps", "VALID=1 OCCUPIED=0 STOP=0 ROUTE_A=1 ROUTE_B=1 wait=0.3 DANGER?1 ASK_A=1 SIGNAL_A?1 K1?1 SIGNAL_B?0 OCCUPIED=1 SIGNAL_A?0 K1?0 ASK_A=0 OCCUPIED=0 DANGER?1"],
			["Both sides", "steps", "VALID=1 OCCUPIED=0 STOP=0 ROUTE_A=1 ROUTE_B=1 wait=0.3 ASK_A=1 ASK_B=1 SIGNAL_A?1 SIGNAL_B?0 OCCUPIED=1 wait=0.2 SIGNAL_A?0 SIGNAL_B?0 OCCUPIED=0 SIGNAL_B?1 SIGNAL_A?0 OCCUPIED=1 wait=0.2 OCCUPIED=0 SIGNAL_A?1 SIGNAL_B?0"],
			["Switches the other way", "steps", "VALID=1 OCCUPIED=0 STOP=0 ROUTE_A=0 ROUTE_B=1 wait=0.3 ASK_A=1 DANGER?1 ROUTE_A=1 SIGNAL_A?1 ROUTE_A=0 SIGNAL_A?0"],
			["Always the safe side", "steps", "VALID=1 OCCUPIED=0 STOP=0 ROUTE_A=1 ROUTE_B=1 wait=0.3 ASK_A=1 SIGNAL_A?1 VALID=~ wait=0.1 DANGER?1 VALID=1 SIGNAL_A?1 OCCUPIED=~ wait=0.1 DANGER?1 OCCUPIED=0 SIGNAL_A?1 STOP=~ wait=0.1 DANGER?1 K1?0"]]},
	"BP-069": {"name": "Loading a wagon", "tier": 10, "stage": 7, "family": "railway", "with": ["proximity_sensor", "machine_interface", "electric_inserter", "rail_station"], "purpose": "Lets arms load once the wagon stands still, counts the pieces and gives the train leave when it has them.",
		"use": ["Forty plates for each wagon", "Unloads the same way: the arm looks the other way"],
		"limits": "WAGON is a proximity sensor at the rail; the wagon has to stand there for two seconds. LOAD leads to ENABLE of a machine interface against the arm, its DONE to MOVED. STOCK says that there is something to load. Leaves the wagon early, loading stops at once, PARTIAL is raised, and whatever the arm holds stays in the arm. The count begins anew with the next wagon.",
		"params": {"target": [40, 1, 255, "Pieces for a wagon"]},
		"make": """
			in WAGON@1 STOCK@2 MOVED@3 ENABLE@4
			out LOAD@5 DONE@6 PARTIAL@7 VALID@8
			r:22k WAGON -
			r:100k STOCK +
			r:100k MOVED -
			r:100k ENABLE -
			r:100k + pp
			ce:1u pp -
			schmitt pp fresh
			rp:10k + h
			rp:10k h -
			rp:20k + z
			rp:1k z -
			opamp here h WAGON
			opamp VALID z WAGON
			r:220k here t
			ce:10u t -
			d t here
			schmitt t t1
			schmitt t1 stands
			not stands away
			or away fresh clear
			schmitt MOVED m0
			schmitt m0 m1
			BP-014(n=8,make=4) CLOCK=m1 ENABLE=less RESET=clear [i<8 COUNT{i}=n{i}]
			dip#{target%16} [i<4 {i+1}=+ {i+1}'=g{i}]
			dip#{target/16} [i<4 {i+1}=+ {i+1}'=g{i+4}]
			@i<8 r:10k g{i} -
			BP-008(n=8,make=4) LESS=less [i<8 A{i}=n{i} B{i}=g{i}]
			not less all
			BP-003(n=4,make=3) stands less STOCK ENABLE LOAD
			and stands all DONE
			// what it had when it went: some, but not all
			BP-004(n=4,make=3) n0 n1 n2 n3 l0
			BP-004(n=4,make=3) n4 n5 n6 n7 l1
			or l0 l1 some
			BP-003(n=3,make=3) stands some less open
			clock#8 c
			dff open c fresh was .
			and was away gone
			and here DONE fresh2
			or fresh2 fresh rest
			dff gone c fresh gone1 .
			BP-011(wins=1) gone1 rest PARTIAL .""",
		"tests": [["?target<100 Loads its number", "steps", "WAGON=0% STOCK=1 ENABLE=1 wait=0.5 LOAD?0 WAGON=100% wait=1 LOAD?0 wait=3 LOAD?1 MOVED^{target-1} LOAD?1 DONE?0 MOVED^ LOAD?0 DONE?1 MOVED^ DONE?1 WAGON=0% wait=0.2 DONE?0 PARTIAL?0"],
			["?target>5 ?target<100 It leaves early", "steps", "WAGON=100% STOCK=1 ENABLE=1 wait=4 LOAD?1 MOVED^3 WAGON=0% wait=0.1 LOAD?0 PARTIAL?1 DONE?0 WAGON=100% wait=4 LOAD?1 MOVED^{target} DONE?1 PARTIAL?0"],
			["Nothing to load, sensor cut off", "steps", "WAGON=100% STOCK=0 ENABLE=1 wait=4 LOAD?0 STOCK=1 LOAD?1 WAGON=~ wait=0.1 LOAD?0 VALID?0"]]},
	"BP-070": {"name": "Monitoring hub", "tier": 10, "stage": 7, "family": "monitoring", "with": ["signal_tower", "operator_panel", "level_sensor", "pressure_sensor"], "purpose": "Four readings, four lamps and one horn. What is new blinks until somebody has seen it.",
		"use": ["The board at the door of a power house", "Four tanks at a look"],
		"limits": "A channel is out of order above its limit, or below it, as you set it; one that is cut off is out of order too and lights LOST. A lamp blinks from the moment it happens until ACK, then stays lit until it is over. What was over before ACK blinks on, so nothing goes by unseen. FIRST is the channel that began, until all is quiet. It keeps no list: for that take a monitoring station.",
		"params": {"low": [3, 1, 8, "Lower limit, tenths"], "high": [8, 2, 9, "Upper limit, tenths"], "m0": [0, 0, 1, "Channel 0 warns", ["when low", "when high"]], "m1": [0, 0, 1, "Channel 1 warns", ["when low", "when high"]], "m2": [1, 0, 1, "Channel 2 warns", ["when low", "when high"]], "m3": [1, 0, 1, "Channel 3 warns", ["when low", "when high"]]},
		"rule": [["low<high", "The lower limit has to be below the upper one"]],
		"make": """
			@i<4 in CHANNEL{i}@{i+1}
			in ACK@5
			@i<4 out LAMP{i}@{i+6}
			out HORN@10 LOST@11 FIRST0@12 FIRST1@13
			@i<4 r:22k CHANNEL{i} -
			r:100k ACK -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			rp:300 + a
			rp:300 a hi
			rp:300 lo b
			rp:300 b -
			pot#{low} lo pl hi
			pot#{high} lo ph hi
			rp:20k + z
			rp:1k z -
			?m0=0 opamp x0 CHANNEL0 pl
			?m0=1 opamp x0 ph CHANNEL0
			?m1=0 opamp x1 CHANNEL1 pl
			?m1=1 opamp x1 ph CHANNEL1
			?m2=0 opamp x2 CHANNEL2 pl
			?m2=1 opamp x2 ph CHANNEL2
			?m3=0 opamp x3 CHANNEL3 pl
			?m3=1 opamp x3 ph CHANNEL3
			@i<4 opamp ok{i} z CHANNEL{i}
			@i<4 not ok{i} l{i}
			BP-004(n=4,make=3) l0 l1 l2 l3 LOST
			clock#7 c
			clock#2 blink
			@i<4 or x{i} l{i} y{i}
			@i<4 dff y{i} c fresh b{i} .
			@i<4 dff b{i} c fresh o{i} no{i}
			// new: it was well a moment ago
			@i<4 and b{i} no{i} n{i}
			or ACK fresh seen
			@i<4 BP-011(wins=1) n{i} seen u{i} .
			@i<4 and u{i} blink w{i}
			@i<4 not u{i} v{i}
			@i<4 and b{i} v{i} s{i}
			@i<4 or w{i} s{i} LAMP{i}
			BP-004(n=4,make=3) u0 u1 u2 u3 HORN
			BP-004(n=4,make=3) b0 b1 b2 b3 any
			or any HORN awake
			not awake asleep
			BP-033(first=1) b0 b1 b2 b3 + f0 f1 .
			dff awake c fresh late first
			BP-013(n=2,make=3) DATA_IN0=f0 DATA_IN1=f1 CLOCK=c ENABLE=first RESET=fresh DATA_OUT0=FIRST0 DATA_OUT1=FIRST1""",
		"tests": [["?m0=0 ?m1=0 ?m2=1 ?m3=1 New, seen, over", "steps", "CHANNEL0=95% CHANNEL1=95% CHANNEL2=5% CHANNEL3=5% wait=0.5 ACK^ wait=0.1 HORN?0 LAMP?0 CHANNEL2=95% wait=0.2 HORN?1 LAMP2?50% ACK^ HORN?0 LAMP?4 wait=1 LAMP?4 CHANNEL2=5% wait=0.1 LAMP?0"],
			["?m0=0 ?m1=0 ?m2=1 ?m3=1 Over before anybody looked", "steps", "CHANNEL0=95% CHANNEL1=95% CHANNEL2=5% CHANNEL3=5% wait=0.5 ACK^ CHANNEL1=5% wait=0.2 CHANNEL1=95% wait=0.2 HORN?1 LAMP1?50% ACK^ HORN?0 LAMP?0"],
			["?m0=0 ?m1=0 ?m2=1 ?m3=1 Who was first", "steps", "CHANNEL0=95% CHANNEL1=95% CHANNEL2=5% CHANNEL3=5% wait=0.5 ACK^ wait=0.1 CHANNEL3=95% wait=0.2 CHANNEL0=5% wait=0.2 FIRST?3 ACK^ FIRST?3 CHANNEL3=5% wait=0.1 FIRST?3 CHANNEL0=95% wait=0.2 CHANNEL1=5% wait=0.2 FIRST?1"],
			["Cut off", "steps", "[i<4 CHANNEL{i}={low+high*5}%] wait=0.5 ACK^ wait=0.1 LAMP?0 LOST?0 CHANNEL1=~ wait=0.2 LOST?1 HORN?1 ACK^ LAMP?2"]]},
}
