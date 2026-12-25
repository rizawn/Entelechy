# Steam junction

Splits a steam line. All branches share the same steam.

| | |
|---|---|
| Identifier | `steam_junction` |
| Era | Era 1.5, Steambridge |
| Category | Steam |
| Required research | Stage 11, Phase D: Steam conversion |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steam pipe](../thermal/steam_pipe.md), 1 [Heat-proof seal](../materials/metal_seal.md) → 1 [Steam junction](../thermal/steam_junction.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, right, back, left |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | 2 kJ of steam |
| Replaced in place by | [Steam main junction](../thermal/steam_main_junction.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR FLUID: no steam. Connect it to a steam line

## Main uses

- Placed in the world.

## Related

[Steam pipe](../thermal/steam_pipe.md), [Heat-proof seal](../materials/metal_seal.md)

[All thermal](README.md)
