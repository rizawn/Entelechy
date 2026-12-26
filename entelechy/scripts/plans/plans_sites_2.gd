class_name PlansSites2
extends RefCounted
## The book of `plans_sites.gd` goes on here.

const ALL: Dictionary = {
	"BP-226": {"name": "Battery backup workshop", "tier": 19, "family": "energy", "sort": "site", "with": ["battery_charger", "battery_bank", "industrial_motor", "distribution_panel"], "purpose": "A lathe and its lamps on 48 volts from cells that are filled while the mains live. The mains go, the work goes on.",
		"use": ["Pumps and lights that must not stop", "Beside a generator that is shut off at night"], "limits": "Mains and cells never meet: the charger turns 230 volts alternating into 55 direct and lets nothing back. Two banks carry the motor for an hour, one kilowatt fills them.",
		"text": """
			put line_breaker MAINS 0 0 on=on
			put battery_charger CHARGER 2 0
			put distribution_panel PANEL 4 0
			put battery_bank BANK1 4 2
			put battery_bank BANK2 5 2
			put circuit_breaker FUSE 6 0
			put electric_lamp LAMP1 8 1
			put electric_lamp LAMP2 10 2
			put industrial_motor MOTOR 8 0 east
			put lathe LATHE 9 0 east recipe=turn_iron
			put crate IRON 7 2
			put hopper - 8 2 east
			put chute - 9 2 north
			put chute - 9 1 north
			put crate RODS 10 0
			cable reinforced_cable MAINS load CHARGER "230 V in"
			cable reinforced_cable CHARGER "55 V out" PANEL
			cable reinforced_cable PANEL BANK1
			cable reinforced_cable PANEL BANK2
			cable reinforced_cable PANEL FUSE
			cable reinforced_cable FUSE MOTOR
			cable insulated_cable FUSE LAMP1
			cable insulated_cable FUSE LAMP2
			trial
			fill heavy_foundation 0 6 5 7
			put industrial_boiler BOILER 1 6 east
			put industrial_engine ENGINE 4 6 east set=3
			fill concrete_foundation 6 6 6 6
			put alternator SOURCE 5 6 east
			put wall_terminal - 3 4
			cable reinforced_cable SOURCE MAINS line
			""",
		"tests": [["The mains go, the work goes on", "BOILER=coal*20 BOILER.water=120 BANK1.charge=30 BANK2.charge=30 wait=200 LAMP1.volts?>44 BANK1.charge?>30 MAINS.on=0 IRON=refined_iron*6 wait=120 LAMP1.volts?>42 RODS?>iron_rod*9"],
			["Cells alone", "BANK1.charge=20 BANK2.charge=20 IRON=refined_iron*6 wait=150 RODS?>iron_rod*9 BANK1.charge?<20"], ["Empty cells, no mains", "IRON=refined_iron*6 wait=60 RODS?0 LAMP1.watts?0 BOILER=coal*20 BOILER.water=120 wait=300 RODS?>iron_rod*9"], ["Saved", "BANK1.charge=20 BANK2.charge=20 IRON=refined_iron*6 wait=30 save wait=120 RODS?>iron_rod*9"]]},
	"BP-227": {"name": "River power facility", "tier": 19, "family": "energy", "sort": "site", "with": ["hydro_turbine", "gears", "dc_generator", "battery_rack"], "purpose": "A propeller in the stream, gears and a generator: current by day and night for nothing but the river.",
		"use": ["Light and tools for the first houses at the river", "Fills a battery while nobody works"], "limits": "It has no more than the river gives at this place. Look at the wattmeter, not at the plate of the generator.",
		"text": """
			ground river
			fill concrete_foundation 0 0 4 4
			put hydro_turbine TURBINE 2 0 south
			put gears GEARS 2 1 north
			put tachometer SHAFT 2 2 south
			put dc_generator GENERATOR 2 3 south
			put fuse_box FUSES 5 2
			put wattmeter METER 7 2
			put wall_terminal BAR 9 2
			fill concrete_foundation 9 4 10 4
			put battery_rack RACK 9 4
			cable reinforced_cable GENERATOR FUSES line
			cable reinforced_cable FUSES load METER line
			cable reinforced_cable METER load BAR
			cable reinforced_cable BAR RACK
			trial
			put dc_motor MOTOR 11 1 east
			put trip_hammer HAMMER 12 1 east recipe=press_iron
			put crate OUT 13 1
			cable insulated_cable BAR MOTOR
			""",
		"tests": [["The river hammers and fills the cells", "RACK.charge=20 HAMMER=refined_iron*10 wait=200 OUT?iron_plate*10 METER.watts?>700 RACK.charge?>21 SHAFT.rpm?<200"], ["Saved", "RACK.charge=20 wait=60 METER.watts?>700 save wait=60 RACK.charge?>21"],
			["Dead calm in the hall", "wait=120 RACK.charge?>1 HAMMER=refined_iron*4 wait=60 OUT?iron_plate*4"]]},
	"BP-228": {"name": "Electric ore production line", "tier": 19, "family": "production", "sort": "site", "with": ["electric_crusher", "electric_ore_washer", "electric_conveyor", "motor_breaker"], "purpose": "Crushes and washes ore without a shaft anywhere: three motors, two cables and a tank.",
		"use": ["Beside a mine where only a cable reaches", "Iron, copper: change the two recipes"], "limits": "2.2 kilowatts at 400 and 230 volts. The gravel stays with the clean ore, sort it out behind the line.",
		"text": """
			fill concrete_foundation 2 0 3 1
			put crate ORE 0 0
			put hopper - 1 0 east
			put electric_crusher CRUSHER 2 0 east recipe=crush_iron_fast
			put electric_conveyor BELT 4 0 east
			put crate MIDDLE 5 0
			put hopper - 6 0 east
			put electric_ore_washer WASHER 7 0 east recipe=iron_concentrate
			put water_tank TANK 7 1
			put fill_funnel FUNNEL 7 2
			put steel_crate CLEAN 9 0
			put motor_breaker MAINS 2 3 on=on
			put busbar BUS 4 3
			put lighting_transformer SMALL 6 3
			put wall_terminal BAR 8 2
			cable three_core_cable MAINS load BUS
			cable three_core_cable BUS CRUSHER
			cable reinforced_cable BUS "L1-L2" SMALL "400 V"
			cable reinforced_cable SMALL "230 V" BAR
			cable insulated_cable BAR WASHER
			cable insulated_cable BAR BELT
			trial
			site POWER BP-224 0 4
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Ore in, clean ore out", "POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 TANK.water=200 wait=200 ORE=iron_ore*24 wait=120 CLEAN?>iron_concentrate*11"],
			["The current goes, and the world is saved", "POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 TANK.water=200 wait=200 ORE=iron_ore*24 wait=40 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=130 CLEAN?>iron_concentrate*11 ORE?0"]]},
	"BP-229": {"name": "Silicon wafer factory", "tier": 19, "family": "works", "sort": "site", "with": ["silicon_furnace", "crystal_grower", "wafer_saw", "wafer_polisher"], "purpose": "Quartz powder and coke go in on the left, polished wafers come out on the right.",
		"use": ["Behind BP-228 and a mill that grinds quartz", "Before a works for diodes and transistors"], "limits": "Two arcs of 8.5 kilowatts: it wants the whole of a big power station and runs slower on a small one. Every crystal costs a quartz crucible and forty litres of water.",
		"text": """
			fill concrete_foundation 0 0 15 2
			put crate RAW 0 1
			put hopper - 1 1 east
			put silicon_furnace ARC1 3 1 east recipe=industrial_silicon
			put hopper - 4 1 east
			put silicon_furnace ARC2 6 1 east recipe=refined_silicon
			put component_feeder LIME 6 0
			put hopper - 7 1 east
			put crystal_grower GROWER1 8 1 east recipe=electronic_silicon
			put hopper - 9 1 east
			put crystal_grower GROWER2 10 1 east recipe=silicon_crystal
			put component_feeder CRUCIBLES 10 0
			put hopper - 11 1 east
			put wafer_saw SAW 12 1 east recipe=raw_wafer
			put hopper - 13 1 east
			put wafer_polisher POLISHER 14 1 east recipe=polished_wafer
			put component_feeder SAND 14 0
			put crate WAFERS 15 1
			put fill_funnel FUNNEL 6 2
			put water_tank TANK 7 2
			put fluid_junction - 8 2
			put water_pipe - 9 2 east
			put fluid_junction - 10 2
			put water_pipe - 11 2 east
			put fluid_junction - 12 2
			put water_pipe - 13 2 east
			put fluid_junction - 14 2
			put busbar BUS 8 3
			put lighting_transformer SMALL 11 3
			cable reinforced_cable BUS "L1-L2" ARC1
			cable reinforced_cable BUS "L2-L3" ARC2
			cable reinforced_cable BUS "L3-L1" GROWER1
			cable reinforced_cable BUS "L3-L1" GROWER2
			cable reinforced_cable BUS "L2-L3" SMALL "400 V"
			cable insulated_cable SMALL "230 V" SAW
			cable insulated_cable SMALL "230 V" POLISHER
			trial
			site POWER BP-224 0 5 units=3
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["From quartz to wafers", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 LIME=limestone_powder*4 CRUCIBLES=quartz_crucible*2 SAND=fine_sand*8 wait=200 RAW=quartz_powder*15+coke*10 wait=700 WAFERS?>polished_wafer*7 BOOK.current_used?>1000"],
			["The current goes while it melts", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 LIME=limestone_powder*4 CRUCIBLES=quartz_crucible*2 SAND=fine_sand*8 wait=200 RAW=quartz_powder*15+coke*10 wait=150 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=650 WAFERS?>polished_wafer*7"]]},
	"BP-230": {"name": "Discrete electronics factory", "tier": 19, "family": "works", "sort": "site", "with": ["process_chamber", "die_saw", "packaging_press", "component_feeder"], "purpose": "Two lines side by side: rectifier diodes on the one, NPN transistors on the other, both from polished wafers.",
		"use": ["Parts for power supplies and switches", "Set the presses to another diode or transistor"], "limits": "Fill the drawers with doping material, leads, frames, wire and resin. Each line has its own transformer.",
		"text": """
			fill foundation 0 0 8 4
			put crate WAFERS1 0 1
			put hopper - 1 1 east
			put process_chamber CHAMBER1 2 1 east recipe=junction_wafer
			put component_feeder DOPE1 2 0
			put hopper - 3 1 east
			put die_saw SAW1 4 1 east recipe=junction_die
			put hopper - 5 1 east
			put packaging_press PRESS1 6 1 east recipe=press_rectifier_diode
			put component_feeder PARTS1 6 0
			put crate DIODES 7 1
			put crate WAFERS2 0 3
			put hopper - 1 3 east
			put process_chamber CHAMBER2 2 3 east recipe=transistor_wafer
			put component_feeder DOPE2 2 4
			put hopper - 3 3 east
			put die_saw SAW2 4 3 east recipe=transistor_die
			put hopper - 5 3 east
			put packaging_press PRESS2 6 3 east recipe=press_npn_transistor
			put component_feeder PARTS2 6 4
			put crate TRANSISTORS 7 3
			put water_tank TANK 2 2
			put fill_funnel FUNNEL 1 2
			put busbar BUS 10 2
			put lighting_transformer T1 9 1
			put lighting_transformer T2 9 3
			cable reinforced_cable BUS "L1-L2" T1 "400 V"
			cable reinforced_cable BUS "L2-L3" T2 "400 V"
			cable insulated_cable T1 "230 V" CHAMBER1
			cable insulated_cable T1 "230 V" SAW1
			cable insulated_cable T1 "230 V" PRESS1
			cable insulated_cable T2 "230 V" CHAMBER2
			cable insulated_cable T2 "230 V" SAW2
			cable insulated_cable T2 "230 V" PRESS2
			trial
			site POWER BP-224 0 8 units=2
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Diodes and transistors", "POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*20 POWER:BOILER2.water=120 TANK.water=200 WAFERS1=polished_wafer*2 WAFERS2=polished_wafer*2 DOPE1=donor_material*1+acceptor_material*1 DOPE2=donor_material*2+acceptor_material*1 PARTS1=component_lead*16+moulding_resin*4 PARTS2=lead_frame*3+bonding_wire*3+moulding_resin*3 wait=500 DIODES?rectifier_diode*24 TRANSISTORS?npn_transistor*18"],
			["The current goes in the middle", "POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*20 POWER:BOILER2.water=120 TANK.water=200 WAFERS1=polished_wafer*2 WAFERS2=polished_wafer*2 DOPE1=donor_material*1+acceptor_material*1 DOPE2=donor_material*2+acceptor_material*1 PARTS1=component_lead*16+moulding_resin*4 PARTS2=lead_frame*3+bonding_wire*3+moulding_resin*3 wait=300 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=350 DIODES?rectifier_diode*24 TRANSISTORS?npn_transistor*18"]]},
	"BP-231": {"name": "PCB materials factory", "tier": 19, "family": "works", "sort": "site", "with": ["fibre_loom", "resin_reactor", "composite_press", "foil_mill"], "purpose": "Glass becomes cloth, tar and varnish become resin, copper strip becomes foil, and two hot presses make copper-clad boards of them.",
		"use": ["In front of a works for printed boards"], "limits": "The cloth and the resin come faster than the presses use them. It stops when one of its four materials runs out and goes on by itself.",
		"text": """
			fill foundation 0 2 5 6
			fill concrete_foundation 6 1 12 6
			put crate GLASS 0 3
			put hopper - 1 3 east
			put fibre_loom LOOM1 2 3 east recipe=spin_glass_fibre
			put hopper - 3 3 east
			put fibre_loom LOOM2 4 3 east recipe=glass_cloth
			put hopper - 5 3 east
			put composite_press PRESS1 6 3 east recipe=press_fibreglass_board
			put hopper - 8 3 east
			put composite_press PRESS2 9 3 east recipe=press_copper_clad_board
			put crate BOARDS 11 3
			put crate TAR 0 5
			put hopper - 1 5 east
			put resin_reactor KETTLE1 2 5 east recipe=resin_precursor
			put hopper - 3 5 east
			put resin_reactor KETTLE2 4 5 east recipe=industrial_resin
			put hopper - 5 5 east
			put resin_reactor KETTLE3 6 5 east recipe=substrate_resin
			put component_feeder QUARTZ 6 6
			put hopper - 6 4 north
			put fluid_junction - 2 6
			put water_tank TANK 3 6
			put fluid_junction - 4 6
			put fill_funnel FUNNEL 3 7
			put crate COPPER 6 1
			put hopper - 7 1 east
			put foil_mill MILL 8 1 east recipe=fine_copper_foil
			put hopper - 9 2 south
			put busbar BUS 9 5
			put lighting_transformer T1 5 4
			put lighting_transformer T2 7 6
			cable reinforced_cable BUS "L1-L2" PRESS1
			cable reinforced_cable BUS "L2-L3" PRESS2
			cable three_core_cable BUS MILL
			cable reinforced_cable BUS "L3-L1" T1 "400 V"
			cable reinforced_cable BUS "L3-L1" T2 "400 V"
			cable insulated_cable T1 "230 V" LOOM1
			cable insulated_cable T1 "230 V" LOOM2
			cable insulated_cable T1 "230 V" KETTLE1
			cable insulated_cable T2 "230 V" KETTLE2
			cable insulated_cable T2 "230 V" KETTLE3
			trial
			site POWER BP-224 0 10 units=3
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Eight boards out of raw things", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 wait=200 GLASS=electronic_glass*2 TAR=coal_tar*2+varnish*2 QUARTZ=quartz_powder*4 COPPER=copper_strip*2 wait=500 BOARDS?copper_clad_board*8"],
			["The copper comes late", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 wait=200 GLASS=electronic_glass*2 TAR=coal_tar*2+varnish*2 QUARTZ=quartz_powder*4 wait=300 BOARDS?0 COPPER=copper_strip*1 wait=200 BOARDS?copper_clad_board*4"], ["Saved", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 wait=200 GLASS=electronic_glass*2 TAR=coal_tar*2+varnish*2 QUARTZ=quartz_powder*4 COPPER=copper_strip*2 wait=120 save wait=380 BOARDS?copper_clad_board*8"]]},
	"BP-232": {"name": "Custom PCB production module", "tier": 19, "family": "works", "sort": "site", "with": ["pcb_printer", "pcb_drill", "pcb_finisher", "component_placer", "reflow_oven", "board_tester"], "purpose": "Six machines in a row make one released board design, from the bare board to the tested one.",
		"use": ["Any board of your own: write its circuit behind make", "Boards for controls, ten and more of one kind"], "limits": "All six machines must be set to the same design. After a new revision set them again: half-made boards of the old one stay what they are. The design has to be released first.",
		"text": """
			put component_feeder BLANKS 0 1
			put pcb_printer PRINTER 1 1 east
			put hopper - 2 1 east
			put pcb_drill DRILL 3 1 east
			put hopper - 4 1 east
			put pcb_finisher FINISHER 5 1 east
			put component_feeder COAT 5 0
			put hopper - 6 1 east
			put component_placer PLACER 7 1 east
			put component_feeder PARTS 7 0
			put hopper - 9 1 east
			put reflow_oven OVEN 10 1 east
			put hopper - 12 1 east
			put board_tester TESTER 13 1 east
			put crate BOARDS 14 1
			make PRINTER BP-006
			make DRILL BP-006
			make FINISHER BP-006
			make PLACER BP-006
			make OVEN BP-006
			make TESTER BP-006
			put busbar BUS 7 3
			put lighting_transformer T1 4 3
			put lighting_transformer T2 10 3
			cable reinforced_cable BUS "L1-L2" T1 "400 V"
			cable reinforced_cable BUS "L2-L3" T2 "400 V"
			cable insulated_cable T1 "230 V" PRINTER
			cable insulated_cable T1 "230 V" DRILL
			cable insulated_cable T1 "230 V" FINISHER
			cable insulated_cable T2 "230 V" PLACER
			cable insulated_cable T2 "230 V" OVEN
			cable insulated_cable T2 "230 V" TESTER
			trial
			site POWER BP-224 0 5 units=2
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Every board and every part is counted", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 BLANKS=copper_clad_board*6+etch_resist*6 COAT=solder_mask*6 PARTS=solder_paste*6+ic_nand*8 wait=500 BOARDS?any*4 BLANKS?copper_clad_board*0 PARTS?ic_nand*0 PLACER?solder_paste*2"], ["No chips, no boards", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 BLANKS=copper_clad_board*2+etch_resist*2 COAT=solder_mask*2 PARTS=solder_paste*2 wait=400 BOARDS?0 PARTS=ic_nand*4 wait=150 BOARDS?any*2"]]},
	"BP-233": {"name": "Digital logic teaching lab", "tier": 19, "family": "works", "sort": "site", "with": ["electronics_housing", "selector_station", "voltmeter", "design_desk", "electronics_workbench"], "purpose": "A half adder and a memory of one bit with switches and meters, a desk to draw on, and an empty housing for what you try yourself.",
		"use": ["Learning what a gate does", "Trying a circuit before a board is made of it"], "limits": "A switch up is high, down is low, ten volts on the meter are a one. Take a board out, put a breadboard in and wire your own. Four cells carry it when the mains are gone.",
		"text": """
			put electronics_workbench BENCH 0 0
			put design_desk DESK 3 0
			put line_breaker MAINS 0 2 on=on
			put battery_charger CHARGER 2 2
			put battery_bank CELLS 4 2
			put wall_terminal BAR 6 2
			cable insulated_cable MAINS load DESK
			cable insulated_cable MAINS load CHARGER "230 V in"
			cable insulated_cable CHARGER "55 V out" CELLS
			cable insulated_cable CELLS BAR
			put electronics_housing ADDER 8 1
			put electronics_housing LATCH 8 4
			put electronics_housing OWN 6 4
			cable insulated_cable BAR ADDER
			cable insulated_cable BAR LATCH
			cable insulated_cable BAR OWN
			circuit ADDER BP-006
			circuit LATCH BP-011
			put selector_station A 9 0 on=off
			put selector_station B 9 1 on=off
			put voltmeter SUM 10 0
			put voltmeter CARRY 10 1
			put selector_station SET 9 4 on=off
			put selector_station RESET 9 5 on=off
			put voltmeter Q 10 4
			cable control_wire ADDER "1" A "11"
			cable control_wire ADDER "+" A "14"
			cable control_wire ADDER "-" A "12"
			cable control_wire ADDER "2" B "11"
			cable control_wire ADDER "+" B "14"
			cable control_wire ADDER "-" B "12"
			cable insulated_cable ADDER "3 and -" SUM
			cable insulated_cable ADDER "4 and -" CARRY
			cable control_wire LATCH "1" SET "11"
			cable control_wire LATCH "+" SET "14"
			cable control_wire LATCH "-" SET "12"
			cable control_wire LATCH "2" RESET "11"
			cable control_wire LATCH "+" RESET "14"
			cable control_wire LATCH "-" RESET "12"
			cable insulated_cable LATCH "3 and -" Q
			""",
		"tests": [["One and one is two", "CELLS.charge=60 wait=3 SUM.volts?<1 CARRY.volts?<1 A.on=1 wait=2 SUM.volts?>7 CARRY.volts?<1 B.on=1 wait=2 SUM.volts?<1 CARRY.volts?>7 A.on=0 wait=2 SUM.volts?>7"], ["It remembers", "CELLS.charge=60 wait=3 RESET.on=1 wait=1 RESET.on=0 wait=1 Q.volts?<1 SET.on=1 wait=1 SET.on=0 wait=5 Q.volts?>7 save wait=1 RESET.on=1 wait=1 Q.volts?<1"]]},
	"BP-236": {"name": "Automatic water utility plant", "tier": 19, "family": "fluids", "sort": "site", "with": ["plc_cpu", "electric_pump", "solenoid_valve", "level_sensor", "flow_sensor", "float_switch"], "purpose": "Keeps a works in water by itself: river pump, raw tank, valve, two service pumps and a controller that looks after them.",
		"use": ["Water for boilers, washers and growers", "The town side of a river works"], "limits": "The river pump hangs on a float switch and needs no controller. When no water comes the service pumps stop and try again after a rest. 230 volts, half a kilowatt.",
		"params": {"low": [50, 20, 70, "Fill below, percent"], "high": [85, 72, 95, "Full at, percent"]},
		"text": """
			ground river
			put water_intake - 2 0
			put electric_pump RIVER 2 1 south
			put water_tank SOURCE 2 2
			put solenoid_valve VALVE 2 3 south
			put fluid_junction - 2 4
			put fluid_junction - 3 4
			put electric_pump PUMP1 2 5 south
			put electric_pump PUMP2 3 5 south
			put water_tank TANK 2 6
			put water_tank TANK2 3 6
			put level_sensor SOURCE_LEVEL 1 2
			put position_sensor VALVE_POSITION 1 3
			put flow_sensor FLOW 1 5
			put level_sensor LEVEL 1 6
			put float_switch FLOAT 3 2
			put plc_supply SUPPLY 5 5 north
			put plc_cpu CPU 6 5 north
			put plc_analog_in READINGS 7 5 north
			put plc_inputs INPUTS 8 5 north
			put plc_relays RELAYS 9 5 north
			put hmi_panel PANEL 10 5 north
			program CPU BP-090 low={low} high={high} rest=20
			put line_breaker MAINS 5 1 on=on
			put wall_terminal BAR 7 2
			put control_transformer SMALL 9 2
			cable insulated_cable MAINS load BAR
			cable insulated_cable BAR "1-2" SUPPLY "supply L N"
			cable insulated_cable BAR "1-2" SMALL "230 V"
			cable control_wire BAR "1" FLOAT "11"
			cable control_wire FLOAT "12" RIVER "L"
			cable control_wire RIVER "N" BAR "2"
			cable sensor_cable SOURCE_LEVEL READINGS "+, - and 1"
			cable sensor_cable LEVEL READINGS "+, - and 2"
			cable sensor_cable FLOW READINGS "+, - and 3"
			cable sensor_cable VALVE_POSITION INPUTS "+, - and 1"
			cable control_wire SMALL "2U" RELAYS "K1"
			cable control_wire RELAYS "K1'" VALVE "A1"
			cable control_wire VALVE "A2" SMALL "2V"
			cable control_wire BAR "1" RELAYS "K2"
			cable control_wire RELAYS "K2'" PUMP1 "L"
			cable control_wire PUMP1 "N" BAR "2"
			cable control_wire BAR "1" RELAYS "K3"
			cable control_wire RELAYS "K3'" PUMP2 "L"
			cable control_wire PUMP2 "N" PUMP1 "N"
			trial
			site POWER BP-224 0 8
			put lighting_transformer T230 10 7
			cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
			cable reinforced_cable T230 "230 V" MAINS line
			""",
		"tests": [["Keeps the tank between its marks", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=600 TANK.water?>{low*2-5} CPU.PUMP1?0 BOOK.drawn_water?>0.1 TANK.water={low*2-10} wait=3 CPU.PUMP1?1 wait=200 TANK.water?>{low*2-5}"],
			["The raw tank is empty: no pump runs dry", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait={low*4+140} MAINS.on=1 TANK.water?>{low} FLOAT.set=0 SOURCE.water=5 TANK.water={low} wait=1 CPU.PUMP1?0 wait=400 TANK.water?>{low+20}"], ["The mains fail and come back", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=100 MAINS.on=0 wait=60 PUMP1.rpm?<2 VALVE.volts?0 MAINS.on=1 wait=500 TANK.water?>{low*2-5}"], ["Saved", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 save wait=400 TANK.water?>{low*2-5}"]]},
	"BP-237": {"name": "Integrated boiler utility plant", "tier": 19, "family": "energy", "sort": "site", "with": ["industrial_boiler", "plc_cpu", "level_sensor", "pressure_sensor", "steam_solenoid_valve", "electric_inserter", "machine_interface"], "purpose": "A boiler that starts from cold at one switch, keeps its water and fire, and gives steam only when it has enough.",
		"use": ["Steam for the works next door", "Where nobody wants to stand at the fire"], "limits": "The valve lets through what one ordinary pipe carries. The arm stops at nine tenths of the pressure; the safety valve is there all the same.",
		"text": """
			fill heavy_foundation 2 4 3 5
			fill foundation 0 0 13 3
			fill foundation 0 4 1 7
			fill foundation 4 4 13 8
			fill foundation 2 6 3 7
			put crate COAL 0 4
			put electric_inserter ARM 1 4 west reach=1
			put machine_interface GATE 1 5
			put industrial_boiler BOILER 3 4 east
			put electric_pump FEED 3 3 south
			put water_tank TANK 3 2
			put fill_funnel FUNNEL 3 1
			put level_sensor LEVEL 2 6
			put pressure_sensor PRESSURE 3 6
			put steam_solenoid_valve VALVE 4 4 east
			put steam_junction LINE 5 4
			put steam_relief SAFETY 5 3
			put steam_junction OUT 6 4
			put selector_station START 6 6 on=off
			put selector_station STOP 7 6 on=off
			put plc_supply SUPPLY 4 8 north
			put plc_cpu CPU 5 8 north
			put plc_analog_in READINGS 6 8 north
			put plc_inputs INPUTS 7 8 north
			put plc_relays RELAYS 8 8 north
			put hmi_panel PANEL 9 8 north
			program CPU BP-091 water=60 steam=70
			put line_breaker MAINS 9 1 on=on
			put wall_terminal BAR 7 2
			put control_transformer SMALL 9 3
			cable insulated_cable MAINS load BAR
			cable insulated_cable BAR "1-2" SUPPLY "supply L N"
			cable insulated_cable BAR "1-2" SMALL "230 V"
			cable insulated_cable BAR "1-2" ARM
			cable sensor_cable LEVEL READINGS "+, - and 1"
			cable sensor_cable PRESSURE READINGS "+, - and 2"
			cable control_wire INPUTS "+" START "11"
			cable control_wire START "14" INPUTS "1"
			cable control_wire INPUTS "+" STOP "11"
			cable control_wire STOP "14" INPUTS "2"
			cable control_wire BAR "1" RELAYS "K1"
			cable control_wire RELAYS "K1'" FEED "L"
			cable control_wire FEED "N" BAR "2"
			cable control_wire INPUTS "+" RELAYS "K2"
			cable insulated_cable RELAYS "+ and -" GATE "+ and -"
			cable control_wire RELAYS "K2'" GATE "ENABLE"
			cable control_wire SMALL "2U" RELAYS "K3"
			cable control_wire RELAYS "K3'" VALVE "A1"
			cable control_wire VALVE "A2" SMALL "2V"
			trial
			put steam_engine ENGINE 8 4 east
			fill load 9 4 11 4 east
			site POWER BP-224 0 10
			put lighting_transformer T230 11 8
			cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
			cable reinforced_cable T230 "230 V" MAINS line
			""",
		"tests": [["From cold to steam", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=200 COAL=coal*40 wait=150 CPU.UP?0 ENGINE.rpm?0 START.on=1 wait=400 ENGINE.rpm?>50 CPU.ON_LINE?1 BOILER.water?>50 COAL?<coal*40"],
			["Too little water, then enough", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=200 COAL=coal*40 wait=150 START.on=1 wait=300 CPU.ON_LINE?1 TANK.water=0 BOILER.water=15 wait=2 CPU.DRY?1 CPU.FUEL?0 TANK.water=200 wait=60 CPU.DRY?0 BOILER.water?>50 wait=100 ENGINE.rpm?>50"],
			["Stopped by hand and started again", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=200 COAL=coal*40 wait=150 START.on=1 wait=300 STOP.on=1 START.on=0 wait=60 ENGINE.rpm?<20 CPU.STEAM?0 STOP.on=0 START.on=1 wait=100 ENGINE.rpm?>50"]]},
	"BP-234": {"name": "Computer assembly workshop", "tier": 19, "family": "works", "sort": "site", "with": ["electronics_assembler", "component_feeder", "computer", "processor_chip"], "purpose": "Motherboards on one side, power supplies on the other, whole computers in the middle, and one beside them that shows what they can do.",
		"use": ["Computers for control rooms and desks"], "limits": "Chips are not put in here: a computer leaves with empty sockets. The one on the test stand has its own and adds two numbers when the current comes on.",
		"text": """
			put component_feeder BOARD_PARTS 0 0
			put electronics_assembler BOARDS 0 1 east recipe=assemble_motherboard
			put hopper - 2 1 east
			put electronics_assembler FINAL 3 1 east recipe=assemble_computer
			put component_feeder CASES 4 0
			put crate COMPUTERS 5 1
			put component_feeder SUPPLY_PARTS 0 4
			put electronics_assembler SUPPLIES 0 3 east recipe=assemble_computer_supply
			put hopper - 2 3 east
			put chute - 3 3 north
			put chute - 3 2 north
			put computer PC 7 1
			fit PC processor_chip rom_chip ram_chip
			program PC add
			put busbar BUS 5 3
			put lighting_transformer SMALL 7 3
			cable three_core_cable BUS BOARDS
			cable three_core_cable BUS FINAL
			cable three_core_cable BUS SUPPLIES
			cable reinforced_cable BUS "L1-L2" SMALL "400 V"
			cable insulated_cable SMALL "230 V" PC
			trial
			site POWER BP-224 0 5
			cable feeder_cable POWER:BUS BUS
			""",
		"tests": [["Two computers out of parts", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 PC.screen?027+015=042 BOARD_PARTS=copper_clad_board*8+ic_socket*14+ic_decoder*4+ic_bus*4+crystal_clock*2+ceramic_capacitor*24 SUPPLY_PARTS=bench_transformer*2+power_diode*8+voltage_regulator*4+reservoir_capacitor*4+steel_sheet*4 CASES=computer_case*2+keyboard*2+screen_tube*2 wait=250 COMPUTERS?computer*2 BOARD_PARTS?0 SUPPLY_PARTS?0 CASES?0"],
			["No screens, no computers", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 BOARD_PARTS=copper_clad_board*4+ic_socket*7+ic_decoder*2+ic_bus*2+crystal_clock*1+ceramic_capacitor*12 SUPPLY_PARTS=bench_transformer*1+power_diode*4+voltage_regulator*2+reservoir_capacitor*2+steel_sheet*2 CASES=computer_case*1+keyboard*1 wait=200 COMPUTERS?0 CASES=screen_tube*1 wait=60 COMPUTERS?computer*1"]]},
}
