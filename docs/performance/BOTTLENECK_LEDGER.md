# What held the game back

Found by switching parts off and on by turns (`tests/perf.gd -- parts`), by the engine's own times per pass (`--gpu-profile`), by timing every part of a tick (`tests/prof.gd -- cost`) and every script of a frame. Iris Xe, 1920 x 1080. "Saved" is for the scene named.

| Nr | Where | Cause | State | Saved |
|---|---|---|---|---|
| P-01 | Shadows on Laptop and Performance | The sun had a size, so every pixel searched for soft edges with many reads; steps of the shadow were blended, which reads twice | mended: from preset High on only | meadow at full scale 46.9 to 29.1 ms, together with P-02 and P-03 |
| P-02 | Water | The shader read the finished picture even with reflections off. That forced a copy of the screen in every frame, also with no water in sight | mended: a second shader without it | 1.6 ms |
| P-03 | Glow | Could not be switched off | mended: own setting, off on Laptop and Performance | 1.9 to 2.5 ms |
| P-04 | Trees and rocks | Full shape as far as on High | mended: the ranges follow "Terrain and model detail" | part of 13.7 ms in the meadow |
| P-05 | Simulation, inputs of every tick | Belts, shafts and buffers looked up through many small functions for machines that stand still | mended | 2.94 to 1.67 ms at 1000 machines |
| P-06 | Machine under the crosshair | Its whole description was made again in every frame | mended: ten times a second | 2.5 ms a frame in the played world |
| P-07 | Needles, arms, lamps, vapour | Every machine within 60 m in every frame, also behind the viewer | mended: near ones every frame, far ones every third, behind the viewer five times a second | 2.1 ms a frame |
| P-08 | Trains | The height of the ground under a rail was worked out again at every step of 0.1 s | mended: remembered until the ground or the works change | 1.9 ms at each step |
| P-09 | Stage of the player | Went through all goals at every question; the recipe book asks a thousand times | mended: remembered | recipe book 309 to 22 ms |
| P-10 | Journal, first opening | Loaded nearly a thousand pictures at once | mended: the engine's loader fetches them when the world begins | 1709 to 174 ms |
| P-11 | Map | 575 chunks were searched for deposits in one frame; the world was drawn behind the map | mended: on a thread; the world rests while the map covers it | see BEFORE_AFTER_COMPARISON.md |
| P-12 | Factory window | About 250 labels were made anew every second | mended: only their words change | 169 to 94 ms at each second, two normal frames included. 35 ms of the rest finds out why each machine stands; open |
| P-13 | First start | An integrated unit began with High: temporal smoothing, indirect light, full size | mended: Laptop, unless a settings file exists | about half the frame |
| P-14 | Circuits on boards | The twelve board machines of the played world take 0.05 to 6 ms each at every step of 0.1 s. This is the circuit itself being solved in C | open, on purpose: a quicker way would change currents and voltages | |
| P-15 | Electrical network | 5.9 ms at every step of 0.1 s with 1279 nodes; most of it is reading the result back into the machines | open | |
| P-16 | Draw calls | 3300 in the played world: machines are made of many parts | open: joining them means building 400 models again | |

## Looked at and left as it was

- Renderer "Mobile": a little quicker on land, slower in large works (51 against 42 ms at 1000 machines) and without some effects.
- Renderer "Compatibility": quickest, but trees became white cards and grass was stretched.
- Solving boards on several threads: the slowest single board sets the time of a tick, and the gain was not worth the risk.
- Moving boards to quieter ticks: works, but every world would then run a little differently from 1.0.1.
- A thread of my own for the pictures of P-10: the game crashed when it was closed. The engine's loader does not.
