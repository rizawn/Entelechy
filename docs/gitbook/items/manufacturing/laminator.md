# Laminator

Presses glass fibre and resin into boards and copper foil onto them.

| | |
|---|---|
| Identifier | `laminator` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 33, Boards and chips |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Induction motor](../electrical/induction_motor.md), 4 [Steel rod](../materials/steel_rod.md), 2 [Heating wire](../materials/heating_wire.md), 2 [Machined gear](../materials/steel_gear.md) → 1 [Laminator](../manufacturing/laminator.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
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
| Rated speed | 150.0 rpm |
| Efficiency | 85 % |

### Recipes

- 2 [Glass fibre](../materials/glass_fibre.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Fibreglass board](../materials/fibreglass_board.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Fibreglass board](../materials/fibreglass_board.md), 2 [Copper foil](../materials/copper_foil.md) → 1 [Copper-clad board](../materials/copper_clad_board.md) (24.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Clear glass](../materials/electronic_glass.md), 1 [Insulating film](../materials/insulating_film.md), 1 [Fine copper foil](../materials/fine_copper_foil.md) → 1 [Touch glass](../materials/touch_glass.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Clear glass](../materials/electronic_glass.md), 6 [Lamp row](../components/led_array.md), 2 [Insulating film](../materials/insulating_film.md), 4 [Counter chip](../chips/ic_counter.md) → 1 [Large display](../materials/large_display.md) (25.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Steel machine frame](../materials/steel_frame.md), [Induction motor](../electrical/induction_motor.md), [Steel rod](../materials/steel_rod.md), [Heating wire](../materials/heating_wire.md), [Machined gear](../materials/steel_gear.md)

[All manufacturing](README.md)
