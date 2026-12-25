# Signal lamp

24 V. Tells from far away what a circuit is doing.

| | |
|---|---|
| Identifier | `signal_lamp` |
| Era | Era III, Electrical Revolution |
| Category | Automation |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Indicator lamp 24 V](../electrical/indicator_lamp.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Signal lamp](../electrical/signal_lamp.md)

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

[Indicator lamp 24 V](../electrical/indicator_lamp.md), [Steel sheet](../materials/steel_sheet.md)

[All electrical](README.md)
