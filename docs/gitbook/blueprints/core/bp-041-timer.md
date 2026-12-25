# BP-041 Timer

Counts time from START on and says when it is up.

| | |
|---|---|
| Identifier | `BP-041` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| START | in | 1 |
| RESET | in | 2 |
| RUNNING | out | 3 |
| DONE | out | 4 |
| ELAPSED0 | out | 5 |
| ELAPSED1 | out | 6 |
| ELAPSED2 | out | 7 |
| ELAPSED3 | out | 8 |
| ELAPSED4 | out | 9 |
| ELAPSED5 | out | 10 |
| ELAPSED6 | out | 11 |
| ELAPSED7 | out | 12 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Time (`set`) | 5 | 1 to 255 |
| Counts in (`unit`) | 1 s | 0.1 s, 1 s, 5 s, 10 s, 20 s |
| START while it runs (`again`) | is ignored | is ignored, begins anew |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in START@1
in RESET@2
out RUNNING@3
out DONE@4
out ELAPSED0@5
out ELAPSED1@6
out ELAPSED2@7
out ELAPSED3@8
out ELAPSED4@9
out ELAPSED5@10
out ELAPSED6@11
out ELAPSED7@12
r#13 START -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
or RESET fresh clear
schmitt START s
schmitt s go
dff + go clear RUNNING idle
clock#4 c
and RUNNING less busy
ic_decade c idle busy . . . . full
BP-014(n=8,make=4) c full idle ELAPSED0 ELAPSED1 ELAPSED2 ELAPSED3 ELAPSED4 ELAPSED5 ELAPSED6 ELAPSED7 .
dip#5 + + + + t3 t2 t1 t0
dip#0 + + + + t7 t6 t5 t4
r#10 t0 -
r#10 t1 -
r#10 t2 -
r#10 t3 -
r#10 t4 -
r#10 t5 -
r#10 t6 -
r#10 t7 -
BP-008(n=8,make=4) ELAPSED0 ELAPSED1 ELAPSED2 ELAPSED3 ELAPSED4 ELAPSED5 ELAPSED6 ELAPSED7 t0 t1 t2 t3 t4 t5 t6 t7 . . less
not less over
and RUNNING over DONE
```

## Dependencies

Built with: [BP-014 Counter](bp-014-counter.md), [BP-008 Comparator](bp-008-comparator.md).

## Component list

25 components, 64 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 11 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Decade counter chip](../../items/chips/ic_decade.md) | 1 |
| [Counter chip](../../items/chips/ic_counter.md) | 2 |
| [Switch row](../../items/components/dip_switch.md) | 2 |
| [Comparator chip](../../items/chips/ic_comparator.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |

## How it behaves

START works when it rises. RESET ends it at any moment. ELAPSED is the time gone, in the same unit; the last tenth of a unit may be missing. After a power cut it stands at nothing and waits for START: a circuit without current remembers nothing.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Runs out**, 10 V, 8 looks, passed:
  `wait=0.3 START^ RUNNING?1 DONE?0 wait=4 DONE?0 ELAPSED?4 wait=1.2 DONE?1 ELAPSED?5 wait=2 DONE?1 ELAPSED?5`
- **Called off**, 10 V, 5 looks, passed:
  `wait=0.3 START^ wait=1.5 ELAPSED?1 RESET=1 RUNNING?0 ELAPSED?0 RESET=0 wait=2 RUNNING?0 ELAPSED?0`
- **Started twice**, 10 V, 3 looks, passed:
  `wait=0.3 START^ wait=2.2 ELAPSED?2 START^ wait=0.1 ELAPSED?2 RUNNING?1`
- **After a power cut**, 10 V, 3 looks, passed:
  `wait=0.3 START^ wait=2 off=1 wait=0.5 RUNNING?0 DONE?0 ELAPSED?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 482 pieces of copper track and 25 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 11 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Decade counter chip](../../items/chips/ic_decade.md), 2 [Counter chip](../../items/chips/ic_counter.md), 2 [Switch row](../../items/components/dip_switch.md), 2 [Comparator chip](../../items/chips/ic_comparator.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead START to screw 1, RESET to screw 2; RUNNING to screw 3, DONE to screw 4, ELAPSED0 to screw 5, ELAPSED1 to screw 6, ELAPSED2 to screw 7, ELAPSED3 to screw 8, ELAPSED4 to screw 9, ELAPSED5 to screw 10, ELAPSED6 to screw 11, ELAPSED7 to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A furnace that has to stay hot for a while
- A mixer that runs for half a minute
- Waits before the next pump starts

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
