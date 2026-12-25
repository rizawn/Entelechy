# Small steam engine

Power source: two cylinders and a flywheel. 480 W at best, from a whole boiler's 2400 W.

| | |
|---|---|
| Identifier | `steam_engine` |
| Era | Era 1.5, Steambridge |
| Category | Power |
| Required research | Stage 12, Phase E: Pilot current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Cylinder](../materials/metal_cylinder.md), 2 [Piston](../materials/piston_assembly.md), 1 [Crankshaft](../materials/crankshaft_assembly.md), 1 [Flywheel](../power/flywheel.md), 1 [Steam buffer](../thermal/steam_buffer.md), 2 [Machine frame](../materials/frame.md), 2 [Fastener pack](../materials/iron_fastener_pack.md) → 1 [Small steam engine](../power/steam_engine.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front; steam at the front, right, left, back |
| Output ports | as input, both ways |
| Energy | it is a power source, see the description |
| Buffer | 16 kJ of steam |
| Replaced in place by | [Industrial steam engine](../power/industrial_engine.md), [Steam turbine](../power/steam_turbine.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR FLUID: no steam. Connect it to a steam line

## Main uses

- Goes into: [Steam-electric converter](../power/steam_converter.md)

## Related

[Cylinder](../materials/metal_cylinder.md), [Piston](../materials/piston_assembly.md), [Crankshaft](../materials/crankshaft_assembly.md), [Flywheel](../power/flywheel.md), [Steam buffer](../thermal/steam_buffer.md), [Machine frame](../materials/frame.md), [Fastener pack](../materials/iron_fastener_pack.md), [Steam-electric converter](../power/steam_converter.md)

[All power](README.md)
