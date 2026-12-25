# Workshop lamp

20 W of warm light.

| | |
|---|---|
| Identifier | `electric_lamp` |
| Era | Era 1.5, Steambridge |
| Category | Electric |
| Required research | Stage 12, Phase E: Pilot current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Copper wire](../materials/copper_wire.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 1 [Terminal block](../materials/terminal_block.md), 1 [Copper plate](../materials/copper_plate.md) → 1 [Workshop lamp](../power/electric_lamp.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | [Signal lamp](../electrical/signal_lamp.md), [Factory lamp](../electrical/factory_lamp.md), [Floodlight](../electrical/arc_floodlight.md), [Street lamp](../electrical/street_lamp.md) |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | direct and alternating |
| Rated voltage | 48.0 V |
| Rated power | 20.0 W |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Copper wire](../materials/copper_wire.md), [Ceramic insulator](../materials/ceramic_insulator.md), [Terminal block](../materials/terminal_block.md), [Copper plate](../materials/copper_plate.md)

[All power](README.md)
