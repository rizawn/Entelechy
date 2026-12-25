# BP-229 Silicon wafer factory

Quartz powder and coke go in on the left, polished wafers come out on the right.

| | |
|---|---|
| Identifier | `BP-229` |
| Kind | Whole works: Whole works |
| Required research | Stage 29, Semiconductors |
| Works with | [Silicon furnace](../../items/thermal/silicon_furnace.md), [Crystal grower](../../items/thermal/crystal_grower.md), [Wafer saw](../../items/manufacturing/wafer_saw.md), [Wafer polisher](../../items/manufacturing/wafer_polisher.md) |

## What it is good for

- Behind BP-228 and a mill that grinds quartz
- Before a works for diodes and transistors

## Limits

Two arcs of 8.5 kilowatts: it wants the whole of a big power station and runs slower on a small one. Every crystal costs a quartz crucible and forty litres of water.

## Building it

16 by 4 cells, 76 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 48 concrete foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 2 |
| [Feeder hopper](../../items/logistics/hopper.md) | 6 |
| [Silicon furnace](../../items/thermal/silicon_furnace.md) | 2 |
| [Component feeder](../../items/logistics/component_feeder.md) | 3 |
| [Crystal grower](../../items/thermal/crystal_grower.md) | 2 |
| [Wafer saw](../../items/manufacturing/wafer_saw.md) | 1 |
| [Wafer polisher](../../items/manufacturing/wafer_polisher.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Water junction](../../items/fluids/fluid_junction.md) | 4 |
| [Water pipe](../../items/fluids/water_pipe.md) | 3 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 17 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 7 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill concrete_foundation 0 0 15 2
put crate RAW 0 1
put hopper - 1 1 east
put silicon_furnace ARC1 3 1 east recipe=industrial_silicon
put hopper - 4 1 east
put silicon_furnace ARC2 6 1 east recipe=refined_silicon
put component_feeder LIME 6 0
put hopper - 7 1 east
put crystal_grower GROWER1 8 1 east recipe=electronic_silicon
put hopper - 9 1 east
put crystal_grower GROWER2 10 1 east recipe=silicon_crystal
put component_feeder CRUCIBLES 10 0
put hopper - 11 1 east
put wafer_saw SAW 12 1 east recipe=raw_wafer
put hopper - 13 1 east
put wafer_polisher POLISHER 14 1 east recipe=polished_wafer
put component_feeder SAND 14 0
put crate WAFERS 15 1
put fill_funnel FUNNEL 6 2
put water_tank TANK 7 2
put fluid_junction - 8 2
put water_pipe - 9 2 east
put fluid_junction - 10 2
put water_pipe - 11 2 east
put fluid_junction - 12 2
put water_pipe - 13 2 east
put fluid_junction - 14 2
put busbar BUS 8 3
put lighting_transformer SMALL 11 3
cable reinforced_cable BUS "L1-L2" ARC1
cable reinforced_cable BUS "L2-L3" ARC2
cable reinforced_cable BUS "L3-L1" GROWER1
cable reinforced_cable BUS "L3-L1" GROWER2
cable reinforced_cable BUS "L2-L3" SMALL "400 V"
cable insulated_cable SMALL "230 V" SAW
cable insulated_cable SMALL "230 V" POLISHER
trial
site POWER BP-224 0 5 units=3
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From quartz to wafers**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 LIME=limestone_powder*4 CRUCIBLES=quartz_crucible*2 SAND=fine_sand*8 wait=200 RAW=quartz_powder*15+coke*10 wait=700 WAFERS?>polished_wafer*7 BOOK.current_used?>1000`
- **The current goes while it melts**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 POWER:TANK3.water=190 POWER:COAL3=coal*40 POWER:BOILER3.water=120 TANK.water=200 LIME=limestone_powder*4 CRUCIBLES=quartz_crucible*2 SAND=fine_sand*8 wait=200 RAW=quartz_powder*15+coke*10 wait=150 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=650 WAFERS?>polished_wafer*7`

[All plans](README.md)
