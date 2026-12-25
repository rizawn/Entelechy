# Steam buffer

A small vessel that evens out a line. It stores steam and makes none.

| | |
|---|---|
| Identifier | `steam_buffer` |
| Era | Era 1.5, Steambridge |
| Category | Steam |
| Required research | Stage 11, Phase D: Steam conversion |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Iron plate](../materials/iron_plate.md), 1 [Cylinder](../materials/metal_cylinder.md), 2 [Heat-proof seal](../materials/metal_seal.md) → 1 [Steam buffer](../thermal/steam_buffer.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, right, back, left |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | 40 kJ of steam |
| Replaced in place by | [Steam accumulator](../thermal/steam_accumulator.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR FLUID: no steam. Connect it to a steam line

## Main uses

- Goes into: [Steam crank](../power/steam_crank.md), [Small steam engine](../power/steam_engine.md)

## Related

[Iron plate](../materials/iron_plate.md), [Cylinder](../materials/metal_cylinder.md), [Heat-proof seal](../materials/metal_seal.md), [Steam crank](../power/steam_crank.md), [Small steam engine](../power/steam_engine.md)

[All thermal](README.md)
