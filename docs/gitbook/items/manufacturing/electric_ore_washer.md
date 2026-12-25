# Electric ore washer

Water carries the stone away and leaves the heavy ore. Uses four litres a run. Washes ore. Lead a water pipe to its side.

| | |
|---|---|
| Identifier | `electric_ore_washer` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Ore washer](../manufacturing/ore_washer.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric ore washer](../manufacturing/electric_ore_washer.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | water at the right, left; cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | current, see below |
| Buffer | 20 pieces of each material from belts and arms; 60 litres of water |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 400.0 W |
| Rated speed | 180.0 rpm |
| Efficiency | 87 % |

### Recipes

- 3 [Crushed iron ore](../materials/crushed_iron_ore.md) → 2 [Iron concentrate](../materials/iron_concentrate.md), 1 [Gravel](../materials/gravel.md) (4 litres of water a run, 10.0 N·m, 7.5 runs a minute at 60 rpm)
- 3 [Crushed copper ore](../materials/crushed_copper_ore.md) → 2 [Copper concentrate](../materials/copper_concentrate.md), 1 [Gravel](../materials/gravel.md) (4 litres of water a run, 10.0 N·m, 7.5 runs a minute at 60 rpm)
- 3 [Silica sand](../resources/silica_sand.md) → 2 [Washed quartz](../materials/washed_quartz.md) (4 litres of water a run, 5.0 N·m, 15.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- NEEDS WATER: lead water to its side or pour a bucket in
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Ore washer](../manufacturing/ore_washer.md), [Motor kit, 230 V](../materials/motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
