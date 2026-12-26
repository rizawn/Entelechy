# Performance, 1.0.0 against 1.0.1

Measured on 2026-12-26 by a script, on the server PC. Raw output: [performance/](performance/).

| | |
|---|---|
| Processor, graphics | Intel Core i7-1165G7 (4 cores), Intel Iris Xe (built in), driver 32.0.101.5768 |
| System | Windows 11 Home, Godot 4.7.2, Vulkan, Forward+ |
| Picture | 1370 x 749: Windows made the window of 1920 x 1080 as small as the screen of this laptop. The same for both versions |
| Settings | preset "Laptop", no vsync, no limit |
| Command | `godot --path <game> --resolution 1920x1080 -s res://tests/bench.gd -- <scene> 5` |
| How | the same script for both versions, by turns, two rounds, the mean of both is shown; all other work on the PC stood still |
| 1.0.0 | sources of `69cb988` with the library that was released |
| 1.0.1 | `a5c8325`; the two scenes of mining at `b6f21ca`, after the repair below and in rounds of their own |

**In short:** 1.0.1 is no faster than 1.0.0. On this laptop the same view takes 0 to 13 % longer, mostly about 1 ms, and 20 MB more memory. The campus of 327 machines comes out better only because one round of 1.0.0 had a single stall of 1.5 s; without it both are alike. A large graphics card was not measured for 1.0.1; the audit of the main PC (RTX 5060) was made with 1.0.0.

## Works

| Scene | 1.0.0 frame (fps) | 1.0.1 frame (fps) | Change | p95 / p99 / longest, 1.0.0 | p95 / p99 / longest, 1.0.1 | CPU 1.0.0 / 1.0.1 | GPU 1.0.0 / 1.0.1 | Memory MB 1.0.0 / 1.0.1 | Works, ms a step 1.0.0 / 1.0.1 | Pieces in 30 s 1.0.0 / 1.0.1 |
|---|---|---|---|---|---|---|---|---|---|---|
| mining, 100 machines | 19.7 ms (51) | 18.5 ms (54) | -6 % | 23.2 / 25.8 / 43 | 22.9 / 24.6 / 28 | 2.3 / 2.2 | 19.1 / 17.9 | 216 / 240 | 0.70 / 0.75 | 14 / 50 |
| mining, 500 machines | 22.1 ms (45) | 22.4 ms (45) | +1 % | 26.6 / 37.8 / 116 | 29.2 / 32.6 / 105 | 3.1 / 3.0 | 21.1 / 21.5 | 238 / 261 | 3.04 / 3.84 | 74 / 260 |
| mining, 1000 machines | 29.1 ms (34) | 39.9 ms (25) | +37 % | 36.7 / 91.8 / 181 | 55.9 / 86.8 / 145 | 5.3 / 4.2 | 25.6 / 25.9 | 258 / 282 | 6.63 / 8.53 | 134 / 510 |
| mining a field, 100 machines | - | 18.8 ms (53) | new | - | 22.3 / 24.4 / 79 | - / 2.4 | - / 18.0 | - / 258 | - / 0.75 | - / 20 |
| mining a field, 500 machines | - | 22.2 ms (45) | new | - | 27.5 / 30.3 / 113 | - / 3.2 | - / 21.2 | - / 269 | - / 3.38 | - / 90 |
| mining a field, 1000 machines | - | 30.1 ms (33) | new | - | 37.7 / 39.8 / 217 | - / 5.3 | - / 25.4 | - / 283 | - / 7.30 | - / 170 |
| robots, 50 machines | 17.4 ms (57) | 19.7 ms (51) | +13 % | 20.3 / 25.0 / 39 | 24.4 / 34.3 / 66 | 2.3 / 2.2 | 16.7 / 18.9 | 234 / 255 | 0.19 / 0.23 | 70 / 70 |
| robots, 250 machines | 20.9 ms (48) | 21.4 ms (47) | +3 % | 28.0 / 30.6 / 134 | 28.1 / 31.6 / 132 | 2.7 / 2.7 | 19.9 / 20.3 | 240 / 262 | 0.94 / 0.96 | 360 / 360 |
| robots, 500 machines | 22.8 ms (44) | 23.9 ms (42) | +5 % | 33.4 / 37.8 / 153 | 34.7 / 37.9 / 176 | 3.5 / 3.5 | 21.4 / 22.5 | 250 / 272 | 1.89 / 2.00 | 725 / 705 |
| campus, 327 machines | 22.6 ms (44) | 20.8 ms (48) | -8 % | 25.1 / 29.3 / 845 | 24.8 / 30.3 / 147 | 6.8 / 4.5 | 19.2 / 19.6 | 266 / 288 | 0.59 / 0.63 | 0 / 0 |

"Mining" is cranks, drills, belts and crates, five machines a line. "Robots" are cells of a robot, three crates and a terminal. "Campus" is the official plan BP-250, the integrated Genesis works. "Works" is the time of one step of all machines, sixty a second.

- The drills of 1.0.1 bring up four times as much from the same deposit, so belts and crates have more to do. That is what the longer frames of 1000 machines are; "mining a field", which brings up a like amount, takes about as long as 1.0.0.
- 1000 machines on this laptop is below 30 fps when every line carries much. This is a limit and is not solved.
- The longest frames, 0.1 to 0.2 s, come when the scene has just been built.

### Found and repaired

The first measurement of 1.0.1 had 42.8 ms a frame and 10.2 ms a step for 1000 mining machines. A drill on a deposit in a part of the land that is not loaded worked that land out anew at every stroke. It is looked up once now: 39.9 ms a frame, 8.5 ms a step. 1.0.0 did the same, but its drills are slower. (R-20)

## Mechanical works

| Scene | 1.0.0 frame (fps) | 1.0.1 frame (fps) | Change | p95 / p99 / longest, 1.0.0 | p95 / p99 / longest, 1.0.1 | CPU 1.0.0 / 1.0.1 | GPU 1.0.0 / 1.0.1 | Memory MB 1.0.0 / 1.0.1 |
|---|---|---|---|---|---|---|---|---|
| 10 components | 17.3 ms (58) | 19.3 ms (52) | +12 % | 20.8 / 26.4 / 28 | 25.2 / 31.4 / 35 | 2.4 / 2.1 | 16.6 / 18.6 | 211 / 233 |
| 20 components | 16.8 ms (59) | 17.3 ms (58) | +3 % | 18.4 / 19.8 / 24 | 20.1 / 21.9 / 29 | 2.5 / 2.3 | 16.1 / 16.6 | 212 / 234 |
| 100 components | 18.8 ms (53) | 18.7 ms (54) | -1 % | 21.5 / 24.8 / 69 | 20.6 / 23.0 / 81 | 2.3 / 2.2 | 18.0 / 17.8 | 218 / 240 |
| 500 components | 22.8 ms (44) | 23.7 ms (42) | +4 % | 25.8 / 27.9 / 154 | 27.7 / 29.8 / 162 | 3.8 / 4.0 | 21.6 / 22.4 | 248 / 270 |
| 1000 components | 28.4 ms (35) | 29.0 ms (34) | +2 % | 31.9 / 34.9 / 207 | 34.0 / 39.6 / 185 | 6.2 / 6.3 | 26.9 / 27.4 | 274 / 296 |

## Steam works

| Scene | 1.0.0 frame (fps) | 1.0.1 frame (fps) | Change | p95 / p99 / longest, 1.0.0 | p95 / p99 / longest, 1.0.1 | CPU 1.0.0 / 1.0.1 | GPU 1.0.0 / 1.0.1 | Memory MB 1.0.0 / 1.0.1 |
|---|---|---|---|---|---|---|---|---|
| steam, 100 machines | 19.0 ms (53) | 20.4 ms (49) | +7 % | 22.5 / 34.3 / 41 | 24.4 / 55.4 / 59 | 2.5 / 2.4 | 18.4 / 19.7 | 218 / 239 |
| steam, 500 machines | 22.0 ms (45) | 23.2 ms (43) | +5 % | 28.9 / 38.1 / 132 | 31.2 / 36.2 / 148 | 3.7 / 3.8 | 21.0 / 22.0 | 239 / 261 |
| steam, 1000 machines | 32.0 ms (31) | 33.2 ms (30) | +4 % | 43.3 / 60.9 / 145 | 44.2 / 57.8 / 135 | 5.9 / 5.8 | 24.9 / 25.4 | 261 / 282 |

## Electrical works

| Scene | 1.0.0 frame (fps) | 1.0.1 frame (fps) | Change | p95 / p99 / longest, 1.0.0 | p95 / p99 / longest, 1.0.1 | CPU 1.0.0 / 1.0.1 | GPU 1.0.0 / 1.0.1 | Memory MB 1.0.0 / 1.0.1 |
|---|---|---|---|---|---|---|---|---|
| era 3, 20 machines | 19.5 ms (51) | 19.1 ms (52) | -2 % | 34.2 / 44.0 / 54 | 22.7 / 41.2 / 56 | 2.4 / 2.4 | 18.8 / 18.4 | 213 / 235 |
| era 3, 100 machines | 19.1 ms (52) | 19.4 ms (51) | +2 % | 22.7 / 24.4 / 75 | 24.3 / 28.4 / 75 | 2.6 / 2.6 | 18.2 / 18.7 | 219 / 241 |
| era 3, 500 machines | 23.9 ms (42) | 23.4 ms (43) | -2 % | 38.4 / 46.2 / 175 | 34.6 / 40.2 / 178 | 4.4 / 4.3 | 22.1 / 22.0 | 242 / 264 |
| era 3, 1000 machines | 32.5 ms (31) | 32.0 ms (31) | -2 % | 58.0 / 68.2 / 166 | 50.8 / 64.5 / 159 | 6.6 / 6.5 | 26.5 / 26.6 | 269 / 290 |

## Land and workshop

| Scene | 1.0.0 frame (fps) | 1.0.1 frame (fps) | Change | p95 / p99 / longest, 1.0.0 | p95 / p99 / longest, 1.0.1 | CPU 1.0.0 / 1.0.1 | GPU 1.0.0 / 1.0.1 | Memory MB 1.0.0 / 1.0.1 |
|---|---|---|---|---|---|---|---|---|
| grassland, first person | 22.4 ms (45) | 23.4 ms (43) | +4 % | 26.5 / 28.0 / 29 | 26.8 / 28.1 / 29 | 3.0 / 2.6 | 21.7 / 22.6 | 210 / 232 |
| forest, first person | 14.3 ms (70) | 15.4 ms (65) | +8 % | 15.9 / 17.1 / 18 | 16.8 / 17.5 / 18 | 1.9 / 1.7 | 13.7 / 14.7 | 213 / 236 |
| river valley | 13.2 ms (75) | 14.5 ms (69) | +9 % | 14.8 / 15.8 / 16 | 16.6 / 18.2 / 19 | 2.3 / 2.1 | 12.6 / 13.8 | 209 / 232 |
| small workshop | 20.2 ms (50) | 21.1 ms (47) | +5 % | 22.3 / 23.4 / 26 | 23.3 / 24.7 / 25 | 2.4 / 2.2 | 19.5 / 20.3 | 215 / 238 |
| machine, first person | 24.4 ms (41) | 24.5 ms (41) | +0 % | 30.0 / 32.0 / 33 | 27.7 / 30.4 / 31 | 3.1 / 2.8 | 23.8 / 23.7 | 215 / 238 |
| altitude 500 m | 18.3 ms (55) | 20.0 ms (50) | +9 % | 20.8 / 22.9 / 24 | 22.1 / 23.5 / 24 | 3.1 / 2.7 | 17.6 / 19.3 | 212 / 235 |
| altitude 3000 m | 21.1 ms (47) | 23.8 ms (42) | +12 % | 23.2 / 25.6 / 27 | 27.2 / 28.8 / 30 | 3.8 / 3.4 | 20.5 / 23.1 | 214 / 237 |
| altitude 10000 m | 21.9 ms (46) | 23.5 ms (43) | +7 % | 24.4 / 27.3 / 28 | 25.6 / 27.0 / 28 | 4.2 / 3.7 | 21.3 / 22.8 | 214 / 237 |
| flight 20 m per frame | 9.7 ms (103) | 10.2 ms (98) | +5 % | 12.4 / 21.6 / 27 | 13.0 / 21.9 / 27 | 0.6 / 0.5 | 9.1 / 9.6 | 193 / 218 |

## Played worlds

| Scene | 1.0.0 frame (fps) | 1.0.1 frame (fps) | Change | p95 / p99 / longest, 1.0.0 | p95 / p99 / longest, 1.0.1 | CPU 1.0.0 / 1.0.1 | GPU 1.0.0 / 1.0.1 | Memory MB 1.0.0 / 1.0.1 |
|---|---|---|---|---|---|---|---|---|
| script world, end of Era V, 491 machines and a train | 19.8 ms (50) | 21.8 ms (46) | +10 % | 38.4 / 54.0 / 66 | 43.5 / 57.7 / 68 | 2.3 / 2.3 | 17.1 / 18.0 | 326 / 349 |
| every machine of 0.6.0, 365 machines, 2932 parts | 15.1 ms (66) | 16.6 ms (60) | +10 % | 17.9 / 20.1 / 35 | 19.8 / 21.2 / 22 | 2.0 / 2.0 | 14.4 / 16.0 | 270 / 293 |

## Where the extra millisecond comes from

It is the graphics unit, also in scenes without a machine. The ground now shows ore fields, far rivers are painted on, and floors no longer flicker against the ground (R-18). All three are in the shader of the ground, which fills most of the picture. This is the likely cause; the three were not measured one by one.

## Not measured

- 1.0.1 on the main PC: NOT TESTED.
- Hours of play without a break: NOT TESTED for 1.0.1.

