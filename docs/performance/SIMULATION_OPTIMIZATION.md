# Simulation

The game computes 60 ticks a second. Water, steam and current go every sixth tick, boards are spread over the five others. None of that was changed, and no machine is skipped because it is far away or out of sight.

## Proof that nothing else comes out

`tests/prof.gd -- state` runs a world for 4800 ticks (80 seconds of play) and takes a checksum of the whole state. 1.0.1 and 1.0.2 were compared after the last change of the simulation:

| World | Machines | Checksum |
|---|---|---|
| Works of cranks, crushers, belts, crates | 300 | identical |
| Played world, Era V | 496 | identical |
| Played world, Era VI | 517 | identical |

So no piece, joule or litre was gained or lost against 1.0.1 in these worlds. The tests for conservation in the suite are untouched and pass as well.

## Cost

| | 1.0.1 | 1.0.2 |
|---|---|---|
| Whole tick, 1000 machines | 6.71 ms | 4.99 ms |
| of it: gathering inputs | 2.94 ms | 1.67 ms |
| of it: machines | 3.11 ms | 2.51 ms |

Later changes (idle machines passed over, animation of far ones by turns) are not in this table; they are in the frame times of [BEFORE_AFTER_COMPARISON.md](BEFORE_AFTER_COMPARISON.md).

The played world with 517 machines takes 6.4 ms a tick on the mean, but unevenly: 1.4 ms in the easiest tick, 9.8 ms in the one with the electrical network. That is the main reason for uneven frames there. What is left is mostly circuits being solved (P-14, P-15).
