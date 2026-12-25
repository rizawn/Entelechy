# Electric fastener machine

Heads and threads bolts, nuts, rivets and nails. Bolts, nuts and washers without end.

| | |
|---|---|
| Identifier | `electric_fastener_machine` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Fastener machine](../manufacturing/fastener_machine.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric fastener machine](../manufacturing/electric_fastener_machine.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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

- 1 [Steel rod](../materials/steel_rod.md), 2 [Nuts](../materials/nut.md), 2 [Washers](../materials/washer.md) → 4 [Steel bolts](../materials/steel_bolt.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 8 [Nuts](../materials/nut.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel sheet](../materials/steel_sheet.md) → 16 [Washers](../materials/washer.md) (16.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 12 [Rivets](../materials/rivet.md) (18.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Iron rod](../materials/iron_rod.md) → 12 [Iron nails](../materials/iron_nails.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 4 [Anchor bolt](../materials/anchor_bolt.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Steel wire](../materials/steel_wire.md) → 6 [Spring](../materials/steel_spring.md) (12.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Fastener machine](../manufacturing/fastener_machine.md), [Motor kit, 230 V](../materials/motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
