# Era II: machines and network parts

Written by `entelechy/tests/gitbook.gd` from the game's registries. Do not edit by hand. 62 entries.

| Name | Id | Stage | Group | Base class | Inertia kg·m² | Friction N·m | Steam W | Recipes | What for |
|---|---|---|---|---|---|---|---|---|---|
| [Ball mill](../gitbook/items/manufacturing/ball_mill.md) | `ball_mill` | 14 | Processing | 0 | 6.0 | 1.2 | - | 10 | A drum of iron balls. Grinds limestone and clay into raw mix, and clinker into cement. |
| [Concrete mixer](../gitbook/items/manufacturing/concrete_mixer.md) | `concrete_mixer` | 15 | Processing | 0 | 3.0 | 1.0 | - | 3 | Turns cement, sand, gravel and water into wet concrete. Pour water in or lead a pipe to its side. |
| [Industrial concrete mixer](../gitbook/items/manufacturing/concrete_mixer_2.md) | `concrete_mixer_2` | 19 | Processing | 1 | 9.0 | 2.0 | - | 2 | Double batches, 240 litres of its own water. Feed it by belt and let a belt carry the concrete to the site. |
| [Concrete block machine](../gitbook/items/manufacturing/block_machine.md) | `block_machine` | 15 | Processing | 0 | 2.0 | 1.0 | - | 3 | Presses and cures concrete blocks and precast slabs. |
| [Industrial kiln](../gitbook/items/thermal/industrial_kiln.md) | `industrial_kiln` | 14 | Processing | 0 | - | - | - | 9 | Burns raw mix to clinker, and fires bricks, insulators and coke by the load. Four times the fire of a brick kiln. |
| [Industrial furnace](../gitbook/items/thermal/industrial_furnace.md) | `industrial_furnace` | 17 | Processing | 2 | - | - | - | 5 | Melts washed iron, copper, tin and bronze four at a time. Needs a reinforced foundation. |
| [Blast furnace](../gitbook/items/thermal/blast_furnace.md) | `blast_furnace` | 16 | Processing | 3 | - | - | - | 2 | Ore, coke and limestone go in, cast iron and slag come out. Burns coke or charcoal only. Needs a heavy foundation. |
| [Steel furnace](../gitbook/items/thermal/steel_furnace.md) | `steel_furnace` | 16 | Processing | 2 | - | - | - | 3 | Burns the carbon out of cast iron until steel is left. Also melts scrap. |
| [Foundry](../gitbook/items/thermal/foundry.md) | `foundry` | 16 | Processing | 0 | - | - | - | 10 | Pours iron and bronze into sand moulds. Needs a casting frame built in and fresh foundry sand. |
| [Ore crusher](../gitbook/items/manufacturing/ore_crusher.md) | `ore_crusher` | 16 | Processing | 1 | 14.0 | 2.5 | - | 4 | Jaws for four pieces at a time. Wants the torque of an engine. |
| [Ore washer](../gitbook/items/manufacturing/ore_washer.md) | `ore_washer` | 16 | Processing | 0 | 1.5 | 0.8 | - | 3 | Water carries the stone away and leaves the heavy ore. Uses four litres a run. |
| [Rolling mill](../gitbook/items/manufacturing/rolling_mill.md) | `rolling_mill` | 16 | Processing | 1 | 18.0 | 3.0 | - | 17 | Rolls hot ingots into plate, sheet, rod, rebar and girders. Heavy work: 35 N·m and more. |
| [Industrial press](../gitbook/items/manufacturing/industrial_press.md) | `industrial_press` | 19 | Processing | 2 | 30.0 | 3.0 | - | 15 | A flywheel and a crank press casings and brackets out of sheet in one stroke. |
| [Precision lathe](../gitbook/items/manufacturing/precision_lathe.md) | `precision_lathe` | 18 | Processing | 1 | 3.0 | 1.0 | - | 10 | Turns spindles, bushings and valves to a hair. |
| [Milling machine](../gitbook/items/manufacturing/milling_machine.md) | `milling_machine` | 18 | Processing | 1 | 3.0 | 1.0 | - | 10 | Cuts gears. Machined gears from castings, precision gears from solid steel. |
| [Drill press](../gitbook/items/manufacturing/drill_press.md) | `drill_press` | 19 | Processing | 0 | 1.5 | 0.8 | - | 3 | Drills flanges and mounting plates. |
| [Industrial saw](../gitbook/items/manufacturing/industrial_saw.md) | `industrial_saw` | 19 | Processing | 0 | 4.0 | 1.2 | - | 5 | Cuts plate and rebar, and logs with less waste. |
| [Wire mill](../gitbook/items/manufacturing/wire_mill.md) | `wire_mill` | 17 | Processing | 0 | 3.0 | 1.0 | - | 8 | Draws copper and steel through a row of dies. |
| [Winding machine](../gitbook/items/manufacturing/winding_machine.md) | `winding_machine` | 18 | Processing | 0 | 1.2 | 0.6 | - | 6 | Winds coils evenly, the thick ones too. |
| [Pipe former](../gitbook/items/manufacturing/pipe_former.md) | `pipe_former` | 17 | Processing | 0 | 4.0 | 1.4 | - | 3 | Rolls plate into tube and closes the seam. |
| [Fastener machine](../gitbook/items/manufacturing/fastener_machine.md) | `fastener_machine` | 19 | Processing | 0 | 2.5 | 1.0 | - | 7 | Heads and threads bolts, nuts, rivets and nails. |
| [Industrial assembler](../gitbook/items/manufacturing/industrial_assembler.md) | `industrial_assembler` | 19 | Processing | 1 | 8.0 | 2.0 | - | 86 | Puts three kinds of parts together: bearings, frames, shafts, belts, cages and rotors. |
| [Steam drill](../gitbook/items/mining/steam_drill.md) | `steam_drill` | 20 | Processing | 0 | - | - | 600.0 | 12 | Drills an open patch with steam alone, no shaft needed. Shows what the patch still holds. |
| [Industrial drill](../gitbook/items/mining/industrial_drill.md) | `industrial_drill` | 20 | Processing | 0 | 10.0 | 3.0 | - | 12 | Two heads, four pieces a run. Its front cell has to reach the patch. |
| [Quarry machine](../gitbook/items/mining/quarry_machine.md) | `quarry_machine` | 20 | Processing | 0 | 12.0 | 3.0 | - | 3 | Breaks stone, limestone and gravel, six pieces a run. Not for ore. |
| [Industrial boiler](../gitbook/items/thermal/industrial_boiler.md) | `industrial_boiler` | 17 | Steam | 3 | - | - | - | 0 | Six small boilers in one: 14 400 W of steam. Water goes in at the side, steam leaves at the front. Needs a heavy foundation. |
| [Steam main](../gitbook/items/thermal/steam_main.md) | `steam_main` | 17 | Steam | 0 | - | - | - | 0 | Wide insulated pipe. Carries six times as much as a steam pipe. |
| [Steam main junction](../gitbook/items/thermal/steam_main_junction.md) | `steam_main_junction` | 17 | Steam | 0 | - | - | - | 0 | Branches or turns a steam main. |
| [Isolation valve](../gitbook/items/thermal/isolation_valve.md) | `isolation_valve` | 17 | Steam | 0 | - | - | - | 0 | Shuts a steam main, so that a part of it can be worked on. |
| [Steam accumulator](../gitbook/items/thermal/steam_accumulator.md) | `steam_accumulator` | 17 | Steam | 1 | - | - | - | 0 | Stores 600 kJ for the moment when everything starts at once. It makes no steam. |
| [Condenser](../gitbook/items/thermal/condenser.md) | `condenser` | 17 | Steam | 0 | - | - | - | 0 | Stands against an engine or turbine and turns its exhaust back into water, up to 6 kW, and 6 kW more for each radiator on it. |
| [Radiator](../gitbook/items/thermal/radiator.md) | `radiator` | 17 | Steam | 0 | - | - | - | 0 | Gives heat to the air. Put it against a condenser. |
| [Heat exchanger](../gitbook/items/thermal/heat_exchanger.md) | `heat_exchanger` | 17 | Steam | 0 | - | - | - | 0 | Put its back against a kiln or furnace: the heat that would be lost boils water into steam. The two never mix. |
| [Pyrometer](../gitbook/items/instrumentation/thermometer.md) | `thermometer` | 17 | Steam | 0 | - | - | - | 0 | Reads the temperature of the furnace, kiln or boiler it stands against. |
| [Industrial tank](../gitbook/items/fluids/industrial_tank.md) | `industrial_tank` | 17 | Water | 1 | - | - | - | 0 | Holds 2000 litres. Put it high and it gives pressure by itself. |
| [Industrial pump](../gitbook/items/fluids/industrial_pump.md) | `industrial_pump` | 17 | Water | 0 | 6.0 | 1.2 | - | 0 | Three litres a turn, up to 25 m high, from the back to the front. |
| [Steam pump](../gitbook/items/fluids/steam_pump.md) | `steam_pump` | 17 | Water | 0 | - | - | - | 0 | Lifts water with steam alone: 0.6 litres a second, for 600 W of steam at 20 m. |
| [Check valve](../gitbook/items/fluids/check_valve.md) | `check_valve` | 17 | Water | 0 | - | - | - | 0 | Lets water pass to the front and never back. |
| [Drain valve](../gitbook/items/fluids/drain_valve.md) | `drain_valve` | 17 | Water | 0 | - | - | - | 0 | Opens a water line onto the ground, to empty it. |
| [Water meter](../gitbook/items/instrumentation/water_meter.md) | `water_meter` | 17 | Water | 0 | - | - | - | 0 | Shows how full a line is, its height of pressure and how much passes. |
| [Industrial steam engine](../gitbook/items/power/industrial_engine.md) | `industrial_engine` | 18 | Power | 3 | 60.0 | 2.0 | - | 0 | 2400 W from 10 kW of steam. Needs a heavy foundation. [T] sets its governor, which holds a steady speed. |
| [Steam turbine](../gitbook/items/power/steam_turbine.md) | `steam_turbine` | 18 | Power | 3 | 40.0 | 1.5 | - | 0 | 4500 W at 300 rpm from 14 kW of steam. Fast and thrifty, and weak when it stands still. [T] sets its governor. |
| [Industrial motor](../gitbook/items/power/industrial_motor.md) | `industrial_motor` | 18 | Power | 0 | 3.0 | 0.4 | - | 0 | 750 W at the shaft from 48 V. Sets a machine free from the line shaft. |
| [Industrial dynamo](../gitbook/items/power/industrial_dynamo.md) | `industrial_dynamo` | 18 | Electric | 1 | 12.0 | 1.0 | - | 0 | 2400 W at 48 V and 120 rpm. Connect it with reinforced cable: thin cable would burn it all. |
| [Steel shaft](../gitbook/items/power/steel_shaft.md) | `steel_shaft` | 18 | Transmission | 0 | 0.4 | 0.004 | - | 0 | Runs in greased bronze. Twelve times less drag than a wooden shaft. |
| [Heavy reduction gears](../gitbook/items/power/steel_gears.md) | `steel_gears` | 18 | Transmission | 0 | 2.0 | 0.15 | - | 0 | Eighth of the speed, eight times the torque, reversed. Turned around it speeds a wheel up. |
| [Industrial gearbox](../gitbook/items/power/industrial_gearbox.md) | `industrial_gearbox` | 18 | Transmission | 0 | 1.2 | 0.08 | - | 0 | The six ratios of a gearbox with half the drag. |
| [Steel pulley](../gitbook/items/power/steel_pulley.md) | `steel_pulley` | 18 | Transmission | 0 | 1.5 | 0.04 | - | 0 | A reinforced belt between two of them pulls 600 N·m before it slips. |
| [Industrial clutch](../gitbook/items/power/industrial_clutch.md) | `industrial_clutch` | 18 | Control | 0 | 1.0 | 0.05 | - | 0 | Connects and separates shafts under full load, up to 1000 N·m. |
| [Torque limiter](../gitbook/items/power/torque_limiter.md) | `torque_limiter` | 18 | Control | 0 | 0.6 | 0.03 | - | 0 | Slips above 120 N·m, so that one blocked machine does not stop the whole line. |
| [Industrial flywheel](../gitbook/items/power/industrial_flywheel.md) | `industrial_flywheel` | 18 | Control | 1 | 150.0 | 0.2 | - | 0 | Ten times the store of a wooden flywheel. Carries a press through its stroke. |
| [Tachometer](../gitbook/items/instrumentation/tachometer.md) | `tachometer` | 18 | Control | 0 | 0.2 | 0.01 | - | 0 | Sits in a shaft and shows its speed, torque and power on a dial. |
| [Utility pole](../gitbook/items/power/utility_pole.md) | `utility_pole` | 18 | Electric | 0 | - | - | - | 0 | Tall pole. Reinforced cable reaches 16 m between two of them. |
| [Junction box](../gitbook/items/power/junction_box.md) | `junction_box` | 18 | Electric | 0 | - | - | - | 0 | Closed branch point for heavy cable. |
| [Disconnect switch](../gitbook/items/power/disconnect_switch.md) | `disconnect_switch` | 18 | Electric | 0 | - | - | - | 0 | Cuts a heavy line off, so that it can be worked on. |
| [Circuit breaker](../gitbook/items/power/circuit_breaker.md) | `circuit_breaker` | 18 | Electric | 0 | - | - | - | 0 | Opens by itself above 40 A. Click it to set it again. |
| [Distribution panel](../gitbook/items/power/distribution_panel.md) | `distribution_panel` | 18 | Electric | 0 | - | - | - | 0 | Shows supply, demand, delivery and losses of the whole net. |
| [Industrial conveyor](../gitbook/items/logistics/fast_conveyor.md) | `fast_conveyor` | 20 | Logistics | 0 | 1.0 | 1.2 | - | 0 | Steel rollers and a strong belt: twice as fast as a conveyor at the same speed of its shaft. |
| [Industrial corner](../gitbook/items/logistics/fast_corner.md) | `fast_corner` | 20 | Logistics | 0 | 1.0 | 1.4 | - | 0 | Leads an industrial conveyor around a corner. |
| [Bulk inserter](../gitbook/items/logistics/bulk_inserter.md) | `bulk_inserter` | 20 | Logistics | 0 | - | - | 500.0 | 0 | A steam inserter that takes three pieces at a time. |
| [Steel crate](../gitbook/items/logistics/steel_crate.md) | `steel_crate` | 20 | Logistics | 0 | - | - | - | 0 | Holds 1200 items. |
| [Silo](../gitbook/items/logistics/silo.md) | `silo` | 20 | Logistics | 1 | - | - | - | 0 | Holds 4000 pieces of one single item: ore, coal, cement, sand. |
