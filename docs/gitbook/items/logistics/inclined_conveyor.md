# Inclined conveyor

Carries items up one storey over three cells. The shaft turns it at the low end.

| | |
|---|---|
| Identifier | `inclined_conveyor` |
| Era | Era 1.5, Steambridge |
| Category | Logistics |
| Required research | Stage 8, Phase A: Mechanical maturity |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Conveyor](../logistics/conveyor.md), 1 [Timber](../materials/timber.md), 1 [Coupling](../materials/coupling.md) → 1 [Inclined conveyor](../logistics/inclined_conveyor.md)

## Machine

| | |
|---|---|
| Dimensions | 3 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the right, left |
| Output ports | goods at the front |
| Energy | passes the shaft on, friction 3.0 N·m |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Conveyor](../logistics/conveyor.md), [Timber](../materials/timber.md), [Coupling](../materials/coupling.md)

[All logistics](README.md)
