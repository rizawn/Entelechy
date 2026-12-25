class_name PlansSites
extends RefCounted
## Whole works, written as SiteText says: everything in them has a plan or a recipe of its own already. This file: the
## works of the first three eras, by hand, water, steam and cable.

const ALL: Dictionary = {
	"BP-211": {"name": "Primitive workshop module", "tier": 19, "family": "production", "sort": "site", "with": ["workbench", "charcoal_kiln", "stone_furnace", "grinder", "crank"], "purpose": "The first roof of a new world: a bench, a kiln, a furnace and a stone to grind on.",
		"use": ["Where everything begins", "The first copper of a new place"], "limits": "It wants your hands: wood, ore and stone into the crates, and somebody at the crank.",
		"text": """
			put workbench BENCH 0 0 east
			put crate WOOD 0 2
			put hopper - 1 2 east
			put charcoal_kiln KILN 2 2 east recipe=charcoal
			put hopper - 3 2 east
			put crate ORE 4 2
			put hopper - 5 2 east
			put stone_furnace FURNACE 6 2 east recipe=refined_copper
			fit FURNACE crucible
			put crate METAL 7 2
			put crank C 2 0 east
			put shaft - 3 0 east
			put grinder STONE 4 0 east recipe=stone_block
			put crate BLOCKS 5 0
			""",
		"tests": [["Wood, ore and stone become parts", "WOOD=wood*14 ORE=copper_ore*4 STONE=stone*6 C.turn=1 wait=240 METAL?>refined_copper*1 BLOCKS?>stone_block*1"],
			["Without ore, and then with it", "WOOD=wood*14 wait=150 METAL?0 FURNACE?>charcoal*0 ORE=copper_ore*4 wait=150 METAL?>refined_copper*0"], ["Nobody turns", "STONE=stone*6 wait=30 BLOCKS?0 STONE.rpm?0"], ["Saved", "WOOD=wood*14 ORE=copper_ore*4 wait=60 save wait=150 METAL?>refined_copper*0"]]},
	"BP-212": {"name": "Hand-crank sawmill cell", "tier": 19, "family": "production", "sort": "site", "with": ["crank", "shaft", "sawmill", "crate"], "purpose": "One turns, one saws: planks before there is any other power.",
		"use": ["The first machine of a new place"], "limits": "It works only while somebody turns the crank.",
		"text": """
			put crank C 0 0 east
			put shaft - 1 0 east
			put sawmill SAW 2 0 east recipe=planks
			put crate OUT 3 0
			""",
		"tests": [["Planks while somebody turns", "SAW=wood*5 C.turn=1 wait=60 SAW.rpm?>5 OUT?>planks*3 C.turn=0 wait=20 SAW.rpm?0"], ["Saved in the middle", "SAW=wood*5 C.turn=1 wait=20 save wait=60 OUT?>planks*3"], ["Nobody turns", "SAW=wood*5 wait=30 OUT?0"]]},
	"BP-213": {"name": "Waterwheel timber mill", "tier": 19, "family": "production", "sort": "site", "with": ["waterwheel", "gears_large", "sawmill", "hopper"], "purpose": "The river saws planks on one side and timber on the other, day and night.",
		"use": ["Wood for everything that is built later"], "limits": "It has to stand at the bank of a river that runs from left to right in front of it, on level ground. A lake turns no wheel.",
		"text": """
			ground river
			put waterwheel WHEEL 2 0 south
			put gears_large - 2 1 north
			put junction - 2 2
			put crate LOGS 3 0
			put hopper - 3 1 south
			put sawmill SAW 3 2 east recipe=planks
			put crate PLANKS 4 2
			put crate WOOD 1 0
			put hopper - 1 1 south
			put sawmill BEAM 1 2 west recipe=timber
			put crate TIMBER 0 2
			""",
		"tests": [["Two saws by one river", "LOGS=wood*20 WOOD=wood*20 wait=180 SAW.rpm?>10 PLANKS?>planks*6 TIMBER?>timber*3 TIMBER?>bark*3"], ["No wood, and then some", "wait=30 PLANKS?0 SAW.rpm?>10 LOGS=wood*5 wait=90 PLANKS?>planks*3"], ["Saved", "LOGS=wood*20 wait=60 save wait=120 PLANKS?>planks*6"]]},
	"BP-214": {"name": "Mechanical ore processing cell", "tier": 19, "family": "production", "sort": "site", "with": ["crusher", "conveyor", "sifter", "trip_hammer"], "purpose": "Ore in at one end, copper plate out at the other: crushed, sifted and hammered along one shaft.",
		"use": ["Behind a mine whose copper is still mixed with stone"], "limits": "The right end of its shaft wants 250 W and more: a waterwheel or a steam engine. Gravel gathers in the middle crates, take it out now and then.",
		"text": """
			put crate ORE 0 2
			put hopper - 1 2 east
			put crusher CRUSHER 2 2 south recipe=crushed_ore
			put conveyor B1 2 3 east
			put conveyor B2 3 3 east
			put conveyor B3 4 3 east
			put crate MIDDLE 5 3
			put hopper - 6 3 east
			put sifter SIFTER 7 3 south recipe=copper_grit
			put hopper - 8 3 east
			put crate GRIT 9 3
			put hopper - 10 3 east
			put trip_hammer HAMMER 11 3 south recipe=copper_plate
			put crate PLATES 11 4
			put junction J1 2 1
			put junction - 3 1
			put shaft - 3 2 south
			fill shaft 4 1 6 1 east
			put junction - 7 1
			put shaft - 7 2 south
			fill shaft 8 1 10 1 east
			put junction LAST 11 1
			put shaft - 11 2 south
			trial
			put steam_engine ENGINE 12 1 west
			put boiler BOILER 14 1 west
			""",
		"tests": [["From ore to plate", "BOILER=coal*4 BOILER.water=20 ORE=ore*20 wait=300 PLATES?>copper_plate*2 MIDDLE?crushed_ore*0 GRIT?>gravel*7"], ["The shaft stops and turns again", "BOILER=coal*4 BOILER.water=20 ORE=ore*20 wait=120 ENGINE.on=0 wait=20 CRUSHER.rpm?0 ENGINE.on=1 wait=240 PLATES?>copper_plate*2"],
			["Saved", "BOILER=coal*4 BOILER.water=20 ORE=ore*20 wait=90 save wait=210 PLATES?>copper_plate*2"]]},
	"BP-215": {"name": "Mechanical transmission workshop", "tier": 19, "family": "production", "sort": "site", "with": ["lathe", "assembler", "crate", "hopper"], "purpose": "Makes the parts of the next line shaft: gears from planks, shafts from timber and metal couplings.",
		"use": ["Before the second mill is built", "Spare parts for long lines"], "limits": "The right end of its shaft wants about 300 W. The couplings come from a workbench, one makes two shafts.",
		"text": """
			put crate TIMBER 0 1
			put hopper - 1 1 east
			put lathe RODS 2 1 south recipe=turn_rod
			put hopper - 3 1 east
			put crate STORE 4 1
			put hopper - 5 1 east
			put lathe PEGS 6 1 south recipe=turn_peg
			put hopper - 7 1 east
			put assembler GEARER 8 1 south recipe=build_gear
			put crate GEARS 8 2
			put hopper - 9 1 west
			put lathe BLANKS 10 1 south recipe=turn_blank
			put hopper - 11 1 west
			put crate PLANKS 12 1
			put crate TIMBER2 14 1
			put hopper - 15 1 east
			put lathe RODS2 16 1 south recipe=turn_rod
			put hopper - 17 1 east
			put assembler SHAFTER 18 1 south recipe=build_shaft
			put crate SHAFTS 18 2
			put hopper - 19 1 west
			put crate COUPLINGS 20 1
			put junction J 2 0
			fill shaft 3 0 5 0 east
			put junction - 6 0
			put shaft - 7 0 east
			put junction - 8 0
			put shaft - 9 0 east
			put junction - 10 0
			fill shaft 11 0 15 0 east
			put junction - 16 0
			put shaft - 17 0 east
			put junction LAST 18 0
			put shaft - 19 0 east
			trial
			put steam_engine ENGINE 20 0 west
			put boiler BOILER 22 0 west
			""",
		"tests": [["Gears and shafts", "BOILER=coal*4 BOILER.water=20 TIMBER=timber*4 PLANKS=planks*5 TIMBER2=timber*2 COUPLINGS=coupling*4 wait=300 GEARS?>gear_wood*3 SHAFTS?>shaft*5"],
			["No couplings, and then some", "BOILER=coal*4 BOILER.water=20 TIMBER2=timber*2 wait=120 SHAFTS?0 COUPLINGS=coupling*2 wait=60 SHAFTS?shaft*4"], ["Saved", "BOILER=coal*4 BOILER.water=20 TIMBER=timber*4 PLANKS=planks*5 wait=100 save wait=200 GEARS?>gear_wood*3"]]},
	"BP-216": {"name": "Steambridge water supply", "tier": 19, "family": "fluids", "sort": "site", "with": ["water_intake", "steam_pump", "check_valve", "water_tank", "boiler"], "purpose": "A steam pump lifts river water into tanks and fills its own boiler from them.",
		"use": ["Water for a whole works from one river", "The first line of pipes"], "limits": "Pour the first ten litres into the funnel: without water no steam, without steam no water. It stops when the coal is used up and holds what it has.",
		"text": """
			ground river
			put water_intake INTAKE 0 0
			put steam_pump PUMP 0 1 south
			put check_valve ONEWAY 0 2 south
			put water_tank TANK 0 3
			put water_tank TANK2 0 4
			put water_tank TANK3 1 4
			put steam_pipe - 1 1 east
			put boiler BOILER 2 1 west
			put fill_funnel FUNNEL 2 0
			put fluid_junction - 2 2
			put water_pipe - 1 3 east
			put fluid_junction - 2 3
			put hopper - 3 1 west
			put crate COAL 4 1
			""",
		"tests": [["From ten litres to three hundred", "FUNNEL.water=10 COAL=coal*20 wait=600 TANK.water?>130 TANK2.water?>90 TANK3.water?>70 BOILER.water?>5 BOOK.drawn_water?>0.3"], ["Without a fire", "FUNNEL.water=10 wait=60 TANK.water?0 COAL=coal*6 wait=300 TANK.water?>50"],
			["The fire goes out and the water stays", "FUNNEL.water=10 COAL=coal*1 wait=600 TANK.water?>20 save wait=60 TANK.water?>20"]]},
	"BP-217": {"name": "Compact steam workshop", "tier": 19, "family": "production", "sort": "site", "with": ["boiler", "steam_engine", "sawmill", "lathe", "trip_hammer"], "purpose": "One boiler, one engine and one shaft for a saw, a lathe and a hammer: the smallest works that stands anywhere.",
		"use": ["Far from any river", "The first works with a fire of its own"], "limits": "The engine gives 480 W, enough for these three and no more. Its tank lasts for hours, the coal in its box for a shift.",
		"text": """
			put crate COAL 0 2
			put hopper - 1 2 east
			put boiler BOILER 2 2 east
			put water_tank TANK 2 3
			put fill_funnel FUNNEL 2 4
			put steam_engine ENGINE 4 2 east
			put junction LINE 5 2
			put shaft - 6 2 east
			fill shaft 7 2 8 2 east
			put junction - 9 2
			put crate WOOD 3 3
			put hopper - 4 3 east
			put sawmill SAW 5 3 south recipe=planks
			put hopper - 6 3 east
			put crate PLANKS 7 3
			put hopper - 8 3 east
			put lathe LATHE 9 3 south recipe=turn_blank
			put hopper - 10 3 east
			put crate BLANKS 11 3
			put crate METAL 7 1
			put hopper - 8 1 east
			put trip_hammer HAMMER 9 1 north recipe=press_iron
			put hopper - 10 1 east
			put crate PLATES 11 1
			""",
		"tests": [["Everything at once", "TANK.water=150 COAL=coal*20 WOOD=wood*12 METAL=refined_iron*8 wait=400 PLATES?>iron_plate*5 BLANKS?>gear_blank*8 BOOK.fuel?>800 ENGINE.rpm?>40"], ["No fire, no work", "TANK.water=150 WOOD=wood*12 wait=60 PLANKS?0 COAL=coal*20 wait=200 BLANKS?>gear_blank*3"],
			["The steam is shut off", "TANK.water=150 COAL=coal*20 WOOD=wood*12 wait=120 ENGINE.on=0 wait=200 SAW.rpm?0 ENGINE.on=1 wait=200 BLANKS?>gear_blank*5"], ["Saved", "TANK.water=150 COAL=coal*20 WOOD=wood*12 wait=120 save wait=200 BLANKS?>gear_blank*5"]]},
	"BP-218": {"name": "Steam-driven cement plant", "tier": 19, "family": "production", "sort": "site", "with": ["crusher", "ball_mill", "industrial_kiln", "concrete_mixer", "steam_engine"], "purpose": "Limestone and clay in, wet concrete out: crushed, ground, burnt, ground again and mixed.",
		"use": ["Before foundations for engines and furnaces are cast"], "limits": "Two engines, each with its own shaft: the left one crushes and grinds, the right one grinds cement and mixes. Clay and the coal for the kiln go into the box RAW, sand and gravel into the box CEMENT. Take the concrete away while it is wet or let a belt carry it to a site.",
		"text": """
			put boiler BOILER1 0 2 south
			put water_tank TANK1 0 1
			put hopper - 1 2 west
			put crate COAL1 2 2
			put steam_engine ENGINE1 1 3 east
			put junction LINE 2 3
			fill shaft 3 3 5 3 east
			put junction - 6 3
			put junction - 14 3
			fill shaft 15 3 17 3 east
			put junction LAST 18 3
			put steam_engine ENGINE2 19 3 west
			put boiler BOILER2 20 2 south
			put water_tank TANK2 20 1
			put hopper - 19 2 east
			put crate COAL2 18 2
			put crate LIMESTONE 0 4
			put hopper - 1 4 east
			put crusher CRUSHER 2 4 south recipe=crushed_limestone
			put hopper - 3 4 east
			put crate RAW 4 4
			put hopper - 5 4 east
			put ball_mill MILL 6 4 south recipe=raw_cement_mix
			put hopper - 7 4 east
			put crate MIX 8 4
			put hopper - 9 4 east
			put industrial_kiln KILN 11 4 east recipe=clinker
			put crate CLINKER 12 4
			put hopper - 13 4 east
			put ball_mill MILL2 14 4 south recipe=cement
			put hopper - 15 4 east
			put crate CEMENT 16 4
			put hopper - 17 4 east
			put concrete_mixer MIXER 18 4 south recipe=wet_concrete
			put water_tank TANK3 19 4
			put crate CONCRETE 18 5
			put crate COAL3 11 6
			put hopper - 11 5 north
			""",
		"tests": [["From stone to concrete", "TANK1.water=150 TANK2.water=150 TANK3.water=200 COAL1=coal*20 COAL2=coal*20 COAL3=coal*20 LIMESTONE=limestone*12 RAW=clay*8 CEMENT=sand*20+gravel*30 wait=700 CONCRETE?>wet_concrete*20"],
			["Without clay", "TANK1.water=150 TANK2.water=150 COAL1=coal*20 COAL2=coal*20 COAL3=coal*20 LIMESTONE=limestone*12 wait=200 CLINKER?0 RAW?>crushed_limestone*2 RAW=clay*8 wait=300 CEMENT?>cement*3"],
			["Saved", "TANK1.water=150 TANK2.water=150 TANK3.water=200 COAL1=coal*20 COAL2=coal*20 COAL3=coal*20 LIMESTONE=limestone*12 RAW=clay*8 CEMENT=sand*20+gravel*30 wait=250 save wait=450 CONCRETE?>wet_concrete*10"]]},
	"BP-219": {"name": "Industrial foundation site", "tier": 19, "family": "production", "sort": "site", "with": ["concrete_mixer", "conveyor", "boiler", "steam_crank"], "purpose": "Mixes concrete and lets a belt pour it into the formwork: six cells of foundation without a single bucket.",
		"use": ["The bed for the first big engine", "Longer beds: draw the field wider and move the belt on"], "limits": "The place of the slab is marked when the plan is built. Formwork, cages, smoothing and stripping stay the work of your hands, and curing takes its time.",
		"text": """
			put crate COAL 0 0
			put hopper - 1 0 east
			put boiler BOILER 2 0 east
			put water_tank TANK 2 1
			put steam_engine ENGINE 4 0 east
			put junction - 5 0
			fill shaft 6 0 7 0 east
			put junction - 8 0
			put shaft - 8 1 south
			put crate DRY 3 1
			put hopper - 4 1 east
			put concrete_mixer MIXER 5 1 south recipe=wet_concrete
			put water_tank TANK2 6 1
			put conveyor BELT1 5 2 east
			put conveyor BELT2 6 2 east
			put conveyor BELT3 7 2 east
			put conveyor BELT4 8 2 east
			form reinforced_foundation SLAB 9 1 10 3
			""",
		"tests": [["From sand to a slab that stands", "TANK.water=150 TANK2.water=200 COAL=coal*20 DRY=cement*12+sand*24+gravel*36 SLAB.form=1 SLAB.bars=1 wait=300 SLAB.poured?12 SLAB.stands?0 SLAB.smooth=1 wait=40 SLAB.strip=1 SLAB.stands?1"],
			["Nothing flows without formwork", "TANK.water=150 TANK2.water=200 COAL=coal*20 DRY=cement*12+sand*24+gravel*36 wait=100 SLAB.poured?0 SLAB.form=1 SLAB.bars=1 wait=200 SLAB.poured?12"],
			["Saved while it is poured", "TANK.water=150 TANK2.water=200 COAL=coal*20 DRY=cement*12+sand*24+gravel*36 SLAB.form=1 SLAB.bars=1 wait=80 save wait=250 SLAB.poured?12"]]},
	"BP-220": {"name": "Steel production workshop", "tier": 19, "family": "production", "sort": "site", "with": ["crusher", "blast_furnace", "steel_furnace", "rolling_mill"], "purpose": "Ore, limestone and coke in, steel plate out: crushed, smelted, refined and rolled in one row.",
		"use": ["Plate for tubes, casings and gears", "Set the mill to rods or girders with the same row"], "limits": "The right end of its shaft wants a kilowatt. Coke goes into the box BURDEN, coal or coke for the steel into the box IRON. Slag gathers beside the iron, take it out.",
		"text": """
			fill heavy_foundation 8 2 9 3
			fill heavy_foundation 12 2 13 3
			fill heavy_foundation 16 2 16 3
			fill foundation 0 0 16 1
			fill foundation 0 2 7 7
			fill foundation 10 2 11 7
			fill foundation 14 2 15 3
			fill foundation 17 2 21 3
			fill foundation 8 4 9 7
			put crate ORE 2 2
			put hopper - 3 2 east
			put crusher CRUSHER 4 2 south recipe=crushed_iron_ore
			put hopper - 5 2 east
			put crate BURDEN 6 2
			put hopper - 7 2 east
			put blast_furnace BLAST 9 2 east recipe=smelt_crushed
			put crate IRON 10 2
			put hopper - 11 2 east
			put steel_furnace STEEL 13 2 east recipe=steel_ingot
			put crate INGOTS 14 2
			put hopper - 15 2 east
			put rolling_mill MILL 16 2 south recipe=steel_plate
			put hopper - 17 2 east
			put crate PLATES 18 2
			put junction FIRST 4 1
			fill shaft 2 1 3 1 east
			put pulley BELT1 1 1 east
			fill shaft 5 1 15 1 east
			put junction LAST 16 1
			put pulley BELT2 1 6 east
			belt BELT1 BELT2
			fill shaft 2 6 5 6 east
			put junction - 6 6
			put crate LIMESTONE 4 5
			put hopper - 5 5 east
			put crusher CRUSHER2 6 5 north recipe=crushed_limestone
			put splitter - 6 4 north
			put chute - 6 3 north
			fill chute 7 4 9 4 east
			put chute - 10 4 north
			put chute - 10 3 north
			trial
			fill heavy_foundation 17 0 21 1
			put industrial_engine ENGINE 17 1 west set=3
			put industrial_boiler BOILER 20 1 west
			""",
		"tests": [["From ore to plate", "ORE=iron_ore*24 LIMESTONE=limestone*8 BURDEN=coke*60 IRON=coal*20 BOILER=coal*20 BOILER.water=120 wait=800 PLATES?>steel_plate*7 INGOTS?>slag*1"],
			["The coke runs out", "ORE=iron_ore*24 LIMESTONE=limestone*8 IRON=coal*20 BOILER=coal*20 BOILER.water=120 wait=200 PLATES?0 BURDEN=coke*60 wait=500 PLATES?>steel_plate*2"],
			["Saved", "ORE=iron_ore*24 LIMESTONE=limestone*8 BURDEN=coke*60 IRON=coal*20 BOILER=coal*20 BOILER.water=120 wait=300 save wait=500 PLATES?>steel_plate*7"]]},
	"BP-221": {"name": "Industrial mining station", "tier": 19, "family": "production", "sort": "site", "with": ["industrial_drill", "boiler", "steam_engine", "crate_large"], "purpose": "An engine drills iron ore out of a deposit into a store of its own and stops when that is full.",
		"use": ["The first link of every chain of metal", "Any other deposit: turn the drill to it and choose what it digs"], "limits": "The drill's front has to reach the deposit. A deposit is finite, in the end the drill stands. The store holds what its limit says.",
		"params": {"limit": [40, 10, 600, "Store"]},
		"text": """
			patch iron_ore 7 1
			put crate COAL 0 1
			put hopper - 1 1 east
			put boiler BOILER 2 1 east
			put water_tank TANK 2 2
			put steam_engine ENGINE 4 1 east
			put shaft LINE 5 1 east
			put industrial_drill DRILL 7 1 east
			put crate_large STORE 8 1 limit={limit}
			""",
		"tests": [["Ore until the store is full", "TANK.water=150 COAL=coal*20 wait={limit*12+60} STORE?iron_ore*{limit}"], ["No steam", "TANK.water=150 wait=30 STORE?0 COAL=coal*20 wait=120 STORE?>iron_ore*3"], ["Saved", "TANK.water=150 COAL=coal*20 wait=100 save wait={limit*12} STORE?iron_ore*{limit}"]]},
	"BP-222": {"name": "Industrial steam power plant", "tier": 19, "family": "energy", "sort": "site", "with": ["industrial_boiler", "industrial_engine", "condenser", "steam_pump"], "purpose": "Two kilowatts at the shaft, and the steam comes back as water: boiler, engine, condenser and a pump between them.",
		"use": ["The line shaft of a big hall", "Before an alternator"], "limits": "Its governor holds 150 turns a minute. The tank makes good what the condenser does not win back. Hang more on the shaft than it has and it slows down, nothing breaks.",
		"text": """
			fill heavy_foundation 0 1 9 5
			put crate COAL 0 4
			put hopper - 1 4 east
			put industrial_boiler BOILER 3 4 east
			put steam_main_junction STEAM 4 4
			put industrial_engine ENGINE 7 4 east set=3
			put tachometer SHAFT 8 4 east
			put condenser CONDENSER 5 3
			put radiator - 5 2
			put radiator - 6 3
			put steam_pump PUMP 4 3 west
			put fluid_junction - 3 3
			put water_tank TANK 3 2
			put fill_funnel FUNNEL 3 1
			trial
			fill heavy_foundation 10 4 17 4
			put industrial_flywheel - 9 4 east
			fill load 10 4 17 4 east
			""",
		"tests": [["Holds its speed under load and wins water back", "COAL=coal*20 TANK.water=190 BOILER.water=120 wait=400 SHAFT.rpm?>140 SHAFT.rpm?<160 BOOK.shaft_from_steam?>50 BOOK.condensed?>0 BOOK.fuel?>1000"],
			["The steam is shut off and comes back", "COAL=coal*20 TANK.water=190 BOILER.water=120 wait=250 SHAFT.rpm?>140 ENGINE.on=0 wait=200 SHAFT.rpm?<20 ENGINE.on=1 wait=200 SHAFT.rpm?>140"], ["Saved", "COAL=coal*20 TANK.water=190 BOILER.water=120 wait=200 save wait=150 SHAFT.rpm?>140"]]},
	"BP-223": {"name": "DC workshop power network", "tier": 19, "family": "energy", "sort": "site", "with": ["dc_generator", "fuse_box", "energy_meter", "dc_motor"], "purpose": "120 volts direct from one shaft: fuses, a meter and two motors that saw and turn wherever a cable reaches.",
		"use": ["The first hall whose machines need no line shaft", "Behind the engine of a compact works"], "limits": "The generator wants 150 turns a minute and gives 1.5 kilowatts; the engine with its governor stands behind it. Two motors run well on it, a third heavy one blows the fuses.",
		"text": """
			fill concrete_foundation 0 1 0 2
			put dc_generator GENERATOR 0 2 north
			put fuse_box FUSES 3 2
			put energy_meter METER 5 2
			put voltmeter VOLTS 5 0
			put wall_terminal BAR 7 2
			cable reinforced_cable GENERATOR FUSES line
			cable reinforced_cable FUSES load METER line
			cable reinforced_cable METER load BAR
			cable insulated_cable BAR VOLTS
			put crate WOOD 8 1
			put hopper - 9 1 east
			put sawmill SAW 10 1 south recipe=planks
			put dc_motor MOTOR1 10 0 south
			put hopper - 11 1 east
			put crate PLANKS 12 1
			put hopper - 13 1 east
			put lathe LATHE 14 1 south recipe=turn_blank
			put dc_motor MOTOR2 14 0 south
			put hopper - 15 1 east
			put crate BLANKS 16 1
			cable insulated_cable BAR MOTOR1
			cable insulated_cable BAR MOTOR2
			trial
			fill heavy_foundation 0 3 1 9
			put industrial_boiler BOILER 0 6 north
			put industrial_engine ENGINE 0 3 north set=3
			""",
		"tests": [["Planks and blanks on 120 volts", "BOILER=coal*20 BOILER.water=120 WOOD=wood*10 wait=300 VOLTS.volts?>100 VOLTS.volts?<130 BLANKS?>gear_blank*19 BOOK.current_used?>1"],
			["The engine is stopped and started again", "BOILER=coal*20 BOILER.water=120 wait=60 ENGINE.on=0 wait=120 WOOD=wood*4 wait=60 BLANKS?0 VOLTS.volts?<5 ENGINE.on=1 wait=150 BLANKS?gear_blank*8"], ["Saved", "BOILER=coal*20 BOILER.water=120 WOOD=wood*10 wait=60 save wait=240 BLANKS?>gear_blank*19"]]},
	"BP-224": {"name": "AC industrial power station", "tier": 19, "family": "energy", "sort": "site", "with": ["industrial_boiler", "steam_turbine", "turbo_alternator", "main_breaker", "busbar"], "purpose": "Up to three turbines on one alternator: 400 volts on three wires, fifty times a second.",
		"use": ["Behind every works with motors", "Other works of this book are tried on it"], "limits": "Spread what it feeds over all three wires: one phase alone sags. Each boiler with its turbine gives 4 kW, the alternator carries 12. The tanks last for hours, longer with a line from the river. Tie what it feeds to the bar BUS.",
		"params": {"units": [1, 1, 3, "Turbines"]},
		"text": """
			fill heavy_foundation 0 4 10 7
			put crate COAL1 0 6
			put hopper - 1 6 east
			put industrial_boiler BOILER1 3 6 east
			put water_tank TANK1 3 5
			put steam_turbine TURBINE1 6 6 east set=2
			put junction HUB 7 6
			put turbo_alternator GENERATOR 8 6 east
			fill foundation 11 4 15 7
			put main_breaker BREAKER 11 5 east on=on
			put busbar BUS 14 5
			put frequency_meter HERTZ 14 7
			cable feeder_cable GENERATOR BREAKER line
			cable feeder_cable BREAKER load BUS
			cable reinforced_cable BUS HERTZ
			?units>1 fill heavy_foundation 6 0 8 3
			?units>1 put industrial_boiler BOILER2 7 2 south
			?units>1 put steam_turbine TURBINE2 7 5 south set=2
			?units>1 put water_tank TANK2 8 2
			?units>1 fill foundation 4 1 5 3
			?units>1 put crate COAL2 4 2
			?units>1 put hopper - 5 2 east
			?units>2 fill heavy_foundation 0 9 7 11
			?units>2 put heavy_foundation - 7 8
			?units>2 put industrial_boiler BOILER3 3 10 east
			?units>2 put steam_turbine TURBINE3 6 10 east set=2
			?units>2 put junction - 7 10
			?units>2 fill shaft 7 7 7 9 south
			?units>2 put water_tank TANK3 3 9
			?units>2 put crate COAL3 0 10
			?units>2 put hopper - 1 10 east
			trial
			put resistance_furnace LOAD1 17 4 recipe=refined_iron
			put resistance_furnace LOAD2 17 5 recipe=refined_iron
			put resistance_furnace LOAD3 17 6 recipe=refined_iron
			cable reinforced_cable BUS "L1-L2" LOAD1
			cable reinforced_cable BUS "L2-L3" LOAD2
			cable reinforced_cable BUS "L3-L1" LOAD3
			""",
		"tests": [["?units=1 Fifty times a second", "TANK1.water=190 COAL1=coal*20 BOILER1.water=120 wait=200 LOAD1=iron_ore*20 wait=70 HERTZ.volts?>360 HERTZ.hz?>47 LOAD1.watts?>3500 LOAD1?>refined_iron*0"], ["?units=2 Two turbines", "TANK1.water=190 COAL1=coal*20 BOILER1.water=120 TANK2.water=190 COAL2=coal*20 BOILER2.water=120 wait=200 LOAD1=iron_ore*20 LOAD2=iron_ore*20 wait=70 HERTZ.volts?>360 HERTZ.hz?>47 LOAD1.watts?>3500 LOAD1?>refined_iron*0"], ["?units=3 Three turbines", "TANK1.water=190 COAL1=coal*20 BOILER1.water=120 TANK2.water=190 COAL2=coal*20 BOILER2.water=120 TANK3.water=190 COAL3=coal*20 BOILER3.water=120 wait=200 LOAD1=iron_ore*20 LOAD2=iron_ore*20 LOAD3=iron_ore*20 wait=70 HERTZ.volts?>360 HERTZ.hz?>47 LOAD1.watts?>3500 LOAD1?>refined_iron*0"],
			["The breaker opens", "TANK1.water=190 COAL1=coal*20 BOILER1.water=120 wait=200 HERTZ.volts?>380 BREAKER.on=0 wait=5 HERTZ.volts?0"]]},
	"BP-225": {"name": "Transformer distribution substation", "tier": 19, "family": "energy", "sort": "site", "with": ["step_down_transformer", "lighting_transformer", "main_breaker", "isolator", "grounding_rod"], "purpose": "Takes 3300 volts from a far line and hands on 400 volts for motors and 230 for tools, each behind a breaker of its own.",
		"use": ["At the edge of a works that is far from its power station", "Behind BP-224 with a step-up transformer there"], "limits": "The isolator is opened only when nothing runs. 230 volts come from two of the three wires, up to 3 kVA. Both earth rods belong to it.",
		"text": """
			fill reinforced_foundation 2 0 3 0
			put isolator GATE 0 0 on=on
			put step_down_transformer TRAFO 2 0
			put grounding_rod EARTH 2 2
			put main_breaker BREAKER 5 0 on=on
			put busbar BUS 8 0
			put motor_breaker OUT400 10 0 on=on
			put lighting_transformer SMALL 8 2
			put line_breaker OUT230 10 2 on=on
			put energy_meter METER 12 2
			cable armoured_cable GATE load TRAFO "3300 V"
			cable feeder_cable TRAFO "400 V" BREAKER line
			cable feeder_cable BREAKER load BUS
			cable three_core_cable BUS OUT400 line
			cable reinforced_cable BUS "L1-L2" SMALL "400 V"
			cable reinforced_cable SMALL "230 V" OUT230 line
			cable reinforced_cable OUT230 load METER line
			trial
			site POWER BP-224 0 14
			fill reinforced_foundation 15 14 16 14
			put step_up_transformer UP 15 14
			put grounding_rod - 15 12
			put distribution_pole POLE1 13 12
			put distribution_pole POLE2 0 4
			cable feeder_cable POWER:BUS UP "400 V"
			cable overhead_line UP "3300 V" POLE1
			cable overhead_line POLE1 POLE2
			cable overhead_line POLE2 GATE line
			put three_phase_motor MOTOR 15 0
			fill concrete_foundation 14 0 15 0
			fill load 16 0 23 0 east
			cable three_core_cable OUT400 load MOTOR
			put arc_floodlight LAMP1 14 2
			put arc_floodlight LAMP2 15 3
			cable insulated_cable METER load LAMP1
			cable insulated_cable METER load LAMP2
			""",
		"tests": [["Motor and lamps far from the station", "POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 wait=300 METER.volts?>205 LAMP1.volts?>205 LAMP2.watts?>330 MOTOR.rpm?>130 TRAFO.watts?>0"],
			["A branch is cut off, the other goes on", "POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 wait=300 OUT400.on=0 wait=60 MOTOR.rpm?<5 LAMP1.volts?>205 OUT400.on=1 wait=60 MOTOR.rpm?>130"],
			["Isolated", "POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 wait=300 BREAKER.on=0 wait=2 GATE.on=0 wait=30 LAMP1.volts?0 TRAFO.watts?0"]]},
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
	"BP-227": {"name": "River power facility", "tier": 19, "family": "energy", "sort": "site", "with": ["hydro_turbine", "steel_gears", "dc_generator", "battery_rack"], "purpose": "A propeller in the stream, gears and a generator: current by day and night for nothing but the river.",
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
		"tests": [["Ore in, clean ore out", "POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 TANK.water=200 wait=200 ORE=iron_ore*24 wait=120 CLEAN?>iron_concentrate*11"]]},
}
