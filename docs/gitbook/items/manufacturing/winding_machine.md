# Winding machine

Winds coils evenly, the thick ones too.

| | |
|---|---|
| Identifier | `winding_machine` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Machine spindle](../materials/spindle.md), 2 [Machined gear](../materials/steel_gear.md), 1 [Coil winder](../tools/bench_winder.md) → 1 [Winding machine](../manufacturing/winding_machine.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.6 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric coil winder](../manufacturing/electric_coil_winder.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 4 [Copper wire](../materials/copper_wire.md), 1 [Rubber sheet](../materials/rubber_sheet.md) → 1 [Copper coil](../materials/coil.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 8 [Copper wire](../materials/copper_wire.md), 2 [Rubber sheet](../materials/rubber_sheet.md) → 1 [Heavy coil](../materials/heavy_coil.md) (20.0 N·m, 5.0 runs a minute at 60 rpm)
- 4 [Magnet wire](../materials/magnet_wire.md), 1 [Magnetic core](../materials/magnet_core.md), 1 [Insulating paper](../materials/insulating_paper.md) → 3 [Electromagnet](../materials/electromagnet.md) (12.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Laminated core](../materials/laminated_core.md), 6 [Magnet wire](../materials/magnet_wire.md), 1 [Insulating paper](../materials/insulating_paper.md) → 1 [Wound stator](../materials/wound_stator.md) (16.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Laminated core](../materials/laminated_core.md), 9 [Magnet wire](../materials/magnet_wire.md), 2 [Insulating paper](../materials/insulating_paper.md) → 1 [Three-phase stator](../materials/three_phase_stator.md) (20.0 N·m, 5.0 runs a minute at 60 rpm)
- 6 [Magnet wire](../materials/magnet_wire.md), 1 [Copper bar](../materials/copper_bar.md), 1 [Insulating paper](../materials/insulating_paper.md) → 1 [Transformer winding](../materials/transformer_coil.md) (18.0 N·m, 7.5 runs a minute at 60 rpm)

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

- Goes into: [Electric coil winder](../manufacturing/electric_coil_winder.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Machine spindle](../materials/spindle.md), [Machined gear](../materials/steel_gear.md), [Coil winder](../tools/bench_winder.md), [Electric coil winder](../manufacturing/electric_coil_winder.md)

[All manufacturing](README.md)
