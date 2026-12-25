# Industrial control

**Status: available**, from stage 41.

**Every control has the same four pieces:** something that measures, a board that decides, something that switches, and a hand that can stop it.

| Task | Blueprint | Measures | Switches |
|---|---|---|---|
| Keep a level | [BP-024](../blueprints/core/bp-024-water-level-control.md) | level sensor | pump over K1 |
| Move water | [BP-025](../blueprints/core/bp-025-reservoir-transfer.md) | two level sensors, a flow sensor if you like | pump over K1 |
| Look after a boiler | [BP-026](../blueprints/core/bp-026-boiler-supervisor.md) | level, temperature, pressure | feed pump K1, coal arm K2 |
| Cool | [BP-027](../blueprints/core/bp-027-cooling-control.md) | temperature, level of the coolant | pump K1, fan K2 |
| Set a speed | [BP-022](../blueprints/core/bp-022-pulse-width-motor-control.md) | any 0 to 10 V | motor drive, or a small motor directly |
| Turn both ways | [BP-021](../blueprints/core/bp-021-direction-control.md) | keys | K1 forward, K2 back |
| Watch voltage and current | [BP-023](../blueprints/core/bp-023-protection-monitor.md) | voltage and current sensor | STOP of a machine |

**Two limits, not one.** A pump that starts and stops at the same level clicks all day. Threshold with hysteresis, [BP-018](../blueprints/core/bp-018-threshold-with-hysteresis.md), starts at the lower one and stops at the upper one.

**The safe side.** Ask of every wire: what happens when it is cut? The official ones pull ENABLE down and STOP up to the side where nothing runs. A sensor without a cable gives 0 V, which is below the 1 V of an empty tank, and counts as no reading.

**After a stop somebody has to look.** The boiler and the transfer do not go on by themselves after a fault: ENABLE has to go low once.

**What stays.** Fuses, breakers, the emergency stop, the safety valve and the float. A board asks; it cannot replace them.

A relay module carries 10 A. For more let it work a contactor.
