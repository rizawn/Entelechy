class_name PlansSites5
extends RefCounted
## The book of `plans_sites.gd` goes on here.

const ALL: Dictionary = {
	"BP-241": {"name": "Robotic machine tending cell", "tier": 19, "family": "robots", "sort": "site", "with": ["sixaxis_robot", "heavy_gripper", "electric_press", "machine_interface"], "purpose": "An arm loads a press, waits outside while it works, and lays what it made into a box.",
		"use": ["Mounting rails through the night"], "limits": "The arm holds the press while it reaches in and stays out while it runs. When the box is full it waits with the pieces in its hand and the press gets no more. The arm begins by itself when it gets current for the first time. After a loss of current at work it stands and keeps its piece until somebody clicks it.",
		"params": {"batch": [2, 1, 10, "Sheets at a time"]},
		"text": """
			fill heavy_foundation 5 3 6 4
			put crate SHEETS 4 0
			put hopper - 4 1 south
			put crate RAW 4 2
			put sixaxis_robot ARM 3 3 east
			fit ARM heavy_gripper
			put electric_press PRESS 5 3 east recipe=mounting_rail
			put machine_interface GATE 7 3 east
			put crate OUT 4 4
			program ARM BP-108:ARM batch={batch}
			cable insulated_cable ARM "+ and -" GATE "+ and -"
			cable control_wire GATE "RUN" ARM "IN1"
			cable control_wire GATE "INPUT" ARM "IN2"
			cable control_wire ARM "OUT1" GATE "STOP"
			cable control_wire ARM "+" GATE "ENABLE"
			put busbar BUS 8 5
			cable reinforced_cable BUS "L1-L2" ARM "supply L N"
			cable three_core_cable BUS PRESS
			trial
			site POWER BP-224 0 7
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Loads, works, empties", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 SHEETS=steel_sheet*4 wait=250 OUT?mounting_rail*16 SHEETS?0 RAW?0 PRESS?0"],
			["The current goes with the arm in the press", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 SHEETS=steel_sheet*2 wait=12 POWER:BREAKER.on=0 wait=10 save POWER:BREAKER.on=1 wait=3 ARM.RESET=1 wait=200 OUT?mounting_rail*8 PRESS?0"]]},
	"BP-250": {"name": "Genesis integrated industrial campus", "tier": 19, "family": "production", "sort": "site", "with": ["turbo_alternator", "steel_furnace", "electric_locomotive", "guided_vehicle", "stacker_crane", "plc_cpu", "control_station", "machine_stand"], "purpose": "One works out of all the others: ore comes by rail, turns into plate, frames and stock, and vehicles, cranes and controllers carry it from one hall to the next.",
		"use": ["The last great work of a world", "Parts of it, one after the other, as you can pay for them"], "limits": "Build it in this order: power station, railway, steel works, workshop, warehouse, then the vehicle between them. It wants level ground, as there is where a world begins; water comes by pipe or by hand. Coal, coke, limestone, bolts and girders still have to be brought. A locomotive with its wagon is put on the rails by hand and set to run by itself. Twelve kilowatts carry it when not every machine works at once.",
		"params": {"least": [20, 5, 200, "Pieces of ore that are worth a train"]},
		"text": """
			site FIRST BP-211 14 1
			site RAIL BP-244 0 8 least={least}
			site STEEL BP-220 14 18
			fill heavy_foundation 31 18 35 19
			put industrial_engine ENGINE 31 19 west set=3
			put industrial_boiler BOILER 34 19 west
			site POWER BP-224 1 28 units=3
			site SHOP BP-247 18 28
			site STORE BP-242 38 28
			site ARMS BP-240 28 38
			site MACHINES BP-249 38 39
			put busbar MIDDLE 26 24
			put busbar EAST 36 36
			cable feeder_cable POWER:BUS SHOP:BUS
			cable feeder_cable SHOP:BUS MIDDLE
			cable feeder_cable MIDDLE RAIL:BUS
			cable feeder_cable SHOP:BUS EAST
			cable feeder_cable EAST STORE:BUS
			cable feeder_cable EAST MACHINES:BUS
			put lighting_transformer LIGHT2 38 37
			cable reinforced_cable EAST "L2-L3" LIGHT2 "400 V"
			cable reinforced_cable LIGHT2 "230 V" ARMS:MAINS line
			put lighting_transformer LIGHT3 35 29
			cable reinforced_cable EAST "L3-L1" LIGHT3 "400 V"
			put wall_terminal CORNER 36 30
			cable reinforced_cable EAST "L1-L2" CORNER
			put agv_stop FROM_RAIL 33 15 stop=1
			put crate YARD 14 21
			put agv_stop TO_STEEL 14 22 stop=2
			put electric_inserter OVER 16 21 west drop=0
			put lighting_transformer LIGHT4 22 25
			cable reinforced_cable MIDDLE "L3-L1" LIGHT4 "400 V"
			cable insulated_cable LIGHT4 "230 V" OVER
			put agv_stop FROM_STEEL 32 21 stop=3
			put agv_stop TO_SHOP 17 31 stop=4
			put agv_stop FROM_SHOP 27 31 stop=5
			put agv_stop TO_STORE 39 28 stop=6
			fit TO_STORE guided_vehicle
			fill agv_lane 37 15 37 31
			fill agv_lane 34 15 36 15
			fill agv_lane 33 21 36 21
			fill agv_lane 14 26 36 26
			fill agv_lane 14 23 14 25
			fill agv_lane 17 27 17 30
			fill agv_lane 28 31 36 31
			put agv_lane - 38 28
			put agv_charger CHARGER 39 27
			cable reinforced_cable CORNER CHARGER
			put agv_control FLEET 38 26 node=9
			cable insulated_cable LIGHT3 "230 V" FLEET "supply L N"
			put plc_supply SUPPLY 39 24 north
			put plc_cpu CARRIER 40 24 north node=1
			fit CARRIER plc_memory
			put hmi_panel PANEL 41 24 north
			cable insulated_cable FLEET "supply L N" SUPPLY "supply L N"
			cable data_cable CARRIER FLEET
			program CARRIER
			node AGV 9
			item PLATE steel_plate
			switch ON "The vehicle works"
			keep num LEG = 1
			keep num S
			keep num GO
			keep num DO
			keep num NO
			keep num CMD
			keep num CARRIED
			num N_LOADS
			num ACT
			num TAKE
			bit CHARGES
			bit R
			WAITED on 700ms if !WAITED
			R = valid(AGV) & AGV.N_DONE1 == NO & CMD == NO & WAITED
			CHARGES set if valid(AGV) & AGV.N_BATT1 < 300
			CHARGES reset if valid(AGV) & AGV.N_BATT1 >= 800
			ACT = 0
			ACT = 1 if R & S == 0 & ON & !CHARGES
			ACT = 4 if R & S == 0 & CHARGES & AGV.N_AT1 != 6
			ACT = 2 if R & S >= 1 & AGV.N_LOAD1 > 0
			ACT = 3 if R & S >= 1 & AGV.N_LOAD1 == 0
			CARRIED = CARRIED + 1 if ACT == 3 & S == 2
			GO = LEG * 2 - 1 if ACT == 1
			GO = LEG * 2 if ACT == 2
			GO = 6 if ACT == 4
			DO = ACT mod 4 if ACT == 1 | ACT == 2 | ACT == 4
			TAKE = 0
			TAKE = PLATE if LEG == 2
			N_LOADS = CARRIED
			LEG = LEG mod 3 + 1 if ACT == 3
			NO = AGV.N_DONE1 + 1 if ACT == 1 | ACT == 2 | ACT == 4
			S = ACT mod 3 if ACT >= 1 & ACT <= 3
			SOON on 600ms if CMD != NO
			CMD = NO if SOON
			AGV.N_GO1 = GO
			AGV.N_DO1 = DO
			AGV.N_TAKE1 = TAKE
			AGV.N_MANY1 = 40
			AGV.N_CMD1 = CMD
			lamp CHARGES "It charges, work waits"
			show LEG "Way: 1 ore, 2 plate, 3 frames"
			show CARRIED "Loads brought"
			show AGV.N_BATT1 "Battery"
			alarm FLAT if AGV.N_FAULT1 == 3 "Its battery is empty"
			done
			put control_station OFFICE 44 23 west node=2
			cable data_cable OFFICE CARRIER
			cable insulated_cable FLEET "supply L N" OFFICE "supply L N"
			program OFFICE
			node CAR 1
			node AGV 9
			num LOADS
			LOADS = CAR.N_LOADS if valid(CAR)
			show LOADS "Loads carried from hall to hall"
			show AGV.N_BATT1 "Battery of the vehicle, thousandths"
			alarm SILENT if !valid(CAR) "The vehicle has lost its controller"
			alarm STUCK if valid(AGV) & AGV.N_FAULT1 > 0 "The vehicle stands and cannot go on"
			done
			""",
		"tests": [["Every hall works: ore, plate and frames go around, an arm makes boards, the mill and the bench a stand", "POWER:TANK1.water=190 POWER:COAL1=coal*60 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*60 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*60 POWER:BOILER3.water=120 wait=250 FIRST:WOOD=wood*14 FIRST:ORE=copper_ore*4 RAIL:TRACK.train=electric_locomotive+ore_wagon RAIL:ORE=iron_ore*40 STEEL:PLATES=steel_plate*2 SHOP:PARTS=i_beam*12+steel_bolt*12 SHOP:CPU.ON=1 CARRIER.ON=1 ARMS:BLANKS=copper_clad_board*2 ARMS:CHIPS=isolator_chip*8 ARMS:GATES=ic_schmitt*4 ARMS:PASTE=solder_paste*3 MACHINES:STOCK=steel_stock*8 MACHINES:PARTS1=frame_rail*8+electrical_enclosure*1+coined_contact*8+steel_bolt*16 wait=600 STORE:CLERK.STORED?>3 STEEL:PLATES?steel_plate*0 STEEL:ORE?>iron_ore*10 OFFICE.LOADS?>2 FIRST:METAL?>refined_copper*1 ARMS:OUT?input_board*2 ARMS:CHIPS?0 MACHINES:DONE?machine_stand*1 MACHINES:STOCK?0"],
			["The current goes while everything is under way", "POWER:TANK1.water=190 POWER:COAL1=coal*60 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*60 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*60 POWER:BOILER3.water=120 wait=250 FIRST:WOOD=wood*14 FIRST:ORE=copper_ore*4 RAIL:TRACK.train=electric_locomotive+ore_wagon RAIL:ORE=iron_ore*40 STEEL:PLATES=steel_plate*2 SHOP:PARTS=i_beam*12+steel_bolt*12 SHOP:CPU.ON=1 CARRIER.ON=1 wait=150 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=530 STORE:CLERK.STORED?>3 STEEL:PLATES?steel_plate*0 STEEL:ORE?>iron_ore*10"]]},
}
