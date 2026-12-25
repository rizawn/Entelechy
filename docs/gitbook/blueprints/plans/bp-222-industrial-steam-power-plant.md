# BP-222 Industrial steam power plant

Two kilowatts at the shaft, and the steam comes back as water: boiler, engine, condenser and a pump between them.

| | |
|---|---|
| Identifier | `BP-222` |
| Kind | Whole works: Whole works |
| Required research | Stage 18, Industrial power |
| Works with | [Industrial boiler](../../items/thermal/industrial_boiler.md), [Industrial steam engine](../../items/power/industrial_engine.md), [Condenser](../../items/thermal/condenser.md), [Steam pump](../../items/fluids/steam_pump.md) |

## What it is good for

- The line shaft of a big hall
- Before an alternator

## Limits

Its governor holds 150 turns a minute. The tank makes good what the condenser does not win back. Hang more on the shaft than it has and it slows down, nothing breaks.

## Building it

10 by 6 cells, 63 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 50 heavy machine foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 1 |
| [Feeder hopper](../../items/logistics/hopper.md) | 1 |
| [Industrial boiler](../../items/thermal/industrial_boiler.md) | 1 |
| [Steam main junction](../../items/thermal/steam_main_junction.md) | 1 |
| [Industrial steam engine](../../items/power/industrial_engine.md) | 1 |
| [Tachometer](../../items/instrumentation/tachometer.md) | 1 |
| [Condenser](../../items/thermal/condenser.md) | 1 |
| [Radiator](../../items/thermal/radiator.md) | 2 |
| [Steam pump](../../items/fluids/steam_pump.md) | 1 |
| [Water junction](../../items/fluids/fluid_junction.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill heavy_foundation 0 1 9 5
put crate COAL 0 4
put hopper - 1 4 east
put industrial_boiler BOILER 3 4 east
put steam_main_junction STEAM 4 4
put industrial_engine ENGINE 7 4 east set=3
put tachometer SHAFT 8 4 east
put condenser CONDENSER 5 3
put radiator - 5 2
put radiator - 6 3
put steam_pump PUMP 4 3 west
put fluid_junction - 3 3
put water_tank TANK 3 2
put fill_funnel FUNNEL 3 1
trial
fill heavy_foundation 10 4 17 4
put industrial_flywheel - 9 4 east
fill load 10 4 17 4 east

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Holds its speed under load and wins water back**
  `COAL=coal*20 TANK.water=190 BOILER.water=120 wait=400 SHAFT.rpm?>140 SHAFT.rpm?<160 BOOK.shaft_from_steam?>50 BOOK.condensed?>0 BOOK.fuel?>1000`
- **The steam is shut off and comes back**
  `COAL=coal*20 TANK.water=190 BOILER.water=120 wait=250 SHAFT.rpm?>140 ENGINE.on=0 wait=200 SHAFT.rpm?<20 ENGINE.on=1 wait=200 SHAFT.rpm?>140`
- **Saved**
  `COAL=coal*20 TANK.water=190 BOILER.water=120 wait=200 save wait=150 SHAFT.rpm?>140`

[All plans](README.md)
