# BP-053 Flow monitor

Tells a pipe in which nothing is wanted from one in which nothing comes.

| | |
|---|---|
| Identifier | `BP-053` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| FLOW | in | 1 |
| EXPECTED | in | 2 |
| ENABLE | in | 3 |
| FLOWING | out | 4 |
| BLOCKED | out | 5 |
| LEAK | out | 6 |
| VALID | out | 7 |
| WARN | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Counts as flowing above, tenths of the scale (`least`) | 2 | 1 to 7 |
| Waits (`wait`) | 5 s | 0.1 s, 1 s, 5 s, 11 s |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in FLOW@1
in EXPECTED@2
in ENABLE@3
out FLOWING@4
out BLOCKED@5
out LEAK@6
out VALID@7
out WARN@8
r#13 EXPECTED -
BP-018(low=2,high=3,mode=1) FLOW ENABLE FLOWING VALID . .
not FLOWING still
not EXPECTED quiet
BP-003(n=4,make=3) EXPECTED still VALID ENABLE dry
and FLOWING quiet runs
r#13 dry t
ce#2 t -
d t dry
schmitt t t1
schmitt t1 BLOCKED
r#13 runs u
ce#2 u -
d u runs
schmitt u u1
schmitt u1 LEAK
not VALID lost
BP-004(n=3,make=3) BLOCKED LEAK lost bad
and bad ENABLE WARN
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md).

## Component list

28 components, 55 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 6 |
| [Precision resistor](../../items/components/precision_resistor.md) | 6 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 3 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 3 |
| [Signal diode](../../items/components/signal_diode.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

BLOCKED: it should flow and does not. LEAK: it flows although it should not. Both only after a while. A sensor that is cut off is neither: VALID goes low. The lamps go out by themselves.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **As it should be**, 10 V, 5 looks, passed:
  `ENABLE=1 EXPECTED=0 FLOW=0% wait=7 WARN?0 FLOWING?0 VALID?1 EXPECTED=1 wait=2 FLOW=90% wait=7 FLOWING?1 WARN?0`
- **Nothing comes**, 10 V, 6 looks, passed:
  `ENABLE=1 EXPECTED=1 FLOW=90% wait=1 FLOW=0% wait=3 BLOCKED?0 wait=4 BLOCKED?1 WARN?1 LEAK?0 FLOW=90% wait=0.3 BLOCKED?0 WARN?0`
- **It runs away**, 10 V, 4 looks, passed:
  `ENABLE=1 EXPECTED=0 FLOW=90% wait=3 LEAK?0 wait=4 LEAK?1 WARN?1 BLOCKED?0`
- **Sensor cut off**, 10 V, 5 looks, passed:
  `ENABLE=1 EXPECTED=1 FLOW=90% wait=0.5 VALID?1 FLOW=~ wait=0.1 VALID?0 WARN?1 wait=6 BLOCKED?0 LEAK?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 362 pieces of copper track and 18 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 6 [Carbon resistor](../../items/components/carbon_resistor.md), 6 [Precision resistor](../../items/components/precision_resistor.md), 2 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 3 [Operational amplifier](../../items/components/operational_amplifier.md), 3 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 2 [Signal diode](../../items/components/signal_diode.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead FLOW to screw 1, EXPECTED to screw 2, ENABLE to screw 3; FLOWING to screw 4, BLOCKED to screw 5, LEAK to screw 6, VALID to screw 7, WARN to screw 8 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A pump that runs and brings nothing
- Water that runs away while all is shut

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
