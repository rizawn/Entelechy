# Data hub

Joins up to 16 data cables and makes every message fresh again: a cable run is good for 60 m, behind a hub it starts anew.

| | |
|---|---|
| Identifier | `data_hub` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 35, Control everywhere |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 2 [Serial interface](../components/serial_interface.md), 4 [Three-state buffer chip](../chips/ic_buffer.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Data hub](../electronics/data_hub.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 2 [Serial interface](../components/serial_interface.md), 4 [Three-state buffer chip](../chips/ic_buffer.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Data hub](../electronics/data_hub.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 2 [Serial interface](../components/serial_interface.md), 4 [Three-state buffer chip](../chips/ic_buffer.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Data hub](../electronics/data_hub.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Rated voltage | 230.0 V |
| Rated power | 10.0 W |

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

[Serial interface](../components/serial_interface.md), [Three-state buffer chip](../chips/ic_buffer.md), [Switch box](../materials/electrical_enclosure.md)

[All electronics and computers](README.md)
