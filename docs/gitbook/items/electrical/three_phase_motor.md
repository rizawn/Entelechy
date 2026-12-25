# Three-phase motor

3 kW at 400 V. Needs all three wires: with one missing it does not start.

| | |
|---|---|
| Identifier | `three_phase_motor` |
| Era | Era III, Electrical Revolution |
| Category | Power |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Cage rotor](../materials/cage_rotor.md), 1 [Three-phase stator](../materials/three_phase_stator.md), 1 [Machine casing](../materials/machine_casing.md), 2 [Terminal block](../materials/terminal_block.md) → 1 [Three-phase motor](../electrical/three_phase_motor.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the front; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 3000.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 90 % |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Industrial electric pump](../electrical/electric_industrial_pump.md), [Traction substation](../railway/traction_substation.md), [Electronics assembler](../manufacturing/electronics_assembler.md), [Foil mill](../manufacturing/foil_mill.md), [Industrial electronics assembler](../manufacturing/industrial_electronics_assembler.md)

## Related

[Cage rotor](../materials/cage_rotor.md), [Three-phase stator](../materials/three_phase_stator.md), [Machine casing](../materials/machine_casing.md), [Terminal block](../materials/terminal_block.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Industrial electric pump](../electrical/electric_industrial_pump.md), [Traction substation](../railway/traction_substation.md), [Electronics assembler](../manufacturing/electronics_assembler.md), [Foil mill](../manufacturing/foil_mill.md), [Industrial electronics assembler](../manufacturing/industrial_electronics_assembler.md)

[All electrical](README.md)
