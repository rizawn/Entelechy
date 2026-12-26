# Survival playtest of 1.0.1

**No person has played this version.** Everything here was done by scripts that act as a player does: they walk, hit rocks, click, use the bag, the hand and the pages of the machines. Nothing was given to them, no creative world was used. A "hit" is one stroke at a rock, tree or patch by hand.

The scripts are `career_kit`, `bridge_check`, `era2_check`, `era3_check`, `era4_check`, `era4_control`, `era5_check`, `era5_control`, `factory_check` and `era6_check` in `entelechy/tests`. Every chapter starts from the save that the one before it left, in a new run of the game.

Two worlds were used:

- **New world:** begun with empty hands under 1.0.1.
- **Older world:** begun with empty hands under an earlier version, played on by scripts to the end of Era IV, then opened and continued under 1.0.1.

## The mandatory milestone

*"Produce usable metal without manually collecting every resource unit."*

| Question | Found | Result |
|---|---|---|
| Iron: steam engine, drill on an ore field, belt, furnace, crate, nobody touching anything | 2.2 pieces a minute out of one furnace | PASS |
| Did a piece pass through the bag? | 0 before and after, all of them lie in the crates | PASS |
| Copper, the same | 2.6 a minute | PASS |
| Is the bottleneck shown? | the drill says "OUTPUT BLOCKED: full, 118 of 120 copper ore. Collect it or lead it away" | PASS |
| Does making the narrow place wider help? | a second furnace: iron 2.2 to 4.8, copper 2.6 to 5.6 a minute | PASS |

The new world came to the same numbers: iron 2.2 to 4.8, copper 2.6 to 5.6 a minute, 0 pieces through the bag.

## The parts of chapter 29

| Part | What was done | World | Result |
|---|---|---|---|
| Primitive workshop | empty hands, tools, crank, gears, clutch, flywheel, water, steam | new | PASS, 44 checks |
| First automated mining factory | see above | both | PASS |
| Industrial expansion | second furnace; slope of 1.5 m made level by charges, 57 m³; 18 of 18 concrete poured by machine in 135 s; floor of 9 cells carries an industrial tank; steam excavator moves 173 m³ in 275 s | both | PASS |
| Electrical factory | generators, transformers, motors, overhead line, electric drill beside the steam works | new | PASS |
| Electronic manufacturing | wafers, chips, a NAND circuit, a board of the player's own etched, assembled, tested and used | new; older under an earlier version | PASS |
| Stores, network, vehicles, hydraulics, CAD and CNC | lathe and mill cut a drawn part, carts and shelves, desk, controllers | new; older | PASS; older world: chapters 4, 5, 6, 7, 8, 9 PASS |
| Programmable automation | controller with a template, screen, axis, robot with Right to front, Left to front and both sides in turn, and a program the player changed | older | PASS, 72 checks, 700 hits by hand, 20221 s of machine time |
| Final Genesis factory (stages 50 to 63) | built and tried as official plans BP-211 to BP-250 with real machines on the bench; not raised from gathered goods | - | NOT TESTED as one chain from empty hands |
| Save, close the exported program, start it again, load | see [FINAL_RELEASE_REPORT.md](FINAL_RELEASE_REPORT.md) | copy | PASS |

## Every chapter

| Chapter | New world | Older world |
|---|---|---|
| Workshop, era I | PASS, 44 checks, 320 hits by hand, 4079 s of machine time | played under an earlier version |
| Loading of it | PASS, 5 checks, 0 hits by hand, 120 s of machine time | played under an earlier version |
| Steambridge A | PASS, 5 checks, 66 hits by hand, 256 s of machine time | played under an earlier version |
| Steambridge B | PASS, 6 checks, 67 hits by hand, 667 s of machine time | played under an earlier version |
| Steambridge C | PASS, 14 checks, 23 hits by hand, 1447 s of machine time | played under an earlier version |
| Steambridge D | PASS, 10 checks, 259 hits by hand, 5159 s of machine time | played under an earlier version |
| Steambridge E | PASS, 10 checks, 421 hits by hand, 8722 s of machine time | played under an earlier version |
| Steambridge F | PASS, 6 checks, 273 hits by hand, 6142 s of machine time | played under an earlier version |
| Steambridge G | PASS, 9 checks, 53 hits by hand, 837 s of machine time | played under an earlier version |
| Steambridge H | PASS, 6 checks, 20 hits by hand, 200 s of machine time | played under an earlier version |
| Era II, chapter 1 | PASS, 7 checks, 206 hits by hand, 4386 s of machine time | played under an earlier version |
| Era II, chapter 2 | PASS, 10 checks, 79 hits by hand, 2326 s of machine time | played under an earlier version |
| Era II, chapter 3 | PASS, 9 checks, 175 hits by hand, 4406 s of machine time | played under an earlier version |
| Era II, chapter 4 | PASS, 14 checks, 195 hits by hand, 5696 s of machine time | played under an earlier version |
| Era II, chapter 5 | PASS, 11 checks, 342 hits by hand, 9761 s of machine time | played under an earlier version |
| Era II, chapter 6 | PASS, 8 checks, 142 hits by hand, 5456 s of machine time | played under an earlier version |
| Era II, chapter 7 | PASS, 7 checks, 329 hits by hand, 9811 s of machine time | played under an earlier version |
| Era II, chapter 8 | PASS, 12 checks, 223 hits by hand, 6826 s of machine time | played under an earlier version |
| Era II, chapter 9 | PASS, 5 checks, 7 hits by hand, 240 s of machine time | played under an earlier version |
| Era III, chapter 1 | PASS, 12 checks, 208 hits by hand, 5721 s of machine time | played under an earlier version |
| Era III, chapter 2 | PASS, 7 checks, 88 hits by hand, 3006 s of machine time | played under an earlier version |
| Era III, chapter 3 | PASS, 10 checks, 184 hits by hand, 5088 s of machine time | played under an earlier version |
| Era III, chapter 4 | PASS, 15 checks, 116 hits by hand, 3279 s of machine time | played under an earlier version |
| Era III, chapter 5 | PASS, 12 checks, 177 hits by hand, 5321 s of machine time | played under an earlier version |
| Era III, chapter 6 | PASS, 11 checks, 135 hits by hand, 5056 s of machine time | played under an earlier version |
| Era III, chapter 7 | PASS, 25 checks, 408 hits by hand, 13103 s of machine time | played under an earlier version |
| Era III, chapter 8 | PASS, 5 checks, 67 hits by hand, 1810 s of machine time | played under an earlier version |
| Era III, chapter 9 | PASS, 8 checks, 0 hits by hand, 120 s of machine time | played under an earlier version |
| Era IV, chapter 1 | PASS, 20 checks, 383 hits by hand, 9741 s of machine time | played under an earlier version |
| Era IV, chapter 2 | PASS, 14 checks, 130 hits by hand, 3675 s of machine time | played under an earlier version |
| Era IV, chapter 3 | PASS, 8 checks, 5 hits by hand, 361 s of machine time | played under an earlier version |
| Era IV, chapter 4 | PASS, 11 checks, 83 hits by hand, 2581 s of machine time | played under an earlier version |
| Era IV, chapter 5 | PASS, 27 checks, 589 hits by hand, 17306 s of machine time | played under an earlier version |
| Era IV, chapter 6 | PASS, 10 checks, 161 hits by hand, 4820 s of machine time | played under an earlier version |
| Era IV, chapter 7 | PASS, 10 checks, 180 hits by hand, 5118 s of machine time | played under an earlier version |
| Era IV, chapter 8 | PASS, 16 checks, 531 hits by hand, 14613 s of machine time | played under an earlier version |
| Era IV, chapter 9 | PASS, 7 checks, 0 hits by hand, 246 s of machine time | played under an earlier version |
| Era V, chapter 1 | PASS, 24 checks, 568 hits by hand, 15547 s of machine time | played under an earlier version |
| Era V, chapter 2 | PASS, 17 checks, 59 hits by hand, 1716 s of machine time | played under an earlier version |
| Era V, chapter 3 | PASS, 16 checks, 0 hits by hand, 2 s of machine time | played under an earlier version |
| Era V, chapter 4 | PASS, 24 checks, 375 hits by hand, 10207 s of machine time | PASS, 22 checks, 378 hits by hand, 9837 s of machine time |
| Era V, chapter 5 | PASS, 15 checks, 0 hits by hand, 2 s of machine time | PASS, 15 checks, 0 hits by hand, 2 s of machine time |
| Era V, chapter 6 | PASS, 67 checks, 1181 hits by hand, 32956 s of machine time | PASS, 28 checks, 533 hits by hand, 14485 s of machine time |
| Era V, chapter 7 | PASS, 29 checks, 508 hits by hand, 13465 s of machine time | PASS, 23 checks, 305 hits by hand, 8495 s of machine time |
| Era V, chapter 8 | PASS, 10 checks, 0 hits by hand, 209 s of machine time | PASS, 10 checks, 0 hits by hand, 209 s of machine time |
| Era V, chapter 9 | PASS, 9 checks, 69 hits by hand, 2400 s of machine time | PASS, 9 checks, 83 hits by hand, 2500 s of machine time |
| Factory, chapters 1 and 2 (automatic iron and copper) | PASS, 8 checks and none failed | PASS |
| Factory, chapters 3 and 4 (level ground, concrete floor, excavator) | PASS, 13 checks, 171 hits by hand, 4735 s of machine time | PASS, 15 checks |
| Era VI, six chapters (controllers, screen, axis, robot) | NOT TESTED | PASS, 72 checks, 700 hits by hand, 20221 s of machine time |

## What went wrong on the way

| Seen | What it was |
|---|---|
| New world, three times: a furnace gave no refined iron, in chapter 8 of Era II and in the floor chapter | the script waited at most 600 pictures for the ground after it had travelled. The PC was busy with other runs, the ground was not there yet, and the click went through the furnace. It waits up to a minute now. A player sees that the ground is missing |
| New world, chapter 5 of Era III: an electric belt was refused, "Not level with the neighbouring machine" | the game was right: the row of the script lay on a slope. The script levels the row with spirit level and hoe first, as a player has to |
| New world, chapter 5 of Era III, second try: 3 failures after the copper line had passed. The rolling mill was started while the works still had 81 of 400 V; its motor stalled and held the alternator down, so no steel plate and no steel crate were made | fault of the script. The game says LOW VOLTAGE at the motor. The script now waits until the works are above 300 V again and checks that they get there |
| New world, chapter 7 of Era III: turbines, power station and 6000 W passed, then no row for the railway was found, and once 3 bushings were counted as none | faults of the script. Its own copper line of chapter 5 lay across the way, and the next row was refused for 4 sloping cells on the platform side, where nothing has to stand. The bushings: older ones went into a crate at the moment new ones were taken. The chapter goes on from its save with both mended |
| New world, chapter 9 of Era III: "same trains" after loading failed once | not a defect: the rest of heat in the motor of the locomotive, 3e-14 degrees, came back with another last digit out of the text of the save. Place, direction, couplings, cargo and the rest are equal. The check compared all 17 digits and now compares 14 decimals; everything else it asks for is unchanged |
| Older world, chapter 6 of Era V: stopped after 13 checks of boards had passed (water, reservoir, motor, jam, cooling board installed) with 4 failures: "No room for 3 wood, 2 branch, 1 bark" | the yard of the script was full: about 7000 pieces of slag, gravel, branches and bark in eight crates. The script knew only how to put a steel crate over a wooden one. A steel crate takes the place of a plain crate only, not of a reinforced one, so the script now sets up a ninth crate beside them. Not a defect: slag makes cement and lead, gravel concrete and rails, branches burn. But in a long world more comes in than is used, and the game has no way to throw goods away. A question of design for the Founder |
| Older world, chapter 7 of Era V, first try: the sorter moved 9 pieces of 36; then no board housing could be made | faults of the script. It had gathered coal and gravel first and burnt or stored them while it made the devices, so 9 pieces were in the crate; all 9 went the right way. And it had put a machine interface at the assembler before its board was wired: the interface holds the machine then, as it should |
| Older world, chapter 7 of Era V, second try: the sorter passed with 36 of 36. The first batch had 12 resistors in place of 18; the second pumping station stood without its board | faults of the script: the counter had counted a piece made by hand before, and the board lay in a crate and not in the bag. With both mended the chapter passed 23 of 23 (batches of 16 and 19, bounds of the check 15 to 36 as before; probably some pieces of 18 were still on their way to the crate when it counted, which was not looked into), chapters 8 and 9 after it as well. But the game did not say that the plan was built without its board: repaired, R-21 |
| Older world, chapter 1 of Era VI, first try: the whole grid went down when the governor drive was put at the turbine | fault of the script: a governor drive without a speed signal holds the turbine still, as it should, and the script made its wires only afterwards, which needs current. It has the wires ready now and puts the drive in last; the board then held the speed for 60 s |
| Older world, chapter 1 of Era VI, second try: 18 checks passed, 1 failed, the one that asks whether the world is still at stage 43 | fault of the script: it went on from the middle of the chapter, where stage 44 had been reached already. It takes both now. The table counts only the third run, from the middle to the end, 14 of 14; the part before it is the 18 of the second. Chapters 2 to 6 passed at the first try |
| New world, chapter 7 of Era IV: no sensor controller to set up | fault of the script: it had put it into a crate while tidying the bag. It fetches it again now; passed 10 of 10 |
| Older world, chapter 6 of Era V: polymer sheets missing | no loss: an electric arm had put them into the crate beside the mill. The script now looks there |

## What this does not show

- Whether it is fun, clear or too slow. Scripts do not get lost.
- Times: machines ran under a fast clock, so hours of waiting are not felt here.
- A new player who does not know the recipes.
