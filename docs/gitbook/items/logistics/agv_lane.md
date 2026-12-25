# Vehicle lane

One metre of floor with a wire in it that vehicles follow. Lanes join wherever they touch. One can walk over them.

| | |
|---|---|
| Identifier | `agv_lane` |
| Era | Era VI, Automation |
| Category | Logistics |
| Required research | Stage 55, Vehicles without drivers |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Guide wire](../materials/guide_wire.md), 1 [Cement powder](../materials/cement.md), 1 [Gravel](../materials/gravel.md) → 2 [Vehicle lane](../logistics/agv_lane.md) (needs a [Stone hammer](../tools/hammer.md) in the bag)
- Industrial assembler: 1 [Guide wire](../materials/guide_wire.md), 1 [Cement powder](../materials/cement.md), 1 [Gravel](../materials/gravel.md) → 3 [Vehicle lane](../logistics/agv_lane.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Guide wire](../materials/guide_wire.md), 1 [Cement powder](../materials/cement.md), 1 [Gravel](../materials/gravel.md) → 3 [Vehicle lane](../logistics/agv_lane.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | none |
| Output ports | none |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### What its panel says, and what to do

- It has no states of its own. The panel shows what is in it and what it is connected to.

## Main uses

- Goes into: [Vehicle stop](../logistics/agv_stop.md)

## Related

[Guide wire](../materials/guide_wire.md), [Cement powder](../materials/cement.md), [Gravel](../materials/gravel.md), [Vehicle stop](../logistics/agv_stop.md)

[All logistics](README.md)
