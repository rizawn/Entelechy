# Performance | 0.6.0

Core i7-1165G7 with its integrated Iris Xe (driver 32.0.101.5768), 16 GB, on the mains, Windows 11, Vulkan, Godot 4.7.2. `tests/bench_electronics.gd`, run from the project and not from the exported game. Raw lines: `data/v060_bench.txt`. No other heavy program ran beside it. This is the only PC at hand; the figures of 0.5.0 on the RTX 5060 cannot be compared with these.

A step of the game is a tenth of a second long. **Load** is the time a circuit takes of the time it lives through: 100 % would be the whole of one processor core.

## Circuits by themselves, without a window

| Circuit | Size | One step, all boards | Load |
|---|---|---|---|
| Blinkers on one supply, never at rest | 100 components, 62 nodes | 4.1 ms | 4.1 % |
| | 200 components, 122 nodes | 8.5 ms | 8.5 % |
| Amplifiers on one supply | 240 components, 162 nodes | 2.2 ms | 2.2 % |
| Blinkers, ten components a board | 100 on 10 boards | 1.9 ms | 1.9 % |
| | 500 on 50 boards | 11.0 ms | 11.0 % |
| | 1000 on 100 boards | 19.9 ms | 19.9 % |
| Counters with figures on one board | 80 components, 800 gates | 1.1 ms | 1.1 % |
| | 250 on 50 boards | 6.0 ms | 6.0 % |
| Programs that never wait | 1 processor | 0.02 ms | under 0.1 % |
| | 100 processors | 2.5 ms | 2.5 %, 22 million instructions a second |

What costs time is not the number of parts but how often something changes: a blinker wants 33 solutions a step, an amplifier at rest 2. Many small boards are cheaper than one large one.

## An electronics hall in a window

One works is 21 pieces: steam engine, three-phase alternator, two transformers, busbars, a housing with a circuit that never rests, two controllers with sensors, a computer that computes, a monitoring station, a hub, four machines of the chip line, two tanks and an electric pump. The boilers are kept full. Window 1370 x 749, VSync off. Milliseconds a frame: mean / p95 / p99.

| Machines | Laptop | High | Whole tick of the game | One step of all boards | Memory, Laptop / High |
|---|---|---|---|---|---|
| 21 | 18.07 / 22.30 / 31.83 | 62.78 / 72.53 / 84.04 | 0.27 ms | 0.33 ms | 181 / 228 MB |
| 105 | 19.76 / 25.56 / 33.45 | 61.10 / 74.02 / 81.07 | 1.22 ms | 1.73 ms | 194 / 240 MB |
| 315 | 22.67 / 34.80 / 46.17 | 65.63 / 85.03 / 107.44 | 3.62 ms | 5.41 ms | 222 / 270 MB |
| 630 | 34.55 / 51.89 / 75.58 | 85.43 / 115.72 / 157.09 | 7.17 ms | 10.75 ms | 264 / 315 MB |

- The graphics chip is the limit on both presets: 17 to 23 of the 18 to 35 ms on Laptop. **On this PC the game is playable on Laptop and not on High**, 12 to 16 frames a second there.
- With 630 machines 150 boards, controllers and computers run. All of them together take 10.8 ms ten times a second. They are spread over the ticks between, so no single frame carries all of it.
- The slowest single frame came to 444 ms with 630 machines. It is the first one after the hall was put there.

**Ten minutes without a break**, 630 machines, Laptop: every minute between 32.95 and 39.10 ms in the mean, the first one the slowest, 34.74 in the tenth. Memory 265 MB, 8836 nodes and 15 732 objects in each of the ten minutes: nothing grows. The slowest frame after the first minute was 92 ms.

The first series of this scene showed the computer as "off". That was a fault of the script: it read it after sixty steps of the boards without the power network, when the stores had run empty. The figures above come from the corrected scene, in which the computer counts and the station shows its six lines.

## Bounds, so that nothing grows without end

| What | Bound |
|---|---|
| Clock of a processor | 20 000 a second of the game. A program that never waits costs as much as any other |
| Events of the logic on one board | 20 000 in one go; what is left waits, and the board says "RUNS BEHIND" and at what share of its pace it lives |
| Readings kept for scope and analyzer | 20 000 for each of 8 probes, 200 of them in a tenth of a second |
| Curve of a monitoring station | 200 points for each of 16 lines |
| Data cable | 20 bytes a step for each net, 64 waiting bytes for each member |
| Terminal of a computer | 16 lines of 40 letters |

## How long things take to build and test

| What | Time |
|---|---|
| Native library and tests, clean, Release | 50 s |
| All suites, three processes side by side | 746 s, the largest one 482 MB |
| All suites, one after another | about 35 min |

## Limits of this PC

Four cores, 16 GB, no graphics card of its own. A test in a window and the suites side by side slow each other down, so window runs were made alone.
