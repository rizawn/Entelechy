# Pattern projector

Shrinks the picture on a glass mask and prints it a hundred times onto one wafer.

| | |
|---|---|
| Identifier | `pattern_projector` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 33, Boards and chips |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Clear glass](../materials/electronic_glass.md), 2 [Lamp bulb](../materials/lamp_bulb.md), 1 [Induction motor](../electrical/induction_motor.md), 4 [Precision gear](../materials/precision_gear.md), 1 [Steel machine frame](../materials/steel_frame.md), 2 [Operational amplifier](../components/operational_amplifier.md) → 1 [Pattern projector](../manufacturing/pattern_projector.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.3 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 250.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 82 % |

### Recipes

- 4 [Oxidised wafer](../materials/oxidised_wafer.md), 1 [Photo lacquer](../materials/photo_lacquer.md), 1 [Circuit mask](../electronics/circuit_mask.md) → 4 [Patterned wafer, logic](../materials/patterned_logic_wafer.md) (5.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Oxidised wafer](../materials/oxidised_wafer.md), 2 [Photo lacquer](../materials/photo_lacquer.md), 1 [Circuit mask](../electronics/circuit_mask.md) → 4 [Patterned wafer, memory](../materials/patterned_memory_wafer.md) (5.0 N·m, 5.0 runs a minute at 60 rpm)
- 4 [Oxidised wafer](../materials/oxidised_wafer.md), 2 [Photo lacquer](../materials/photo_lacquer.md), 2 [Circuit mask](../electronics/circuit_mask.md) → 4 [Patterned wafer, processor](../materials/patterned_processor_wafer.md) (5.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Clear glass](../materials/electronic_glass.md), 1 [Circuit mask](../electronics/circuit_mask.md) → 4 [Encoder disc](../materials/encoder_disc.md) (10.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Clear glass](../materials/electronic_glass.md), [Lamp bulb](../materials/lamp_bulb.md), [Induction motor](../electrical/induction_motor.md), [Precision gear](../materials/precision_gear.md), [Steel machine frame](../materials/steel_frame.md), [Operational amplifier](../components/operational_amplifier.md)

[All manufacturing](README.md)
