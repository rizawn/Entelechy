# Induction motor

750 W at 230 V, alternating. No brushes to wear. Runs a little slower than the field and draws a heavy current while it starts.

| | |
|---|---|
| Identifier | `induction_motor` |
| Era | Era III, Electrical Revolution |
| Category | Power |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench, Electric assembler |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Cage rotor](../materials/cage_rotor.md), 1 [Wound stator](../materials/wound_stator.md), 2 [Housing casting](../materials/housing_casting.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Induction motor](../electrical/induction_motor.md) (needs a [Wrench](../tools/wrench.md) in the bag)
- Electric assembler: 1 [Cage rotor](../materials/cage_rotor.md), 1 [Wound stator](../materials/wound_stator.md), 1 [Housing casting](../materials/housing_casting.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Induction motor](../electrical/induction_motor.md) (45.0 N·m, 3.8 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 750.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 85 % |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Motor kit, 230 V](../materials/motor_kit.md), [Battery charger](../electrical/battery_charger.md), [Rotary converter](../electrical/rotary_converter.md), [Electric inserter](../electrical/electric_inserter.md), [Electric pump](../electrical/electric_pump.md), [Crystal grower](../thermal/crystal_grower.md), [Wafer saw](../manufacturing/wafer_saw.md), [Wafer polisher](../manufacturing/wafer_polisher.md), [Die saw](../manufacturing/die_saw.md), [Packaging press](../manufacturing/packaging_press.md), [Laminator](../manufacturing/laminator.md), [Board printer](../manufacturing/pcb_printer.md), [Board drill](../manufacturing/pcb_drill.md), [Component placer](../manufacturing/component_placer.md) and 7 more

## Related

[Cage rotor](../materials/cage_rotor.md), [Wound stator](../materials/wound_stator.md), [Housing casting](../materials/housing_casting.md), [Terminal block](../materials/terminal_block.md), [Motor kit, 230 V](../materials/motor_kit.md), [Battery charger](../electrical/battery_charger.md), [Rotary converter](../electrical/rotary_converter.md), [Electric inserter](../electrical/electric_inserter.md), [Electric pump](../electrical/electric_pump.md), [Crystal grower](../thermal/crystal_grower.md) and 15 more

[All electrical](README.md)
