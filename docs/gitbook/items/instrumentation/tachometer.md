# Tachometer

Sits in a shaft and shows its speed, torque and power on a dial.

| | |
|---|---|
| Identifier | `tachometer` |
| Era | Era II, Industrial Revolution |
| Category | Control |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machined gear](../materials/steel_gear.md), 1 [Copper strip](../materials/copper_strip.md), 1 [Glass pane](../materials/glass_pane.md), 1 [Bronze bushing](../materials/bronze_bushing.md) → 1 [Tachometer](../instrumentation/tachometer.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.01 N·m |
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

[Machined gear](../materials/steel_gear.md), [Copper strip](../materials/copper_strip.md), [Glass pane](../materials/glass_pane.md), [Bronze bushing](../materials/bronze_bushing.md)

[All instrumentation](README.md)
