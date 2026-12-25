# 0.9.5 Industrial Ecosystem: what was done

Built, not played, not reviewed. No new machines, parts or blueprints. Counts of everything registered: `docs/qa/V095_INVENTORY.md`.

## Faults found and mended

| Fault | Since | How it was found | Now |
|---|---|---|---|
| An arm that reached into a machine from the side never came out again: it felt that very machine in its way | 0.8.0 | line of old and new machines | the machine its tool is in does not count as an obstacle |
| Taking a machine tool down with a piece in its jaws lost the piece | 0.9.0 | same | it comes back as a misfit part, or as the finished part |
| Machines wrote down what they hold only at a save, so taking one down could give back less or more than it held | 0.8.0 | same | they write it down before they are taken away |
| `governor_drive` asked for a thing no one can make | 0.7.5 | walk through all recipes | it asks for the operational amplifier |
| Rules of settings with "one or the other" were never applied | 0.9.0 | every setting at its ends | applied; BP-179, BP-190 and BP-176 refuse what does not fit |
| BP-098 kept its rule under a wrong name, so it was ignored | 0.8.0 | same | applied |
| BP-200 always wrote the tolerance with a last digit of 0 | 0.9.0 | same | right |
| 40 plans allowed settings at which their own tests failed | 0.8.0 to 0.9.0 | same | the range is smaller, or the test counts with the setting |
| A test of a plan without controllers and robots could stop the game | 0.8.0 | plans that carry nonsense | it is refused in words |
| Oil and air nets looked at every building for each post | 0.9.0 | reading | they ask the wires only |
| Bearing sets and coined contacts had no use | 0.9.0 | walk through all recipes | main spindle, machine stand |
| The assembly tool of a robot could be made with one screwdriver for part and tool at once | 0.8.0 | audit of all recipes | it is made with a wrench |

## Checks run on this server without a window

| Check | Result |
|---|---|
| BP-071 to BP-210, usual settings | 140 of 140, BP-210 after its test was corrected |
| BP-071 to BP-210, each setting at its smallest and largest | 421 combinations; 57 failed at first and were corrected, all of those run again and good |
| BP-001 to BP-070, every value of every setting (run after this version was closed, corrected on `release/v1.0.0-genesis`) | 4490 tests passed and 25 failed at first, all of them in BP-049, 052, 058, 061 and 062. Corrected: BP-049 61 of 61, BP-052 32 of 32, BP-058 45 of 45, BP-061 28 of 28. BP-062: its range was cut; 49 settings run again and good, the rest not run again |
| `test_audit` | 2 of 12 tests failed at first, corrected and good on `release/v1.0.0-genesis` |
| Every goal of 63 stages can be reached with what is unlocked by then | good |
| Nonsense in plans of all sorts | refused in words, within 8 s for a sort |
| Hand, belt, arm and lathe in one line; current cut every third turn; saved at each turn | nothing lost, nothing doubled, one part comes out right in the end |
| Misfit parts | have no use on purpose: they are the price of a worn tool |

## How the ages work together

| From | To | By | Checked by |
|---|---|---|---|
| hand, crank, water | crusher, mill, saw | shafts and belts | suites since 0.3 |
| steam | shafts, alternator | engine, turbine | suites of 0.4 and 0.5 |
| current | motors, benches, boards | cables, transformers | suites of 0.5 |
| boards | relays, pumps, governors | housings and posts | suites of 0.6 to 0.7.5 |
| controllers | all of these | modules, relays, analog posts | `test_v080_world` |
| arms | crates, belts, stations, machine tools | places on the floor | `test_v080_world`, `test_v095_whole` |
| networks, warehouse, vehicles, trains | controllers and crates | cables, lanes, rails | `test_v085_world` |
| oil and air | press, clamps, cylinders | hoses | `test_v090_world` |
| drawings of parts, jobs, machines | lathe, mill, printer, bench | the library | `test_v090_world` |

## Balance

No number of the economy was changed by feel. Changed because something could not be made or had no use: the governor drive (operational amplifier), main spindle (2 bearing sets for 4 bearings), machine stand (8 coined contacts more). Times to the first tool, machine or line were not measured: that needs someone who plays.

## Not run

Survival from the start, long runs of 30 minutes and more, frame rates, all graphics, the exported game, saves of a player from the old PC, a second person's review. They are listed in `docs/review/MAIN_PC_REVIEW.md`.
