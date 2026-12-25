# Fixture table

Holds four pieces where an arm finds them.

| | |
|---|---|
| Identifier | `fixture_table` |
| Era | Era VI, Automation |
| Category | Logistics |
| Required research | Stage 49, The first arm |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 2 [Gripper jaw](../materials/gripper_jaw.md) → 1 [Fixture table](../logistics/fixture_table.md) (needs a [Wrench](../tools/wrench.md) in the bag)
- Industrial assembler: 1 [Steel machine frame](../materials/steel_frame.md), 2 [Gripper jaw](../materials/gripper_jaw.md) → 1 [Fixture table](../logistics/fixture_table.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Steel machine frame](../materials/steel_frame.md), 2 [Gripper jaw](../materials/gripper_jaw.md) → 1 [Fixture table](../logistics/fixture_table.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | goods from belts and arms at every side |
| Output ports | goods, taken by hoppers and arms |
| Energy | none |
| Buffer | 4 items |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### What its panel says, and what to do

- It has no states of its own. The panel shows what is in it and what it is connected to.

## Main uses

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Gripper jaw](../materials/gripper_jaw.md)

[All logistics](README.md)
