# Defect ledger of 1.0.1

Faults found in 1.0.0 by the audit on the main PC ([V100_MAIN_PC_AUDIT.md](../review/V100_MAIN_PC_AUDIT.md)) and during this work.
Status: FIXED (changed, with a test that fails on the old code), OPEN, NOT OURS.

| No. | Fault | Cause | Change | Test | Status |
|---|---|---|---|---|---|
| A-01 | The game lands on the slower graphics unit | The Windows driver of the NVIDIA card has no Vulkan entry | The menu and Settings, Display name the card in use and say what to do when it is the one inside the processor. Nothing on the PC is changed by the game | seen in the menu on the server PC | NOT OURS, notice added |
| A-02 | The shaft of the hydraulic motor and the machine stand stands still in the picture | No entry in `MachineMotion.SPIN` | two entries; the machine assembly bench has no shaft and is no longer asked for one | `test_every_shaft_is_seen_turning`, `visual_check` 865 of 865 | FIXED |
| A-03 | A robot that never had current begins with a fault | Any half second without current was a fault | Only an arm that has been home can lose its place. Before that it says WAITING FOR POWER. A loss at work is still a fault, the piece stays in the hand, somebody resets it | `test_a_robot_without_current_from_the_start_only_waits`; BP-240 and BP-241 now start without a reset | FIXED |
| A-04 | Two buttons called "Drawing" | same word twice | "Circuit drawings" is the page, "As a schematic" shows the breadboard as a drawing | `test_the_workbench_has_one_drawing_page` | FIXED |
| A-05 | Tests not brought along | the kept world was made for 0.7.0 | the world is made anew from the list of all machines and items, `qa_world_101.json`; six pages expected at the design desk; the laboratory check presses the right button | `test_audit_stress`, `desk_check`, `lab_check` | FIXED (obsolete tests) |
| A-06 | Far rivers are steps or a grey line | the land far away is sampled too coarsely for a bed 7 m wide | far tiles have no bed; the ground shader paints the river along the same line, never thinner than a point of the picture; the map does the same | `test_far_rivers_have_no_steps`, `test_map_markers_waypoint_and_mouse`, pictures from 350 to 12000 m | FIXED |
| A-07 | Alarm texts are cut at 40 letters | `left(40)` | up to 120 letters, a longer text is a mistake with its line; small displays end with "..." and the page of the panel has the whole text | `test_an_alarm_says_its_whole_text` | FIXED |
| A-08 | First import may crash the editor | Godot 4.7.2 | none, the setup script tries again | | NOT OURS |
| A-09 | 18 files longer than 500 lines | the books of plans grew | the six long books are 15 files of less than 500 lines, with the same content to the letter. 17 files of program code have 504 to 1022 lines and stay: cutting them changes nothing for a player and risks faults | sum over the whole book before and after | PARTLY, the rest accepted (P3) |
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
| R-11 | In one order of loading the recipes of every drill were missing | the recipes are put together while classes load and asked a function of a class that was not there yet | they ask its list instead | survival run `bridge_check` A, which showed it; `test_drills.gd` | FIXED |
| R-12 | A world with an axis or an indexing table was not saved, or the machine stood in another column afterwards. Since 0.8.0 | the way it had gone was written over the column of its cell | its place has a name of its own in the file. A file of 1.0.0 in which the column is lost already cannot be mended | `test_an_axis_stays_where_it_stands`, the world with every machine | FIXED |
| R-13 | A hydraulic drill without oil said that its steam machine gets none, and was said to be satisfied by one unit | one text for every kind of flow; not measured | it says oil; the text says "close to its full speed": 153 of 180 rpm, 312 of 360 pieces | `test_drill_rates.gd` | FIXED |
| R-14 | The bucket wheels of the electric excavator and the earthmover stood still while they worked | the engine takes nodes whose name ends in `_Wheel` for vehicle wheels and renames them on import | the part is called `Spin_Rotor`, both models rebuilt | `visual_check.gd` 895 of 895 | FIXED |
| R-15 | A splitter that was blocked named the engine beside it as what blocks it | it looked at every neighbour and not only at those that take pieces | only ways that take the piece are named | `test_a_splitter_names_the_way_that_is_full_and_not_a_shaft_beside_it` | FIXED |
| R-16 | A robot that lost its current while it looked for home went on as if it had found it | came in with the repair of A-03 | it looks for home again | plan BP-103, which found it; BP-096 to BP-110 | FIXED |
| R-17 | A key on the screen of a controller never came up again: after START and STOP nothing could be started, and once an alarm had been seen every later one counted as seen. Since 0.8.0 | nothing put the value back; the trial bench did, so no test of a program showed it | a key and ACK are on for one round of the controller | `test_a_key_on_the_glass_comes_up_again`; found by `era6_check.gd` in survival | FIXED |
| R-18 | The ground came through floors that lie level with it: concrete, formwork and machine-poured floors showed patches of earth | both lie at the same height to the millimetre since ground can be levelled; on natural ground up to 5 cm of earth could stand above a floor | the ground is drawn 12 cm further back along the line of sight, by its depth only: position, light and shadow are the same (`terrain.gdshader`) | pictures of the same floor before and after, `pictures/floor_with_a_machine.jpg`; found by looking at the pictures of `factory_check.gd` | FIXED |

## Checks that were out of date

These failed while the game was right. What they ask was changed for the reason given, not to make them pass.

| Check | What it asked | Why that no longer holds |
|---|---|---|
| `visual_check.gd`, patches of gravel and tin | that every patch stands 0.25 m high | shallow patches lie flat on purpose; it now asks that the patch is higher than the place that is pointed at |
| `founder_check.gd`, names of buttons | the exact letters of the old menu | the new menu writes them in capitals |
| `bridge_kit.gd`, state after loading | that `sum_out` is the same | this counter begins anew on purpose, its reader allows for it |
| `era2_kit`, `find_field` | patches found by their old names | patches have numbers since the new deposits |
| `era2_check.gd`, chapter 7 | 60 pieces of iron ore are 60 runs of a steam drill | a run brings four pieces now; it waits for thirty runs |
| `era5_kit.gd`, goods of a machine | that they lie in the machine | an electric arm beside the foil mill had put the sheet into its crate already, as it should; the script looks there too |
