# Industrial pump

Three litres a turn, up to 25 m high, from the back to the front.

| | |
|---|---|
| Identifier | `industrial_pump` |
| Era | Era II, Industrial Revolution |
| Category | Water |
| Required research | Stage 17, Heat under control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Cylinder casting](../materials/cylinder_casting.md), 1 [Industrial piston](../materials/industrial_piston.md), 1 [Connecting rod](../materials/connecting_rod.md), 2 [Industrial seal](../materials/industrial_seal.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Industrial pump](../fluids/industrial_pump.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the right, left; water at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 1.2 N·m |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied
- NEEDS WATER: lead water to its side or pour a bucket in

## Main uses

- Goes into: [Steam pump](../fluids/steam_pump.md), [Industrial concrete mixer](../manufacturing/concrete_mixer_2.md), [Industrial electric pump](../electrical/electric_industrial_pump.md), [High-capacity pump](../electrical/high_capacity_pump.md)

## Related

[Cylinder casting](../materials/cylinder_casting.md), [Industrial piston](../materials/industrial_piston.md), [Connecting rod](../materials/connecting_rod.md), [Industrial seal](../materials/industrial_seal.md), [Industrial bearing](../materials/industrial_bearing.md), [Steam pump](../fluids/steam_pump.md), [Industrial concrete mixer](../manufacturing/concrete_mixer_2.md), [Industrial electric pump](../electrical/electric_industrial_pump.md), [High-capacity pump](../electrical/high_capacity_pump.md)

[All fluids](README.md)
