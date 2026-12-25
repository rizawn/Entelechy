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
| R-03 | A merger with three ways in left the third one waiting for ever | only the side that came last had to wait, so two sides took turns | the next side around that has a piece ready goes first | `test_a_merger_takes_turns_and_a_full_store_stops_the_line` | FIXED |
| R-04 | Belts carried less than they should: 200 instead of 240, 300 instead of 480 pieces a minute | the rest of the way of a step was lost each time a piece went from belt to belt, and the next one was held back by the front | a piece keeps its way and its distance | `test_every_belt_carries_what_it_says` | FIXED |
| R-05 | Splitters, mergers and sorters let through 120 to 150 pieces a minute whatever belt led to them | one piece at a time inside | four pieces inside, twice as fast: up to 1200 | `test_a_splitter_shares_fairly_and_goes_around_a_full_way` | FIXED |
| R-06 | The four new belts had no picture, and the rapid ones opened before their polymer sheet could be made | icons not baked; opened one stage group too early | baked; they open with "Materials engineering" | `test_every_item_has_name_picture_text_and_a_purpose`, `test_everything_can_be_made_from_the_wild` | FIXED |
| R-07 | The text of a program was hard to read before the world behind it | the editor had no ground of its own | dark ground, bright letters | picture of the page | FIXED |
| R-08 | A blocked machine said that it is full, not what stands in its way | the state looked at the machine alone | it names the belt, crate or machine in front and its state | `test_overlays_say_what_the_simulation_says` | FIXED |
| R-09 | A controller said RUNS although nothing was wired to an input of its program | inputs without a wire read 0 | SENSOR MISSING with name, module and channel, also for an analog signal outside 1 to 9 V and a silent address | `test_a_row_becomes_one_controller` | FIXED |
| R-10 | A machine tool with too little stock only named the pieces | | it also says the size of the bar or block that the job is cut from | read in the code | FIXED |
