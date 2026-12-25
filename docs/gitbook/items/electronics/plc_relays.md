# Relay output module

Four contacts of 10 A that belong to no voltage: for the coils of contactors, valves and small motors.

| | |
|---|---|
| Identifier | `plc_relays` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 45, Modular controllers |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Module casing](../materials/module_casing.md), 1 [Output board](../materials/output_board.md), 1 [Relay module](../components/relay_board.md), 1 [Backplane connector](../materials/backplane_connector.md), 1 [Mounting rail](../materials/mounting_rail.md) → 1 [Relay output module](../electronics/plc_relays.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Module casing](../materials/module_casing.md), 1 [Output board](../materials/output_board.md), 1 [Relay module](../components/relay_board.md), 1 [Backplane connector](../materials/backplane_connector.md), 1 [Mounting rail](../materials/mounting_rail.md) → 1 [Relay output module](../electronics/plc_relays.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Module casing](../materials/module_casing.md), 1 [Output board](../materials/output_board.md), 1 [Relay module](../components/relay_board.md), 1 [Backplane connector](../materials/backplane_connector.md), 1 [Mounting rail](../materials/mounting_rail.md) → 1 [Relay output module](../electronics/plc_relays.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, K1, K1', K2, K2', K3, K3', K4, K4' |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 1.0 W |
| Resistance | 100.0 ohm |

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

[Module casing](../materials/module_casing.md), [Output board](../materials/output_board.md), [Relay module](../components/relay_board.md), [Backplane connector](../materials/backplane_connector.md), [Mounting rail](../materials/mounting_rail.md)

[All electronics and computers](README.md)
