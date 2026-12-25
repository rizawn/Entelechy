# BP-067 Occupied track

Watches a section of track with a sensor at each end: from the first car that comes in until the last has left at the other end.

| | |
|---|---|
| Identifier | `BP-067` |
| Kind | Works and railway |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SENSOR_A | in | 1 |
| SENSOR_B | in | 2 |
| RESET | in | 3 |
| OCCUPIED | out | 4 |
| CLEAR | out | 5 |
| VALID | out | 6 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SENSOR_A@1
in SENSOR_B@2
in RESET@3
out OCCUPIED@4
out CLEAR@5
out VALID@6
r#11 SENSOR_A -
r#11 SENSOR_B -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
rp#11 + h
rp#11 h -
rp#13 + z
rp#5 z -
opamp a h SENSOR_A
opamp b h SENSOR_B
opamp av z SENSOR_A
opamp bv z SENSOR_B
and av bv VALID
clock#7 c
dff a c fresh a1 na1
dff b c fresh b1 nb1
dff a1 c fresh a2 .
dff b1 c fresh b2 .
and a1 empty fa
and b1 empty fb
not fa nfa
and fb nfa ib
BP-011(wins=1,make=2) fa out FROM_A .
BP-011(wins=1,make=2) ib out FROM_B .
and b2 nb1 lb
and a2 na1 la
BP-003(n=3,make=3) FROM_A lb na1 ta
BP-003(n=3,make=3) FROM_B la nb1 tb
nor a1 b1 quiet
BP-003(n=3,make=3) RESET quiet VALID by
BP-004(n=3,make=3) ta tb by left
dff left c fresh out .
BP-004(n=3,make=3) a1 b1 fresh in
BP-011(wins=0,make=2) in out busy empty
not VALID blind
or busy blind OCCUPIED
not OCCUPIED CLEAR
```

## Dependencies

Built with: [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md).

## Component list

28 components, 92 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 4 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Precision resistor](../../items/components/precision_resistor.md) | 4 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 4 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 3 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 3 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 3 |
| [NOR chip](../../items/chips/ic_nor.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |

## How it behaves

Two proximity sensors, each against a rail. A train may be longer than the section. One that turns back and leaves where it came in keeps it occupied until RESET: better a false stop than a false go. It also counts as occupied when a sensor is cut off, and after a power cut until RESET is pressed.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Through and out**, 10 V, 6 looks, passed:
  `SENSOR_A=0% SENSOR_B=0% wait=0.4 OCCUPIED?1 RESET^ wait=0.1 CLEAR?1 SENSOR_A=100% wait=0.1 OCCUPIED?1 SENSOR_A=0% wait=1 OCCUPIED?1 SENSOR_B=100% wait=0.3 OCCUPIED?1 SENSOR_B=0% wait=0.1 CLEAR?1`
- **The other way, a long train**, 10 V, 3 looks, passed:
  `SENSOR_A=0% SENSOR_B=0% wait=0.4 RESET^ wait=0.1 SENSOR_B=100% wait=0.2 SENSOR_A=100% wait=0.2 SENSOR_B=0% wait=0.1 OCCUPIED?1 SENSOR_A=0% wait=0.1 CLEAR?1 SENSOR_A=100% wait=0.1 SENSOR_A=0% wait=0.1 OCCUPIED?1`
- **Turns back**, 10 V, 2 looks, passed:
  `SENSOR_A=0% SENSOR_B=0% wait=0.4 RESET^ wait=0.1 SENSOR_A=100% wait=0.2 SENSOR_A=0% wait=0.2 SENSOR_A=100% wait=0.2 SENSOR_A=0% wait=0.2 OCCUPIED?1 RESET^ wait=0.1 CLEAR?1`
- **Sensor cut off**, 10 V, 6 looks, passed:
  `SENSOR_A=0% SENSOR_B=0% wait=0.4 RESET^ wait=0.1 CLEAR?1 SENSOR_B=~ wait=0.1 OCCUPIED?1 VALID?0 RESET^ OCCUPIED?1 SENSOR_B=0% wait=0.1 VALID?1 CLEAR?1`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 636 pieces of copper track and 48 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 4 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 4 [Precision resistor](../../items/components/precision_resistor.md), 4 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 3 [AND chip](../../items/chips/ic_and.md), 3 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 3 [NAND chip](../../items/chips/ic_nand.md), 1 [NOR chip](../../items/chips/ic_nor.md), 2 [OR chip](../../items/chips/ic_or.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SENSOR_A to screw 1, SENSOR_B to screw 2, RESET to screw 3; OCCUPIED to screw 4, CLEAR to screw 5, VALID to screw 6 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Before BP-068, which works the signals
- A crossing that rings while a train is near

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
