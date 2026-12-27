# Presets and settings

| | Performance | Balanced | High | Ultra | Laptop |
|---|---|---|---|---|---|
| Scale of the world | 70 % | 85 % | 100 % | 100 % | 75 % |
| Edges | FXAA | FXAA | TAA | TAA + MSAA | FXAA |
| Shadows | Low, 50 m | Medium, 90 m | High, 140 m | Ultra, 220 m | Medium, 50 m |
| Soft shadow edges | no | no | yes | yes | no |
| Land in full, chunks | 2 | 3 | 4 | 6 | 3 |
| Glow | no | yes | yes | yes | no |
| Reflections, indirect light, occlusion | no | occlusion | yes | yes | no |
| Textures | Low | Medium | High | High | High |

New in 1.0.2: names Performance and Balanced (were Low and Medium; the file of settings keeps its numbers), the setting Glow, frame limits 45, 75, 90 and 165, and the first start, which picks Laptop on graphics inside the processor. Every value can still be set alone. Window size, full screen, render scale, vertical sync, smoothing, shadows, distances, plants, textures, reflections, occlusion, indirect light and atmosphere were there before.

Switched during play: all of them. No restart is needed.

## Mean FPS on Iris Xe, 1920 x 1080

| | Performance | Laptop | Balanced | High |
|---|---|---|---|---|
| meadow | 67 | 50 | 38 | 11 |
| forest | 82 | 65 | 45 | 15 |
| river | 91 | 71 | 51 | 17 |
| land from above | 69 | 48 | 31 | 11 |
| works, 100 machines | 61 | 44 | 29 | 10 |
| works, 500 machines | 51 | 37 | 24 | 10 |
| works, 1000 machines | 40 | 30 | 20 | 9 |

## Which to take

| PC | Preset | Extra |
|---|---|---|
| Graphics inside the processor, 1920 x 1080 | Laptop | limit 45 or 60 |
| The same, 2560 x 1440 | Laptop | render scale 0.60 |
| The same, large works or as many FPS as possible | Performance | |
| RTX 5060 | High is where to begin | not measured, see HARDWARE_AND_GPU_REPORT.md |
