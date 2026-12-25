# Directional valve

Coil A leads the oil from P to A and from B to T, coil B the other way round. [T] chooses what the middle does: shut holds, vent lets A and B go, idle sends the pump's oil back.

| | |
|---|---|
| Identifier | `oil_valve` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 57, Oil under pressure |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Valve block](../materials/valve_block.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Solenoid](../electrical/solenoid.md), 2 [Spring](../materials/steel_spring.md), 4 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Directional valve](../power/oil_valve.md) (needs a [Wrench](../tools/wrench.md) in the bag)
- Industrial assembler: 1 [Valve block](../materials/valve_block.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Solenoid](../electrical/solenoid.md), 2 [Spring](../materials/steel_spring.md), 4 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Directional valve](../power/oil_valve.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Valve block](../materials/valve_block.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Solenoid](../electrical/solenoid.md), 2 [Spring](../materials/steel_spring.md), 4 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Directional valve](../power/oil_valve.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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

[Valve block](../materials/valve_block.md), [Valve spool](../materials/valve_spool.md), [Solenoid](../electrical/solenoid.md), [Spring](../materials/steel_spring.md), [Bronze fitting](../materials/bronze_fitting.md)

[All power](README.md)
