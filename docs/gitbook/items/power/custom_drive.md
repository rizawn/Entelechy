# Custom transmission

An open frame. Fit the gears you choose: their teeth set the ratio.

| | |
|---|---|
| Identifier | `custom_drive` |
| Era | Era 1.5, Steambridge |
| Category | Transmission |
| Required research | Stage 8, Phase A: Mechanical maturity |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 2 [Coupling](../materials/coupling.md) → 1 [Custom transmission](../power/custom_drive.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.3 N·m |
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

[Machine frame](../materials/frame.md), [Coupling](../materials/coupling.md)

[All power](README.md)
