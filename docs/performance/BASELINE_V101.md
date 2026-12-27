# Baseline: 1.0.1 before any change

Sources of 1.0.1 (`501bbfe`, the game of the released exe), Intel Iris Xe, 1920 x 1080. The measuring scripts were copied into a separate, frozen tree; nothing else in it was touched.

| What | 1.0.1 |
|---|---|
| First start on this PC | preset High: 11 FPS in the meadow, 9 to 10 FPS in works of 100 to 500 machines |
| Preset Laptop, meadow, forest, river | 33, 47, 48 FPS |
| Works of 100, 500, 1000, 2000 machines, Laptop | 35, 29, 23, 7 FPS |
| Played world, 517 machines, on foot, Laptop | 26 FPS, 1 % of the frames slower than 81 ms |
| Run over new land, Laptop | mean 22.2 ms, 92 frames over 33 ms in 40 s |
| First opening of the journal | a stop of 1.4 s |
| First opening of the map | a stop of 0.6 s |
| Page Factory | a stop of 0.14 s every second |
| One tick with 1000 machines | 6.7 ms |

All pairs are in [BEFORE_AFTER_COMPARISON.md](BEFORE_AFTER_COMPARISON.md), the causes in [BOTTLENECK_LEDGER.md](BOTTLENECK_LEDGER.md).
