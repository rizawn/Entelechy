# An automatic water tank

Blueprint: [BP-024](../blueprints/core/bp-024-water-level-control.md).

**Build** in a row: water tank, **electric pump**, water tank. The arrow of the pump points at the second.

**The board:** a copy of the blueprint, starts at 3 tenths, stops at 8. Prove it, close it, one board by order, into a housing with 24 V.

| From | To | Cable |
|---|---|---|
| Level sensor at the second tank: + - S | housing + - 1 (TANK_LEVEL) | sensor cable |
| Operator panel + - | housing + - | insulated cable |
| KEY1 | 3 (AUTO) | control wire |
| KEY2 | 4 (STOP) | control wire |
| 6 (LOW_WARNING), 7 (FAULT), 5 (PUMP_REQUEST) | LAMP1, LAMP2, LAMP3 | control wire |
| line 230 V | K1 | insulated cable |
| K1' | pump | insulated cable |

SOURCE_OK stays free: a resistor on the board pulls it to "good". Lead a float switch of the first tank there if it can run dry.

**Run it**

1. Fill the first tank. Press KEY1. The lamp for low water is lit, the pump runs.
2. At 8 tenths it stops: 160 of 200 litres.
3. Take water out until it is under 3 tenths. It starts again.
4. Pull the sensor cable off. The pump stops, FAULT lights up. An empty tank would give 1 V, a missing sensor gives nothing: the board can tell.
