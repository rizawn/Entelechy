class_name PlansSites4
extends RefCounted
## The book of `plans_sites.gd` goes on here.

const ALL: Dictionary = {
	"BP-242": {"name": "Automated warehouse module", "tier": 19, "family": "warehouse", "sort": "site", "with": ["stacker_crane", "crane_rail", "storage_rack", "plc_cpu", "plc_memory"], "purpose": "What falls in at the entrance is put away by itself, what is ordered comes to the exit, and nothing is promised twice.",
		"use": ["Between the works that make plates and those that use them"], "limits": "Two kinds can be ordered here, the racks take any. An order is taken only when all of it is there; one at a time. Orders go before putting away. The racks hold thirty shelves of a hundred.",
		"text": """
			fill concrete_foundation 1 3 7 3
			put stacker_crane CRANE 1 3 east node=8
			fill crane_rail 2 3 7 3 east
			put crate ENTRANCE 2 2
			put crate EXIT 2 4
			put storage_rack RACK1 3 2
			fill storage_rack 4 2 7 2
			put storage_rack RACK2 3 4
			fill storage_rack 4 4 7 4
			put crate INCOMING 2 0
			put hopper - 2 1 south
			put hopper - 2 5 south
			put crate OUTGOING 2 6
			put plc_supply SUPPLY 4 6 north
			put plc_cpu CLERK 5 6 north node=1
			fit CLERK plc_memory
			put hmi_panel PANEL 6 6 north
			program CLERK
			node CRANE 8
			item IRON iron_plate
			item COPPER copper_plate
			set KIND 1..2 = 1 "1 iron plates, 2 copper plates"
			set AMOUNT 1..200 = 20 "How many"
			key ORDER "Order them"
			keep num OPEN
			keep num WHAT
			keep num JOB
			keep num STORED
			keep num SENT
			keep num STEP
			keep num WAS
			keep num MODE
			keep num ITEM
			num PLACE
			keep num FROM
			keep num TO
			keep num MANY
			keep num TELL
			bit NEW
			bit SHORT
			bit OVER
			bit KNOWN
			NEW set if rise(ORDER) & OPEN == 0
			WHAT = IRON if rise(ORDER) & OPEN == 0 & KIND == 1
			WHAT = COPPER if rise(ORDER) & OPEN == 0 & KIND == 2
			SHORT reset if rise(ORDER)
			WAITED on 1500ms if STEP == WAS & !WAITED
			WAS = STEP
			num LOOK
			num OF_KIND
			LOOK = 1
			LOOK = CRANE.N_WHERE if WAS == 1
			OF_KIND = WHAT
			OF_KIND = ITEM if WAS == 1
			CRANE.N_LOOK = LOOK
			CRANE.N_OF = OF_KIND
			ASKED on 1500ms if NEW & WAS == 0
			KNOWN = ASKED & valid(CRANE)
			OPEN = AMOUNT if KNOWN & CRANE.N_HAS >= AMOUNT
			SHORT set if KNOWN & CRANE.N_HAS < AMOUNT
			NEW reset if KNOWN
			STEP = 2 if WAS == 0 & WAITED & valid(CRANE) & !NEW & OPEN > 0 & CRANE.N_WHERE > 0
			MODE = 2 if WAS == 0 & STEP == 2
			FROM = CRANE.N_WHERE if WAS == 0 & STEP == 2
			TO = 4 if WAS == 0 & STEP == 2
			MANY = min(OPEN, 40) if WAS == 0 & STEP == 2
			STEP = 1 if WAS == 0 & WAITED & valid(CRANE) & !NEW & OPEN == 0 & CRANE.N_COUNT > 0
			ITEM = CRANE.N_ITEM if WAS == 0 & STEP == 1
			PLACE = CRANE.N_FREE
			PLACE = CRANE.N_WHERE if CRANE.N_WHERE > 0 & CRANE.N_ROOM > 0
			MODE = 1 if WAS == 1
			FROM = 1 if WAS == 1
			TO = PLACE if WAS == 1
			MANY = 40 if WAS == 1
			STEP = 2 if WAS == 1 & WAITED & valid(CRANE) & PLACE > 0
			STEP = 0 if WAS == 1 & WAITED & PLACE == 0
			JOB = CRANE.N_DONE + 1 if WAS == 2 & WAITED & valid(CRANE)
			TELL = JOB if WAS == 2 & WAITED & valid(CRANE)
			STEP = 3 if WAS == 2 & WAITED & valid(CRANE)
			OVER = WAS == 3 & valid(CRANE) & CRANE.N_DONE == JOB
			OPEN = max(OPEN - CRANE.N_MOVED, 0) if OVER & MODE == 2
			SENT = SENT + CRANE.N_MOVED if OVER & MODE == 2
			STORED = STORED + CRANE.N_MOVED if OVER & MODE == 1
			STEP = 0 if OVER
			CRANE.N_FROM = FROM
			CRANE.N_TO = TO
			CRANE.N_MANY = MANY
			CRANE.N_JOB = TELL
			show OPEN "Still to fetch"
			show STORED "Put away"
			show SENT "Sent out"
			alarm TOO_FEW if SHORT "There are not so many in the racks"
			STANDS on 10s if WAS == 1 & PLACE == 0
			alarm FULL if STANDS "The racks have no place for it"
			alarm BLIND if !valid(CRANE) "The crane does not answer"
			done
			cable data_cable CLERK CRANE
			put busbar BUS 9 4
			put lighting_transformer SMALL 9 6
			cable reinforced_cable BUS "L1-L2" CRANE "supply L N"
			cable reinforced_cable BUS "L2-L3" SMALL "400 V"
			cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
			trial
			site POWER BP-224 0 8
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Put away, ordered, sent", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 INCOMING=iron_plate*50+copper_plate*30 wait=150 INCOMING?0 ENTRANCE?0 CLERK.STORED?80 CLERK.AMOUNT=45 CLERK.ORDER^ wait=120 OUTGOING?iron_plate*45 CLERK.OPEN?0 CLERK.KIND=2 CLERK.AMOUNT=10 CLERK.ORDER^ wait=60 OUTGOING?copper_plate*10 OUTGOING?iron_plate*45"],
			["More than there is: nothing is sent", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 RACK1=iron_plate*20 CLERK.AMOUNT=40 CLERK.ORDER^ wait=30 CLERK.SHORT?1 OUTGOING?0 RACK1?iron_plate*20 CLERK.AMOUNT=20 CLERK.ORDER^ wait=60 OUTGOING?iron_plate*20 CLERK.SHORT?0"],
			["The current goes while it carries", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 RACK2=iron_plate*60 CLERK.AMOUNT=60 CLERK.ORDER^ wait=9 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=150 OUTGOING?iron_plate*60 RACK2?0 EXIT?0"]]},
	"BP-243": {"name": "AGV distribution depot", "tier": 19, "family": "vehicles", "sort": "site", "with": ["agv_control", "agv_lane", "agv_stop", "agv_charger", "guided_vehicle", "plc_cpu", "plc_memory"], "purpose": "Two vehicles fetch what two workshops call for out of one depot. Each call gets one vehicle, and a vehicle that rests is charged.",
		"use": ["Workshops across a yard", "Where no belt may lie"], "limits": "Each vehicle keeps to its own lane, so none waits for the other; the lane goes round the stop at the first workshop, for no vehicle drives over a stop that is not its own. It brings what lies in the depot, the first kind by its name; what a workshop has no room for comes home again. Six calls can wait.",
		"params": {"lot": [12, 1, 40, "Pieces for one call"], "least": [200, 100, 400, "Battery that is enough for a trip, thousandths"]},
		"text": """
			put agv_stop HOME1 0 2 stop=1
			fit HOME1 guided_vehicle
			fill agv_lane 1 2 5 2
			put agv_stop A1 6 2 stop=3
			fill agv_lane 5 1 7 1
			fill agv_lane 7 2 9 2
			put agv_stop B1 10 2 stop=5
			put agv_stop HOME2 0 4 stop=2
			fit HOME2 guided_vehicle
			fill agv_lane 1 4 5 4
			put agv_stop A2 6 4 stop=4
			fill agv_lane 5 5 7 5
			fill agv_lane 7 4 9 4
			put agv_stop B2 10 4 stop=6
			put crate DEPOT 0 3
			put crate SHOP_A 6 3
			put crate SHOP_B 10 3
			put agv_charger CHARGER1 0 1
			put agv_charger CHARGER2 0 5
			put agv_control FLEET 3 3 node=9
			put plc_supply SUPPLY 5 6 north
			put plc_cpu OFFICE 6 6 north node=1
			fit OFFICE plc_memory
			put hmi_panel PANEL 7 6 north
			program OFFICE
			node AGV 9
			key CALL_A "Bring some to A"
			key CALL_B "Bring some to B"
			keep list CALLS 6
			keep num S1
			keep num S2
			keep num V1
			keep num V2
			keep num SERVED
			num ACT1
			num ACT2
			keep num NO1
			keep num NO2
			keep num CMD1
			keep num CMD2
			keep num G1
			keep num G2
			keep num D1
			keep num D2
			bit R1
			bit R2
			bit NOTHING
			WAITED on 700ms if !WAITED
			CALLS add 1 if rise(CALL_A)
			CALLS add 2 if rise(CALL_B)
			R1 = valid(AGV) & AGV.N_DONE1 == NO1 & CMD1 == NO1 & WAITED
			R2 = valid(AGV) & AGV.N_DONE2 == NO2 & CMD2 == NO2 & WAITED
			ACT1 = 0
			ACT1 = 1 if R1 & S1 == 0 & CALLS[1] > 0 & AGV.N_BATT1 >= {least}
			V1 = CALLS[1] if ACT1 == 1
			CALLS drop if ACT1 == 1
			ACT1 = 2 if R1 & S1 == 1 & AGV.N_LOAD1 > 0
			ACT1 = 4 if R1 & S1 == 1 & AGV.N_LOAD1 == 0
			ACT1 = 3 if R1 & S1 == 2
			ACT1 = 4 if R1 & S1 == 3
			NOTHING set if ACT1 == 4 & S1 == 1
			S1 = ACT1 mod 4 if ACT1 > 0
			G1 = 1 if ACT1 == 1 | ACT1 == 3
			G1 = V1 * 2 + 1 if ACT1 == 2
			D1 = ACT1 mod 3 if ACT1 >= 1 & ACT1 <= 3
			NO1 = AGV.N_DONE1 + 1 if ACT1 >= 1 & ACT1 <= 3
			SERVED = SERVED + 1 if ACT1 == 3
			ACT2 = 0
			ACT2 = 1 if R2 & S2 == 0 & CALLS[1] > 0 & AGV.N_BATT2 >= {least}
			V2 = CALLS[1] if ACT2 == 1
			CALLS drop if ACT2 == 1
			ACT2 = 2 if R2 & S2 == 1 & AGV.N_LOAD2 > 0
			ACT2 = 4 if R2 & S2 == 1 & AGV.N_LOAD2 == 0
			ACT2 = 3 if R2 & S2 == 2
			ACT2 = 4 if R2 & S2 == 3
			NOTHING set if ACT2 == 4 & S2 == 1
			S2 = ACT2 mod 4 if ACT2 > 0
			G2 = 2 if ACT2 == 1 | ACT2 == 3
			G2 = V2 * 2 + 2 if ACT2 == 2
			D2 = ACT2 mod 3 if ACT2 >= 1 & ACT2 <= 3
			NO2 = AGV.N_DONE2 + 1 if ACT2 >= 1 & ACT2 <= 3
			SERVED = SERVED + 1 if ACT2 == 3
			NOTHING reset if rise(CALL_A) | rise(CALL_B)
			SOON1 on 600ms if CMD1 != NO1
			SOON2 on 600ms if CMD2 != NO2
			CMD1 = NO1 if SOON1
			CMD2 = NO2 if SOON2
			AGV.N_GO1 = G1
			AGV.N_GO2 = G2
			AGV.N_DO1 = D1
			AGV.N_DO2 = D2
			AGV.N_MANY1 = {lot}
			AGV.N_MANY2 = {lot}
			AGV.N_CMD1 = CMD1
			AGV.N_CMD2 = CMD2
			show SERVED "Calls answered"
			show AGV.N_BATT1 "Battery of the first"
			show AGV.N_BATT2 "Battery of the second"
			alarm EMPTY_DEPOT if NOTHING "Nothing lies in the depot"
			alarm FLAT if AGV.N_FAULT1 == 3 | AGV.N_FAULT2 == 3 "A battery is empty"
			done
			cable data_cable OFFICE FLEET
			put busbar BUS 3 6
			put lighting_transformer SMALL 3 8
			cable reinforced_cable BUS "L1-L2" CHARGER1
			cable reinforced_cable BUS "L2-L3" CHARGER2
			cable reinforced_cable BUS "L3-L1" SMALL "400 V"
			cable insulated_cable SMALL "230 V" FLEET "supply L N"
			cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
			trial
			site POWER BP-224 0 10 units=2
			put busbar BETWEEN 9 9
			cable feeder_cable POWER:BUS BETWEEN
			cable feeder_cable BETWEEN BUS
			""",
		"tests": [["Two calls, two vehicles", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=230 DEPOT=iron_plate*{lot*3} OFFICE.CALL_A^ OFFICE.CALL_B^ wait=60 SHOP_A?iron_plate*{lot} SHOP_B?iron_plate*{lot} DEPOT?iron_plate*{lot} OFFICE.SERVED?2 OFFICE.CALL_B^ wait=60 SHOP_B?iron_plate*{lot*2} DEPOT?0 OFFICE.S1?0"],
			["An empty depot", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=230 OFFICE.CALL_A^ wait=30 OFFICE.NOTHING?1 SHOP_A?0 DEPOT=iron_plate*{lot} OFFICE.CALL_A^ wait=60 SHOP_A?iron_plate*{lot} OFFICE.NOTHING?0"],
			["The current goes on the way", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=230 DEPOT=iron_plate*{lot} OFFICE.CALL_B^ wait=9 POWER:BREAKER.on=0 wait=10 save POWER:BREAKER.on=1 wait=90 SHOP_B?iron_plate*{lot} DEPOT?0"]]},
	"BP-244": {"name": "Rail freight terminal", "tier": 19, "family": "railway", "sort": "site", "with": ["rail_station", "freight_port", "electric_locomotive", "ore_wagon", "traction_substation", "catenary_mast", "plc_cpu"], "purpose": "Forty metres of electric railway with a platform at each end: the train leaves when it is worth it and goes back when it is empty.",
		"use": ["Ore from the mine to the furnaces", "The first kilometre of a longer line"], "limits": "Put a locomotive and a wagon on the rails and set the train to run by itself: they are no part of the plan. For a longer line lay rails and masts between the platforms; the wire has to follow.",
		"params": {"least": [50, 5, 200, "Pieces that are worth a trip"], "long": [60, 10, 900, "Seconds it waits at most"]},
		"text": """
			put rail_buffer - 0 4 west
			fill rail 1 4 8 4
			put rail TRACK 9 4
			fill rail 10 4 39 4
			put rail_buffer - 40 4 east
			put crate ORE 8 7
			put hopper - 8 6 north
			put rail_station LOADING 8 5 north
			put freight_port PORT1 9 5 node=10
			put rail_station UNLOADING 32 5 north set=1
			put freight_port PORT2 33 5 node=10
			put hopper - 32 6 south
			put crate STORE 32 7
			put plc_supply SUPPLY1 11 7 north
			put plc_cpu SENDER 12 7 north node=1
			put hmi_panel - 13 7 north
			program SENDER BP-145:OFFICE least={least} long={long}
			put plc_supply SUPPLY2 26 7 north
			put plc_cpu RECEIVER 27 7 north node=1
			put hmi_panel - 28 7 north
			program RECEIVER BP-146:OFFICE
			cable data_cable SENDER PORT1
			cable sensor_cable SUPPLY1 PORT1
			cable data_cable RECEIVER PORT2
			cable sensor_cable SUPPLY2 PORT2
			fill heavy_foundation 18 1 19 1
			put traction_substation SUB 18 1
			put rail_feeder FEEDER 20 3 south
			put catenary_mast M1 3 3 south
			put catenary_mast M2 9 3 south
			put catenary_mast M3 15 3 south
			put catenary_mast M4 21 3 south
			put catenary_mast M5 27 3 south
			put catenary_mast M6 33 3 south
			put catenary_mast M7 39 3 south
			chain contact_wire M1 M2 M3 M4 M5 M6 M7
			cable contact_wire FEEDER M4
			cable railway_cable SUB "600 V out" FEEDER
			put busbar BUS 19 7
			put lighting_transformer SMALL1 14 9
			put lighting_transformer SMALL2 24 9
			cable reinforced_cable BUS "L1-L2" SUB "400 V in"
			cable reinforced_cable BUS "L2-L3" SMALL1 "400 V"
			cable reinforced_cable BUS "L3-L1" SMALL2 "400 V"
			cable insulated_cable SMALL1 "230 V" SUPPLY1 "supply L N"
			cable insulated_cable SMALL2 "230 V" SUPPLY2 "supply L N"
			trial
			site POWER BP-224 0 11 units=2
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["The ore gets to the other end", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 ORE=ore*120 wait=250 TRACK.train=electric_locomotive+ore_wagon wait=400 STORE?ore*120 ORE?0 LOADING?0 SENDER.SENT?>0"],
			["Not worth a trip yet", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 ORE=ore*{least-1} wait=250 TRACK.train=electric_locomotive+ore_wagon wait={long/3+2} PORT1.TRAIN?1 STORE?0 ORE=ore*30 wait=300 STORE?>ore*{least-2}"]]},
	"BP-239": {"name": "PLC assembly workshop", "tier": 19, "family": "control", "sort": "site", "with": ["electric_assembler", "machine_interface", "plc_cpu", "plc_counter", "plc_memory", "component_feeder"], "purpose": "Two assemblers in a row make bearings and then shafts, exactly as many as were ordered at the panel.",
		"use": ["Shafts for the next machines", "Any two steps where one feeds the other"], "limits": "Shafts come in twos, so an odd number gives one more. When parts run out the workshop waits and says which bench waits; when they come it goes on where it was, also after a loss of current.",
		"params": {"wait": [15, 5, 120, "Seconds without work until it calls"]},
		"text": """
			fill concrete_foundation 1 2 2 3
			fill concrete_foundation 4 2 5 3
			fill foundation 1 1 7 1
			fill foundation 3 2 3 3
			fill foundation 6 2 7 3
			put component_feeder PARTS 1 1
			put machine_interface GATE1 2 1 north
			put electric_assembler BEARINGS 1 2 east recipe=assemble_bearing
			put hopper - 3 2 east
			put component_feeder RODS 4 1
			put machine_interface GATE2 5 1 north
			put electric_assembler SHAFTS 4 2 east recipe=assemble_shaft
			put hopper - 6 2 east
			put crate GOODS 7 2
			put plc_supply SUPPLY 1 6 north
			put plc_cpu CPU 2 6 north
			fit CPU plc_memory
			put plc_inputs INPUTS 3 6 north
			put plc_counter COUNTER 4 6 north
			put plc_outputs OUTPUTS 5 6 north
			put hmi_panel PANEL 6 6 north
			program CPU
			in RUNS1 1.1
			in RUNS2 1.2
			in MADE 2.1 count
			out LET1 3.1
			out LET2 3.2
			set BATCH 1..200 = 10 "How many shafts"
			key START "Start the order"
			key STOP "Give it up"
			keep num LEFT
			keep num TOTAL
			num SEEN
			num CAME
			bit READY
			CAME = 0
			CAME = max(MADE - SEEN, 0) if READY
			SEEN = MADE
			READY set if !READY
			TOTAL = TOTAL + CAME
			LEFT = max(LEFT - CAME, 0)
			LEFT = BATCH if rise(START) & LEFT == 0
			LEFT = 0 if rise(STOP)
			LET1 = LEFT > 0
			LET2 = LEFT > 0
			LACK1 on {wait}s if LEFT > 0 & !RUNS1 & !RUNS2
			show LEFT "Still to make"
			show TOTAL "Made so far"
			lamp LET2 "It works on an order"
			alarm WAITS if LACK1 "Parts are missing"
			done
			cable sensor_cable GATE1 "+, - and RUN" INPUTS "+, - and 1"
			cable sensor_cable GATE2 "+, - and RUN" INPUTS "+, - and 2"
			cable control_wire GATE2 "DONE" COUNTER "1"
			cable control_wire OUTPUTS "1" GATE1 "ENABLE"
			cable control_wire OUTPUTS "2" GATE2 "ENABLE"
			put busbar BUS 8 5
			put lighting_transformer SMALL 8 7
			cable three_core_cable BUS BEARINGS
			cable three_core_cable BUS SHAFTS
			cable reinforced_cable BUS "L1-L2" SMALL "400 V"
			cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
			trial
			site POWER BP-224 0 8
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["As many as were ordered", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 PARTS=housing_casting*8+bronze_bushing*8+lubricant*8 RODS=steel_rod*8 wait=30 GOODS?0 CPU.BATCH=6 CPU.START^ wait=250 GOODS?steel_shaft*6 CPU.LEFT?0 wait=60 GOODS?steel_shaft*6"],
			["Parts run out and come", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 PARTS=housing_casting*2+bronze_bushing*2+lubricant*2 RODS=steel_rod*1 CPU.BATCH=4 CPU.START^ wait=150 GOODS?steel_shaft*2 CPU.WAITS?1 RODS=steel_rod*1 wait=80 GOODS?steel_shaft*4 CPU.WAITS?0 CPU.LEFT?0"],
			["The current goes in the middle of an order", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 PARTS=housing_casting*3+bronze_bushing*3+lubricant*3 RODS=steel_rod*3 CPU.BATCH=6 CPU.START^ wait=50 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=220 GOODS?steel_shaft*6 CPU.LEFT?0"]]},
	"BP-240": {"name": "Robotic PCB assembly line", "tier": 19, "family": "robots", "sort": "site", "with": ["scara_robot", "assembly_station", "tool_rack", "vacuum_gripper", "assembly_tool", "plc_cpu"], "purpose": "An arm lays every part on its board, changes its tool and solders it. Boards fall in on one side and leave on the other.",
		"use": ["Input boards for controllers", "Other boards after a change of the program and of the bench"], "limits": "It makes input boards. What it lays on the board is gone from the box it came from. When a part is missing it waits with the board half done, calls, and goes on when the part is there; nothing is thrown away. The arm begins by itself when it gets current for the first time. After a loss of current at work it stands and keeps its piece until somebody clicks it.",
		"text": """
			put crate BLANKS 4 0
			put hopper - 4 1 south
			put crate BOARDS 4 2
			put crate PASTE 3 2
			put crate GATES 3 1
			put crate CHIPS 5 3
			put scara_robot ARM 3 3 east
			fit ARM vacuum_gripper
			put crate OUT 4 3
			put assembly_station BENCH 4 4 recipe=robot_assemble_input_board
			put tool_rack RACK 3 5
			fit RACK assembly_tool
			program ARM
			arm scara
			use vacuum_gripper
			place BOARDS any 1 -1
			place CHIPS any 2 0
			place GATES any 0 -2
			place PASTE any 0 -1
			place BENCH assembly_station 1 1
			place RACK tool_rack 0 2
			place OUT any 1 0
			output SHORT 1
			num MADE
			num STAGE
			home
			NEXT:
			if STAGE == 0
			pick BOARDS copper_clad_board
			put BENCH
			set STAGE = 1
			end
			if STAGE == 1
			pick PASTE solder_paste for 5s else LACKS
			off SHORT
			put BENCH
			set STAGE = 2
			end
			if STAGE >= 2 & STAGE < 6
			pick CHIPS isolator_chip for 5s else LACKS
			off SHORT
			put BENCH
			set STAGE = STAGE + 1
			go NEXT
			end
			if STAGE >= 6 & STAGE < 8
			pick GATES ic_schmitt for 5s else LACKS
			off SHORT
			put BENCH
			set STAGE = STAGE + 1
			go NEXT
			end
			if STAGE == 8
			change assembly_tool at RACK
			work BENCH
			set STAGE = 9
			end
			change vacuum_gripper at RACK
			pick BENCH input_board
			put OUT
			set MADE = MADE + 1
			set STAGE = 0
			go NEXT
			LACKS:
			on SHORT
			go NEXT
			RECOVER:
			home
			if HOLDS
			back
			end
			go NEXT
			done
			put plc_supply SUPPLY 6 6 north
			put plc_cpu CPU 7 6 north
			put plc_inputs INPUTS 8 6 north
			put hmi_panel PANEL 9 6 north
			program CPU
			in LACKS 1.1
			num TIMES
			TIMES = TIMES + 1 if rise(LACKS)
			show TIMES "Times a part was missing"
			alarm SHORT if LACKS "A part is missing at the arm"
			done
			cable insulated_cable ARM "OUT1 and -" INPUTS "1 and -"
			put line_breaker MAINS 7 2 on=on
			put wall_terminal BAR 6 4
			cable insulated_cable MAINS load BAR
			cable insulated_cable BAR "1-2" ARM "supply L N"
			cable insulated_cable BAR "1-2" SUPPLY "supply L N"
			trial
			site POWER BP-224 0 8
			put lighting_transformer T230 11 7
			cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
			cable reinforced_cable T230 "230 V" MAINS line
			""",
		"tests": [["Every part once", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 BLANKS=copper_clad_board*2 CHIPS=isolator_chip*8 GATES=ic_schmitt*4 PASTE=solder_paste*3 wait=200 OUT?input_board*2 CHIPS?0 GATES?0 PASTE?solder_paste*1 BLANKS?0 BOARDS?0 CPU.LACKS?0"],
			["A part is missing and comes", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 BLANKS=copper_clad_board*1 CHIPS=isolator_chip*3 GATES=ic_schmitt*2 PASTE=solder_paste*1 wait=60 OUT?0 CPU.LACKS?1 CHIPS=isolator_chip*1 wait=60 OUT?input_board*1 CPU.LACKS?0"],
			["The current goes with a part in the hand", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 BLANKS=copper_clad_board*1 CHIPS=isolator_chip*4 GATES=ic_schmitt*2 PASTE=solder_paste*1 wait=14 MAINS.on=0 wait=10 save MAINS.on=1 wait=3 ARM.RESET=1 wait=100 OUT?input_board*1 CHIPS?0 GATES?0 PASTE?0"]]},
}
