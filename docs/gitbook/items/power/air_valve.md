# Air valve

Coil A feeds A and lets B out into the open, coil B the other way round. With the spring it needs only coil A and goes back by itself. [T] chooses.

| | |
|---|---|
| Identifier | `air_valve` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 58, Air that works |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Polymer casing](../materials/polymer_casing.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Solenoid](../electrical/solenoid.md), 2 [Silencer](../materials/silencer.md), 3 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Air valve](../power/air_valve.md) (needs a [Wrench](../tools/wrench.md) in the bag)
- Industrial assembler: 1 [Polymer casing](../materials/polymer_casing.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Solenoid](../electrical/solenoid.md), 2 [Silencer](../materials/silencer.md), 3 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Air valve](../power/air_valve.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Polymer casing](../materials/polymer_casing.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Solenoid](../electrical/solenoid.md), 2 [Silencer](../materials/silencer.md), 3 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Air valve](../power/air_valve.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, A, B |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 2.0 W |
| Resistance | 50.0 ohm |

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

[Polymer casing](../materials/polymer_casing.md), [Valve spool](../materials/valve_spool.md), [Solenoid](../electrical/solenoid.md), [Silencer](../materials/silencer.md), [Bronze fitting](../materials/bronze_fitting.md)

[All power](README.md)
