# Defect ledger of 1.0.1

Faults found in 1.0.0 by the audit on the main PC ([V100_MAIN_PC_AUDIT.md](../review/V100_MAIN_PC_AUDIT.md)) and during this work.
Status: FIXED (changed, with a test that fails on the old code), OPEN, NOT OURS.

| No. | Fault | Cause | Change | Test | Status |
|---|---|---|---|---|---|
| A-01 | The game lands on the slower graphics unit | The Windows driver of the NVIDIA card has no Vulkan entry | The menu and Settings, Display name the card in use and say what to do when it is the one inside the processor. Nothing on the PC is changed by the game | seen in the menu on the server PC | NOT OURS, notice added |
| A-02 | The shaft of the hydraulic motor and the machine stand stands still in the picture | No entry in `MachineMotion.SPIN` | two entries; the machine assembly bench has no shaft and is no longer asked for one | `test_every_shaft_is_seen_turning`, `visual_check` 865 of 865 | FIXED |
| A-03 | A robot that never had current begins with a fault | Any half second without current was a fault | Only an arm that has been home can lose its place. Before that it says WAITING FOR POWER. A loss at work is still a fault, the piece stays in the hand, somebody resets it | `test_a_robot_without_current_from_the_start_only_waits`; BP-240 and BP-241 now start without a reset | FIXED |
| A-04 | Two buttons called "Drawing" | same word twice | "Circuit drawings" is the page, "As a schematic" shows the breadboard as a drawing | `test_the_workbench_has_one_drawing_page` | FIXED |
| A-05 | Tests not brought along | the kept world was made for 0.7.0 | the world is made anew from the list of all machines and items; six pages expected at the design desk; the laboratory check presses the right button | `test_audit_stress`, `desk_check`, `lab_check` | changed, world is made at the end of this work |
| A-06 | Far rivers are steps or a grey line | the land far away is sampled too coarsely for a bed 7 m wide | far tiles have no bed; the ground shader paints the river along the same line, never thinner than a point of the picture; the map does the same | `test_far_rivers_have_no_steps`, `test_map_markers_waypoint_and_mouse`, pictures from 350 to 12000 m | FIXED |
| A-07 | Alarm texts are cut at 40 letters | `left(40)` | up to 120 letters, a longer text is a mistake with its line; small displays end with "..." and the page of the panel has the whole text | `test_an_alarm_says_its_whole_text` | FIXED |
| A-08 | First import may crash the editor | Godot 4.7.2 | none, the setup script tries again | | NOT OURS |
| A-09 | 18 files longer than 500 lines | | | | OPEN |
| A-10 | `LICENSE.txt` is not in the branch | it was never committed and is not on the server PC either | has to be copied from the main PC by the Founder | | OPEN, needs the file |
| R-01 | Limestone, gravel, tin, silica and fireclay looked like bushes | `WorldAssets.variant` knew only the first five patches, the rest fell through to the bushes | every patch takes the model with its name | `test_every_patch_shows_its_mineral`, picture from above | FIXED |
| R-02 | The same five minerals were never on the map | the list of the map was older than they are | all ten are on the map, with the size of the field and what is left | seen in the code; pictures of the mining view | FIXED |
