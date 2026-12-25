# Floodlight

400 W on a mast. Lights a yard or a building site.

| | |
|---|---|
| Identifier | `arc_floodlight` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 24, Distribution |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Lamp bulb](../materials/lamp_bulb.md), 2 [Steel tube](../materials/steel_tube.md), 2 [Steel sheet](../materials/steel_sheet.md) → 1 [Floodlight](../electrical/arc_floodlight.md)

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
| Rated power | 400.0 W |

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

[Lamp bulb](../materials/lamp_bulb.md), [Steel tube](../materials/steel_tube.md), [Steel sheet](../materials/steel_sheet.md)

[All electrical](README.md)
