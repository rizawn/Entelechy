# Rendering

Iris Xe, 1920 x 1080. What each part costs was measured by switching it off and on by turns, preset Laptop at scale 1.0, sources of 1.0.1:

| Part | Meadow, ms of about 40 |
|---|---|
| Near trees and rocks | 13.7 |
| Shadows | 13.3 |
| Shader of the far ground | 5.5 |
| Far land and far trees | 5.2 |
| Shader of the near ground | 3.4 |
| Edge smoothing (FXAA) | 3.4 |
| Haze | 3.0 |
| Glow | 2.5 |
| Water | 2.0 |

## High resolution on a slow unit

- The world is drawn smaller and enlarged with FSR 1, which is part of Godot. The interface keeps full size, so text stays sharp at any resolution.
- Laptop draws 75 % of the width and height, Performance 70 %. For 2560 x 1440 on such a unit 60 % was measured, see [GRAPHICS_PRESET_REPORT.md](GRAPHICS_PRESET_REPORT.md).
- DLSS, XeSS and FSR 3 are not in the game and nothing claims so. FSR 2 is in Godot but costs more on this unit than it saves; it was not added.

## Renderers

Mean frame in ms at scale 1.0. "Forward+" is the one in use, after the change of the shadows.

| | Forward+ | Mobile | Compatibility (1.0.1) |
|---|---|---|---|
| Meadow | 29.1 | 26.4 | 24.7 |
| Forest | 21.2 | 18.2 | 19.6 |
| River | 19.0 | 16.8 | 15.6 |
| Works, 500 | 31.2 | 31.8 | 33.6 |
| Works, 1000 | 42.0 | 51.0 | not measured |

Forward+ stays: Mobile loses in large works, Compatibility shows wrong pictures.

## Does it still look the same

Pictures of the same views from both versions were laid side by side: meadow, forest, river, works, the played world on foot and from above. High and Ultra are meant to be unchanged. On Laptop and Performance the edges of shadows are a little harder, there is no glow, and trees take their simpler shape earlier.
