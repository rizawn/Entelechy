# Industrial power

Sources are curves in `core/src/network.c`: torque over speed, bounded by the steam that is there.

| Source | Limit | Steam to shaft | Idle speed measured |
|---|---|---|---|
| Small engine | 480 W | | 234 rpm |
| Industrial engine | 2400 W | 24 % | 233 rpm |
| Turbine | 4500 W | 32 % | 489 rpm |
| Industrial motor | 750 W | from 48 V | |

- Sources on one line add up: two engines gave 419 W each on a common load.
- Steam is used by the work that is done, so an engine without a load takes almost none. The governor on the industrial engine is the part that shows this; there is no separate model of it.
- A torque limiter slips above 120 N·m, a clutch carries 1000 N·m, a pulley belt 600 N·m.
- Dynamo: at most 2400 W, 48 V at 120 rpm. Measured: 658 W given, 648 W used, 47.3 V through reinforced cable; breaker opened above 40 A.
- Since 0.5.0 several direct current sources may share a group of cables. See [DC_SIMULATION](DC_SIMULATION.md).
