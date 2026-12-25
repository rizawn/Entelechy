# BP-043 Sequence control

One step after the other. The next begins when the one before has said that it is done.

| | |
|---|---|
| Identifier | `BP-043` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| START | in | 1 |
| STEP_DONE | in | 2 |
| STOP | in | 3 |
| STEP0 | out | 4 |
| STEP1 | out | 5 |
| STEP2 | out | 6 |
| ENABLE | out | 7 |
| COMPLETE | out | 8 |
| FAULT | out | 9 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Steps (`n`) | 4 | 2 to 8 |
| After the last (`round`) | stops | stops, begins again |
| Longest step (`limit`) | 5 s | no limit, 1 s, 5 s, 11 s, 52 s |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in START@1
in STEP_DONE@2
in STOP@3
out STEP0@4
out STEP1@5
out STEP2@6
out ENABLE@7
out COMPLETE@8
out FAULT@9
r#13 START -
r#13 STEP_DONE -
r#13 STOP -
r#13 + p
ce#0 p -
schmitt p fresh
or STOP fresh clear
schmitt START s
schmitt s s1
schmitt STEP_DONE d0
schmitt d0 done
not FAULT fine
BP-004(n=3,make=3) clear last FAULT halt
dff fine s1 halt ENABLE idle
or idle - zero
BP-014(n=4,make=4) done ENABLE zero STEP0 STEP1 STEP2 c3 .
BP-008(n=4,make=4) STEP0 STEP1 STEP2 c3 - - + - . last .
or clear s1 forget
BP-011(wins=1,make=2) last forget COMPLETE .
r#13 ENABLE t
ce#2 t -
r#2 t u
or idle done rest
power_mosfet rest u -
schmitt t t1
schmitt t1 late
BP-011(wins=1,make=2) late clear FAULT .
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-014 Counter](bp-014-counter.md), [BP-008 Comparator](bp-008-comparator.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md).

## Component list

19 components, 57 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 6 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Counter chip](../../items/chips/ic_counter.md) | 1 |
| [Comparator chip](../../items/chips/ic_comparator.md) | 1 |
| [Power MOSFET](../../items/components/power_mosfet.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 2 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 2 |

## How it behaves

STEP counts from 0 and only means something while ENABLE is high: lead both to BP-010 for one signal a step. STEP_DONE has to go low before it counts again. A step that takes too long stops everything with FAULT, until STOP is pressed. It stops without remembering where it was.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **From the first to the last**, 10 V, 18 looks, passed:
  `wait=0.3 ENABLE?0 START^ ENABLE?1 STEP?0 STEP_DONE^ STEP?1 ENABLE?1 COMPLETE?0 STEP_DONE^ STEP?2 ENABLE?1 COMPLETE?0 STEP_DONE^ STEP?3 ENABLE?1 COMPLETE?0 STEP_DONE^ ENABLE?0 COMPLETE?1 STEP_DONE^ ENABLE?0 START^ ENABLE?1 STEP?0 COMPLETE?0`
- **Stops**, 10 V, 7 looks, passed:
  `wait=0.3 START^ STEP_DONE^ STEP?1 STOP=1 ENABLE?0 STEP?0 START^ ENABLE?0 STOP=0 ENABLE?0 START^ ENABLE?1 FAULT?0`
- **A step that never ends**, 10 V, 7 looks, passed:
  `wait=0.3 START^ wait=4 STEP_DONE^ STEP?1 wait=4 FAULT?0 wait=2.5 FAULT?1 ENABLE?0 START^ ENABLE?0 STOP^ FAULT?0 START^ ENABLE?1`
- **After a power cut**, 10 V, 3 looks, passed:
  `wait=0.3 START^ STEP_DONE^ off=1 wait=0.3 ENABLE?0 STEP?0 FAULT?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 400 pieces of copper track and 19 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 6 [Carbon resistor](../../items/components/carbon_resistor.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Counter chip](../../items/chips/ic_counter.md), 1 [Comparator chip](../../items/chips/ic_comparator.md), 1 [Power MOSFET](../../items/components/power_mosfet.md), 2 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [OR chip](../../items/chips/ic_or.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [D flip-flop chip](../../items/chips/ic_flipflop.md), 2 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead START to screw 1, STEP_DONE to screw 2, STOP to screw 3; STEP0 to screw 4, STEP1 to screw 5, STEP2 to screw 6, ENABLE to screw 7, COMPLETE to screw 8, FAULT to screw 9 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Fill, heat, stir, empty
- Starts a works machine by machine

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
