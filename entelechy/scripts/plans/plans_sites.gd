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
	"BP-219": {"name": "Industrial foundation site", "tier": 19, "family": "production", "sort": "site", "with": ["concrete_mixer", "conveyor", "boiler", "steam_engine"], "purpose": "Mixes concrete and lets a belt pour it into the formwork: six cells of foundation without a single bucket.",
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
			["The raw tank is empty: no pump runs dry", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=300 MAINS.on=1 TANK.water?>{low} FLOAT.set=0 SOURCE.water=5 TANK.water={low} wait=1 CPU.PUMP1?0 wait=400 TANK.water?>{low+20}"], ["The mains fail and come back", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=100 MAINS.on=0 wait=60 PUMP1.rpm?<2 VALVE.volts?0 MAINS.on=1 wait=500 TANK.water?>{low*2-5}"], ["Saved", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 save wait=400 TANK.water?>{low*2-5}"]]},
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
		"tests": [["A wish is done by a real pump", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ROOM.WISH=600 ROOM.SEND^ wait=3 ROOM.ANSWER?2 wait=200 LOCAL.N_LEVEL?>580 LOCAL.N_LEVEL?<640 TANK.water?>110"], ["Outside the limits, or run from beside it", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ROOM.WISH={most+50} ROOM.SEND^ wait=3 ROOM.ANSWER?3 LOCAL.N_TARGET?300 LOCAL.BESIDE=1 ROOM.WISH=600 ROOM.SEND^ wait=3 ROOM.ANSWER?4 LOCAL.N_TARGET?300"],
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
			["Not worth a trip yet", "POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 ORE=ore*{least-1} wait=250 TRACK.train=electric_locomotive+ore_wagon wait={long/3} PORT1.TRAIN?1 STORE?0 ORE=ore*30 wait=300 STORE?>ore*{least-2}"]]},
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
		"tests": [["Ore, plate and frames go from hall to hall", "POWER:TANK1.water=190 POWER:COAL1=coal*60 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*60 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*60 POWER:BOILER3.water=120 wait=250 FIRST:WOOD=wood*14 FIRST:ORE=copper_ore*4 RAIL:TRACK.train=electric_locomotive+ore_wagon RAIL:ORE=iron_ore*40 STEEL:PLATES=steel_plate*2 SHOP:PARTS=i_beam*12+steel_bolt*12 SHOP:CPU.ON=1 CARRIER.ON=1 wait=600 STORE:CLERK.STORED?>3 STEEL:PLATES?steel_plate*0 STEEL:ORE?>iron_ore*10 OFFICE.LOADS?>2 FIRST:METAL?>refined_copper*1"],
			["The current goes while everything is under way", "POWER:TANK1.water=190 POWER:COAL1=coal*60 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*60 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*60 POWER:BOILER3.water=120 wait=250 FIRST:WOOD=wood*14 FIRST:ORE=copper_ore*4 RAIL:TRACK.train=electric_locomotive+ore_wagon RAIL:ORE=iron_ore*40 STEEL:PLATES=steel_plate*2 SHOP:PARTS=i_beam*12+steel_bolt*12 SHOP:CPU.ON=1 CARRIER.ON=1 wait=150 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=530 STORE:CLERK.STORED?>3 STEEL:PLATES?steel_plate*0 STEEL:ORE?>iron_ore*10"]]},
}
