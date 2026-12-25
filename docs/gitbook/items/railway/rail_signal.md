# Rail signal

Faces the rail on the right of the coming train. With 24 V it shows clear; without current it is at danger and automatic trains wait. [T] shows programs to begin with.

| | |
|---|---|
| Identifier | `rail_signal` |
| Era | Era III, Electrical Revolution |
| Category | Railway |
| Required research | Stage 28, Power for a country |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel tube](../materials/steel_tube.md), 1 [Solenoid](../electrical/solenoid.md), 1 [Indicator lamp 24 V](../electrical/indicator_lamp.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Rail signal](../railway/rail_signal.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | 1, 2 |
| Current | direct and alternating |
| Rated voltage | 24.0 V |
| Rated power | 5.0 W |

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

[Steel tube](../materials/steel_tube.md), [Solenoid](../electrical/solenoid.md), [Indicator lamp 24 V](../electrical/indicator_lamp.md), [Terminal block](../materials/terminal_block.md)

[All railway](README.md)
