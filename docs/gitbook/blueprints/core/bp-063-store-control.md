# BP-063 Store control

Fills a store when it runs low and gives out of it only above a reserve.

| | |
|---|---|
| Identifier | `BP-063` |
| Kind | Works and railway |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| STOCK | in | 1 |
| DEMAND | in | 2 |
| ENABLE | in | 3 |
| FILL | out | 4 |
| RELEASE | out | 5 |
| EMPTY | out | 6 |
| FULL | out | 7 |
| VALID | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Fills below, tenths (`low`) | 4 | 1 to 8 |
| Full at, tenths (`high`) | 8 | 2 to 9 |
| Reserve, tenths (`least`) | 2 | 1 to 7 |
| Wanted at once (`both`) | both go on | both go on, filling waits, giving waits |

Filling has to start below full.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in STOCK@1
in DEMAND@2
in ENABLE@3
out FILL@4
out RELEASE@5
out EMPTY@6
out FULL@7
out VALID@8
r#13 DEMAND -
BP-018(low=4,high=8,mode=0) STOCK ENABLE FILL VALID . FULL
BP-018(low=2,high=3,mode=1) STOCK ENABLE enough v2 under .
and under v2 EMPTY
and DEMAND enough RELEASE
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md).

## Component list

37 components, 73 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 7 |
| [Precision resistor](../../items/components/precision_resistor.md) | 12 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 4 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 6 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 2 |

## How it behaves

Works from how full a store is; put a level sensor against the crate. When both are asked for at once your setting decides. Without a reading neither goes in nor out.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Between empty and full**, 10 V, 8 looks, passed:
  `ENABLE=1 DEMAND=0 STOCK=35% wait=0.5 FILL?1 RELEASE?0 STOCK=60% wait=0.2 FILL?1 STOCK=85% wait=0.2 FILL?0 FULL?1 DEMAND=1 RELEASE?1 STOCK=15% wait=0.2 RELEASE?0 EMPTY?1`
- **Both at once**, 10 V, 3 looks, passed:
  `ENABLE=1 DEMAND=1 STOCK=95% wait=0.5 RELEASE?1 STOCK=35% wait=0.2 FILL?1 RELEASE?1`
- **Sensor cut off**, 10 V, 4 looks, passed:
  `ENABLE=1 DEMAND=1 STOCK=95% wait=0.5 RELEASE?1 STOCK=~ wait=0.2 RELEASE?0 FILL?0 VALID?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 476 pieces of copper track and 24 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 7 [Carbon resistor](../../items/components/carbon_resistor.md), 12 [Precision resistor](../../items/components/precision_resistor.md), 4 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 6 [Operational amplifier](../../items/components/operational_amplifier.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [OR chip](../../items/chips/ic_or.md), 2 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead STOCK to screw 1, DEMAND to screw 2, ENABLE to screw 3; FILL to screw 4, RELEASE to screw 5, EMPTY to screw 6, FULL to screw 7, VALID to screw 8 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A crate of plates between two halls
- Keeps the last steel for the boiler, not for the boards

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
