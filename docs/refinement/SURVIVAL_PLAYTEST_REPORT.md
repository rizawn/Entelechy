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

@@FACNEW@@

## The parts of chapter 29

| Part | What was done | World | Result |
|---|---|---|---|
| Primitive workshop | empty hands, tools, crank, gears, clutch, flywheel, water, steam | new | PASS, 44 checks |
| First automated mining factory | see above | @@FACWORLD@@ | PASS |
| Industrial expansion | second furnace; slope of 1.5 m made level by charges, 57 m³; 18 of 18 concrete poured by machine in 135 s; floor of 9 cells carries an industrial tank; steam excavator moves 173 m³ in 275 s | @@FACWORLD@@ | PASS |
| Electrical factory | generators, transformers, motors, overhead line, electric drill beside the steam works | @@W3@@ | @@E3@@ |
| Electronic manufacturing | wafers, chips, a NAND circuit, a board of the player's own etched, assembled, tested and used | @@W4@@ | @@E4@@ |
| Stores, network, vehicles, hydraulics, CAD and CNC | lathe and mill cut a drawn part, carts and shelves, desk, controllers | @@W5@@ | @@E5@@ |
| Programmable automation | controller with a template, screen, axis, robot with Right to front, Left to front and both sides in turn, and a program the player changed | older | @@E6@@ |
| Final Genesis factory (stages 50 to 63) | built and tried as official plans BP-211 to BP-250 with real machines on the bench; not raised from gathered goods | - | NOT TESTED as one chain from empty hands |
| Save, close the exported program, start it again, load | see [FINAL_RELEASE_REPORT.md](FINAL_RELEASE_REPORT.md) | copy | @@EXE@@ |

## Every chapter

@@TABLE@@

## What went wrong on the way

| Seen | What it was |
|---|---|
| New world, chapter 8 of Era II: a furnace gave no refined iron once | not reproduced; the same chapter passed from the same save. Suspected: a click of the script that hit nothing just after it had travelled. The script now prints what the furnace says when this happens |
| Older world, chapter 6 of Era V: polymer sheets missing | no loss: an electric arm had put them into the crate beside the mill. The script now looks there |

## What this does not show

- Whether it is fun, clear or too slow. Scripts do not get lost.
- Times: machines ran under a fast clock, so hours of waiting are not felt here.
- A new player who does not know the recipes.
