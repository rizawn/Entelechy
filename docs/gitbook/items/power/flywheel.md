# Flywheel

Stores energy in its spin and evens out load changes. It creates no power.

| | |
|---|---|
| Identifier | `flywheel` |
| Era | Era I, Mechanical Age |
| Category | Control |
| Required research | Stage 4, Mechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Gear blank](../materials/gear_blank.md), 4 [Stone](../resources/stone.md), 6 [Crushed ore](../materials/crushed_ore.md) → 1 [Flywheel](../power/flywheel.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.1 N·m |
| Buffer | none |
| Replaced in place by | [Industrial flywheel](../power/industrial_flywheel.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Goes into: [Small steam engine](../power/steam_engine.md)

## Related

[Gear blank](../materials/gear_blank.md), [Stone](../resources/stone.md), [Crushed ore](../materials/crushed_ore.md), [Small steam engine](../power/steam_engine.md)

[All power](README.md)
