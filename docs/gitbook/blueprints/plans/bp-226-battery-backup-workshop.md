# BP-226 Battery backup workshop

A lathe and its lamps on 48 volts from cells that are filled while the mains live. The mains go, the work goes on.

| | |
|---|---|
| Identifier | `BP-226` |
| Kind | Whole works: Whole works |
| Required research | Stage 27, Stored energy |
| Works with | [Battery charger](../../items/electrical/battery_charger.md), [Battery bank](../../items/electrical/battery_bank.md), [Industrial motor](../../items/power/industrial_motor.md), [Distribution panel](../../items/power/distribution_panel.md) |

## What it is good for

- Pumps and lights that must not stop
- Beside a generator that is shut off at night

## Limits

Mains and cells never meet: the charger turns 230 volts alternating into 55 direct and lets nothing back. Two banks carry the motor for an hour, one kilowatt fills them.

## Building it

11 by 3 cells, 15 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 13 |
| [Battery charger](../../items/electrical/battery_charger.md) | 1 |
| [Distribution panel](../../items/power/distribution_panel.md) | 1 |
| [Battery bank](../../items/electrical/battery_bank.md) | 2 |
| [Circuit breaker](../../items/power/circuit_breaker.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 8 |
| [Workshop lamp](../../items/power/electric_lamp.md) | 2 |
| [Industrial motor](../../items/power/industrial_motor.md) | 1 |
| [Lathe](../../items/manufacturing/lathe.md) | 1 |
| [Storage crate](../../items/logistics/crate.md) | 2 |
| [Feeder hopper](../../items/logistics/hopper.md) | 1 |
| [Gravity chute](../../items/logistics/chute.md) | 2 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put line_breaker MAINS 0 0 on=on
put battery_charger CHARGER 2 0
put distribution_panel PANEL 4 0
put battery_bank BANK1 4 2
put battery_bank BANK2 5 2
put circuit_breaker FUSE 6 0
put electric_lamp LAMP1 8 1
put electric_lamp LAMP2 10 2
put industrial_motor MOTOR 8 0 east
put lathe LATHE 9 0 east recipe=turn_iron
put crate IRON 7 2
put hopper - 8 2 east
put chute - 9 2 north
put chute - 9 1 north
put crate RODS 10 0
cable reinforced_cable MAINS load CHARGER "230 V in"
cable reinforced_cable CHARGER "55 V out" PANEL
cable reinforced_cable PANEL BANK1
cable reinforced_cable PANEL BANK2
cable reinforced_cable PANEL FUSE
cable reinforced_cable FUSE MOTOR
cable insulated_cable FUSE LAMP1
cable insulated_cable FUSE LAMP2
trial
fill heavy_foundation 0 6 5 7
put industrial_boiler BOILER 1 6 east
put industrial_engine ENGINE 4 6 east set=3
fill concrete_foundation 6 6 6 6
put alternator SOURCE 5 6 east
put wall_terminal - 3 4
cable reinforced_cable SOURCE MAINS line

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The mains go, the work goes on**
  `BOILER=coal*20 BOILER.water=120 BANK1.charge=30 BANK2.charge=30 wait=200 LAMP1.volts?>44 BANK1.charge?>30 MAINS.on=0 IRON=refined_iron*6 wait=120 LAMP1.volts?>42 RODS?>iron_rod*9`
- **Cells alone**
  `BANK1.charge=20 BANK2.charge=20 IRON=refined_iron*6 wait=150 RODS?>iron_rod*9 BANK1.charge?<20`
- **Empty cells, no mains**
  `IRON=refined_iron*6 wait=60 RODS?0 LAMP1.watts?0 BOILER=coal*20 BOILER.water=120 wait=300 RODS?>iron_rod*9`
- **Saved**
  `BANK1.charge=20 BANK2.charge=20 IRON=refined_iron*6 wait=30 save wait=120 RODS?>iron_rod*9`

[All plans](README.md)
