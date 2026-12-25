# Machine assembly bench

Puts machines together: stands, and every machine whose plan you have closed. What goes in is what is in the plan.

| | |
|---|---|
| Identifier | `machine_bench` |
| Era | Era VII, Precision Engineering |
| Category | Processing |
| Required research | Stage 62, Machines of your own |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Frame rail](../materials/frame_rail.md), 3 [Machine plate](../materials/machine_plate.md), 12 [Steel bolts](../materials/steel_bolt.md), 1 [Crane mast](../materials/crane_mast.md) → 1 [Machine assembly bench](../manufacturing/machine_bench.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 6 [Frame rail](../materials/frame_rail.md), 3 [Machine plate](../materials/machine_plate.md), 12 [Steel bolts](../materials/steel_bolt.md), 1 [Crane mast](../materials/crane_mast.md) → 1 [Machine assembly bench](../manufacturing/machine_bench.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 6 [Frame rail](../materials/frame_rail.md), 3 [Machine plate](../materials/machine_plate.md), 12 [Steel bolts](../materials/steel_bolt.md), 1 [Crane mast](../materials/crane_mast.md) → 1 [Machine assembly bench](../manufacturing/machine_bench.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 2 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.4 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 400.0 V |
| Rated power | 1500.0 W |
| Rated speed | 120.0 rpm |
| Efficiency | 85 % |

### Recipes

- 8 [Frame rail](../materials/frame_rail.md), 2 [Machine plate](../materials/machine_plate.md), 1 [Switch box](../materials/electrical_enclosure.md), 8 [Coined contact](../materials/coined_contact.md), 16 [Steel bolts](../materials/steel_bolt.md) → 1 [Machine stand](../power/machine_stand.md) (40.0 N·m, 7.5 runs a minute at 60 rpm)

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

[Frame rail](../materials/frame_rail.md), [Machine plate](../materials/machine_plate.md), [Steel bolts](../materials/steel_bolt.md), [Crane mast](../materials/crane_mast.md)

[All manufacturing](README.md)
