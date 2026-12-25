# BP-223 DC workshop power network

120 volts direct from one shaft: fuses, a meter and two motors that saw and turn wherever a cable reaches.

| | |
|---|---|
| Identifier | `BP-223` |
| Kind | Whole works: Whole works |
| Required research | Stage 22, Direct current |
| Works with | [Direct current generator](../../items/electrical/dc_generator.md), [Fuse box](../../items/electrical/fuse_box.md), [Energy meter](../../items/electrical/energy_meter.md), [Direct current motor](../../items/electrical/dc_motor.md) |

## What it is good for

- The first hall whose machines need no line shaft
- Behind the engine of a compact works

## Limits

The generator wants 150 turns a minute and gives 1.5 kilowatts; the engine with its governor stands behind it. Two motors run well on it, a third heavy one blows the fuses.

## Building it

17 by 3 cells, 18 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 2 concrete foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Direct current generator](../../items/electrical/dc_generator.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 7 |
| [Fuse box](../../items/electrical/fuse_box.md) | 1 |
| [Energy meter](../../items/electrical/energy_meter.md) | 1 |
| [Voltmeter](../../items/electrical/voltmeter.md) | 1 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 15 |
| [Storage crate](../../items/logistics/crate.md) | 3 |
| [Feeder hopper](../../items/logistics/hopper.md) | 4 |
| [Sawmill](../../items/manufacturing/sawmill.md) | 1 |
| [Direct current motor](../../items/electrical/dc_motor.md) | 2 |
| [Lathe](../../items/manufacturing/lathe.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill concrete_foundation 0 1 0 2
put dc_generator GENERATOR 0 2 north
put fuse_box FUSES 3 2
put energy_meter METER 5 2
put voltmeter VOLTS 5 0
put wall_terminal BAR 7 2
cable reinforced_cable GENERATOR FUSES line
cable reinforced_cable FUSES load METER line
cable reinforced_cable METER load BAR
cable insulated_cable BAR VOLTS
put crate WOOD 8 1
put hopper - 9 1 east
put sawmill SAW 10 1 south recipe=planks
put dc_motor MOTOR1 10 0 south
put hopper - 11 1 east
put crate PLANKS 12 1
put hopper - 13 1 east
put lathe LATHE 14 1 south recipe=turn_blank
put dc_motor MOTOR2 14 0 south
put hopper - 15 1 east
put crate BLANKS 16 1
cable insulated_cable BAR MOTOR1
cable insulated_cable BAR MOTOR2
trial
fill heavy_foundation 0 3 1 9
put industrial_boiler BOILER 0 6 north
put industrial_engine ENGINE 0 3 north set=3

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Planks and blanks on 120 volts**
  `BOILER=coal*20 BOILER.water=120 WOOD=wood*10 wait=300 VOLTS.volts?>100 VOLTS.volts?<130 BLANKS?>gear_blank*19 BOOK.current_used?>1`
- **The engine is stopped and started again**
  `BOILER=coal*20 BOILER.water=120 wait=60 ENGINE.on=0 wait=120 WOOD=wood*4 wait=60 BLANKS?0 VOLTS.volts?<5 ENGINE.on=1 wait=150 BLANKS?gear_blank*8`
- **Saved**
  `BOILER=coal*20 BOILER.water=120 WOOD=wood*10 wait=60 save wait=240 BLANKS?>gear_blank*19`

[All plans](README.md)
