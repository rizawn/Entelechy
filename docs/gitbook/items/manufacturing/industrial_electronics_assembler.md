# Industrial electronics assembler

Prints, drills, places, solders and tests in one housing. Give it orders: which board, which revision, how many. It takes the parts from belts, arms and component feeders beside it and stops when an order is done.

| | |
|---|---|
| Identifier | `industrial_electronics_assembler` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 39, Board engineering |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 1 [Three-phase motor](../electrical/three_phase_motor.md), 6 [Precision gear](../materials/precision_gear.md), 1 [Microcontroller](../chips/microcontroller.md), 4 [Heating wire](../materials/heating_wire.md), 4 [Sealed casing](../materials/sealed_casing.md), 4 [Solenoid](../electrical/solenoid.md) → 1 [Industrial electronics assembler](../manufacturing/industrial_electronics_assembler.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 2400.0 W |
| Rated speed | 180.0 rpm |
| Efficiency | 88 % |

### Recipes


### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Three-phase motor](../electrical/three_phase_motor.md), [Precision gear](../materials/precision_gear.md), [Microcontroller](../chips/microcontroller.md), [Heating wire](../materials/heating_wire.md), [Sealed casing](../materials/sealed_casing.md), [Solenoid](../electrical/solenoid.md)

[All manufacturing](README.md)
