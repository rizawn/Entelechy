# Operator panel

Four keys and four lamps for a board. Each key either stays or springs back.

| | |
|---|---|
| Identifier | `operator_panel` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Electronics |
| Required research | Stage 40, Logic systems |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Polymer casing](../materials/polymer_casing.md), 4 [Panel key](../materials/panel_key.md), 4 [Coloured lens](../materials/coloured_lens.md), 4 [Light-emitting diode](../components/led.md), 1 [Edge connector](../materials/edge_connector.md) → 1 [Operator panel](../electronics/operator_panel.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Polymer casing](../materials/polymer_casing.md), 4 [Panel key](../materials/panel_key.md), 4 [Coloured lens](../materials/coloured_lens.md), 4 [Light-emitting diode](../components/led.md), 1 [Edge connector](../materials/edge_connector.md) → 1 [Operator panel](../electronics/operator_panel.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Polymer casing](../materials/polymer_casing.md), 4 [Panel key](../materials/panel_key.md), 4 [Coloured lens](../materials/coloured_lens.md), 4 [Light-emitting diode](../components/led.md), 1 [Edge connector](../materials/edge_connector.md) → 1 [Operator panel](../electronics/operator_panel.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, -, KEY1, KEY2, KEY3, KEY4, LAMP1, LAMP2, LAMP3, LAMP4 |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.5 W |
| Resistance | 200.0 ohm |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Polymer casing](../materials/polymer_casing.md), [Panel key](../materials/panel_key.md), [Coloured lens](../materials/coloured_lens.md), [Light-emitting diode](../components/led.md), [Edge connector](../materials/edge_connector.md)

[All electronics and computers](README.md)
