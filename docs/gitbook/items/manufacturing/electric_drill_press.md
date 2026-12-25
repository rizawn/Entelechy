# Electric drill press

Drills flanges and mounting plates. Drills flanges and plates wherever a cable reaches.

| | |
|---|---|
| Identifier | `electric_drill_press` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Drill press](../manufacturing/drill_press.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric drill press](../manufacturing/electric_drill_press.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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
| Rated power | 600.0 W |
| Rated speed | 180.0 rpm |
| Efficiency | 87 % |

### Recipes

- 1 [Steel plate](../materials/steel_plate.md) → 2 [Pipe flange](../materials/pipe_flange.md), 1 [Steel scrap](../materials/steel_scrap.md) (26.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md) → 3 [Mounting plate](../materials/mounting_plate.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md) → 1 [Machine plate](../materials/machine_plate.md) (45.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Drill press](../manufacturing/drill_press.md), [Motor kit, 230 V](../materials/motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
