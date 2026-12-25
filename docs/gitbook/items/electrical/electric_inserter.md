# Electric inserter

Twice as quick as a steam arm on a third of its power, and it draws nothing while it waits.

| | |
|---|---|
| Identifier | `electric_inserter` |
| Era | Era III, Electrical Revolution |
| Category | Logistics |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steam inserter](../logistics/steam_inserter.md), 1 [Induction motor](../electrical/induction_motor.md), 1 [Limit switch](../electrical/limit_switch.md) → 1 [Electric inserter](../electrical/electric_inserter.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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

[Steam inserter](../logistics/steam_inserter.md), [Induction motor](../electrical/induction_motor.md), [Limit switch](../electrical/limit_switch.md)

[All electrical](README.md)
