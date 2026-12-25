# BP-231 PCB materials factory

Glass becomes cloth, tar and varnish become resin, copper strip becomes foil, and two hot presses make copper-clad boards of them.

| | |
|---|---|
| Identifier | `BP-231` |
| Kind | Whole works: Whole works |
| Required research | Stage 36, Materials engineering |
| Works with | [Fibre loom](../../items/manufacturing/fibre_loom.md), [Resin reactor](../../items/thermal/resin_reactor.md), [Composite press](../../items/thermal/composite_press.md), [Foil mill](../../items/manufacturing/foil_mill.md) |

## What it is good for

- In front of a works for printed boards

## Limits

The cloth and the resin come faster than the presses use them. It stops when one of its four materials runs out and goes on by itself.

## Building it

13 by 8 cells, 102 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 42 concrete foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Foundation](../../items/construction/foundation.md) | 30 |
| [Storage crate](../../items/logistics/crate.md) | 4 |
| [Feeder hopper](../../items/logistics/hopper.md) | 10 |
| [Fibre loom](../../items/manufacturing/fibre_loom.md) | 2 |
| [Composite press](../../items/thermal/composite_press.md) | 2 |
| [Resin reactor](../../items/thermal/resin_reactor.md) | 3 |
| [Component feeder](../../items/logistics/component_feeder.md) | 1 |
| [Water junction](../../items/fluids/fluid_junction.md) | 2 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |
| [Foil mill](../../items/manufacturing/foil_mill.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 14 |
| [Three-core cable](../../items/materials/three_core_cable.md) | 5 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 2 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 16 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill foundation 0 2 5 6
fill concrete_foundation 6 1 12 6
put crate GLASS 0 3
put hopper - 1 3 east
put fibre_loom LOOM1 2 3 east recipe=spin_glass_fibre
put hopper - 3 3 east
put fibre_loom LOOM2 4 3 east recipe=glass_cloth
put hopper - 5 3 east
put composite_press PRESS1 6 3 east recipe=press_fibreglass_board
put hopper - 8 3 east
put composite_press PRESS2 9 3 east recipe=press_copper_clad_board
put crate BOARDS 11 3
put crate TAR 0 5
put hopper - 1 5 east
put resin_reactor KETTLE1 2 5 east recipe=resin_precursor
put hopper - 3 5 east
put resin_reactor KETTLE2 4 5 east recipe=industrial_resin
put hopper - 5 5 east
put resin_reactor KETTLE3 6 5 east recipe=substrate_resin
put component_feeder QUARTZ 6 6
put hopper - 6 4 north
put fluid_junction - 2 6
put water_tank TANK 3 6
put fluid_junction - 4 6
put fill_funnel FUNNEL 3 7
put crate COPPER 6 1
put hopper - 7 1 east
put foil_mill MILL 8 1 east recipe=fine_copper_foil
put hopper - 9 2 south
put busbar BUS 9 5
put lighting_transformer T1 5 4
put lighting_transformer T2 7 6
cable reinforced_cable BUS "L1-L2" PRESS1
cable reinforced_cable BUS "L2-L3" PRESS2
cable three_core_cable BUS MILL
cable reinforced_cable BUS "L3-L1" T1 "400 V"
cable reinforced_cable BUS "L3-L1" T2 "400 V"
cable insulated_cable T1 "230 V" LOOM1
cable insulated_cable T1 "230 V" LOOM2
cable insulated_cable T1 "230 V" KETTLE1
cable insulated_cable T2 "230 V" KETTLE2
cable insulated_cable T2 "230 V" KETTLE3
trial
site POWER BP-224 0 10 units=3
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Eight boards out of raw things**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 wait=200 GLASS=electronic_glass*2 TAR=coal_tar*2+varnish*2 QUARTZ=quartz_powder*4 COPPER=copper_strip*2 wait=500 BOARDS?copper_clad_board*8`
- **The copper comes late**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 wait=200 GLASS=electronic_glass*2 TAR=coal_tar*2+varnish*2 QUARTZ=quartz_powder*4 wait=300 BOARDS?0 COPPER=copper_strip*1 wait=200 BOARDS?copper_clad_board*4`
- **Saved**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 wait=200 GLASS=electronic_glass*2 TAR=coal_tar*2+varnish*2 QUARTZ=quartz_powder*4 COPPER=copper_strip*2 wait=120 save wait=380 BOARDS?copper_clad_board*8`

[All plans](README.md)
