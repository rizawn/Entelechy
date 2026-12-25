# Motor drive

230 V in, 0 to 130 V direct out for a motor. 0 to 10 V at S set the speed, 10 V at D turn it round. It chops the current instead of burning what is too much.

| | |
|---|---|
| Identifier | `motor_drive` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 35, Control everywhere |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 4 [Power MOSFET](../components/power_mosfet.md), 4 [Power diode](../components/power_diode.md), 1 [Power inductor](../components/power_inductor.md), 2 [Reservoir capacitor](../components/reservoir_capacitor.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Motor drive](../electronics/motor_drive.md) (needs a [Fine soldering iron](../tools/fine_soldering_iron.md) in the bag)
- Electronics assembler: 4 [Power MOSFET](../components/power_mosfet.md), 4 [Power diode](../components/power_diode.md), 1 [Power inductor](../components/power_inductor.md), 2 [Reservoir capacitor](../components/reservoir_capacitor.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Motor drive](../electronics/motor_drive.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 4 [Power MOSFET](../components/power_mosfet.md), 4 [Power diode](../components/power_diode.md), 1 [Power inductor](../components/power_inductor.md), 2 [Reservoir capacitor](../components/reservoir_capacitor.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Motor drive](../electronics/motor_drive.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L, N, +, -, S, D, 0 |
| Current | direct and alternating |
| Rated voltage | 130.0 V |
| Takes in | 230.0 V |
| Rated power | 1500.0 W |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Smart drill](../mining/smart_drill.md), [Controlled drill](../mining/plc_drill.md), [Grading rig](../manufacturing/grading_rig.md)

## Related

[Power MOSFET](../components/power_mosfet.md), [Power diode](../components/power_diode.md), [Power inductor](../components/power_inductor.md), [Reservoir capacitor](../components/reservoir_capacitor.md), [Switch box](../materials/electrical_enclosure.md), [Smart drill](../mining/smart_drill.md), [Controlled drill](../mining/plc_drill.md), [Grading rig](../manufacturing/grading_rig.md)

[All electronics and computers](README.md)
