# BP-224 AC industrial power station

Up to three turbines on one alternator: 400 volts on three wires, fifty times a second.

| | |
|---|---|
| Identifier | `BP-224` |
| Kind | Whole works: Whole works |
| Required research | Stage 28, Power for a country |
| Works with | [Industrial boiler](../../items/thermal/industrial_boiler.md), [Steam turbine](../../items/power/steam_turbine.md), [Turbo alternator](../../items/electrical/turbo_alternator.md), [Main breaker](../../items/electrical/main_breaker.md), [Busbar](../../items/electrical/busbar.md) |

## What it is good for

- Behind every works with motors
- Other works of this book are tried on it

## Limits

Spread what it feeds over all three wires: one phase alone sags. Each boiler with its turbine gives 4 kW, the alternator carries 12. The tanks last for hours, longer with a line from the river. Tie what it feeds to the bar BUS.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Turbines | 1 | 1 to 3 |

## Building it

16 by 8 cells, 74 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 44 heavy machine foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 1 |
| [Feeder hopper](../../items/logistics/hopper.md) | 1 |
| [Industrial boiler](../../items/thermal/industrial_boiler.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Steam turbine](../../items/power/steam_turbine.md) | 1 |
| [Shaft junction](../../items/power/junction.md) | 1 |
| [Turbo alternator](../../items/electrical/turbo_alternator.md) | 1 |
| [Feeder cable](../../items/materials/feeder_cable.md) | 7 |
| [Foundation](../../items/construction/foundation.md) | 20 |
| [Main breaker](../../items/electrical/main_breaker.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 2 |
| [Frequency meter](../../items/electrical/frequency_meter.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill heavy_foundation 0 4 10 7
put crate COAL1 0 6
put hopper - 1 6 east
put industrial_boiler BOILER1 3 6 east
put water_tank TANK1 3 5
put steam_turbine TURBINE1 6 6 east set=2
put junction HUB 7 6
put turbo_alternator GENERATOR 8 6 east
fill foundation 11 4 15 7
put main_breaker BREAKER 11 5 east on=on
put busbar BUS 14 5
put frequency_meter HERTZ 14 7
cable feeder_cable GENERATOR BREAKER line
cable feeder_cable BREAKER load BUS
cable reinforced_cable BUS HERTZ
trial
put resistance_furnace LOAD1 17 4 recipe=refined_iron
put resistance_furnace LOAD2 17 5 recipe=refined_iron
put resistance_furnace LOAD3 17 6 recipe=refined_iron
cable reinforced_cable BUS "L1-L2" LOAD1
cable reinforced_cable BUS "L2-L3" LOAD2
cable reinforced_cable BUS "L3-L1" LOAD3

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Fifty times a second**
  `TANK1.water=190 COAL1=coal*20 BOILER1.water=120 wait=200 LOAD1=iron_ore*20 wait=70 HERTZ.volts?>360 HERTZ.hz?>47 LOAD1.watts?>3500 LOAD1?>refined_iron*0`
- **The breaker opens**
  `TANK1.water=190 COAL1=coal*20 BOILER1.water=120 wait=200 HERTZ.volts?>380 BREAKER.on=0 wait=5 HERTZ.volts?0`

[All plans](README.md)
