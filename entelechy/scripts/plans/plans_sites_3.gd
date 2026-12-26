class_name PlansSites3
extends RefCounted
## The book of `plans_sites.gd` goes on here.

const ALL: Dictionary = {
	"BP-235": {"name": "Embedded sensor network lab", "tier": 19, "family": "network", "sort": "site", "with": ["plc_cpu", "bus_node", "data_hub", "level_sensor", "temperature_sensor"], "purpose": "Two nodes at the ends of data cables measure a tank and a boiler; the head shows both and says when a reading has gone stale.",
		"use": ["Learning how readings travel", "The first network of a works"], "limits": "The last good reading stays on the screen, and FRESH tells whether it still counts. A node without current is silent, not zero.",
		"text": """
			put plc_supply SUPPLY 0 1 north
			put plc_cpu HEAD 1 1 north
			put hmi_panel PANEL 2 1 north
			program HEAD
			node TANK_NODE 7
			node BOILER_NODE 8
			num LEVEL
			num HEAT
			bit FRESH_L
			bit FRESH_H
			FRESH_L = valid(TANK_NODE) & TANK_NODE.OK1
			FRESH_H = valid(BOILER_NODE) & BOILER_NODE.OK1
			LEVEL = TANK_NODE.N_IN1 if FRESH_L
			HEAT = BOILER_NODE.N_IN1 if FRESH_H
			STALE_L on 3s if !FRESH_L
			STALE_H on 3s if !FRESH_H
			show LEVEL "Tank"
			show HEAT "Boiler"
			lamp FRESH_L "The tank is fresh"
			lamp FRESH_H "The boiler is fresh"
			alarm TANK_SILENT if STALE_L "No reading from the tank"
			alarm BOILER_SILENT if STALE_H "No reading from the boiler"
			done
			put data_hub HUB 4 1
			put water_tank TANK 9 0
			put level_sensor LEVEL 8 0
			put plc_supply SUPPLY1 7 1 north
			put bus_node NODE1 8 1 north node=7
			put boiler BOILER 9 4 east
			put temperature_sensor HEAT 8 4
			put plc_supply SUPPLY2 7 5 north
			put bus_node NODE2 8 5 north node=8
			cable data_cable HEAD HUB
			cable data_cable HUB NODE1
			cable data_cable HUB NODE2
			cable sensor_cable LEVEL NODE1 "+, - and IN1"
			cable sensor_cable HEAT NODE2 "+, - and IN1"
			cable insulated_cable SUPPLY1 "+ and -" NODE1 "+ and -"
			cable insulated_cable SUPPLY2 "+ and -" NODE2 "+ and -"
			put line_breaker MAINS 1 3 on=on
			put wall_terminal BAR 4 3
			put knife_switch CUT 5 2 on=on
			cable insulated_cable MAINS load BAR
			cable insulated_cable BAR SUPPLY "supply L N"
			cable insulated_cable BAR HUB
			cable insulated_cable BAR CUT line
			cable insulated_cable CUT load SUPPLY1 "supply L N"
			cable insulated_cable BAR SUPPLY2 "supply L N"
			trial
			site POWER BP-224 0 7
			put lighting_transformer T230 11 8
			put wall_terminal W230 5 6
			cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
			cable reinforced_cable T230 "230 V" W230
			cable reinforced_cable W230 MAINS line
			""",
		"tests": [["What is measured arrives", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=150 wait=150 HEAD.LEVEL?>700 HEAD.LEVEL?<800 HEAD.FRESH_H?1 TANK.water=20 wait=5 HEAD.LEVEL?<150 HEAD.HEAT?<50 BOILER=coal*5 BOILER.water=15 wait=120 HEAD.HEAT?>90"],
			["Silent is not empty", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=150 wait=150 HEAD.FRESH_L?1 CUT.on=0 wait=10 HEAD.FRESH_L?0 HEAD.LEVEL?>700 HEAD.TANK_SILENT?1 HEAD.FRESH_H?1 CUT.on=1 wait=10 HEAD.FRESH_L?1 HEAD.TANK_SILENT?0"]]},
	"BP-238": {"name": "Industrial cooling utility", "tier": 19, "family": "thermal", "sort": "site", "with": ["condenser", "cooling_tower", "electric_pump", "plc_cpu"], "purpose": "Cools a big engine's steam back into water with a tower, pumps the water home, and stops both when there is nothing to cool.",
		"use": ["Behind every big engine and turbine", "Where water is scarce"], "limits": "One tower takes 24 kilowatts besides the 6 of the condenser. The boiler here is the heat load: put your own engine in its place.",
		"text": """
			fill heavy_foundation 0 1 8 5
			fill foundation 0 6 8 8
			put crate COAL 0 4
			put hopper - 1 4 east
			put industrial_boiler BOILER 3 4 east
			put steam_main_junction STEAM 4 4
			put industrial_engine ENGINE 7 4 east set=3
			put condenser CONDENSER 5 3
			put cooling_tower TOWER 5 2
			put electric_pump RETURN 4 3 west
			put fluid_junction - 3 3
			put water_tank TANK 3 2
			put fill_funnel FUNNEL 3 1
			put level_sensor WATER 6 3
			put pressure_sensor PRESSURE 4 5
			put plc_supply SUPPLY 1 8 north
			put plc_cpu CPU 2 8 north
			put plc_analog_in READINGS 3 8 north
			put plc_relays RELAYS 4 8 north
			put hmi_panel PANEL 5 8 north
			program CPU
			in WATER 1.1 analog
			in STEAM 1.2 analog
			out COOLER 2.1
			out RETURN 2.2
			bit HOT
			HOT set if STEAM > 20% | !valid(STEAM)
			HOT reset if valid(STEAM) & STEAM < 10%
			COOLER = HOT
			RETURN set if WATER > 20%
			RETURN reset if WATER < 5% | !valid(WATER)
			STUCK on 60s if WATER > 90%
			show WATER "Water won back"
			show STEAM "Steam"
			lamp COOLER "Tower"
			lamp RETURN "Return pump"
			alarm FULL if STUCK "The water does not flow back"
			done
			cable sensor_cable WATER READINGS "+, - and 1"
			cable sensor_cable PRESSURE READINGS "+, - and 2"
			put line_breaker MAINS 7 7 on=on
			put wall_terminal BAR 7 6
			cable insulated_cable MAINS load BAR
			cable insulated_cable BAR "1-2" SUPPLY "supply L N"
			cable control_wire BAR "1" RELAYS "K1"
			cable control_wire RELAYS "K1'" TOWER "L"
			cable control_wire TOWER "N" BAR "2"
			cable control_wire BAR "1" RELAYS "K2"
			cable control_wire RELAYS "K2'" RETURN "L"
			cable control_wire RETURN "N" BAR "2"
			trial
			fill heavy_foundation 9 4 17 4
			put industrial_flywheel - 8 4 east
			fill load 9 4 16 4 east
			site POWER BP-224 0 9
			put lighting_transformer T230 10 8
			cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
			cable reinforced_cable T230 "230 V" MAINS line
			""",
		"tests": [["Cools and brings the water home", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=100 COAL=coal*20 BOILER.water=120 wait=800 TOWER.watts?>450 ENGINE.rpm?>140 BOOK.condensed?>0.006 CONDENSER.water?<9 TANK.water?>95 BOILER.water?>100"],
			["Nothing to cool, no current used", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=100 BOILER.water=120 wait=150 TOWER.watts?0 COAL=coal*3 wait=200 TOWER.watts?>450 ENGINE.on=0 BOILER.steam=0 BOILER.heat=0 COAL?0 wait=3 TOWER.watts?0 CPU.COOLER?0"],
			["Saved while it cools", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=100 COAL=coal*20 BOILER.water=120 wait=400 save wait=400 TOWER.watts?>450 ENGINE.rpm?>140 TANK.water?>95 BOILER.water?>100"]]},
	"BP-245": {"name": "SCADA utility control room", "tier": 19, "family": "monitoring", "sort": "site", "with": ["control_station", "wall_display", "plc_cpu", "electric_pump", "level_sensor"], "purpose": "From the desk you wish for a level; the controller at the tank checks the wish, does it with a real pump, and answers.",
		"use": ["Water, heat or speed of a hall far away", "The first desk of a control room"], "limits": "ANSWER 1 is on its way, 2 taken, 3 outside its limits, 4 run from beside it. A tank that does not answer goes on by its last order.",
		"params": {"least": [100, 0, 400, "Least it takes, thousandths"], "most": [800, 500, 900, "Most it takes, thousandths"]},
		"text": """
			ground river
			put water_intake - 9 0
			put electric_pump PUMP 9 1 south
			put water_tank TANK 9 2
			put level_sensor LEVEL 8 2
			put plc_supply SUPPLY 5 4 north
			put plc_cpu LOCAL 6 4 north node=2
			put plc_analog_in READINGS 7 4 north
			put plc_relays RELAYS 8 4 north
			program LOCAL
			in WATER 1.1 analog
			out PUMP 2.1
			switch BESIDE "Run from here"
			num N_ASKED
			num N_NO
			num N_SEEN
			num N_SAID
			num N_LEVEL
			keep num N_TARGET = 300
			bit NEW
			NEW = N_NO != N_SEEN
			N_SAID = 2 if NEW
			N_SAID = 3 if NEW & (N_ASKED < {least} | N_ASKED > {most})
			N_SAID = 4 if NEW & BESIDE
			N_TARGET = N_ASKED if NEW & N_SAID == 2
			N_SEEN = N_NO if NEW
			N_LEVEL = WATER if valid(WATER)
			PUMP = valid(WATER) & WATER < N_TARGET
			show N_TARGET "Target"
			show N_LEVEL "Tank"
			done
			put control_station ROOM 1 4 node=1
			program ROOM BP-129:ROOM
			put wall_display WALL 3 2
			cable data_cable ROOM LOCAL
			cable data_cable WALL ROOM
			cable sensor_cable LEVEL READINGS "+, - and 1"
			put line_breaker MAINS 1 1 on=on
			put wall_terminal BAR 4 1
			put knife_switch CUT 5 1 on=on
			cable insulated_cable MAINS load BAR
			cable insulated_cable BAR "1-2" ROOM "supply L N"
			cable insulated_cable BAR "1-2" WALL "supply L N"
			cable insulated_cable BAR "1-2" CUT line
			cable insulated_cable CUT load SUPPLY "supply L N"
			cable control_wire BAR "1" RELAYS "K1"
			cable control_wire RELAYS "K1'" PUMP "L"
			cable control_wire PUMP "N" BAR "2"
			trial
			site POWER BP-224 0 7
			put lighting_transformer T230 10 6
			put wall_terminal W230 5 6
			cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
			cable reinforced_cable T230 "230 V" W230
			cable reinforced_cable W230 MAINS line
			""",
		"tests": [["A wish is done by a real pump", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ROOM.WISH={most-200} ROOM.SEND^ wait=3 ROOM.ANSWER?2 wait=200 LOCAL.N_LEVEL?>{most-220} LOCAL.N_LEVEL?<{most-160} TANK.water?>{most/5-50}"], ["Outside the limits, or run from beside it", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ROOM.WISH={most+50} ROOM.SEND^ wait=3 ROOM.ANSWER?3 LOCAL.N_TARGET?300 LOCAL.BESIDE=1 ROOM.WISH=600 ROOM.SEND^ wait=3 ROOM.ANSWER?4 LOCAL.N_TARGET?300"],
			["The tank does not answer", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 CUT.on=0 wait=5 ROOM.WISH=500 ROOM.SEND^ wait=5 ROOM.ANSWER?1 CUT.on=1 wait=10 ROOM.ANSWER?2 LOCAL.N_TARGET?500"]]},
	"BP-246": {"name": "Hydraulic manufacturing workshop", "tier": 19, "family": "hydraulics", "sort": "site", "with": ["hydraulic_press", "hydraulic_unit", "oil_valve", "relief_manifold", "plc_cpu", "machine_interface"], "purpose": "One pump and two presses: the first makes panels out of sheets, the second presses four of them into two enclosures.",
		"use": ["Enclosures for every control cabinet", "Any two press jobs one after the other"], "limits": "One press at a time, or the pump would serve neither. A press goes down only when something lies ready and never harder than the relief lets it. When it does not get through the piece within its time it goes up, says so and waits for ACK.",
		"params": {"late": [25, 15, 90, "Longest stroke, seconds"]},
		"text": """
			put crate SHEETS 0 2
			put hopper - 1 2 east
			put hydraulic_press PRESS1 2 2 east recipe=pressed_panel
			put machine_interface GATE1 2 1 north
			put hopper - 3 2 east
			put hydraulic_press PRESS2 4 2 east recipe=press_electrical_enclosure
			put machine_interface GATE2 4 1 north
			put component_feeder TERMINALS 4 4
			put hopper - 5 2 east
			put crate ENCLOSURES 6 2
			put hydraulic_unit UNIT 0 5
			fit UNIT hydraulic_oil hydraulic_oil hydraulic_oil hydraulic_oil hydraulic_oil hydraulic_oil
			put relief_manifold RELIEF 1 5
			put oil_junction PRESSURE 2 5
			put oil_junction RETURN 3 5
			put oil_valve VALVE1 5 5
			put oil_valve VALVE2 6 5
			put pressure_transmitter BAR 1 6
			cable hydraulic_hose UNIT "P" RELIEF "P"
			cable hydraulic_hose RELIEF "P" PRESSURE "1"
			cable hydraulic_hose UNIT "TANK" RELIEF "T"
			cable hydraulic_hose RELIEF "T" RETURN "1"
			cable hydraulic_hose PRESSURE "2" BAR "P"
			cable hydraulic_hose PRESSURE "3" VALVE1 "P"
			cable hydraulic_hose PRESSURE "4" VALVE2 "P"
			cable hydraulic_hose RETURN "3" VALVE1 "T"
			cable hydraulic_hose RETURN "4" VALVE2 "T"
			cable hydraulic_hose VALVE1 "A" PRESS1 "A"
			cable hydraulic_hose VALVE1 "B" PRESS1 "B"
			cable hydraulic_hose VALVE2 "A" PRESS2 "A"
			cable hydraulic_hose VALVE2 "B" PRESS2 "B"
			put plc_supply SUPPLY 1 8 north
			put plc_cpu CPU 2 8 north
			put plc_inputs INPUTS 3 8 north
			put plc_analog_in READINGS 4 8 north
			put plc_outputs OUTPUTS 5 8 north
			put hmi_panel PANEL 6 8 north
			program CPU
			in HOME1 1.1
			in END1 1.2
			in PART1 1.3
			in HOME2 1.4
			in END2 1.5
			in PART2 1.6
			in BAR 2.1 analog
			out DOWN1 3.1
			out UP1 3.2
			out DOWN2 3.3
			out UP2 3.4
			out PUMP 3.5
			out LET 3.6
			switch ON "On"
			bit GO1
			bit GO2
			bit LEFT1
			bit LEFT2
			bit WEAK
			num MADE
			GO2 set if ON & HOME1 & HOME2 & !GO1 & (PART2 | LEFT2) & !WEAK
			GO1 set if ON & HOME1 & HOME2 & !GO2 & (PART1 | LEFT1) & !WEAK
			READY1 on 1s if GO1
			READY2 on 1s if GO2
			DOWN1 = GO1 & READY1
			DOWN2 = GO2 & READY2
			LATE1 on {late}s if DOWN1
			LATE2 on {late}s if DOWN2
			LEFT1 set if DOWN1
			LEFT1 reset if END1
			LEFT2 set if DOWN2
			LEFT2 reset if END2
			GO1 reset if END1 | LATE1 | !ON
			GO2 reset if END2 | LATE2 | !ON
			UP1 = !GO1 & !HOME1
			UP2 = !GO2 & !HOME2
			WEAK set if LATE1 | LATE2
			WEAK reset if ACK
			PUMP = GO1 | GO2 | UP1 | UP2
			LET = ON
			MADE = MADE + 1 if rise(END2)
			alarm TOO_WEAK if WEAK "A press does not get through its piece"
			show MADE "Strokes of the second press"
			show BAR "Pressure"
			done
			cable sensor_cable PRESS1 "+, - and HOME" INPUTS "+, - and 1"
			cable control_wire PRESS1 "END" INPUTS "2"
			cable sensor_cable GATE1 "+, - and INPUT" INPUTS "+, - and 3"
			cable sensor_cable PRESS2 "+, - and HOME" INPUTS "+, - and 4"
			cable control_wire PRESS2 "END" INPUTS "5"
			cable sensor_cable GATE2 "+, - and INPUT" INPUTS "+, - and 6"
			cable sensor_cable BAR READINGS "+, - and 1"
			cable sensor_cable VALVE1 "+, - and A" OUTPUTS "+, - and 1"
			cable control_wire VALVE1 "B" OUTPUTS "2"
			cable sensor_cable VALVE2 "+, - and A" OUTPUTS "+, - and 3"
			cable control_wire VALVE2 "B" OUTPUTS "4"
			cable sensor_cable UNIT "sensor at ON" OUTPUTS "+, - and 5"
			cable control_wire OUTPUTS "6" GATE1 "ENABLE"
			cable control_wire GATE1 "ENABLE" GATE2 "ENABLE"
			put busbar BUS 8 5
			put lighting_transformer SMALL 8 7
			cable reinforced_cable BUS "L1-L2" UNIT "supply L N"
			cable reinforced_cable BUS "L2-L3" SMALL "400 V"
			cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
			trial
			site POWER BP-224 0 10 units=2
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Sheets become enclosures", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 CPU.ON=1 SHEETS=steel_sheet*8 TERMINALS=terminal_block*2 wait=450 ENCLOSURES?electrical_enclosure*4 SHEETS?0 TERMINALS?0 CPU.WEAK?0"],
			["Too weak: nothing is made, then it goes on", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 RELIEF.set=2 wait=200 CPU.ON=1 SHEETS=steel_sheet*4 TERMINALS=terminal_block*1 wait=100 CPU.WEAK?1 ENCLOSURES?0 RELIEF.set=0 CPU.ACK^ wait=200 ENCLOSURES?electrical_enclosure*2 CPU.WEAK?0"],
			["Saved in the stroke", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 CPU.ON=1 SHEETS=steel_sheet*4 TERMINALS=terminal_block*1 wait=6 save wait=150 ENCLOSURES?electrical_enclosure*2 SHEETS?0"]]},
	"BP-247": {"name": "Pneumatic assembly workshop", "tier": 19, "family": "pneumatics", "sort": "site", "with": ["air_compressor", "air_tank", "air_clamp", "air_pusher", "air_valve", "electric_drill_press", "electric_assembler", "plc_cpu"], "purpose": "Air holds a plate while it is drilled and shoves the pieces on to the bench where frames are put together.",
		"use": ["Frames for machines", "Light work that has to be held"], "limits": "The drill turns only while the clamp is tight. The compressor runs when the tank wants it, not all day; without air everything stands and nothing is spoiled.",
		"params": {"low": [50, 40, 60, "Compressor starts below, percent of 10 bar"]},
		"text": """
			fill concrete_foundation 5 3 6 4
			fill foundation 0 2 4 4
			fill foundation 5 2 6 2
			fill foundation 7 2 8 4
			put crate PLATES 0 3
			put hopper - 1 3 east
			put electric_drill_press DRILL 2 3 east recipe=drill_plate
			put air_clamp CLAMP 2 2 south
			put machine_interface GATE1 2 4 south
			put hopper BETWEEN 3 3 east
			put machine_interface GATE2 3 2 north
			put air_pusher PUSHER 4 3 east
			put electric_assembler BENCH 5 3 east recipe=assemble_frame
			put component_feeder PARTS 5 2
			put hopper - 7 3 east
			put crate FRAMES 8 3
			put air_compressor COMPRESSOR 0 6
			put air_tank TANK 1 6
			put air_service_unit SERVICE 2 6
			put air_junction LINE 3 6
			put air_valve HOLD 4 6
			put air_valve SHOVE 5 6
			put pressure_transmitter BAR 1 7
			cable air_hose COMPRESSOR "P" TANK "P"
			cable air_hose TANK "P" BAR "P"
			cable air_hose TANK "P" SERVICE "IN"
			cable air_hose SERVICE "OUT" LINE "1"
			cable air_hose LINE "2" HOLD "P"
			cable air_hose LINE "3" SHOVE "P"
			cable air_hose HOLD "A" CLAMP "A"
			cable air_hose HOLD "B" CLAMP "B"
			cable air_hose SHOVE "A" PUSHER "A"
			cable air_hose SHOVE "B" PUSHER "B"
			put plc_supply SUPPLY 1 9 north
			put plc_cpu CPU 2 9 north
			put plc_inputs INPUTS 3 9 north
			put plc_analog_in READINGS 4 9 north
			put plc_outputs OUTPUTS 5 9 north
			put hmi_panel PANEL 6 9 north
			program CPU
			in TIGHT 1.1
			in THERE 1.2
			in RUNS 1.3
			in HOME 1.4
			in END 1.5
			in WAITS 1.6
			in BAR 2.1 analog
			out PUMP 3.1
			out HOLD 3.2
			out DRILL 3.3
			out SHOVE 3.4
			switch ON "On"
			num STROKES
			PUMP set if ON & BAR < {low}%
			PUMP reset if BAR > 75% | !ON
			REST on 2s if !THERE & !RUNS
			HOLD = ON & !REST
			DRILL = ON & TIGHT
			num EMPTY_ONES
			EMPTY_ONES = EMPTY_ONES + 1 if rise(END)
			EMPTY_ONES = 0 if WAITS | RUNS
			STUCK on 8s if SHOVE
			SHOVE set if ON & EMPTY_ONES < 8 & HOME & BAR > 35%
			SHOVE reset if END | STUCK | !ON
			STROKES = STROKES + 1 if rise(END)
			LATE on 60s if HOLD & !TIGHT
			alarm NO_GRIP if LATE "The clamp does not get tight: is there air?"
			show STROKES "Pieces shoved"
			show BAR "Air"
			done
			cable sensor_cable CLAMP "+, - and TIGHT" INPUTS "+, - and 1"
			cable sensor_cable GATE1 "+, - and INPUT" INPUTS "+, - and 2"
			cable control_wire GATE1 "RUN" INPUTS "3"
			cable sensor_cable PUSHER "+, - and HOME" INPUTS "+, - and 4"
			cable control_wire PUSHER "END" INPUTS "5"
			cable sensor_cable GATE2 "+, - and INPUT" INPUTS "+, - and 6"
			cable control_wire GATE1 "+" GATE2 "ENABLE"
			cable sensor_cable BAR READINGS "+, - and 1"
			cable sensor_cable COMPRESSOR "sensor at ON" OUTPUTS "+, - and 1"
			cable sensor_cable HOLD "+, - and A" OUTPUTS "+, - and 2"
			cable control_wire OUTPUTS "3" GATE1 "ENABLE"
			cable sensor_cable SHOVE "+, - and A" OUTPUTS "+, - and 4"
			put busbar BUS 8 6
			put lighting_transformer SMALL 8 8
			cable reinforced_cable BUS "L1-L2" COMPRESSOR "supply L N"
			cable three_core_cable BUS BENCH
			cable reinforced_cable BUS "L2-L3" SMALL "400 V"
			cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
			cable insulated_cable SMALL "230 V" DRILL
			trial
			site POWER BP-224 0 11 units=2
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Drilled, shoved, put together", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 CPU.ON=1 PLATES=steel_plate*2 PARTS=i_beam*8+steel_bolt*8 wait=450 FRAMES?steel_frame*4 PLATES?0 CPU.NO_GRIP?0"],
			["No air, no work", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 PLATES=steel_plate*2 PARTS=i_beam*4+steel_bolt*4 wait=60 FRAMES?0 CPU.ON=1 wait=400 FRAMES?steel_frame*2"]]},
	"BP-248": {"name": "Precision parts factory", "tier": 19, "family": "tools", "sort": "site", "with": ["cnc_lathe", "cnc_mill", "measuring_station", "turning_tool", "gear_cutter", "steel_stock"], "purpose": "A lathe for shafts of your measures and a mill for gears, each with a station behind it that lets only good parts through.",
		"use": ["Shafts and gears for machines of your own"], "limits": "The tools wear with what they cut. When misfit parts turn up in a waste box it is time for a new one; it goes in by hand. The shaft has the measures you set here and is a part of its own.",
		"params": {"d": [30, 8, 100, "Diameter of the shaft, mm"], "length": [100, 20, 500, "Its length, mm"]}, "rule": [["length<d*12+1", "So thin and long it would bend under the tool"]],
		"text": """
			put crate STOCK1 0 0
			put hopper - 1 0 east
			put cnc_lathe LATHE 2 0 east
			fit LATHE turning_tool cutting_fluid
			make LATHE BP-191 d={d} length={length}
			put hopper - 3 0 east
			put measuring_station GAUGE1 4 0 east
			make GAUGE1 BP-191 d={d} length={length}
			put crate SHAFTS 5 0
			put crate WASTE1 4 1
			put crate STOCK2 0 4
			put hopper - 1 4 east
			put cnc_mill MILL 2 4 east recipe=cnc_precision_gear
			fit MILL end_mill twist_drill gear_cutter cutting_fluid
			put hopper - 3 4 east
			put measuring_station GAUGE2 4 4 east filter=precision_gear
			put crate GEARS 5 4
			put crate WASTE2 4 5
			put crate TOOLS 0 2
			put busbar BUS 7 3
			put lighting_transformer SMALL 7 5
			cable reinforced_cable BUS "L1-L2" LATHE "supply L N"
			cable reinforced_cable BUS "L2-L3" MILL "supply L N"
			cable reinforced_cable BUS "L3-L1" SMALL "400 V"
			cable insulated_cable SMALL "230 V" GAUGE1 "supply L N"
			cable insulated_cable SMALL "230 V" GAUGE2 "supply L N"
			trial
			site POWER BP-224 0 7 units=2
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Shafts of your measures, and gears", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 STOCK1=steel_stock*40 STOCK2=steel_stock*3 wait=300 SHAFTS?>@BP-191*0 WASTE1?misfit_part*0 GEARS?>precision_gear*0 WASTE2?0 STOCK1?<steel_stock*40"],
			["The current goes in the cut", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 STOCK2=steel_stock*1 wait=8 POWER:BREAKER.on=0 wait=5 POWER:BREAKER.on=1 wait=5 MILL.RESET=1 STOCK2=steel_stock*1 wait=200 WASTE2?misfit_part*1 GEARS?precision_gear*1"]]},
	"BP-249": {"name": "Custom machine assembly factory", "tier": 19, "family": "machines", "sort": "site", "with": ["machine_bench", "machine_stand", "cnc_mill", "selector_station", "component_feeder"], "purpose": "Two benches: one makes stands, one makes the machine you designed. Beside them stands a finished stand, where the machine is put on and shown to work.",
		"use": ["Building machines of your own in numbers", "Trying one before it goes to its place"], "limits": "The bench is set to the conveyor drive that counts, BP-208. Close another plan of yours and choose it at the bench: the feeders then want other parts. The machine is carried to the stand by hand.",
		"params": {"many": [5, 1, 20, "Things at a time"]},
		"text": """
			put crate STOCK 0 1
			put hopper - 1 1 east
			put cnc_mill MILL 2 1 east recipe=cnc_machine_plate
			fit MILL end_mill twist_drill cutting_fluid
			put hopper - 3 1 east
			put machine_bench STANDS 4 1 east recipe=machine_stand
			put component_feeder PARTS1 4 0
			put hopper - 5 1 east
			put crate DONE 6 1
			put hopper - 7 1 west
			put machine_bench BENCH 8 1 west
			make BENCH BP-208 many={many}
			put component_feeder PARTS2 9 1
			put component_feeder PARTS3 8 2
			put crate GOODS 6 5
			put hopper - 7 5 east
			put machine_stand STAND 8 5 east
			put crate COUNTED 9 5
			put crate WASTE 8 6
			put selector_station GO 8 4 on=off
			cable control_wire STAND "+" GO "11"
			cable control_wire GO "14" STAND "IN1"
			put busbar BUS 5 6
			cable reinforced_cable BUS "L1-L2" MILL "supply L N"
			cable reinforced_cable BUS "L2-L3" STANDS
			cable reinforced_cable BUS "L3-L1" BENCH
			cable reinforced_cable BUS "L2-L3" STAND "supply L N"
			trial
			site POWER BP-224 0 8 units=2
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["A machine is made, put up, and counts", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 PARTS2=frame_rail*4+machine_plate*1+steel_bolt*8+drive_kit*1+precision_gear*4+conveyor*2 PARTS3=plc_cpu*1+plc_supply*1+plc_inputs*1+plc_counter*1+plc_outputs*1+plc_analog_out*1 wait=150 DONE?@BP-208 PARTS2?0 PARTS3?0 DONE->STAND=@BP-208 DONE?0 GOODS=copper_plate*{many*2+2} wait=3 GO.on=1 wait={many*3+40} COUNTED?copper_plate*{many} GO.on=0 wait=2 save GO.on=1 wait={many*3+40} COUNTED?copper_plate*{many*2}"],
			["A stand out of stock and parts", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 STOCK=steel_stock*8 PARTS1=frame_rail*8+electrical_enclosure*1+coined_contact*8+steel_bolt*16 wait=400 DONE?machine_stand*1 STOCK?0 PARTS1?0"],
			["A part is missing: no machine", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 PARTS2=frame_rail*4+machine_plate*1+steel_bolt*8+precision_gear*4+conveyor*2 PARTS3=plc_cpu*1+plc_supply*1+plc_inputs*1+plc_counter*1+plc_outputs*1+plc_analog_out*1 wait=100 DONE?0 PARTS2=drive_kit*1 wait=100 DONE?@BP-208"]]},
}
