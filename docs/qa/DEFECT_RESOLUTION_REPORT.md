# What was found and what was repaired

One line for each defect. How to reproduce it, the cause and the files are in [DEFECT_LEDGER.md](DEFECT_LEDGER.md).

| ID | What the player saw | Cause | Repair | Test that holds it now |
|---|---|---|---|---|
| D-001 | A drain valve hardly drained | Core leaks by fill, valve passed a fixed rate | Leak worked out from the amount in the line | `test_drain_valve_empties_a_line` |
| D-002 | A water meter always showed 0 | Flow kept only for steam | Flow summed for each group of pipes | `test_water_parts_keep_every_litre` |
| D-003 | "No speed" at furnaces that have no shaft | Speed always read from the shaft | Fires and steam machines have their own reasons | `test_bottlenecks_name_the_cause` |
| D-004 | Port adapter without a use | Forgotten in the recipes | The silo needs two | `test_every_item_has_name_picture_text_and_a_purpose` |
| D-005 | Concrete too bright, handle beside the hand, gaps in models | Models and materials | Baked again | `visual_check`, pictures |
| D-006 | Recipe page empty for fired goods | Page read a field such recipes lack | Page and planner | `test_every_item_shows_all_its_recipes` |
| D-007 | Description scrolled away with the list | One scroll area | Two | `test_recipe_pictures_scroll_without_the_description` |
| D-008 | Belt against a pipe never filled | Belt wanted a target | Belt fills | `test_a_belt_against_a_pipe_still_fills_for_the_arms` |
| D-009 | Closed worlds stayed in memory | Reference outlived the world | Reference cut | `test_new_game_replaces_the_old_world_without_leaks` |
| D-011 | Pale block in the ore crusher and on refined ingots | Helper shape baked with the model | Sources corrected, baked again | `test_every_model_surface_has_a_known_material` |
| D-012 | A working condenser said "wrong port" | Port check did not know that an engine belongs beside it | Check knows the pair | `test_condenser_wins_water_back` |
| D-013 | Arms and belts filled a blast furnace but never lit it | Coke is material and fuel; the check stopped at the full tray | A cold fire comes first, a full tray no longer refuses for the fire | `test_metal_line_works_by_itself` |
| D-014 | Goal said 60 pieces and counted to 30 | It counts runs | Text | `test_items` |
| D-015 | 0.4 s standstill at every click in the recipe book | Every slot searched all recipes | Index | `test_items`, `test_view` |
| D-016 | Script error when an electrical machine was looked at in the moment it was placed | Its circuit had no zone yet | Text waits for the next step | `test_a_machine_just_placed_can_be_looked_at` |
| D-017 | An open overload relay said "fuse open" | One text for all trips | Its own text | `test_overload_relay_and_emergency_stop_open_a_contactor` |
| D-018 | Arms of newer machines without moving parts when classes load in another order | Shared tables copied from a list still empty | List made when first asked for | `test_a_newer_machine_moves_like_its_older_kind` |
| D-019 | Load shedder switched on and off without end with a motor behind it | It let go within one step of a sag | The line has to stay low for 3 s; takes back at 90 % | `test_load_shedder_lets_a_motor_start` |
| D-020 | An electric train stuck at the first step of the ground | Too heavy, geared too fast | Gear for 3 m/s, 2 tonnes, says when a place is too steep | `test_a_loaded_train_climbs_a_step_of_the_ground` |
| D-021 | On Intel Iris Xe the picture died after one to three minutes, or the game crashed | The graphics driver hangs with Direct3D 12 | The game draws with Vulkan | `smoke_run` in a window on that PC |
| D-022 | Oscilloscope and multimeter raised a script error | A line was drawn for probes without a reading | Only what was read is drawn | `lab_check` |
| D-023 | Worlds of Era IV were written as format 6 | Number not raised | Format 7 | `test_a_world_of_0_5_0_moves_on` |
| D-024 | Errors in the log at every save with an empty computer | Empty memory was packed | Empty text | `test_a_processor_in_a_save` |
| D-025 | Large circuits were slow | Solver went through empty places of its table | Filled places only | `test_large` in the core |
| D-026 | A new board design was forgotten after the next save | Reading the older file took its designs for those of the open world | Registered again after a save | `test_saving_keeps_the_open_world` |
| D-027 | Some transistor circuits got impossible volts | First guess of a limited supply ran astray | Guess without the limit, bounded strides, a second search | `test_gate_of_mosfets` in the core |
| D-028 | A latch of two gates never came to rest after switching on | Both inputs unknown for ever | Unclear counts as low once; gates answer one after the other | `test_latch_at_power_on` in the core |
| D-029 | A world with more than 1000 counters would not open | Limit of the reader | 20 000 | `test_a_world_that_counted_everything_opens_again` |
| D-030 | Latches of gate chips forgot what they held when anything was built | Levels at pins were not carried over | Carried over | `test_a_change_elsewhere_leaves_memories_alone` |
| D-031 | After stage 35 the screen spoke of Era III | Old text | Text names no era | read in the play |
| D-032 | A quiet board burned its lamp without current, and an overloaded part never died | A board at rest was not booked and not watched | Pays while at rest; hot parts keep it awake | `test_a_quiet_board_is_no_free_lamp` |
| D-033 | Works with idle motors were called overloaded | Watts on the plates were added up | Counts when the sources give nine tenths of what they can or the voltage breaks down | `test_only_a_real_overload_is_called_one` |
| D-034 | The meter cut its sentences off | Sentences were drawn as large as readings | Smaller, up to three lines | `test_era4_lab`, `lab_check.gd` |
| D-035 | Half of the wall of the industrial tank stood in the ground | The model was placed by its middle with the height of its foot | Placed right | `visual_check.gd` |
| D-036 | A design file without its module took another design for it | Modules were looked up by number only | Refused, the missing one is named | `test_era5_rules` |
| D-037 | What held itself on let go when a saved world was opened | Coils and motors began at 0 V after loading | Volts and frequency are there from the first step | `test_what_holds_itself_still_holds_after_loading` |

**Sum:** 37 found, 36 repaired, 1 open. D-006 to D-009 were repaired in 0.3.6 and 0.3.6.1; found in 0.4.0: eleven, one of them left open; found in 0.5.0: D-016 to D-021, all repaired or, for D-021, avoided. Found in 0.6.0: D-022 to D-035 and D-037, all repaired; D-027 to D-033 were found while 0.7.0 was drafted, D-037 by the test of the exe. Open: D-010, P3, accepted: goods moved from crate to crate count again for one goal.

No repair raised a supply, removed a need for energy, switched off a collision, skipped a check or hid an item.
