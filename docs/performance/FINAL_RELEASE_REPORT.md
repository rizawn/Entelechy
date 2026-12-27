# 1.0.2: final report

**Class: PERFORMANCE UPDATE RELEASE CANDIDATE.** Verified on one PC with Intel Iris Xe. The RTX 5060 was not at hand and no person has played this version.

1.0.2 is smoother than 1.0.1 on this PC: 19 to 34 % less time for a picture with the preset Laptop, half the time in works of 2000 machines, and the long stops of journal and map are gone. High was not changed and is not faster.

| | |
|---|---|
| Source | `dev/v1.0.2-performance`, exe from `ce6d9e2`; files in [v1.0.2.md](../releases/v1.0.2.md) |
| Drawn by | Intel Iris Xe, Vulkan, Forward+ |
| Limit | the graphics unit up to about 500 machines, then both, at 2000 the simulation on one core |
| Numbers | [BEFORE_AFTER_COMPARISON.md](BEFORE_AFTER_COMPARISON.md), [FACTORY_STRESS_TEST.md](FACTORY_STRESS_TEST.md) |
| Tests | 585 passed, 0 failed; [REGRESSION_REPORT.md](REGRESSION_REPORT.md) |
| Temperatures | not measured |

## Targets of the directive

They were meant for the RTX 5060 and are open there. On Iris Xe at 1920 x 1080, Laptop / Performance:

| Target | Reached here |
|---|---|
| 50 to 100 machines, 120 FPS | no: 44 / 61 |
| 250 to 500 machines, 90 to 120 FPS | no: 37 / 51 |
| 1000 machines, 60 FPS | no: 30 / 40 |
| No repeated stops of 100 to 200 ms | in the played world: map at most 45 ms; Factory at most 88 ms; journal once 108 ms at its first opening |
| Smooth land | yes: no frame over 33 ms in the run, 92 before |

## Open

- P-14, P-15 and P-16 in [BOTTLENECK_LEDGER.md](BOTTLENECK_LEDGER.md): boards, electrical network, number of parts of a machine. The first two make frames uneven in a large electrical world.
- RTX 5060: choice of the card, High, Ultra, 1440p, 4K.
- Creating a new world and building were tested by the suite, not by hand in the exe.
