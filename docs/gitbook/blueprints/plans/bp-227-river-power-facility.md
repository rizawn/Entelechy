# BP-227 River power facility

A propeller in the stream, gears and a generator: current by day and night for nothing but the river.

| | |
|---|---|
| Identifier | `BP-227` |
| Kind | Whole works: Whole works |
| Required research | Stage 28, Power for a country |
| Works with | [River turbine](../../items/power/hydro_turbine.md), [Gear pair](../../items/power/gears.md), [Direct current generator](../../items/electrical/dc_generator.md), [Battery rack](../../items/electrical/battery_rack.md) |

## What it is good for

- Light and tools for the first houses at the river
- Fills a battery while nobody works

## Limits

It has no more than the river gives at this place. Look at the wattmeter, not at the plate of the generator.

## Building it

11 by 5 cells, 35 pieces, on the bank of a river.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 27 concrete foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [River turbine](../../items/power/hydro_turbine.md) | 1 |
| [Gear pair](../../items/power/gears.md) | 1 |
| [Tachometer](../../items/instrumentation/tachometer.md) | 1 |
| [Direct current generator](../../items/electrical/dc_generator.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 10 |
| [Fuse box](../../items/electrical/fuse_box.md) | 1 |
| [Wattmeter](../../items/electrical/wattmeter.md) | 1 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |
| [Battery rack](../../items/electrical/battery_rack.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
ground river
fill concrete_foundation 0 0 4 4
put hydro_turbine TURBINE 2 0 south
put gears GEARS 2 1 north
put tachometer SHAFT 2 2 south
put dc_generator GENERATOR 2 3 south
put fuse_box FUSES 5 2
put wattmeter METER 7 2
put wall_terminal BAR 9 2
fill concrete_foundation 9 4 10 4
put battery_rack RACK 9 4
cable reinforced_cable GENERATOR FUSES line
cable reinforced_cable FUSES load METER line
cable reinforced_cable METER load BAR
cable reinforced_cable BAR RACK
trial
put dc_motor MOTOR 11 1 east
put trip_hammer HAMMER 12 1 east recipe=press_iron
put crate OUT 13 1
cable insulated_cable BAR MOTOR

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The river hammers and fills the cells**
  `RACK.charge=20 HAMMER=refined_iron*10 wait=200 OUT?iron_plate*10 METER.watts?>700 RACK.charge?>21 SHAFT.rpm?<200`
- **Saved**
  `RACK.charge=20 wait=60 METER.watts?>700 save wait=60 RACK.charge?>21`
- **Dead calm in the hall**
  `wait=120 RACK.charge?>1 HAMMER=refined_iron*4 wait=60 OUT?iron_plate*4`

[All plans](README.md)
