# Waveform analyzer

Draws volts and amperes over time. A motor's current runs behind, a capacitor's ahead.

| | |
|---|---|
| Identifier | `waveform_analyzer` |
| Era | Era III, Electrical Revolution |
| Category | Meters |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Meter movement](../materials/meter_movement.md), 2 [Glass pane](../materials/glass_pane.md), 1 [Bench motor](../electrical/bench_motor.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Waveform analyzer](../electrical/waveform_analyzer.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | L1, N1, L2, N2 |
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

[Meter movement](../materials/meter_movement.md), [Glass pane](../materials/glass_pane.md), [Bench motor](../electrical/bench_motor.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
