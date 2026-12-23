# Silo

Holds 4000 pieces of one single item: ore, coal, cement, sand.

| | |
|---|---|
| Identifier | `silo` |
| Era | Era II, Industrial Revolution |
| Category | Logistics |
| Required research | Stage 20, Mining and transport |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Steel plate](../materials/steel_plate.md), 4 [Steel sheet](../materials/steel_sheet.md), 12 [Rivets](../materials/rivet.md), 2 [Port adapter](../materials/port_adapter.md) → 1 [Silo](../logistics/silo.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | goods from belts and arms at every side |
| Output ports | goods, taken by hoppers and arms |
| Energy | none |
| Buffer | 4000 items |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### What its panel says, and what to do

- It has no states of its own. The panel shows what is in it and what it is connected to.

## Main uses

- Placed in the world.

## Related

[Steel plate](../materials/steel_plate.md), [Steel sheet](../materials/steel_sheet.md), [Rivets](../materials/rivet.md), [Port adapter](../materials/port_adapter.md)

[All logistics](README.md)
