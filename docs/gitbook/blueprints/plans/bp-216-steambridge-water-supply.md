# BP-216 Steambridge water supply

A steam pump lifts river water into tanks and fills its own boiler from them.

| | |
|---|---|
| Identifier | `BP-216` |
| Kind | Whole works: Whole works |
| Required research | Stage 17, Heat under control |
| Works with | [Water intake](../../items/fluids/water_intake.md), [Steam pump](../../items/fluids/steam_pump.md), [Check valve](../../items/fluids/check_valve.md), [Water tank](../../items/fluids/water_tank.md), [Small boiler](../../items/thermal/boiler.md) |

## What it is good for

- Water for a whole works from one river
- The first line of pipes

## Limits

Pour the first ten litres into the funnel: without water no steam, without steam no water. It stops when the coal is used up and holds what it has.

## Building it

5 by 5 cells, 14 pieces, on the bank of a river.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Water intake](../../items/fluids/water_intake.md) | 1 |
| [Steam pump](../../items/fluids/steam_pump.md) | 1 |
| [Check valve](../../items/fluids/check_valve.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 3 |
| [Steam pipe](../../items/thermal/steam_pipe.md) | 1 |
| [Small boiler](../../items/thermal/boiler.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |
| [Water junction](../../items/fluids/fluid_junction.md) | 2 |
| [Water pipe](../../items/fluids/water_pipe.md) | 1 |
| [Feeder hopper](../../items/logistics/hopper.md) | 1 |
| [Storage crate](../../items/logistics/crate.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
ground river
put water_intake INTAKE 0 0
put steam_pump PUMP 0 1 south
put check_valve ONEWAY 0 2 south
put water_tank TANK 0 3
put water_tank TANK2 0 4
put water_tank TANK3 1 4
put steam_pipe - 1 1 east
put boiler BOILER 2 1 west
put fill_funnel FUNNEL 2 0
put fluid_junction - 2 2
put water_pipe - 1 3 east
put fluid_junction - 2 3
put hopper - 3 1 west
put crate COAL 4 1

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From ten litres to three hundred**
  `FUNNEL.water=10 COAL=coal*20 wait=600 TANK.water?>130 TANK2.water?>90 TANK3.water?>70 BOILER.water?>5 BOOK.drawn_water?>0.3`
- **Without a fire**
  `FUNNEL.water=10 wait=60 TANK.water?0 COAL=coal*6 wait=300 TANK.water?>50`
- **The fire goes out and the water stays**
  `FUNNEL.water=10 COAL=coal*1 wait=600 TANK.water?>20 save wait=60 TANK.water?>20`

[All plans](README.md)
