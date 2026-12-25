# Performance settings

**Status: available.**

| Setting | What it does |
|---|---|
| Preset: Low, Medium, High, Ultra, Laptop, Custom | sets all graphics options at once |
| Laptop | about the picture of Medium, drawn at 75 % and with a limit of 45 frames a second, which you can change. For quiet fans and battery |
| Frame limit | 30 to 240 or none. Menus never draw more than 60, a window in the background 15 |
| Render distance | chunks of 32 m kept around you |
| Render scale, shadows, vegetation, reflections, ambient light | one by one, the preset then says Custom |

What costs the most with a large factory in view: shadows, then vegetation, then render scale. The simulation itself is small: see the performance report of the release.

**Integrated graphics:** choose Laptop or Low. On an Intel Iris Xe (Core i7-1165G7) an electrical works of 100 machines ran at about 35 frames a second with Laptop and 17 with High, 1000 machines at 21 and 13.

**Vulkan and Direct3D 12:** the game draws with Vulkan and falls back to Direct3D 12 where Vulkan is missing. `Entelechy.exe --rendering-driver d3d12` forces the other one. On Intel Iris Xe do not use it: the graphics driver can stop in the middle of play.

**Known limitation:** no temperatures were ever measured. The limits lower the load; how warm a laptop gets depends on the laptop.
