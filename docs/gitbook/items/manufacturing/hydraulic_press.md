# Hydraulic press

Up to 240 kN. A piece lies under it until the ram has gone all the way through; with too little pressure it stops there and nothing is made.

| | |
|---|---|
| Identifier | `hydraulic_press` |
| Era | Era VII, Precision Engineering |
| Category | Processing |
| Required research | Stage 57, Oil under pressure |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Press frame](../materials/press_frame.md), 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 1 [Press die](../materials/press_die.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Hydraulic press](../manufacturing/hydraulic_press.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 1 [Press frame](../materials/press_frame.md), 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 1 [Press die](../materials/press_die.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Hydraulic press](../manufacturing/hydraulic_press.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Press frame](../materials/press_frame.md), 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 1 [Press die](../materials/press_die.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Hydraulic press](../manufacturing/hydraulic_press.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 2 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | +, -, HOME, END |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.2 W |
| Resistance | 500.0 ohm |

### Recipes

- 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Pressed panel](../materials/pressed_panel.md)
- 1 [Steel plate](../materials/steel_plate.md) → 1 [Pressed shell](../materials/pressed_shell.md)
- 2 [Industrial bearing](../materials/industrial_bearing.md), 1 [Steel rod](../materials/steel_rod.md) → 1 [Bearing set](../materials/bearing_set.md)
- 1 [Copper plate](../materials/copper_plate.md) → 4 [Coined contact](../materials/coined_contact.md)
- 2 [Pressed shell](../materials/pressed_shell.md), 4 [Steel bolts](../materials/steel_bolt.md) → 2 [Machine casing](../materials/machine_casing.md)
- 4 [Pressed panel](../materials/pressed_panel.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Switch box](../materials/electrical_enclosure.md)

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

[Press frame](../materials/press_frame.md), [Hydraulic cylinder](../materials/hydraulic_cylinder.md), [Press die](../materials/press_die.md), [Bronze fitting](../materials/bronze_fitting.md)

[All manufacturing](README.md)
