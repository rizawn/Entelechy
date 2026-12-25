# Water from one reservoir to another

Blueprint: [BP-025](../blueprints/core/bp-025-reservoir-transfer.md), with the flow sensor set to "watched".

**Build** in a row: tank, electric pump, water valve, tank. A level sensor at each tank, a **flow sensor** at the pump.

| From | To |
|---|---|
| Level sensor, first tank | + - 1 (SOURCE_LEVEL) |
| Level sensor, second tank | + - 2 (DESTINATION_LEVEL) |
| Flow sensor | + - 4 (FLOW) |
| KEY1 of a panel | 3 (ENABLE) |
| 6, 7, 8 | LAMP1 (source low), LAMP2 (full), LAMP3 (fault) |
| line, pump | through K1 |

**Run it.** KEY1. It moves water until the second tank is at 8 tenths or the first at its least level. What leaves one arrives in the other.

**Break it.** Shut the valve while the pump should run. After five seconds without flow the pump stops and FAULT lights up. Open the valve: nothing happens yet. Press KEY1 off and on, then it goes on. It waits for you, because a pump against a shut valve is something to look at.
