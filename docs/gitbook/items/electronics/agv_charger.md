# Vehicle charger

Put it beside a stop. A vehicle that stands there without an order is charged.

| | |
|---|---|
| Identifier | `agv_charger` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 55, Vehicles without drivers |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Switch box](../materials/electrical_enclosure.md), 8 [Power MOSFET](../components/power_mosfet.md), 2 [Heat sink](../materials/heat_sink.md), 2 [Edge connector](../materials/edge_connector.md), 1 [Microcontroller](../chips/microcontroller.md) → 1 [Vehicle charger](../electronics/agv_charger.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Switch box](../materials/electrical_enclosure.md), 8 [Power MOSFET](../components/power_mosfet.md), 2 [Heat sink](../materials/heat_sink.md), 2 [Edge connector](../materials/edge_connector.md), 1 [Microcontroller](../chips/microcontroller.md) → 1 [Vehicle charger](../electronics/agv_charger.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Switch box](../materials/electrical_enclosure.md), 8 [Power MOSFET](../components/power_mosfet.md), 2 [Heat sink](../materials/heat_sink.md), 2 [Edge connector](../materials/edge_connector.md), 1 [Microcontroller](../chips/microcontroller.md) → 1 [Vehicle charger](../electronics/agv_charger.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 4000.0 W |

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

[Switch box](../materials/electrical_enclosure.md), [Power MOSFET](../components/power_mosfet.md), [Heat sink](../materials/heat_sink.md), [Edge connector](../materials/edge_connector.md), [Microcontroller](../chips/microcontroller.md)

[All electronics and computers](README.md)
