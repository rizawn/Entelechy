# Water automation

**Status: available**, from stage 41.

**The station:** tank, electric pump, tank in a row; the pump pushes to the side its arrow shows. A level sensor at each tank that matters. The line of the pump leads through K1 of the housing.

| What goes wrong | What you see | What the board does |
|---|---|---|
| Sensor cable cut | reading 0 V | pump off, FAULT |
| Source empty | SOURCE LOW | pump off, on again two tenths above the least level |
| Second tank full | DESTINATION FULL | pump off |
| Valve shut or pipe missing | the flow sensor reads nothing | after 5 s: pump off, FAULT until ENABLE was off once. Only with the flow sensor set to "watched" |
| No current for the pump | lamp of the request is lit, no water | asks on; look at the breaker |
| Board taken out | all contacts open | pump off |

**A pump that is switched off runs on** for ten or twenty seconds. That is its flywheel, not a fault.

**Water is never made.** What is missing in one tank is in the other, in the pipes or on the floor.

Do it: [Automatic water tank](../tutorials/48-automatic-water-tank.md), [Reservoir transfer](../tutorials/49-reservoir-transfer.md).
