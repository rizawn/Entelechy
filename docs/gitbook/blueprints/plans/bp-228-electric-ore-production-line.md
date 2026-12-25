# BP-228 Electric ore production line

Crushes and washes ore without a shaft anywhere: three motors, two cables and a tank.

| | |
|---|---|
| Identifier | `BP-228` |
| Kind | Whole works: Whole works |
| Required research | Stage 26, Electrified industry |
| Works with | [Electric crusher](../../items/manufacturing/electric_crusher.md), [Electric ore washer](../../items/manufacturing/electric_ore_washer.md), [Electric conveyor](../../items/electrical/electric_conveyor.md), [Three-pole breaker](../../items/electrical/motor_breaker.md) |

## What it is good for

- Beside a mine where only a cable reaches
- Iron, copper: change the two recipes

## Limits

2.2 kilowatts at 400 and 230 volts. The gravel stays with the clean ore, sort it out behind the line.

## Building it

10 by 4 cells, 18 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 4 concrete foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 2 |
| [Feeder hopper](../../items/logistics/hopper.md) | 2 |
| [Electric crusher](../../items/manufacturing/electric_crusher.md) | 1 |
| [Electric conveyor](../../items/electrical/electric_conveyor.md) | 1 |
| [Electric ore washer](../../items/manufacturing/electric_ore_washer.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |
| [Steel crate](../../items/logistics/steel_crate.md) | 1 |
| [Three-pole breaker](../../items/electrical/motor_breaker.md) | 1 |
| [Three-core cable](../../items/materials/three_core_cable.md) | 6 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 5 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 8 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill concrete_foundation 2 0 3 1
put crate ORE 0 0
put hopper - 1 0 east
put electric_crusher CRUSHER 2 0 east recipe=crush_iron_fast
put electric_conveyor BELT 4 0 east
put crate MIDDLE 5 0
put hopper - 6 0 east
put electric_ore_washer WASHER 7 0 east recipe=iron_concentrate
put water_tank TANK 7 1
put fill_funnel FUNNEL 7 2
put steel_crate CLEAN 9 0
put motor_breaker MAINS 2 3 on=on
put busbar BUS 4 3
put lighting_transformer SMALL 6 3
put wall_terminal BAR 8 2
cable three_core_cable MAINS load BUS
cable three_core_cable BUS CRUSHER
cable reinforced_cable BUS "L1-L2" SMALL "400 V"
cable reinforced_cable SMALL "230 V" BAR
cable insulated_cable BAR WASHER
cable insulated_cable BAR BELT
trial
site POWER BP-224 0 4
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Ore in, clean ore out**
  `POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 TANK.water=200 wait=200 ORE=iron_ore*24 wait=120 CLEAN?>iron_concentrate*11`
- **The current goes, and the world is saved**
  `POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 TANK.water=200 wait=200 ORE=iron_ore*24 wait=40 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=130 CLEAN?>iron_concentrate*11 ORE?0`

[All plans](README.md)
