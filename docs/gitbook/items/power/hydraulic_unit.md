# Hydraulic unit

Pumps oil out of its tank into line P, 20 litres a minute at up to 200 bar. All oil has to come back to TANK. Fill it with hydraulic oil. It runs while ON is high, or always when nothing is wired to ON.

| | |
|---|---|
| Identifier | `hydraulic_unit` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 57, Oil under pressure |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Gear pump](../materials/gear_pump.md), 2 [Motor kit, 230 V](../materials/motor_kit.md), 4 [Steel sheet](../materials/steel_sheet.md), 1 [Filter element](../materials/filter_element.md), 1 [Valve block](../materials/valve_block.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Hydraulic unit](../power/hydraulic_unit.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 1 [Gear pump](../materials/gear_pump.md), 2 [Motor kit, 230 V](../materials/motor_kit.md), 4 [Steel sheet](../materials/steel_sheet.md), 1 [Filter element](../materials/filter_element.md), 1 [Valve block](../materials/valve_block.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Hydraulic unit](../power/hydraulic_unit.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Gear pump](../materials/gear_pump.md), 2 [Motor kit, 230 V](../materials/motor_kit.md), 4 [Steel sheet](../materials/steel_sheet.md), 1 [Filter element](../materials/filter_element.md), 1 [Valve block](../materials/valve_block.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Hydraulic unit](../power/hydraulic_unit.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N, +, -, ON, READY |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 6500.0 W |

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

[Gear pump](../materials/gear_pump.md), [Motor kit, 230 V](../materials/motor_kit.md), [Steel sheet](../materials/steel_sheet.md), [Filter element](../materials/filter_element.md), [Valve block](../materials/valve_block.md), [Switch box](../materials/electrical_enclosure.md)

[All power](README.md)
