# Transformers and lines | 0.5.0

From `tests/test_era3_ac.gd`, 2026-12-24. The same motor at the end of 71 m of line:

| Line at | Lost on the line | Motor | Volts at the motor |
|---|---|---|---|
| 400 V | 2.69 W | 335 W, 151 rpm | 394 |
| 3300 V, two transformers | 0.07 W | 334 W, 151 rpm | 374 |

The loss on the wire falls to a fortieth. The transformers cost some volts of their own, as they should.

Also checked: 230 to 24 V and 400 to 230 V under load; no work on direct current; NOT EARTHED without a rod within 4 m; watts in equal watts out plus loss (native and in the game's books).
