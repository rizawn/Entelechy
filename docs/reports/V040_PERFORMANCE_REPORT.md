# Performance | 0.4.0

Ryzen AI 7 350, RTX 5060 Laptop, Windows 11, on the mains, 1920x1080, VSync off, no other heavy program running. `tests/bench.gd`, one scene after another, build from the project. Milliseconds a frame: mean / p95 / p99. The 1 % low in frames a second is 1000 divided by p99.

## Against 0.3.6, High

| Scene | 0.3.6 | 0.4.0 |
|---|---|---|
| 100 mechanical machines | 6.43 / 7.19 / 7.69 | 6.46 / 7.15 / 7.96 |
| 500 | 8.21 / 9.49 / 12.17 | 8.25 / 10.09 / 12.09 |
| 1000 | 13.91 / 15.63 / 18.31 | 13.91 / 16.14 / 17.45 |
| 100 steam machines, pipes and belts | 6.33 / 7.33 / 7.95 | 6.49 / 7.44 / 8.93 |
| 500 | 7.89 / 9.92 / 12.54 | 8.60 / 11.26 / 14.80 |
| 1000 | 17.07 / 21.00 / 28.00 | 18.70 / 24.20 / 28.63 |

Shaft works cost the same as before. Steam works of 500 and more machines came out about 9 % slower. The cause was not traced, and two runs of the same scene differ by up to 8 % (500 machines: 8.60 and 9.26 ms), so part of it may be chance.

## All scenes of 0.4.0

| Scene | High | Laptop | Low | Shown |
|---|---|---|---|---|
| Grassland, first person | 5.96 / 6.30 / 6.89 | 2.16 / 2.71 / 3.32 | | |
| Forest, first person | 4.11 / 4.37 / 4.83 | 1.56 / 1.91 / 2.36 | | |
| River valley | 3.83 / 4.10 / 4.76 | 1.61 / 2.06 / 2.60 | | |
| Small workshop | 6.33 / 6.74 / 7.37 | 2.17 / 2.50 / 2.82 | | |
| Industrial works, 100 machines | 6.48 / 7.56 / 8.26 | 3.39 / 5.04 / 7.12 | 1.78 / 2.39 / 3.09 | engines, dynamos, motors, belts, arms |
| 500 | 9.64 / 12.53 / 14.56 | 6.32 / 8.39 / 10.20 | 5.96 / 7.68 / 12.33 | 25 works |
| 1000 | 21.21 / 26.42 / 29.66 | 17.71 / 22.86 / 26.77 | 16.33 / 20.16 / 21.98 | 50 works |
| Steam works, 1000 | 18.70 / 24.20 / 28.63 | 14.15 / 19.25 / 23.20 | | |
| Four storeys, 640 parts | 10.55 / 14.96 / 19.59 | 4.23 / 7.90 / 9.14 | 3.13 / 6.01 / 8.40 | 144 cells a floor, columns |
| Concrete site, 400 cells | 7.41 / 11.03 / 11.92 | 3.37 / 6.14 / 8.75 | 3.10 / 5.93 / 9.67 | 700 of its concrete poured |
| Flight, 20 m a frame | 3.26 / 5.03 / 7.90 | 2.14 / 5.53 / 7.50 | | new land all the time, slowest frame 12.8 ms |

Rail scene: not measured, there is no railway.

## Where the time goes

| 1000 industrial machines | High | Laptop | Low |
|---|---|---|---|
| Frames a second | 47 | 56 | 61 |
| Slowest frame | 149 ms | 141 ms | 142 ms |
| CPU of drawing / GPU | 6.5 / 7.2 ms | 3.9 / 2.5 ms | 3.4 / 2.0 ms |
| Simulation, one tick | 4.1 ms | 3.8 ms | 3.7 ms |
| Memory / video memory | 334 / 780 MB | 253 / 489 MB | 240 / 444 MB |

At 1000 machines the limit is the simulation and the moving parts on one CPU core, not the graphics card. That is why Low gains little there. At 100 machines it is the graphics card. What makes the single slowest frame was not traced.

Laptop preset: a third to a half of the frame time of High in ordinary scenes, and it stops at its frame limit in play (the limit is off in this measurement).

## Ten minutes with 1000 steam machines

| After | mean / p95 / p99 | Memory | Nodes | Objects |
|---|---|---|---|---|
| 1 min | 21.48 / 29.26 / 34.07 | 316 MB | 13378 | 17614 |
| 5 min | 16.85 / 22.42 / 24.42 | 316 MB | 13378 | 17614 |
| 10 min | 18.21 / 24.64 / 29.47 | 316 MB | 13378 | 17614 |

Memory, nodes and objects did not move. Frame time went up and down between 16.9 and 21.7 ms without a trend.

## Not measured

Temperature, power draw and fan noise: no reliable reading was available, so nothing is claimed. Integrated graphics and AMD cards. Battery. A person's own factory.
