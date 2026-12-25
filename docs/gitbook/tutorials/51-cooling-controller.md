# A cooling controller

Blueprint: [BP-027](../blueprints/core/bp-027-cooling-control.md). The crystal grower wants water and gets hot.

**Build:** crystal grower, a tank and an electric pump to it, a ventilation fan beside it. Temperature sensor at the grower, scale up to 100 degrees (`T`). Level sensor at the tank.

| From | To |
|---|---|
| Temperature sensor | 1 |
| Level sensor of the tank | 2 (COOLANT_LEVEL) |
| KEY1 | 3 (ENABLE) |
| 6 (WARNING) | LAMP1 |
| line, pump | through K1 |
| line, fan | through K2 |

**Run it.** Make a crystal. Above 4 tenths of the scale the pump starts, above 6 the fan too. Below 2 tenths the pump stops.

**Empty the tank** while it is hot: the pump stops, WARNING lights up. The fan goes on.

If pump and fan start too late, set the limits lower and make a new revision.
