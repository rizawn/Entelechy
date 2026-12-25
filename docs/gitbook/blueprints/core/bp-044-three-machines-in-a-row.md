# BP-044 Three machines in a row

Lets three machines work one after the other on the same order, each only when it has its material.

| | |
|---|---|
| Identifier | `BP-044` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| READY0 | in | 1 |
| READY1 | in | 2 |
| READY2 | in | 3 |
| COMPLETE0 | in | 4 |
| COMPLETE1 | in | 5 |
| COMPLETE2 | in | 6 |
| START | in | 7 |
| STOP | in | 8 |
| FAULT | in | 9 |
| MACHINE0 | out | 10 |
| MACHINE1 | out | 11 |
| MACHINE2 | out | 12 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| After the third (`round`) | begins again | stops, begins again |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in READY0@1
in READY1@2
in READY2@3
in COMPLETE0@4
in COMPLETE1@5
in COMPLETE2@6
in START@7
in STOP@8
in FAULT@9
out MACHINE0@10
out MACHINE1@11
out MACHINE2@12
r#13 READY0 -
r#13 READY1 -
r#13 READY2 -
r#13 COMPLETE0 -
r#13 COMPLETE1 -
r#13 COMPLETE2 -
r#13 START -
r#13 STOP -
r#13 FAULT -
r#13 + p
ce#0 p -
schmitt p fresh
or STOP fresh clear
clock#8 c
dff COMPLETE0 c clear x0 .
dff COMPLETE1 c clear x1 .
dff COMPLETE2 c clear x2 .
dff x0 c clear y0 z0
dff x1 c clear y1 z1
dff x2 c clear y2 z2
BP-003(n=3,make=3) x0 z0 on0 e0
BP-003(n=3,make=3) x1 z1 on1 e1
BP-003(n=3,make=3) x2 z2 on2 e2
not e0 k0
not e1 k1
not e2 k2
and on0 k0 stay0
and on1 k1 stay1
and on2 k2 stay2
dff START c clear a0 .
dff a0 c clear a1 na
BP-004(n=3,make=3) on0 on1 on2 some
not some none
BP-003(n=3,make=3) a0 na none begin
BP-004(n=3,make=3) stay0 begin e2 d0
or stay1 e0 d1
or stay2 e1 d2
dff d0 c clear on0 .
dff d1 c clear on1 .
dff d2 c clear on2 .
not FAULT fine
BP-003(n=3,make=3) on0 READY0 fine MACHINE0
BP-003(n=3,make=3) on1 READY1 fine MACHINE1
BP-003(n=3,make=3) on2 READY2 fine MACHINE2
BP-004(n=3,make=3) MACHINE0 MACHINE1 MACHINE2 any
not any still
and some still waits
r#7 waits l
led#1 l -
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md).

## Component list

30 components, 95 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 11 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Light-emitting diode](../../items/components/led.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 3 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 6 |
| [AND chip](../../items/chips/ic_and.md) | 5 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |

## How it behaves

Lead INPUT of each machine interface to READY and its DONE to COMPLETE. A machine without material is waited for: the yellow lamp on the board is lit. FAULT holds the machine whose turn it is; it goes on when FAULT is gone. STOP ends the order.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **In their order**, 10 V, 6 looks, passed:
  `wait=0.3 READY=7 MACHINE?0 START^ MACHINE?1 COMPLETE1^ MACHINE?1 COMPLETE0^ MACHINE?2 COMPLETE1^ MACHINE?4 COMPLETE2^ MACHINE?1`
- **No material**, 10 V, 4 looks, passed:
  `wait=0.3 READY=5 START^ COMPLETE0^ MACHINE?0 wait=1 MACHINE?0 READY=7 MACHINE?2 READY=0 MACHINE?0`
- **Fault and stop**, 10 V, 5 looks, passed:
  `wait=0.3 READY=7 START^ COMPLETE0^ FAULT=1 MACHINE?0 FAULT=0 MACHINE?2 STOP=1 MACHINE?0 STOP=0 MACHINE?0 START^ MACHINE?1`
- **A long DONE counts once**, 10 V, 2 looks, passed:
  `wait=0.3 READY=7 START^ COMPLETE=7 wait=0.5 MACHINE?2 COMPLETE=0 MACHINE?2`
- **After a power cut**, 10 V, 1 look, passed:
  `wait=0.3 READY=7 START^ off=1 READY=7 wait=0.3 MACHINE?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 763 pieces of copper track and 132 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 11 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Light-emitting diode](../../items/components/led.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 3 [OR chip](../../items/chips/ic_or.md), 6 [D flip-flop chip](../../items/chips/ic_flipflop.md), 5 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead READY0 to screw 1, READY1 to screw 2, READY2 to screw 3, COMPLETE0 to screw 4, COMPLETE1 to screw 5, COMPLETE2 to screw 6, START to screw 7, STOP to screw 8, FAULT to screw 9; MACHINE0 to screw 10, MACHINE1 to screw 11, MACHINE2 to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Crush, sieve, melt
- Press, cure, cut

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
