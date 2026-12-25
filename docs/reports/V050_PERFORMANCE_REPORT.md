# Performance | 0.5.0

Ryzen AI 7 350, RTX 5060 Laptop, Windows 11, on the mains, 1920x1080, VSync off. `tests/bench.gd`, one scene after another, run from the project and not from the exported game. Raw lines: `data/v050_bench.txt`. These runs used Direct3D 12. The release uses Vulkan (D-021), and on this PC the figures were not measured again with it. Milliseconds a frame: mean / p95 / p99. The 1 % low in frames a second is 1000 divided by p99.

## Against 0.4.0, High

| Scene | 0.4.0 | 0.5.0 |
|---|---|---|
| 100 mechanical machines | 6.46 / 7.15 / 7.96 | 6.08 / 6.64 / 8.34 |
| 500 | 8.25 / 10.09 / 12.09 | 8.17 / 9.36 / 10.16 |
| 1000 | 13.91 / 16.14 / 17.45 | 14.43 / 16.39 / 18.71 |
| 100 steam machines, pipes and belts | 6.49 / 7.44 / 8.93 | 6.27 / 7.42 / 8.46 |
| 500 | 8.60 / 11.26 / 14.80 | 7.68 / 9.86 / 12.07 |
| 1000 | 18.70 / 24.20 / 28.63 | 15.18 / 19.18 / 33.25 |
| 100 industrial machines | 6.48 / 7.56 / 8.26 | 6.40 / 7.56 / 8.92 |
| 500 | 9.64 / 12.53 / 14.56 | 11.38 / 15.21 / 18.22 |
| 1000 | 21.21 / 26.42 / 29.66 | 18.55 / 21.74 / 24.33 |
| Four storeys, 640 parts | 10.55 / 14.96 / 19.59 | 9.28 / 11.88 / 15.91 |
| Concrete site, 400 cells | 7.41 / 11.03 / 11.92 | 7.58 / 11.96 / 16.74 |
| Grassland, first person | 5.96 / 6.30 / 6.89 | 6.03 / 6.52 / 7.33 |
| Forest, first person | 4.11 / 4.37 / 4.83 | 4.18 / 4.46 / 4.68 |
| River valley | 3.83 / 4.10 / 4.76 | 3.89 / 4.17 / 4.75 |
| Small workshop | 6.33 / 6.74 / 7.37 | 6.33 / 6.78 / 7.15 |
| Flight, 20 m a frame | 3.26 / 5.03 / 7.90 | 3.32 / 5.14 / 12.75 |

Landscape and small works cost the same as before. Large steam works and 1000 industrial machines came out faster. Slower: 500 industrial machines by about 18 %, and the slowest frames of the concrete site, of the flight and of 1000 steam machines. No cause was traced, neither for the better nor for the worse figures. Each of these scenes ran once, and in 0.4.0 two runs of one scene already differed by up to 8 %.

## New scenes, High

| Scene | Mean / p95 / p99 |
|---|---|
| 10 mechanical machines | 5.89 / 6.45 / 6.94 |
| 20 | 5.84 / 6.30 / 6.64 |
| A machine close up, first person | 6.95 / 7.49 / 7.91 |
| Seen from 500 m | 5.03 / 5.42 / 7.92 |
| 3000 m | 5.01 / 5.91 / 6.44 |
| 10 000 m | 4.99 / 5.87 / 6.86 |

## The played world

The world of the survival script: 315 machines, 186 electrical parts, one train.

| Preset | Mean / p95 / p99 | Slowest frame | CPU of drawing / GPU | Memory / video memory |
|---|---|---|---|---|
| High, in the series | 11.53 / 18.00 / 22.12 | 28.0 ms | 6.80 / 4.47 ms | 258 / 1010 MB |
| High, alone | 5.69 mean | not kept | not kept | not kept |
| Laptop | 3.24 / 4.42 / 6.99 | 7.3 ms | 1.61 / 1.44 ms | 192 / 742 MB |
| Low | 2.87 / 3.93 / 6.18 | 7.0 ms | 1.37 / 1.20 ms | 181 / 704 MB |

High was measured twice and one figure is double the other. The cause was not traced. The run alone is not in the raw file; only its mean was noted. Until it is measured again, count on the slower one.

## Electrical works and ten minutes without a break

Measured on 2026-12-25 on another PC, the only one at hand: Core i7-1165G7 with its integrated Iris Xe (driver 32.0.101.5768), 16 GB, on the mains, Vulkan. One works is 20 machines: steam engine, three-phase alternator, two transformers, two motors, charger, battery, control circuit, lamps and meters. The boilers are kept full. The figures say how the works behave under load and what integrated graphics can do. They cannot be compared with the tables above.

| Machines | Laptop, 1920x1061 | High, 1370x749 | Whole tick | One step of the current | Memory, Laptop / High |
|---|---|---|---|---|---|
| 20 | 38.63 / 37.25 / 38.52, first frames of up to 1.8 s in it | 67.90 / 70.97 / 78.05 | 0.09 ms | 0.28 ms | 164 / 210 MB |
| 100 | 28.69 / 37.78 / 40.21 | 59.89 / 69.92 / 74.80 | 0.38 ms | 1.24 ms | 170 / 217 MB |
| 500 | 33.58 / 47.92 / 61.78 | 69.35 / 88.89 / 95.17 | 1.84 ms | 7.09 ms | 193 / 246 MB |
| 1000 | 46.90 / 80.22 / 106.76 | 76.73 / 106.23 / 122.34 | 4.54 ms | 13.09 ms | 220 / 271 MB |

- The window was not the same size in both series, so the presets cannot be compared with each other either.
- The motor of the first works turned at 150 rpm. In the series on High its lamp was read at 50 W at every size, and in both series at the end.
- The graphics chip is the limit: 28 to 38 of the 29 to 47 ms on Laptop, 59 to 75 of the 60 to 77 ms on High. Laptop is the preset for such a PC. High is not playable there, 13 to 17 frames a second.
- At 1000 machines one step of the current takes 13 ms. It comes ten times a second, so it makes single frames slow, which is seen in p95 and p99.

**Ten minutes without a break**, 1000 machines, Laptop: every minute between 29.72 and 35.51 ms in the mean, 30.62 in the eighth and 31.79 in the tenth, so nothing grows slower. Memory 220 MB, 11 886 nodes and 17 630 objects in each of the ten minutes. The slowest frame of all was 173 ms. At the end the motor turned at 150 rpm and the lamp had 50 W.

The older lines "era 3" and "soak" in the raw file, from the RTX 5060, are not used. They show lamps at 0 W. That was a fault of the script: it read them after sixty steps of the current without the shafts, when the alternators had run empty. Whether the engines of those runs had steam all the time cannot be told from the file. This scene has to be measured again on that PC.

## Where the time goes

| 1000 machines, High | Mechanical | Steam | Industrial |
|---|---|---|---|
| Frames a second | 69 | 66 | 54 |
| Slowest frame | 118 ms | 125 ms | 136 ms |
| CPU of drawing / GPU | 6.4 / 7.1 ms | 5.5 / 6.6 ms | 6.1 / 7.3 ms |
| Simulation, one tick | 3.5 ms | 2.2 ms | 4.2 ms |
| Memory / video memory | 337 / 734 MB | 331 / 794 MB | 350 / 780 MB |

As in 0.4.0, single slow frames of over 100 ms remain at 1000 machines. What makes them was not traced.

## Not measured

- Temperature, power draw and fan noise.
- Laptop and Low in any scene but the played world. The figures of 0.4.0 were not repeated.
- AMD cards, battery. Of integrated graphics only the electrical works above.
- The RTX 5060 with Vulkan.
- The frame rate of the exported game.
- A person's own factory.
