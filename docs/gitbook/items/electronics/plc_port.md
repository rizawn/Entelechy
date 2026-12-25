# Network port

A module that gives a controller a second address on another cable. The two cables stay apart: only what the program carries over goes through.

| | |
|---|---|
| Identifier | `plc_port` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 52, One cable for all |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Module casing](../materials/module_casing.md), 1 [Network board](../materials/network_board.md), 1 [Backplane connector](../materials/backplane_connector.md), 1 [Mounting rail](../materials/mounting_rail.md) → 1 [Network port](../electronics/plc_port.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Module casing](../materials/module_casing.md), 1 [Network board](../materials/network_board.md), 1 [Backplane connector](../materials/backplane_connector.md), 1 [Mounting rail](../materials/mounting_rail.md) → 1 [Network port](../electronics/plc_port.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Module casing](../materials/module_casing.md), 1 [Network board](../materials/network_board.md), 1 [Backplane connector](../materials/backplane_connector.md), 1 [Mounting rail](../materials/mounting_rail.md) → 1 [Network port](../electronics/plc_port.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, - |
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

[Module casing](../materials/module_casing.md), [Network board](../materials/network_board.md), [Backplane connector](../materials/backplane_connector.md), [Mounting rail](../materials/mounting_rail.md)

[All electronics and computers](README.md)
