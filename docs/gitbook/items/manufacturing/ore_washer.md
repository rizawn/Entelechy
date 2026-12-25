# Ore washer

Water carries the stone away and leaves the heavy ore. Uses four litres a run.

| | |
|---|---|
| Identifier | `ore_washer` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 16, Iron and steel |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 3 [Iron plate](../materials/iron_plate.md), 1 [Iron gear](../materials/iron_gear.md), 2 [Water pipe](../fluids/water_pipe.md) → 1 [Ore washer](../manufacturing/ore_washer.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; water at the right, left; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.8 N·m on top |
| Buffer | 20 pieces of each material from belts and arms; 60 litres of water |
| Replaced in place by | [Electric ore washer](../manufacturing/electric_ore_washer.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 3 [Crushed iron ore](../materials/crushed_iron_ore.md) → 2 [Iron concentrate](../materials/iron_concentrate.md), 1 [Gravel](../materials/gravel.md) (4 litres of water a run, 10.0 N·m, 7.5 runs a minute at 60 rpm)
- 3 [Crushed copper ore](../materials/crushed_copper_ore.md) → 2 [Copper concentrate](../materials/copper_concentrate.md), 1 [Gravel](../materials/gravel.md) (4 litres of water a run, 10.0 N·m, 7.5 runs a minute at 60 rpm)
- 3 [Silica sand](../resources/silica_sand.md) → 2 [Washed quartz](../materials/washed_quartz.md) (4 litres of water a run, 5.0 N·m, 15.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied
- NEEDS WATER: lead water to its side or pour a bucket in

## Main uses

- Goes into: [Electric ore washer](../manufacturing/electric_ore_washer.md)

## Related

[Machine frame](../materials/frame.md), [Iron plate](../materials/iron_plate.md), [Iron gear](../materials/iron_gear.md), [Water pipe](../fluids/water_pipe.md), [Electric ore washer](../manufacturing/electric_ore_washer.md)

[All manufacturing](README.md)
