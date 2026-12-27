# World streaming

A run over new land for 40 seconds at 9 m a second with the head turning (`tests/perf.gd -- walk 5`), preset Laptop, 1920 x 1080. Land, plants and far hills are built on threads as in 1.0.1; this was not changed.

| | 1.0.1 | 1.0.2 |
|---|---|---|
| Mean | 22.23 ms | 15.84 ms |
| Median | 19.96 ms | 14.61 ms |
| 95 % | 33.41 ms | 22.79 ms |
| 99 % | 35.37 ms | 25.85 ms |
| Longest | 36.4 ms | 28.1 ms |
| Frames over 33 ms | 92 | 0 |

No frame was held up by land being loaded; the slow ones in 1.0.1 were slow to draw.
