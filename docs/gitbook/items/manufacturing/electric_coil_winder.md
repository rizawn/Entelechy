# Electric coil winder

Winds coils evenly, the thick ones too. Winds armatures and transformer coils as well.

| | |
|---|---|
| Identifier | `electric_coil_winder` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Winding machine](../manufacturing/winding_machine.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric coil winder](../manufacturing/electric_coil_winder.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | current, see below |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 500.0 W |
| Rated speed | 180.0 rpm |
| Efficiency | 87 % |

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
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Winding machine](../manufacturing/winding_machine.md), [Motor kit, 230 V](../materials/motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
