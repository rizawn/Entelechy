# BP-057 Fuel feed

Lets an arm bring fuel while it is wanted, and notices when none arrives.

| | |
|---|---|
| Identifier | `BP-057` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| FUEL_LEVEL | in | 1 |
| DEMAND | in | 2 |
| FED | in | 3 |
| ENABLE | in | 4 |
| TRIP | in | 5 |
| FEED | out | 6 |
| LOW_FUEL | out | 7 |
| BLOCKED | out | 8 |
| VALID | out | 9 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Fuel is short below, tenths of the store (`least`) | 1 | 1 to 5 |
| A piece has to come within (`wait`) | 52 s | 5 s, 11 s, 52 s, 110 s |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in FUEL_LEVEL@1
in DEMAND@2
in FED@3
in ENABLE@4
in TRIP@5
out FEED@6
out LOW_FUEL@7
out BLOCKED@8
out VALID@9
r#13 DEMAND -
r#13 FED -
r#13 TRIP -
BP-018(low=1,high=2,mode=0) FUEL_LEVEL ENABLE LOW_FUEL VALID . .
not TRIP free
BP-003(n=3,make=3) DEMAND ENABLE free FEED
not FEED rest
or rest FED anew
r#13 FEED t
ce#4 t -
r#1 t u
power_mosfet anew u -
schmitt t t1
schmitt t1 BLOCKED
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md).

## Component list

27 components, 53 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 8 |
| [Precision resistor](../../items/components/precision_resistor.md) | 6 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 3 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Power MOSFET](../../items/components/power_mosfet.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

FEED leads to ENABLE of a machine interface against the arm or belt, its DONE to FED. DEMAND comes from BP-018 or BP-026. BLOCKED: it was asked for and not a piece came in all that time; it goes out with the next piece. TRIP stops it whatever else is wanted. Draught and safety valve of the boiler stay their own.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Pieces come**, 10 V, 5 looks, passed:
  `ENABLE=1 FUEL_LEVEL=90% DEMAND=0 wait=0.5 FEED?0 LOW_FUEL?0 DEMAND=1 FEED?1 wait=2 FED^ wait=2 FED^ wait=2 FED^ wait=2 FED^ wait=2 FED^ BLOCKED?0 DEMAND=0 FEED?0`
- **Trip**, 10 V, 2 looks, passed:
  `ENABLE=1 FUEL_LEVEL=90% DEMAND=1 wait=0.5 TRIP=1 FEED?0 TRIP=0 FEED?1`
- **The store runs out**, 10 V, 3 looks, passed:
  `ENABLE=1 FUEL_LEVEL=90% DEMAND=1 wait=0.5 FUEL_LEVEL=2% wait=0.2 LOW_FUEL?1 FEED?1 FUEL_LEVEL=~ wait=0.2 VALID?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 362 pieces of copper track and 18 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 8 [Carbon resistor](../../items/components/carbon_resistor.md), 6 [Precision resistor](../../items/components/precision_resistor.md), 2 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 3 [Operational amplifier](../../items/components/operational_amplifier.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Power MOSFET](../../items/components/power_mosfet.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead FUEL_LEVEL to screw 1, DEMAND to screw 2, FED to screw 3, ENABLE to screw 4, TRIP to screw 5; FEED to screw 6, LOW_FUEL to screw 7, BLOCKED to screw 8, VALID to screw 9 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- The arm that stokes a boiler
- A belt of coal that is only to run on demand

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
