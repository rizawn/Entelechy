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

**Sum:** 15 found, 14 repaired, 1 open. D-006 to D-009 were repaired in 0.3.6 and 0.3.6.1 and are tested again here; found in 0.4.0: ten, all repaired. Open: D-010, P3, accepted: goods moved from crate to crate count again for one goal.

No repair raised a supply, removed a need for energy, switched off a collision, skipped a check or hid an item.
