# BP-248 Precision parts factory

A lathe for shafts of your measures and a mill for gears, each with a station behind it that lets only good parts through.

| | |
|---|---|
| Identifier | `BP-248` |
| Kind | Whole works: Whole works |
| Required research | Stage 61, Printed and measured |
| Works with | [CNC lathe](../../items/manufacturing/cnc_lathe.md), [CNC mill](../../items/manufacturing/cnc_mill.md), [Measuring station](../../items/power/measuring_station.md), [Turning tool](../../items/tools/turning_tool.md), [Gear cutter set](../../items/tools/gear_cutter.md), [Steel stock](../../items/materials/steel_stock.md) |

## What it is good for

- Shafts and gears for machines of your own

## Limits

The tools wear with what they cut. When misfit parts turn up in a waste box it is time for a new one; it goes in by hand. The shaft has the measures you set here and is a part of its own.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Diameter of the shaft, mm | 30 | 8 to 100 |
| Its length, mm | 100 | 20 to 500 |

So thin and long it would bend under the tool.

## Building it

8 by 6 cells, 17 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

Some machines work after designs of your own library: BP-191 CNC lathe turning job. The desk takes them over; prove and release them before you build.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 7 |
| [Feeder hopper](../../items/logistics/hopper.md) | 4 |
| [CNC lathe](../../items/manufacturing/cnc_lathe.md) | 1 |
| [Turning tool](../../items/tools/turning_tool.md) | 1 |
| [Cutting fluid](../../items/materials/cutting_fluid.md) | 2 |
| [Measuring station](../../items/power/measuring_station.md) | 2 |
| [CNC mill](../../items/manufacturing/cnc_mill.md) | 1 |
| [End mill set](../../items/tools/end_mill.md) | 1 |
| [Twist drill set](../../items/tools/twist_drill.md) | 1 |
| [Gear cutter set](../../items/tools/gear_cutter.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 14 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 10 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crate STOCK1 0 0
put hopper - 1 0 east
put cnc_lathe LATHE 2 0 east
fit LATHE turning_tool cutting_fluid
make LATHE BP-191 d=30 length=100
put hopper - 3 0 east
put measuring_station GAUGE1 4 0 east
make GAUGE1 BP-191 d=30 length=100
put crate SHAFTS 5 0
put crate WASTE1 4 1
put crate STOCK2 0 4
put hopper - 1 4 east
put cnc_mill MILL 2 4 east recipe=cnc_precision_gear
fit MILL end_mill twist_drill gear_cutter cutting_fluid
put hopper - 3 4 east
put measuring_station GAUGE2 4 4 east filter=precision_gear
put crate GEARS 5 4
put crate WASTE2 4 5
put crate TOOLS 0 2
put busbar BUS 7 3
put lighting_transformer SMALL 7 5
cable reinforced_cable BUS "L1-L2" LATHE "supply L N"
cable reinforced_cable BUS "L2-L3" MILL "supply L N"
cable reinforced_cable BUS "L3-L1" SMALL "400 V"
cable insulated_cable SMALL "230 V" GAUGE1 "supply L N"
cable insulated_cable SMALL "230 V" GAUGE2 "supply L N"
trial
site POWER BP-224 0 7 units=2
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Shafts of your measures, and gears**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 STOCK1=steel_stock*40 STOCK2=steel_stock*3 wait=300 SHAFTS?>@BP-191*0 WASTE1?misfit_part*0 GEARS?>precision_gear*0 WASTE2?0 STOCK1?<steel_stock*40`
- **The current goes in the cut**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 STOCK2=steel_stock*1 wait=8 POWER:BREAKER.on=0 wait=5 POWER:BREAKER.on=1 wait=5 MILL.RESET=1 STOCK2=steel_stock*1 wait=200 WASTE2?misfit_part*1 GEARS?precision_gear*1`

[All plans](README.md)
