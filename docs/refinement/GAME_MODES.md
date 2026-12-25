# Game modes

All of them run on the same simulation. What differs is what costs something, what is known, and what lies in the ground.

| Mode | Goods | Stages | Land |
|---|---|---|---|
| Survival | earned | through goals | ordinary |
| Creative | free | all open | ordinary |
| Engineering laboratory | free | all open | level as far as one sees, a river, no woods and no ore |
| Industrial challenge | a depot, the rest is earned | all open | ordinary, with a yard of 26 x 22 cells that carries every machine |
| Custom sandbox | earned | from the era that was chosen | ordinary, by its own rules |

## Laboratory

K makes a test fixture of the machine one looks at: a crate that is always full of one good, a crate that swallows and counts, a crank that turns by itself, a tank, boiler or battery kept at a level, a controller, robot or machine tool that has its current without a cable, a sensor that says a share of its scale. The state of such a machine begins with TEST FIXTURE.

Nothing leaves: there is no way to move goods between worlds, plans and copied settings do not carry fixtures, and a file that claims to be another kind of world loses them when it is read.

## Challenges

| Task | Aim | What the layout of the book reaches alone, measured with `tests/challenge_rates.gd` |
|---|---|---|
| Plate for the bridge | 15 steel plates a minute over 5 minutes | about 10 |
| Water for the works | 500 litres in tanks for 5 minutes | 464 after 14 minutes, still rising |
| Six boards by the evening | 6 boards made by machines | 6 after about 7 minutes: this one asks for a design and a line, not for speed |
| The lean line | 5 copper plates a minute with at most 1800 W of steam over 5 minutes | 8.6 a minute with 2330 W: too much. Geared down 5.8 with 1678 W: done, `test_the_lean_line_can_be_built` |
| The night shift | 45 mounting rails a minute over 4 minutes and 100 moves of robots | about 33 with one cell |

Counted is what the simulation measured of machines. Goods in the bag, goods made by hand and goods from the crates do not count. The plans of the book for whole works are closed there. The two aims that ask for a second cell (plate, rails) follow from the measured rate of one; two cells side by side were not run as a whole.

## Custom

Ore in every field (half to five times), pieces for every stroke by hand, force that machines ask of a shaft, wear of cutting tools and rock crowns, and what is known at the start. A world keeps its rules; other values in a file are refused. Every rule has a test of its effect in `tests/test_modes.gd` but the wear and the strokes by hand, which are read in the code only.

Saves of every earlier version load as before: they have none of these fields and get the ordinary rules.
