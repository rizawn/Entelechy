# Defect ledger

Defects of the game found while building and auditing 0.4.0, and the ones the audit goes back to. Faults of test scripts are listed at the end and are not counted. Nothing is deleted here.

| ID | Affected | Severity | Status |
|---|---|---|---|
| D-001 | Drain valve | P2 | closed |
| D-002 | Water meter | P2 | closed |
| D-003 | Factory page, bottlenecks | P2 | closed |
| D-004 | Port adapter | P2 | closed |
| D-005 | Concrete, tool handles, gaps in new models | P3 | closed |
| D-006 | Recipe page of fired goods | P2 | closed in 0.3.6.1 |
| D-007 | Recipe page, scrolling | P3 | closed in 0.3.6.1 |
| D-008 | Belts that end against a pipe or funnel | P2 | closed in 0.3.6 |
| D-009 | Closed world stays in memory | P2 | closed in 0.3.6 |
| D-011 | Ore crusher, refined copper, refined iron: models | P3 | closed |
| D-012 | Condenser: text in the inspector | P2 | closed |
| D-013 | Blast furnace fed by arms or belts | P1 | closed |
| D-014 | Goal of the steam drills: text | P3 | closed |
| D-015 | Recipe book: opening a page | P2 | closed |
| D-016 | Electrical machine just placed: inspector | P2 | closed |
| D-017 | Overload relay: text | P3 | closed |
| D-018 | Moving parts of newer machines | P3 | closed |
| D-019 | Load shedder: hunting | P2 | closed |
| D-020 | Electric train on natural ground | P1 | closed |
| D-010 | Goal "products put into crates" | P3 | open, accepted |
| D-021 | Direct3D 12 on Intel Iris Xe | P1 | closed: the game uses Vulkan |
| D-022 | Oscilloscope and multimeter: script error | P2 | closed before 0.6.0 |
| D-023 | Worlds of Era IV written as format 6 | P1 | closed before 0.6.0 |
| D-024 | Empty computer or controller: error at every save | P3 | closed before 0.6.0 |
| D-025 | One large net made electronics slow | P2 | closed before 0.6.0 |
| D-026 | A new board design was forgotten after the next save | P1 | closed before 0.6.0 |
| D-027 | Some transistor circuits got impossible volts | P1 | closed before 0.6.0 |
| D-028 | A latch of two gates never came to rest after switching on | P2 | closed before 0.6.0 |

## D-001 Drain valve hardly drains
- **Reproduce:** full industrial tank, pipe, drain valve, open it.
- **Expected:** the line runs empty at the rate on the page. **Actual:** the flow became smaller and smaller; a large line never emptied.
- **Cause:** the core lets a vessel leak in proportion to its fill; the valve passed a fixed rate as if the line were full.
- **Changed:** `entelechy/scripts/build/plant_sim.gd`. The leak is worked out from the amount in the line.
- **Retest:** `test_era2_heat :: test_drain_valve_empties_a_line`. **Regression:** `test_steam`, `test_audit_water`, native `test_plant`. Pass.

## D-002 Water meter always shows nothing
- **Reproduce:** water meter in a line with water running through.
- **Expected:** litres a second. **Actual:** 0.
- **Cause:** flow was only kept for steam lines, and only for the network as a whole.
- **Changed:** `plant_sim.gd`. Flow through a group of pipes is summed while the step is made; the meter reads its group.
- **Retest:** `test_era2_heat :: test_water_parts_keep_every_litre`. **Regression:** as D-001. Pass.

## D-003 Bottleneck list blames the wrong thing
- **Reproduce:** a furnace with material and no fuel, or a steam assembler, and the Factory page.
- **Expected:** "no fire", or nothing. **Actual:** "no speed", although these machines have no shaft.
- **Cause:** speed was always read from the shaft.
- **Changed:** `entelechy/scripts/build/factory_stats.gd`.
- **Retest:** `test_era2_works :: test_bottlenecks_name_the_cause`. **Regression:** `test_factory`. Pass.

## D-004 Port adapter without a purpose
- **Reproduce:** craft one and look for a recipe that uses it. **Expected:** a use. **Actual:** none.
- **Cause:** its use was dropped while the recipes were written.
- **Changed:** `entelechy/scripts/core/era_two_recipes.gd`: the silo needs two for its inlets.
- **Retest:** `test_audit :: test_every_item_has_name_picture_text_and_a_purpose`, which found it. **Regression:** `test_items`, `test_era2_recipes`. Pass.

## D-005 Visible faults in new models
- **Reproduce:** pictures of `visual_check`. **Actual:** concrete too bright, tool handle beside the hand, a gap between two parts of a machine.
- **Changed:** materials and Forma sources. **Retest:** pictures again, `visual_check` 570 of 570. Pass.

## D-006 Recipe page empty for fired goods
- **Reproduce:** 0.3.6, Recipes, charcoal or brick. **Actual:** no recipe and an error in the log.
- **Cause:** the page read a field that recipes with heat do not have. **Changed:** recipe page and planner. **Retest:** `test_items :: test_every_item_shows_all_its_recipes`. Pass.

## D-007 Description scrolls together with the list
- **Reproduce:** 0.3.6, Recipes, scroll the pictures. **Cause:** one scroll area for both. **Changed:** two areas. **Retest:** `test_items :: test_recipe_pictures_scroll_without_the_description`. Pass.

## D-008 Belt against a pipe or funnel stays empty
- **Reproduce:** belt whose end faces a pipe, an arm beside the end. **Cause:** a belt only filled when it had a target. **Changed:** belts. **Retest:** `test_limits :: test_a_belt_against_a_pipe_still_fills_for_the_arms`, `test_audit_parts :: test_belts_dock_and_let_go_at_every_machine`. Pass.

## D-009 Closed world stays in memory
- **Reproduce:** open and close a world several times. **Cause:** a reference to the world outlived it. **Retest:** `test_flow :: test_new_game_replaces_the_old_world_without_leaks`; soak of `test_audit_stress`: plus 0 objects. Pass.

## D-010 Crate to crate counts again
- **Reproduce:** let an arm move goods from one crate to another. **Actual:** the goal counts them a second time.
- **Why it stays:** no item is gained and no recipe opens early that could not be reached by the same line; telling "made" from "moved" would need a mark on every single piece.

## D-011 White block inside three models
- **Reproduce:** 1000 machines in `bench.gd -- era2`; the log warns of a surface without a material. In the game: a pale plate in the middle of the ore crusher, pale flicker on the ingots.
- **Cause:** a helper shape in the model sheet had no underscore before its name and was baked along with the model. The two ingots have carried this since 0.3.6.
- **Changed:** `visuals/source/era2_machines.forma`, `visuals/source/items.forma`, three models and icons baked again.
- **Retest:** `test_audit_parts :: test_every_model_surface_has_a_known_material`, new, over every model. **Regression:** `visual_check`. Pass.

## D-012 A working condenser says "wrong port"
- **Reproduce:** industrial engine, condenser beside it as its page says, look at the condenser. Seen in the survival play, stage 18.
- **Expected:** how much water it wins back. **Actual:** "WRONG PORT: Industrial steam engine next to it carries steam, this port carries water", while water came back.
- **Cause:** the condenser has water ports on all sides; the check for ports of different kinds did not know that an engine belongs there.
- **Changed:** `entelechy/scripts/build/plant_sim.gd`, `waste_heat.gd`. A steam pipe against a water port is still reported.
- **Retest:** `test_era2_heat :: test_condenser_wins_water_back`, with a new check. **Regression:** `test_steam` (wrong ports), `test_audit_water`. Pass.

## D-013 A blast furnace cannot be fed without hands
- **Reproduce:** crate with iron concentrate, coke and limestone, steam arm, blast furnace.
- **Expected:** cast iron. **Actual:** "NO FUEL: click it with coke or charcoal" for ever, while coke lay in the crate. Automated steel was impossible. Found when step 31 of the acceptance scenario had no test of its own.
- **Cause:** coke is material and fuel there. The check for a place (`accepts`) stopped at "the tray is full" and never offered the piece to the fire, although `give` would have put it there.
- **Changed:** `entelechy/scripts/build/logistics.gd`. A full tray no longer refuses for the fire, and a cold fire comes before the tray.
- **Retest:** `test_era2_recipes :: test_metal_line_works_by_itself`, new: 24 concentrate become 24 steel ingots, 20 slag beside them, nothing carried by hand. **Regression:** every suite. Pass.

## D-014 The goal says 60 and counts to 30
- **Reproduce:** stage 20, goal "Let steam drills bring up 60 pieces", counter 0/30. Seen on a picture of the survival play.
- **Cause:** the goal counts runs, a run brings two pieces. **Changed:** `entelechy/scripts/core/era_two.gd`: "work 30 runs, 2 pieces each". The amount to do is the same.
- **Retest:** `test_items`, `test_era2_works`. Pass.

## D-015 A click in the recipe book takes 0.4 seconds
- **Reproduce:** page Recipes, click a picture: about 400 ms without a new frame.
- **Cause:** every slot of the page searched all 506 recipes, and the stage of each.
- **Changed:** `entelechy/scripts/core/recipe_db.gd`, `quests.gd`: an index made once. Now 12 ms. The first opening of the page after the start still takes about 0.6 s.
- **Retest:** `test_items`, `test_view`. **Regression:** every suite. Pass.

## D-016 Looking at an electrical machine in the moment it is placed
- **Reproduce:** place a pole or a contactor while the pointer rests on its cell; found by the survival play of 0.5.0, phases 3 and 4. For up to a tenth of a second the inspector asks for a zone that is not sorted yet.
- **Expected:** a text. **Actual:** a script error in the log and an empty line; the game went on.
- **Cause:** a part has no zone until the next step of the circuits.
- **Changed:** `entelechy/scripts/build/circuit_net.gd`: a new part starts with an empty zone.
- **Retest:** `test_era3_use :: test_a_machine_just_placed_can_be_looked_at`, new; it fails without the change. Pass.

## D-017 An overload relay calls itself a fuse
- **Reproduce:** jam a motor behind an overload relay, look at the relay. **Actual:** "FUSE OPEN". **Changed:** `entelechy/scripts/build/circuit_text.gd`: "RELAY OPEN".

## D-018 Newer machines without their moving parts when the classes load in another order
- **Reproduce:** start the game out of a script (`godot -s`) that names the building tables first, place an electric inserter: a script error at every frame, the arm stands still. A normal start of the game was not affected: there the tables are read in the right order.
- **Cause:** the tables of moving parts, sounds and cable hooks copy the entries of the older machine while the classes load; the list of machines could still be empty then.
- **Changed:** `entelechy/scripts/build/building_db.gd`: the list is made when it is first asked for.
- **Retest:** `test_era3_use :: test_a_newer_machine_moves_like_its_older_kind`, new. The survival play from phase 5 on. Pass.

## D-019 Load shedder switched on and off without end when a motor stood behind it
- **Found by:** the survival play, phase F: 78 switchings within minutes, the assembler behind the shedder never ran.
- **Reproduce:** three-phase alternator on an industrial engine, load shedder, electric assembler behind it. Every time the shedder takes the line back, the motor pulls it down to 316 V for about a second, and the shedder lets go at once.
- **Cause:** it let go in the very step in which the line was below 82 %.
- **Changed:** `entelechy/scripts/build/circuits.gd` (`hold`), `entelechy/scripts/core/era_three.gd`: the line has to stay low for 3 seconds. It takes the line back at 90 % instead of 95 %: a working engine set gives 91 to 96 %, so it often never came back.
- **Retest:** `test_era3_control :: test_load_shedder_lets_a_motor_start`, new, and `test_transfer_switch_and_load_shedder`. Survival play phase F.

## D-020 No train could get over a step of the ground
- **Found by:** the survival play, phase G: the first railway laid on real ground. The locomotive rocked in a hollow at 14.4 m and never reached its wagon.
- **Reproduce:** the ground has steps of 25 cm and a rail may be laid over one. A locomotive alone, notch 4, stood still at the first step. All tests before had been on level foundations.
- **Cause:** 4 tonnes and a gear for 6 m/s. The pull at the current a substation gives was a third of what a step needs. In practice the trains never went faster than 2.3 m/s anyway.
- **Changed:** `trains.gd`, `rails.gd`: gear for 3 m/s, 2 tonnes. A train that stands on a steeper place says "TOO STEEP: level the ground under the track". Notch 0 opens the motor circuit: before, a motor pushed on for a moment and the way to stop came out longer. `placement.gd`: masts, platforms and signals may stand one step higher or lower than the track, in whichever order they are built; before only the rail could.
- **Found with it:** an automatic train rolled past the platform behind a step downwards, because the brake (0.9 N/kg) was weaker than the grade, went on to the buffer stop where no wire was left, and stood there for good. The brake has 1.8 N/kg now, and an automatic train turns back where the wire ends.
- **Retest:** `test_rail :: test_a_loaded_train_climbs_a_step_of_the_ground`, new: a full wagon over one step, five in a row refused with the reason; `test_an_automatic_train_stops_beside_a_step_and_turns_where_the_wire_ends`, new. All of `test_rail`. Survival play phase G.

## D-021 The picture dies on Intel Iris Xe with Direct3D 12
- **Found by:** the move to another PC, 2026-12-25: i7-1165G7, Iris Xe, driver 32.0.101.5768 of July 2024. The first integrated graphics this game ever ran on.
- **Reproduce:** `--path entelechy -- --smoke --shots=<folder>` on that PC. After one to three minutes every graphics call fails with 0x887a0005 (device removed). Three runs of three: twice the game went on without a picture, once the process crashed.
- **Cause:** the graphics driver hangs in a compute job and Windows resets it: `LKD_0x141_Tdr:6_IMAGE_igdkmdn64.sys_GEN12LP_DX12COMPUTE_BBHANG`. Which job of the renderer sets it off was not traced.
- **Proof that it is the driver path:** the same check with `--rendering-driver vulkan`: 76 of 76, no error. So were `play_check` (41) and `founder_check` (59).
- **Changed:** `entelechy/project.godot`: `rendering_device/driver.windows` is `vulkan` for everybody. Decided by the Founder on 2026-12-25. The fault of the driver is still there: who starts the game with `--rendering-driver d3d12`, or has no Vulkan, can meet it.
- **Retest:** on the same PC with the setting of the game and no flag, 2026-12-25: `smoke_run` 76 of 76 and `visual_check` 695 of 695, both on Vulkan, no error of the graphics. Before that the electrical works ran for ten minutes with 1000 machines.
- **Not tried:** a newer Intel driver; Vulkan on the RTX 5060, where all earlier versions ran with Direct3D 12; a PC without Vulkan.

## D-022 Oscilloscope and multimeter raised a script error
- **Found by:** the survival play of Era IV, phase 2, at the first look through the oscilloscope.
- **Reproduce:** put the instrument on the bench and open its page before its probes have read anything.
- **Expected:** an empty screen. **Actual:** "Out of bounds get index '0' (on base: 'Array')", the page stayed blank that time.
- **Cause:** the page drew a line for every probe, whether there was a reading for it or not.
- **Changed:** `entelechy/scripts/ui/instruments.gd`: only what has been read is drawn; before that it says "The probes have seen nothing yet".
- **Retest:** `lab_check` in a window, survival phase 2 from the start.

## D-023 Worlds of Era IV were written as format 6
- **Found by:** reading the save code for the migration report.
- **Reproduce:** save a world with a breadboard, open it with 0.5.0.
- **Expected:** 0.5.0 refuses it. **Actual:** the format number was still that of 0.5.0, so it would have opened it, dropped every board and design and written the rest back. The copy of the original before the first save was not made either.
- **Changed:** `entelechy/scripts/core/save_manager.gd`: format 7.
- **Retest:** `test_audit_stress :: test_a_world_of_0_5_0_moves_on`, new: the old file is kept beside the new one.

## D-024 An empty computer or controller wrote an error into the log at every save
- **Reproduce:** place a controller, write no program, save.
- **Cause:** an empty memory was packed all the same; the engine refuses to pack nothing.
- **Changed:** `entelechy/scripts/electronics/processor.gd`: an empty memory is an empty text.
- **Retest:** `test_era4_logic :: test_a_processor_in_a_save`, `test_era4_world`.

## D-025 Circuits on one large net were slow
- **Found by:** `bench_electronics`: 200 components on one net took 76 ms, 500 took 585 ms for a tenth of a second.
- **Cause:** the solver went through every place of its table, though almost all are empty.
- **Changed:** `core/src/analog.c`: only filled places are visited, in an order that keeps them few. `entelechy/scripts/electronics/`: boards far from the player take turns.
- **Retest:** 200 components 8.4 ms, 500 components 46 ms. `test_analog :: test_large`; all answers as before.

## D-026 A new board design was forgotten after the next save
- **Found by:** the survival run of Era IV, phase 5: `LabDisplay.show_all` could not find the design of a board that stood in a housing.
- **Reproduce:** save, release a board design, save again. **Expected:** the board stays an item with recipes. **Actual:** its items, recipes and copper were unknown until the world was loaded again.
- **Cause:** before a save replaces the older file it reads that file to see whether it is good for a backup. Reading a file registers the designs in it, and the older file does not know the newest one.
- **Changed:** `entelechy/scripts/core/save_manager.gd`, `scripts/electronics/designs.gd`: after a save the designs of the open world are registered again (`Designs.hold`). What stood in the save was right all the time.
- **Retest:** `test_era4_logic :: test_saving_keeps_the_open_world` fails without the change and passes with it. Survival phases 5 to 9.

## D-027 Some transistor circuits got impossible volts
- **Found by:** the first trial of a NAND gate made of four MOSFETs behind a board supply: with one load it worked, with another the solver gave up or answered with minus 120 million volts.
- **Expected:** output within 0.4 V of a rail for every load a transistor can drive. **Actual:** 59 of 120 combinations of supply, inputs and load were wrong.
- **Cause:** two things in `core/src/analog.c`. A supply with a current limit was taken to be at its limit in the very first guess, when every node still stands at 0 V, and the guess ran off to 90 million volts. And the allowance for nodes that hang on almost nothing grew with the size of the guess until the wrong answer was within it.
- **Changed:** the first guess is made without the limit, early strides are bounded, a node that is less certain than 0.01 V counts as unanswered, and when the direct search fails a second one begins with every node tied to its reference and loosens the ties step by step.
- **Retest:** `test_analog :: test_gate_of_mosfets`, 120 combinations, 0 wrong. All native tests pass in Debug and Release. Side by side with the old library 200 components on one net take 10 ms instead of 53 ms; other figures are within the scatter of the measurement.

## D-028 A latch of two gates never came to rest after switching on
- **Found by:** the rule check of drawings of 0.7.0: two NAND gates that hold each other, switched on without a set or a reset.
- **Expected:** one of the two sides wins, as with real chips. **Actual:** both gates stayed "neither high nor low", or changed places for ever and used up the time a board has.
- **Cause:** inputs were unknown in the first moment and kept each other unknown; and all gates answered at exactly the same time.
- **Changed:** `core/src/board.c`: an input that is unclear at the moment its chip gets current counts as low once; after twelve answers within one moment gates answer one after the other. A floating input still shows as neither.
- **Retest:** `test_board :: test_latch_at_power_on`, all native tests in Debug and Release, `test_era4_circuits`, `test_era4_logic`, `test_era4_world`.

## D-029 A world that had counted more than 1000 different things could not be opened again
- **Found by:** reading the loader while the library of 0.7.0 was written. No such save is known.
- **Expected:** every world that was saved opens. **Actual:** the loader refused a list of more than 1000 counters. Every item counts as made, crafted, placed and gathered under its own name, so a long game with its 768 items, or many boards of one's own, would have gone past that.
- **Changed:** `entelechy/scripts/core/game_session.gd`: up to 20 000.
- **Retest:** `test_save :: test_a_world_that_counted_everything_opens_again`: refused before the change, opens after it.

## D-030 Latches made of gate chips forgot what they held as soon as anything was built or set anywhere
- **Found by:** the reservoir control of 0.7.0 in the world: the same board that passed on the bench stood with its outputs at 5 V after a valve far from it had been closed.
- **Expected:** building, wiring or setting another machine does not reach a board. **Actual:** every such change lays all boards out anew. Volts and the insides of the chips were carried over, the levels at the pins of the chips were not. Two gates that hold each other over their pins then saw each other as unknown and stayed so for good. Flip-flop, counter and memory chips kept what they held.
- **Changed:** `entelechy/scripts/electronics/el_circuit.gd`: the levels at the pins and the beat of clock modules are carried over too.
- **Retest:** `test_era4_circuits :: test_a_change_elsewhere_leaves_memories_alone`: every example board and a latch of two NAND gates, laid out anew while they run. It fails without the change.

## D-031 The end of the last stage was called the end of Era III
- **Found by:** the survival play, phase 7: after stage 35 the corner of the screen said "Era III complete".
- **Changed:** `entelechy/scripts/ui/hud_text.gd`: "Every stage is done." It names no era any more.
- **Retest:** read in the source and in the log of the play; `test_ui`.

## D-032 A board on which nothing changed lived without current and could not burn
- **Found by:** measuring a hundred controllers for 0.7.0.
- **Expected:** a lamp on a board takes its power as long as it burns, and a part with a fifth too much heat dies after some seconds. **Actual:** half a second after everything stood still the housing stopped working the board out, and with that it also stopped booking what the board takes. A lamp in a housing burnt on for ever after its cable was cut, and a resistor that was a little overloaded never burnt out.
- **Cause:** `ElHouse.step` left before the energy was booked; `ElHouse._rests` did not look at parts that were getting hot. The boards of the workbench were not concerned, they never rest.
- **Changed:** `entelechy/scripts/electronics/el_house.gd`, `el_circuit.gd`: a board at rest pays each step what it took last; one with a hot part, a motor, a battery of its own, a program or a clock never rests; warmth and light wake it. Boards with relays may rest now, which they did not before. A board that is too fast for its share of time says "RUNS BEHIND" and how much, which was only said on the workbench.
- **Retest:** `test_era4_world :: test_a_quiet_board_is_no_free_lamp`: fails before the change with 8.3 J still in the store after 25 s, passes after it. `test_era4_circuits`, `test_era4_world` complete.

## D-033 Works with idle motors were called overloaded
- **Found by:** the trial of the survival play of 0.7.0: "OVERLOAD: 18000 W asked for, 17000 W available" stood on every machine while the line held 357 to 369 of 400 V.
- **Expected:** the word stands where more is taken than the source can give. **Actual:** the watts asked for were the sum of what stands on the plates. A motor that turns freely takes a small part of that, so works with enough motors were overloaded for good, also at night.
- **Measured:** four induction motors turning freely on one alternator of 1500 W: plates 7059 W, given 39 W, and one lamp beside them said OVERLOAD.
- **Changed:** `entelechy/scripts/build/circuit_net.gd`: `over` is true when more is asked for than there is and the sources give more than nine tenths of what they can, or the voltage at the machine is under six tenths. `circuit_text.gd` uses it. The watts and volts themselves were right and did not change.
- **Retest:** `test_era3_ac :: test_only_a_real_overload_is_called_one`: motors running freely are none, six floodlights on the same alternator are one.

## D-034 The meter cut its sentences off
- **Found by:** looking at the pictures of 0.6.0: "Clip a probe to the board, then touch..." ran out of the display of the multimeter at the workbench.
- **Expected:** a reading is large, a sentence can be read to its end. **Actual:** both were drawn at size 30 in one line.
- **Changed:** `entelechy/scripts/ui/instruments.gd`: what does not fit in one line is drawn smaller, in up to three lines.
- **Retest:** `test_era4_lab`, `lab_check.gd` in a window, looked at in a picture.

## D-035 Half of the wall of the industrial tank stood in the ground
- **Found by:** looking at the pictures of 0.5.0 and 0.6.0: the two upper hoops hung in the air above the wall.
- **Expected:** a tank of 2.4 m with four hoops around it. **Actual:** the wall went from 1.09 m under the ground to 1.29 m above it, since 0.4.0. The amount of water, the ports and the room the tank takes were right.
- **Cause:** the pipe of the model is placed by its middle, and it was given the height of its foot. A look at all models for parts under the ground found no other of this kind.
- **Changed:** `entelechy/visuals/source/era2_power.forma`, `visuals/models/industrial_tank.glb`.
- **Retest:** `visual_check.gd :: feature.tank_wall_stands`, looked at in a picture.

## D-036 A design file without its module took another design for it
- **Found by:** the test of bad files for the exchange of designs in 0.7.0, before it was released.
- **Expected:** a file that names a module it does not bring is refused, and says which one is missing. **Actual:** modules are named by number, so the drawing silently took whatever design had that number in the library of the player.
- **Changed:** `entelechy/scripts/electronics/sheet_designs.gd`, `take()`: every module of a file must come with the file or be official.
- **Retest:** `test_era5_rules`, files with holes, wrong numbers and circles.

## D-037 What held itself on let go when a saved world was opened
- **Found by:** the test of the exported 0.6.0. The heat of one cable was 0.086 apart between two saves with 0.3 s between them, where 0.05 is allowed. The limit was not changed; the cause was looked for.
- **Expected:** a contactor that holds itself through its own contact goes on holding. **Actual:** for the first tenth of a second after loading every coil saw 0 V and every motor a line without frequency. All coils let go: a start and stop circuit was off for good, a transfer switch changed over and back, and all motors drew their starting current at once (79 A through a transformer that carries 7 A). Since 0.5.0, in every world.
- **Cause:** the volts of a machine were saved but not used after loading, those of parts on a board were not saved, and an alternator told its frequency only after its first step.
- **Changed:** `entelechy/scripts/build/circuit_net.gd`: a part starts with the volts it had, an alternator with the frequency of its speed. `board.gd`: parts of a board keep their volts in the save. In a world of an older version a coil that was pulled in is taken to have its rated volts.
- **Retest:** `test_era3_works :: test_what_holds_itself_still_holds_after_loading`, seen failing before. It loads twice, the second time without the new entry, and wants not one contact to switch.

## Faults of test scripts, corrected
Hammer put into a crate before use; a fuel that was also an ingredient burnt; the sand of the foundry made from its own waste without end; a click too many that fed the next run; dictionaries compared by their order; a hose expected to lift water to a pump. In each case the game was right and the script was changed, never a limit of the game. The benchmark of the electrical works read its lamps right after sixty steps of the current without the shafts, when the alternators had run empty, and reported 0 W; in play they had 50 W the whole time (2026-12-25). Phase E of Era 1.5 gave a small motor one log to show that it is too weak for the saw. Since 0.5.0 a motor that already turns cuts that one log by its swing, and stalls at the second; the script now gives five (2026-12-25). Phase A of Era III asked for 200 pieces in a crate after a larger one was put over it; making the larger one had taken nine out of it. The script now compares before and after (2026-12-25). Phase 7 of Era IV emptied 120 litres out of a tank of 187 and waited for a level that needs more; and it put a data hub into a crate and then wanted to place it from its hand (2026-12-25). Phase 8 of Era IV: the cable for a sensor was to be made at an assembler that was cut off from the current at that moment; 60 resistors were made for a crate that has to be eight tenths full; the yard of crates grew over a machine that was at work and took its load with it; parts for the assembler of the line went to the machine and its product was looked for there, though arms had taken both to the crates (2026-12-25).
