# Concrete block machine

Presses and cures concrete blocks and precast slabs.

| | |
|---|---|
| Identifier | `block_machine` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 15, Concrete |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 2 [Iron plate](../materials/iron_plate.md), 2 [Iron rod](../materials/iron_rod.md), 1 [Iron gear](../materials/iron_gear.md), 1 [Casting mould](../tools/metal_mould.md) → 1 [Concrete block machine](../manufacturing/block_machine.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Wet concrete](../materials/wet_concrete.md) → 2 [Concrete block](../materials/concrete_block.md) (12.0 N·m, 5.0 runs a minute at 60 rpm)
- 2 [Wet concrete](../materials/wet_concrete.md), 1 [Rebar mesh](../materials/rebar_mesh.md) → 4 [Reinforced block](../materials/reinforced_block.md) (14.0 N·m, 3.8 runs a minute at 60 rpm)
- 1 [Wet concrete](../materials/wet_concrete.md), 1 [Rebar mesh](../materials/rebar_mesh.md) → 1 [Precast slab](../construction/precast_slab.md) (14.0 N·m, 3.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Iron plate](../materials/iron_plate.md), [Iron rod](../materials/iron_rod.md), [Iron gear](../materials/iron_gear.md), [Casting mould](../tools/metal_mould.md)

[All manufacturing](README.md)
