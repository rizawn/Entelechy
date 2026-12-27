# 1.0.1 and 1.0.2 side by side

Intel Iris Xe, no frame limit, no vertical sync, 300 frames for each line, 1.0.1 first and 1.0.2 after it, nothing else running. Tool: `tests/perf.gd`, the same file in both source trees. "Mean" and percentiles are whole frames, not graphics time alone. "Longest" is left out: in works it is the frame in which the machines are set up.

## Laptop, 1920 x 1080 at 75 %

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| meadow | 30.1 | 19.9 | 33 to 50 | 32.1 to 21.6 | 32.7 to 22.5 | 34 % |
| forest | 21.1 | 15.4 | 47 to 65 | 23.4 to 17.1 | 24.8 to 18.2 | 27 % |
| river | 20.8 | 14.0 | 48 to 71 | 26.5 to 15.6 | 28.0 to 16.6 | 32 % |
| land from above | 26.6 | 20.9 | 38 to 48 | 29.4 to 22.8 | 31.5 to 24.6 | 21 % |
| works, 100 machines | 28.5 | 22.9 | 35 to 44 | 31.5 to 29.6 | 33.2 to 38.3 | 19 % |
| works, 500 machines | 34.0 | 26.8 | 29 to 37 | 38.0 to 33.2 | 40.6 to 35.4 | 21 % |
| works, 1000 machines | 42.8 | 33.1 | 23 to 30 | 54.8 to 38.9 | 61.8 to 42.9 | 23 % |

A world played by scripts up to Era VI, 517 machines, the whole game with its windows:

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| played, on foot | 38.1 | 28.5 | 26 to 35 | 63.0 to 49.7 | 81.1 to 63.6 | 25 % |
| played, from above | 31.1 | 23.8 | 32 to 42 | 50.6 to 43.2 | 53.7 to 46.2 | 23 % |
| played, window Inventory | 30.6 | 23.8 | 33 to 42 | 51.4 to 43.1 | 56.9 to 46.3 | 22 % |
| played, window Factory | 34.4 | 24.9 | 29 to 40 | 54.7 to 43.8 | 141.8 to 85.9 | 27 % |
| played, window Plans | 30.6 | 23.8 | 33 to 42 | 50.8 to 42.6 | 58.2 to 46.8 | 22 % |
| played, window Journal | 36.0 | 24.3 | 28 to 41 | 52.2 to 42.9 | 58.4 to 47.1 | 33 % |
| played, map | 37.5 | 9.2 | 27 to 108 | 60.0 to 28.7 | 77.9 to 37.1 | 75 % |

## Performance, 1920 x 1080 at 70 %

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| meadow | 19.4 | 15.0 | 52 to 67 | 21.6 to 16.7 | 23.5 to 17.2 | 22 % |
| forest | 15.0 | 12.2 | 67 to 82 | 16.8 to 13.9 | 20.1 to 14.3 | 19 % |
| river | 14.0 | 11.0 | 71 to 91 | 15.5 to 12.2 | 16.1 to 12.6 | 21 % |
| land from above | 17.7 | 14.5 | 57 to 69 | 19.3 to 16.2 | 20.2 to 17.5 | 18 % |
| works, 100 machines | 19.4 | 16.4 | 52 to 61 | 21.9 to 21.5 | 22.9 to 27.4 | 15 % |
| works, 500 machines | 23.4 | 19.5 | 43 to 51 | 29.9 to 23.9 | 31.6 to 26.2 | 17 % |
| works, 1000 machines | 32.6 | 24.9 | 31 to 40 | 37.6 to 34.6 | 43.4 to 38.0 | 24 % |

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| played, on foot | 28.2 | 21.7 | 35 to 46 | 48.0 to 39.1 | 54.2 to 47.7 | 23 % |
| played, from above | 27.1 | 21.9 | 37 to 46 | 47.1 to 39.0 | 49.1 to 44.8 | 19 % |
| played, window Inventory | 25.9 | 21.5 | 39 to 46 | 45.0 to 39.5 | 48.8 to 44.8 | 17 % |
| played, window Factory | 29.1 | 22.1 | 34 to 45 | 46.0 to 38.4 | 140.7 to 83.8 | 24 % |
| played, window Plans | 26.1 | 20.7 | 38 to 48 | 46.4 to 34.2 | 51.0 to 39.5 | 21 % |
| played, window Journal | 31.3 | 21.4 | 32 to 47 | 47.2 to 33.6 | 52.1 to 42.4 | 32 % |
| played, map | 33.2 | 9.1 | 30 to 110 | 60.4 to 31.0 | 76.4 to 42.6 | 73 % |

## Balanced, 1920 x 1080 at 85 %

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| meadow | 39.3 | 26.6 | 25 to 38 | 42.5 to 28.4 | 45.7 to 29.7 | 32 % |
| forest | 28.3 | 22.4 | 35 to 45 | 30.4 to 24.8 | 33.2 to 26.6 | 21 % |
| river | 24.9 | 19.8 | 40 to 51 | 27.5 to 21.9 | 33.5 to 23.0 | 20 % |
| land from above | 39.1 | 32.2 | 26 to 31 | 42.1 to 34.5 | 48.8 to 36.9 | 18 % |
| works, 100 machines | 41.0 | 34.8 | 24 to 29 | 44.4 to 46.6 | 48.2 to 50.1 | 15 % |
| works, 500 machines | 48.9 | 40.9 | 20 to 24 | 53.8 to 47.1 | 57.5 to 48.7 | 16 % |
| works, 1000 machines | 59.8 | 49.2 | 17 to 20 | 73.0 to 56.3 | 77.8 to 74.5 | 18 % |

## High, 1920 x 1080 at 100 %

Not meant for this unit. It shows that nothing was taken away there.

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| meadow | 93.8 | 93.8 | 11 to 11 | 97.5 to 97.5 | 99.8 to 98.9 | -0 % |
| forest | 65.0 | 65.3 | 15 to 15 | 66.9 to 68.3 | 69.1 to 70.0 | -0 % |
| river | 58.6 | 59.0 | 17 to 17 | 64.1 to 61.8 | 68.3 to 64.8 | -1 % |
| land from above | 94.7 | 94.6 | 11 to 11 | 97.9 to 98.7 | 106.5 to 105.2 | 0 % |
| works, 100 machines | 96.7 | 96.6 | 10 to 10 | 101.3 to 101.2 | 105.5 to 112.4 | 0 % |
| works, 500 machines | 105.3 | 104.2 | 9 to 10 | 115.4 to 111.0 | 123.7 to 116.3 | 1 % |
| works, 1000 machines | not finished | 115.5 | 9 | 129.7 | 135.4 | |

## Laptop, 2560 x 1440 at 60 %

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| played, on foot | 42.2 | 31.4 | 24 to 32 | 64.0 to 54.3 | 76.2 to 65.1 | 26 % |
| played, from above | 34.7 | 26.8 | 29 to 37 | 54.8 to 45.9 | 58.3 to 48.8 | 23 % |
| played, window Inventory | 34.2 | 26.6 | 29 to 38 | 52.9 to 46.6 | 60.9 to 48.3 | 22 % |
| played, window Factory | 38.3 | 28.1 | 26 to 36 | 58.3 to 46.7 | 147.2 to 87.3 | 27 % |
| played, window Plans | 34.4 | 26.7 | 29 to 37 | 54.1 to 46.0 | 57.6 to 51.4 | 22 % |
| played, window Journal | 39.6 | 27.3 | 25 to 37 | 55.1 to 47.0 | 61.5 to 51.9 | 31 % |
| played, map | 41.0 | 9.9 | 24 to 101 | 63.6 to 28.8 | 82.0 to 44.7 | 76 % |

Land and works at this size, 1.0.2 only:

| Scene | Mean ms, 1.0.1 | 1.0.2 | FPS | 95 % ms | 99 % ms | Time saved |
|---|---|---|---|---|---|---|
| meadow | not finished | 24.3 | 41 | 26.4 | 27.0 | |
| forest | not finished | 18.7 | 53 | 20.8 | 23.0 | |
| river | not finished | 17.0 | 59 | 18.8 | 20.0 | |
| land from above | not finished | 27.1 | 37 | 29.1 | 31.0 | |
| works, 100 machines | not finished | 28.8 | 35 | 32.4 | 46.6 | |
| works, 500 machines | not finished | 34.6 | 29 | 38.1 | 42.3 | |
| works, 1000 machines | not finished | 41.3 | 24 | 51.7 | 67.1 | |

## Memory in the played world, on foot

| | 1.0.1 | 1.0.2 |
|---|---|---|
| Memory counted by the engine | 403 MB | 408 MB |
| Graphics memory | 450 MB | 497 MB |
| Draw calls | 3651 | 3277 |
| Triangles | 1.29 M | 1.11 M |

1.0.2 holds the pictures of all items from the start (about 60 MB). 1.0.1 loaded them when the journal was opened.

## The exported games

Both exe files, the same world of 517 machines, the same settings (Laptop, no limit), window 1280 x 720, the panel of F3 after 25 seconds: 39 FPS in 1.0.1, 50 FPS in 1.0.2. One reading each. Everything else on this page was measured from the sources with the same engine, because the exe takes no script.

## Noise and discarded runs

- The same scene differs by up to 10 % between runs an hour apart. Why was not looked into; warmth is likely. Pairs were therefore taken close together.
- One run of the played world in 1.0.1 (55 ms) was thrown away: another measurement still ran beside it. It was taken again alone some ten minutes after its partner (38 ms).
