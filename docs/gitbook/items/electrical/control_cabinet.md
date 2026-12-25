# Control cabinet

A steel box with a mounting plate for relays, fuses and terminals. Twelve posts lead outside. Click it to wire it.

| | |
|---|---|
| Identifier | `control_cabinet` |
| Era | Era III, Electrical Revolution |
| Category | Automation |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Switch box](../materials/electrical_enclosure.md), 3 [Terminal strip](../electrical/terminal_strip.md), 1 [Mounting plate](../materials/mounting_plate.md) → 1 [Control cabinet](../electrical/control_cabinet.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 |
| Current | direct and alternating |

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

[Switch box](../materials/electrical_enclosure.md), [Terminal strip](../electrical/terminal_strip.md), [Mounting plate](../materials/mounting_plate.md)

[All electrical](README.md)
