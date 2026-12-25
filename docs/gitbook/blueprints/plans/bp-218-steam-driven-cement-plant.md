# BP-218 Steam-driven cement plant

Limestone and clay in, wet concrete out: crushed, ground, burnt, ground again and mixed.

| | |
|---|---|
| Identifier | `BP-218` |
| Kind | Whole works: Whole works |
| Required research | Stage 15, Concrete |
| Works with | [Crusher](../../items/manufacturing/crusher.md), [Ball mill](../../items/manufacturing/ball_mill.md), [Industrial kiln](../../items/thermal/industrial_kiln.md), [Concrete mixer](../../items/manufacturing/concrete_mixer.md), [Small steam engine](../../items/power/steam_engine.md) |

## What it is good for

- Before foundations for engines and furnaces are cast

## Limits

Two engines, each with its own shaft: the left one crushes and grinds, the right one grinds cement and mixes. Clay and the coal for the kiln go into the box RAW, sand and gravel into the box CEMENT. Take the concrete away while it is wet or let a belt carry it to a site.

## Building it

21 by 7 cells, 42 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Small boiler](../../items/thermal/boiler.md) | 2 |
| [Water tank](../../items/fluids/water_tank.md) | 3 |
| [Feeder hopper](../../items/logistics/hopper.md) | 11 |
| [Storage crate](../../items/logistics/crate.md) | 9 |
| [Small steam engine](../../items/power/steam_engine.md) | 2 |
| [Shaft junction](../../items/power/junction.md) | 4 |
| [Shaft](../../items/power/shaft.md) | 6 |
| [Crusher](../../items/manufacturing/crusher.md) | 1 |
| [Ball mill](../../items/manufacturing/ball_mill.md) | 2 |
| [Industrial kiln](../../items/thermal/industrial_kiln.md) | 1 |
| [Concrete mixer](../../items/manufacturing/concrete_mixer.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put boiler BOILER1 0 2 south
put water_tank TANK1 0 1
put hopper - 1 2 west
put crate COAL1 2 2
put steam_engine ENGINE1 1 3 east
put junction LINE 2 3
fill shaft 3 3 5 3 east
put junction - 6 3
put junction - 14 3
fill shaft 15 3 17 3 east
put junction LAST 18 3
put steam_engine ENGINE2 19 3 west
put boiler BOILER2 20 2 south
put water_tank TANK2 20 1
put hopper - 19 2 east
put crate COAL2 18 2
put crate LIMESTONE 0 4
put hopper - 1 4 east
put crusher CRUSHER 2 4 south recipe=crushed_limestone
put hopper - 3 4 east
put crate RAW 4 4
put hopper - 5 4 east
put ball_mill MILL 6 4 south recipe=raw_cement_mix
put hopper - 7 4 east
put crate MIX 8 4
put hopper - 9 4 east
put industrial_kiln KILN 11 4 east recipe=clinker
put crate CLINKER 12 4
put hopper - 13 4 east
put ball_mill MILL2 14 4 south recipe=cement
put hopper - 15 4 east
put crate CEMENT 16 4
put hopper - 17 4 east
put concrete_mixer MIXER 18 4 south recipe=wet_concrete
put water_tank TANK3 19 4
put crate CONCRETE 18 5
put crate COAL3 11 6
put hopper - 11 5 north

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From stone to concrete**
  `TANK1.water=150 TANK2.water=150 TANK3.water=200 COAL1=coal*20 COAL2=coal*20 COAL3=coal*20 LIMESTONE=limestone*12 RAW=clay*8 CEMENT=sand*20+gravel*30 wait=700 CONCRETE?>wet_concrete*20`
- **Without clay**
  `TANK1.water=150 TANK2.water=150 COAL1=coal*20 COAL2=coal*20 COAL3=coal*20 LIMESTONE=limestone*12 wait=200 CLINKER?0 RAW?>crushed_limestone*2 RAW=clay*8 wait=300 CEMENT?>cement*3`
- **Saved**
  `TANK1.water=150 TANK2.water=150 TANK3.water=200 COAL1=coal*20 COAL2=coal*20 COAL3=coal*20 LIMESTONE=limestone*12 RAW=clay*8 CEMENT=sand*20+gravel*30 wait=250 save wait=450 CONCRETE?>wet_concrete*10`

[All plans](README.md)
