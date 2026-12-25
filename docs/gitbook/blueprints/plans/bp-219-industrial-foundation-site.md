# BP-219 Industrial foundation site

Mixes concrete and lets a belt pour it into the formwork: six cells of foundation without a single bucket.

| | |
|---|---|
| Identifier | `BP-219` |
| Kind | Whole works: Whole works |
| Required research | Stage 15, Concrete |
| Works with | [Concrete mixer](../../items/manufacturing/concrete_mixer.md), [Conveyor](../../items/logistics/conveyor.md), [Small boiler](../../items/thermal/boiler.md), [Small steam engine](../../items/power/steam_engine.md) |

## What it is good for

- The bed for the first big engine
- Longer beds: draw the field wider and move the belt on

## Limits

The place of the slab is marked when the plan is built. Formwork, cages, smoothing and stripping stay the work of your hands, and curing takes its time.

## Building it

11 by 4 cells, 24 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 6 reinforced foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 2 |
| [Feeder hopper](../../items/logistics/hopper.md) | 2 |
| [Small boiler](../../items/thermal/boiler.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 2 |
| [Small steam engine](../../items/power/steam_engine.md) | 1 |
| [Shaft junction](../../items/power/junction.md) | 2 |
| [Shaft](../../items/power/shaft.md) | 3 |
| [Concrete mixer](../../items/manufacturing/concrete_mixer.md) | 1 |
| [Conveyor](../../items/logistics/conveyor.md) | 4 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crate COAL 0 0
put hopper - 1 0 east
put boiler BOILER 2 0 east
put water_tank TANK 2 1
put steam_engine ENGINE 4 0 east
put junction - 5 0
fill shaft 6 0 7 0 east
put junction - 8 0
put shaft - 8 1 south
put crate DRY 3 1
put hopper - 4 1 east
put concrete_mixer MIXER 5 1 south recipe=wet_concrete
put water_tank TANK2 6 1
put conveyor BELT1 5 2 east
put conveyor BELT2 6 2 east
put conveyor BELT3 7 2 east
put conveyor BELT4 8 2 east
form reinforced_foundation SLAB 9 1 10 3

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From sand to a slab that stands**
  `TANK.water=150 TANK2.water=200 COAL=coal*20 DRY=cement*12+sand*24+gravel*36 SLAB.form=1 SLAB.bars=1 wait=300 SLAB.poured?12 SLAB.stands?0 SLAB.smooth=1 wait=40 SLAB.strip=1 SLAB.stands?1`
- **Nothing flows without formwork**
  `TANK.water=150 TANK2.water=200 COAL=coal*20 DRY=cement*12+sand*24+gravel*36 wait=100 SLAB.poured?0 SLAB.form=1 SLAB.bars=1 wait=200 SLAB.poured?12`
- **Saved while it is poured**
  `TANK.water=150 TANK2.water=200 COAL=coal*20 DRY=cement*12+sand*24+gravel*36 SLAB.form=1 SLAB.bars=1 wait=80 save wait=250 SLAB.poured?12`

[All plans](README.md)
