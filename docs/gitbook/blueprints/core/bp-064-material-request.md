# BP-064 Material request

Orders what is missing and remembers what is on its way, so that nothing is ordered twice.

| | |
|---|---|
| Identifier | `BP-064` |
| Kind | Works and railway |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| STOCK0 | in | 1 |
| STOCK1 | in | 2 |
| STOCK2 | in | 3 |
| STOCK3 | in | 4 |
| ARRIVED | in | 5 |
| ENABLE | in | 6 |
| RESET | in | 7 |
| REQUEST | out | 8 |
| TRANSIT0 | out | 9 |
| TRANSIT1 | out | 10 |
| TRANSIT2 | out | 11 |
| TRANSIT3 | out | 12 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Lots wanted (`target`) | 8 | 1 to 15 |
| One request every (`pace`) | 0.5 s | 0.5 s, 1 s, 2 s, 4 s |

One lot is no store: ask for two at least.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in STOCK0@1
in STOCK1@2
in STOCK2@3
in STOCK3@4
in ARRIVED@5
in ENABLE@6
in RESET@7
out REQUEST@8
out TRANSIT0@9
out TRANSIT1@10
out TRANSIT2@11
out TRANSIT3@12
r#13 ARRIVED -
r#13 ENABLE -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
or RESET fresh clear
clock#2 c0
BP-014(n=4,make=4) REQUEST + clear q0 q1 q2 q3 .
schmitt ARRIVED a0
schmitt a0 a1
BP-014(n=4,make=4) a1 some clear g0 g1 g2 g3 .
BP-032(n=4,make=3) q0 q1 q2 q3 g0 g1 g2 g3 TRANSIT0 TRANSIT1 TRANSIT2 TRANSIT3 - .
BP-004(n=4,make=3) TRANSIT0 TRANSIT1 TRANSIT2 TRANSIT3 some
BP-007(n=4,make=4) STOCK0 STOCK1 STOCK2 STOCK3 TRANSIT0 TRANSIT1 TRANSIT2 TRANSIT3 s0 s1 s2 s3 - s4
dip#8 + + + + t3 t2 t1 t0
r#10 t0 -
r#10 t1 -
r#10 t2 -
r#10 t3 -
BP-008(n=4,make=4) s0 s1 s2 s3 t0 t1 t2 t3 . . less
not s4 small
BP-003(n=3,make=3) less small ENABLE want
not c0 nc
dff want nc clear yes .
and yes c0 REQUEST
```

## Dependencies

Built with: [BP-014 Counter](bp-014-counter.md), [BP-032 Subtractor](bp-032-subtractor.md), [BP-005 XOR](bp-005-xor.md), [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md), [BP-007 Full adder](bp-007-full-adder.md), [BP-008 Comparator](bp-008-comparator.md).

## Component list

26 components, 88 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 8 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Counter chip](../../items/chips/ic_counter.md) | 2 |
| [Adder chip](../../items/chips/ic_adder.md) | 1 |
| [Switch row](../../items/components/dip_switch.md) | 1 |
| [Comparator chip](../../items/chips/ic_comparator.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [XOR chip](../../items/chips/ic_xor.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 3 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 1 |

## How it behaves

STOCK is a number of lots, from BP-014 or BP-019. Each pulse at REQUEST is one lot; each pulse at ARRIVED takes one off TRANSIT. It asks until STOCK and TRANSIT together make the target, one lot at a time. A lot that is lost on the way is waited for until RESET. A lot has to be counted into STOCK when it arrives, not later.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **As many as are missing**, 10 V, 4 looks, passed:
  `ENABLE=1 STOCK=2 wait=8 TRANSIT?6 wait=2 TRANSIT?6 ARRIVED^ STOCK=3 wait=1.5 TRANSIT?5 REQUEST?0`
- **Used up**, 10 V, 4 looks, passed:
  `ENABLE=1 STOCK=8 wait=2 TRANSIT?0 STOCK=7 wait=2 TRANSIT?1 STOCK=6 wait=2 TRANSIT?2 ENABLE=0 STOCK=0 wait=2 TRANSIT?2`
- **Nothing on its way, nothing arrives**, 10 V, 1 look, passed:
  `ENABLE=0 STOCK=0 wait=0.5 ARRIVED^3 TRANSIT?0`
- **Reset, power cut**, 10 V, 3 looks, passed:
  `ENABLE=1 STOCK=7 wait=2 TRANSIT?1 RESET=1 TRANSIT?0 ENABLE=0 RESET=0 wait=1 TRANSIT?0`

## Making the board

Laid out by itself it takes a board of 110 by 76 steps, with 700 pieces of copper track and 92 vias.

One board from the industrial electronics assembler: 5 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 8 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 2 [Counter chip](../../items/chips/ic_counter.md), 1 [Adder chip](../../items/chips/ic_adder.md), 1 [Switch row](../../items/components/dip_switch.md), 1 [Comparator chip](../../items/chips/ic_comparator.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [OR chip](../../items/chips/ic_or.md), 2 [XOR chip](../../items/chips/ic_xor.md), 2 [Inverter chip](../../items/chips/ic_inverter.md), 3 [AND chip](../../items/chips/ic_and.md), 1 [D flip-flop chip](../../items/chips/ic_flipflop.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead STOCK0 to screw 1, STOCK1 to screw 2, STOCK2 to screw 3, STOCK3 to screw 4, ARRIVED to screw 5, ENABLE to screw 6, RESET to screw 7; REQUEST to screw 8, TRANSIT0 to screw 9, TRANSIT1 to screw 10, TRANSIT2 to screw 11, TRANSIT3 to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Plates from the other hall
- Wagons of coal, one for each request

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
