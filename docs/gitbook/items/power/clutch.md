# Clutch

Connects or separates two shafts while they turn. Slips above 250 N·m.

| | |
|---|---|
| Identifier | `clutch` |
| Era | Era I, Mechanical Age |
| Category | Control |
| Required research | Stage 4, Mechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Gear blank](../materials/gear_blank.md), 1 [Coupling](../materials/coupling.md), 4 [Crushed ore](../materials/crushed_ore.md) → 1 [Clutch](../power/clutch.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.05 N·m |
| Buffer | none |
| Replaced in place by | [Industrial clutch](../power/industrial_clutch.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Gear blank](../materials/gear_blank.md), [Coupling](../materials/coupling.md), [Crushed ore](../materials/crushed_ore.md)

[All power](README.md)
