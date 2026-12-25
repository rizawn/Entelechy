# Steam crank

Power source: steam pushes a piston, the piston turns the shaft. 200 W at best, from 1000 W of steam.

| | |
|---|---|
| Identifier | `steam_crank` |
| Era | Era 1.5, Steambridge |
| Category | Power |
| Required research | Stage 11, Phase D: Steam conversion |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 1 [Cylinder](../materials/metal_cylinder.md), 1 [Piston](../materials/piston_assembly.md), 1 [Crankshaft](../materials/crankshaft_assembly.md), 1 [Steam buffer](../thermal/steam_buffer.md), 1 [Iron gear](../materials/iron_gear.md), 1 [Steam valve](../thermal/steam_valve.md) → 1 [Steam crank](../power/steam_crank.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front; steam at the right, back, left |
| Output ports | as input, both ways |
| Energy | it is a power source, see the description |
| Buffer | 8 kJ of steam |
| Replaced in place by | none |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR FLUID: no steam. Connect it to a steam line

## Main uses

- Goes into: [Steam assembler](../manufacturing/steam_assembler.md)

## Related

[Machine frame](../materials/frame.md), [Cylinder](../materials/metal_cylinder.md), [Piston](../materials/piston_assembly.md), [Crankshaft](../materials/crankshaft_assembly.md), [Steam buffer](../thermal/steam_buffer.md), [Iron gear](../materials/iron_gear.md), [Steam valve](../thermal/steam_valve.md), [Steam assembler](../manufacturing/steam_assembler.md)

[All power](README.md)
