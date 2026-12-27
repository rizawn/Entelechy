# World streaming

A run over new land for 40 seconds at 9 m a second with the head turning (`tests/perf.gd -- walk 5`), preset Laptop, 1920 x 1080. Land, plants and far hills are built on threads as in 1.0.1; this was not changed.

| | 1.0.1 | 1.0.2, first half of the work | 1.0.2 |
|---|---|---|---|
| Mean | 24.39 ms | 17.93 ms | WALK_MEAN |
| Median | 22.39 ms | 16.60 ms | WALK_MEDIAN |
| 95 % | 34.84 ms | 25.26 ms | WALK_P95 |
| 99 % | 37.39 ms | 27.81 ms | WALK_P99 |
| Longest | 39.0 ms | 32.5 ms | WALK_MAX |
| Frames over 33 ms | 145 | 0 | WALK_OVER |

No frame was held up by land being loaded; the slow ones in 1.0.1 were slow to draw.
