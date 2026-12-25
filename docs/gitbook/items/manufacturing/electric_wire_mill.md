# Electric wire drawing machine

Draws copper and steel through a row of dies. Draws copper and steel through a row of dies.

| | |
|---|---|
| Identifier | `electric_wire_mill` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Wire mill](../manufacturing/wire_mill.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric wire drawing machine](../manufacturing/electric_wire_mill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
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
| Rated power | 750.0 W |
| Rated speed | 180.0 rpm |
| Efficiency | 87 % |

### Recipes

- 1 [Steel rod](../materials/steel_rod.md) → 4 [Steel wire](../materials/steel_wire.md) (28.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper rod](../materials/copper_rod.md) → 5 [Copper wire](../materials/copper_wire.md) (18.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel wire](../materials/steel_wire.md) → 12 [Rebar ties](../materials/rebar_tie.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Copper rod](../materials/copper_rod.md), 1 [Insulating varnish](../materials/varnish.md) → 12 [Magnet wire](../materials/magnet_wire.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Copper rod](../materials/copper_rod.md) → 16 [Contact wire](../materials/contact_wire.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper wire](../materials/copper_wire.md) → 10 [Bonding wire](../materials/bonding_wire.md) (8.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Copper wire](../materials/copper_wire.md), 1 [Tin ingot](../materials/tin_ingot.md) → 32 [Component leads](../materials/component_lead.md) (10.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Clear glass](../materials/electronic_glass.md) → 4 [Glass fibre](../materials/glass_fibre.md) (8.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Wire mill](../manufacturing/wire_mill.md), [Motor kit, 230 V](../materials/motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
