# Factory lamp

60 W at 230 V, under an enamel shade.

| | |
|---|---|
| Identifier | `factory_lamp` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Lamp bulb](../materials/lamp_bulb.md), 1 [Steel sheet](../materials/steel_sheet.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Factory lamp](../electrical/factory_lamp.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 60.0 W |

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

[Lamp bulb](../materials/lamp_bulb.md), [Steel sheet](../materials/steel_sheet.md), [Terminal block](../materials/terminal_block.md)

[All electrical](README.md)
