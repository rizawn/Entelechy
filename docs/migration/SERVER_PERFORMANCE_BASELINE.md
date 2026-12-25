# What this PC can do | 2026-12-25

Core i7-1165G7 (4 cores, 8 threads), 15.8 GB, Iris Xe, on the mains. **Not comparable with the figures of the old PC** (Ryzen AI 7 350, RTX 5060): another processor, another graphics chip, and Vulkan instead of Direct3D 12.

## Building and testing

| | Time | Memory |
|---|---|---|
| Native library, Debug and Release, with their 7 tests each, from nothing | 31 s | |
| First import of the assets, 2494 files | 60 s | |
| Release export | 27 s | |
| All 31 headless suites, 4 at once | 332 s, nearly all processor time of 8 threads | 535 MB at most for one suite |
| Longest suite, `test_audit_parts.gd` | 215 s | |
| `test_items.gd`, the one that used to run out of time | 24.5 s | 535 MB |
| One suite alone, start of Godot included | 5 to 60 s | 220 to 350 MB |

Run at most 4 suites at once, 3 while a window is open. `run_tests.ps1` looks at the free memory and at the number of processors by itself.

## The solvers

| | Debug | Release |
|---|---|---|
| Circuits, 512 699 checks | 1.01 s | 0.15 s |
| Mechanical networks | 1.43 s | 0.90 s |
| Water, steam, fire | 0.45 s | 0.37 s |

In the game, electrical works under load, Release:

| Machines | Whole tick (60 a second) | One step of the current (10 a second) |
|---|---|---|
| 20 | 0.09 ms | 0.28 ms |
| 100 | 0.38 ms | 1.24 ms |
| 500 | 1.84 ms | 7.09 ms |
| 1000 | 4.54 ms | 13.09 ms |

## The game in a window, Vulkan

| 1920x1061, preset Laptop | Mean | p95 | p99 |
|---|---|---|---|
| 100 machines | 28.7 ms, 35 a second | 37.8 | 40.2 |
| 500 | 33.6 ms, 30 | 47.9 | 61.8 |
| 1000 | 46.9 ms, 21 | 80.2 | 106.8 |

High gives 13 to 17 frames a second at 1370x749. Ten minutes with 1000 machines: 30 to 36 ms in every minute, memory constant at 220 MB. The whole table is in `docs/reports/V050_PERFORMANCE_REPORT.md`, the raw lines in `docs/reports/data/v050_bench.txt`.

The graphics chip sets the limit, not the processor. The survival play therefore runs here with a settings file of its own: light graphics, but the same distance in which the world is loaded.

## Disk

| | |
|---|---|
| Repository with `.git` | 348 MB of files, 181 MB history |
| `.godot`, imported assets | 147 MB |
| `C:\IzoLabs\EntelechyCache` | 2 GB, of it 1.2 GB the downloaded templates, which can be deleted |
| Free on C: | 25 GB of 281 GB |

25 GB is enough for now. One release takes 260 MB, one round of all tests a few MB.

## Not measured

Temperature, power draw, running on battery, days without a restart.
