# Saving and loading

| Situation | Evidence | Result |
|---|---|---|
| Every item in a bag and in a crate | `test_every_item_is_kept_by_a_save` | PASS |
| Every machine as built | 4 directions, drills and wheel at their own places | PASS |
| 12 saves in the middle of work: belts, arm with a piece, boiler hot, recipe half done | `test_saving_again_and_again_in_the_middle_of_the_work` | PASS, item and energy sums equal |
| Site in every state of concrete, ground changed | `test_era2_civil` | PASS |
| Half finished sheet on the workbench | `test_bench` | PASS |
| Swimming player | `test_a_swimmer_swims_on_after_loading` | PASS |
| Factory while nobody is near, chunks unloaded | `test_a_factory_works_on_while_nobody_is_near`, `test_streaming` | PASS |
| Saves with impossible values, cut or changed files | `test_save`, `test_hostile_sites_are_refused` | refused, original kept |
| Saves of older versions | see `V040_SAVE_MIGRATION_REPORT` | PASS |
| Random building with saving and loading among the steps, seeds 1 to 4 | 4 times 700 steps | PASS |
| Soak: one hour of a 34 machine factory, simulated in 34 s | 5801 pieces moved, memory +0.07 MB, objects +0 | PASS |

The soak is one simulated hour without a picture. A long session in the window is in the performance report.
