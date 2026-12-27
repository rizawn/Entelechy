# Hardware and graphics

All measurements of 1.0.2 were taken on this PC on 2026-12-26 and 2026-12-27. The Founder chose it: "ini pake pc server, no gpu".

| | |
|---|---|
| Processor | Intel Core i7-1165G7, 4 cores, 8 threads |
| Graphics | Intel Iris Xe inside the processor, driver 32.0.101.5768; no other graphics unit |
| Memory | 16 GB, shared with the graphics |
| Desktop | 1366 x 768, power plan "Acer", on mains |
| Engine | Godot 4.7.2 stable, Forward+, Vulkan |

- The game picks the Iris Xe because there is nothing else. The first line of every measurement names the unit that was used.
- Full HD and 2560 x 1440 were measured in a window without a frame that is larger than the desktop. The graphics unit draws all its pixels. What is not included is the time a real monitor of that size needs.
- Processor and graphics share one power budget here. When one works harder, the other slows down, so graphics times wander by 1 to 2 ms between runs. Comparisons were made by turns, old and new one after the other.
- Not measured: temperatures, clocks, watts. No tool for them is installed, and none was added.
- Not changed: drivers, Windows settings, registry, clocks, fans, power plan.

## RTX 5060

NOT TESTED. The card is in the main PC. Nothing in these reports says how fast 1.0.2 is on it. What can be said without it:

- Presets High and Ultra keep soft shadows, glow, reflections and all distances of 1.0.1. The picture there is meant to be the same.
- Savings in the simulation and in the windows do not depend on the graphics card.
- To check that Windows gives the game the right card: Settings, Display, "Graphics card in use". The F3 panel shows processor and graphics time side by side.
