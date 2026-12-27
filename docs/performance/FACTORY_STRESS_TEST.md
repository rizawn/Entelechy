# Large works

Preset Laptop, 1920 x 1080 at 75 %, Iris Xe. All machines run all the time, near or far. The number of pieces made was not made smaller to win time: the checksums of three worlds are the same in both versions, see [SIMULATION_OPTIMIZATION.md](SIMULATION_OPTIMIZATION.md).

## Shafts, crushers, belts, crates

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| meadow | 30.1 | 19.9 | 33 to 50 | 32.1 to 21.6 | 32.7 to 22.5 | 34 % |
| forest | 21.1 | 15.4 | 47 to 65 | 23.4 to 17.1 | 24.8 to 18.2 | 27 % |
| river | 20.8 | 14.0 | 48 to 71 | 26.5 to 15.6 | 28.0 to 16.6 | 32 % |
| land from above | 26.6 | 20.9 | 38 to 48 | 29.4 to 22.8 | 31.5 to 24.6 | 21 % |
| works, 100 machines | 28.5 | 22.9 | 35 to 44 | 31.5 to 29.6 | 33.2 to 38.3 | 19 % |
| works, 500 machines | 34.0 | 26.8 | 29 to 37 | 38.0 to 33.2 | 40.6 to 35.4 | 21 % |
| works, 1000 machines | 42.8 | 33.1 | 23 to 30 | 54.8 to 38.9 | 61.8 to 42.9 | 23 % |
| works, 2000 machines | 139.7 | 66.7 | 7 to 15 | 157.3 to 106.0 | 184.6 to 117.5 | 52 % |

## Steam

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| steam, 100 machines | 29.9 | 24.0 | 33 to 42 | 35.9 to 29.4 | 41.1 to 61.8 | 20 % |
| steam, 500 machines | 34.1 | 26.5 | 29 to 38 | 40.3 to 34.2 | 41.6 to 35.6 | 22 % |
| steam, 1000 machines | 40.7 | 32.1 | 25 to 31 | 52.8 to 43.4 | 57.7 to 47.8 | 21 % |

## Electrical, Era III

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| era 3, 20 machines | 28.8 | 23.6 | 35 to 42 | 34.8 to 28.5 | 74.9 to 30.6 | 18 % |
| era 3, 100 machines | 28.1 | 22.8 | 36 to 44 | 32.8 to 27.7 | 34.7 to 30.5 | 19 % |
| era 3, 500 machines | 34.1 | 32.8 | 29 to 30 | 46.0 to 47.3 | 51.4 to 54.0 | 4 % |
| era 3, 1000 machines | 41.7 | 35.0 | 24 to 29 | 71.3 to 54.5 | 74.8 to 66.8 | 16 % |

The line of 500 machines in 1.0.2 was a stray: the scene was measured twice more in both versions, one after the other, and gave 33.9 to 27.7 and 33.9 to 27.2 ms, 99 % 51.8 to 45.7 and 51.4 to 44.5 ms. The other lines came out the same within 4 %. With 20 machines 1.0.2 has three slow frames of 55 to 75 ms right after the works are set up, which make up its 99 %; 1.0.1 has one or two.

## Genesis campus BP-250

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| campus, 327 machines | 27.6 | 22.3 | 36 to 45 | 33.4 to 27.6 | 41.4 to 78.9 | 19 % |

## A world as it is played: 517 machines, network of 1279 nodes, boards, computers, a train

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| played, on foot | 38.1 | 28.5 | 26 to 35 | 63.0 to 49.7 | 81.1 to 63.6 | 25 % |
| played, from above | 31.1 | 23.8 | 32 to 42 | 50.6 to 43.2 | 53.7 to 46.2 | 23 % |
| played, window Inventory | 30.6 | 23.8 | 33 to 42 | 51.4 to 43.1 | 56.9 to 46.3 | 22 % |
| played, window Factory | 34.4 | 24.9 | 29 to 40 | 54.7 to 43.8 | 141.8 to 85.9 | 27 % |
| played, window Plans | 30.6 | 23.8 | 33 to 42 | 50.8 to 42.6 | 58.2 to 46.8 | 22 % |
| played, window Journal | 36.0 | 24.3 | 28 to 41 | 52.2 to 42.9 | 58.4 to 47.1 | 33 % |
| played, map | 37.5 | 9.2 | 27 to 108 | 60.0 to 28.7 | 77.9 to 37.1 | 75 % |

## What this means

- Up to about 500 machines the graphics unit is the limit. Around 1000 both are. At 2000 it is the simulation, which runs on one core.
- At 2000 machines a tick took 16.7 ms in 1.0.1 and takes 11.5 ms in 1.0.2, with the same 2400 pieces in 30 seconds. 1.0.1 had no time left there to draw; the game would run slower than the clock. 1.0.2 keeps up, at 15 FPS.
- So 2000 machines work, but are not pleasant to play on this PC.

## Half an hour without a pause

The played world with 517 machines, `perf.gd played ... 1620`: the program ran 33 minutes, 27 of them measured minute by minute.

| | First minute | Last minute |
|---|---|---|
| Mean | 33.1 ms | 31.9 ms |
| 99 % | 46.9 ms | 44.0 ms |
| Memory, graphics memory | 380, 375 MB | 380, 375 MB |
| Nodes, objects | 15103, 26151 | 15103, 26151 |

The slowest minute was the third with 37.1 ms. Its cause is not known. Nothing grew and nothing became slower. The world stood ready but mostly idle: its deposits are used up, only boards, programs, network and train ran.
