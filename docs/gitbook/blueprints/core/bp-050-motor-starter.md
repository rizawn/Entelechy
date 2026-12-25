# BP-050 Motor starter

START and STOP for a motor behind a contactor. It holds itself, and it does not start again by itself.

| | |
|---|---|
| Identifier | `BP-050` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| START | in | 1 |
| STOP | in | 2 |
| READY | in | 3 |
| OVERLOAD | in | 4 |
| RUNNING | in | 5 |
| RESET | in | 6 |
| CONTACTOR | out | 7 |
| FAULT | out | 8 |
| STOPPED | out | 9 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Waits for the motor (`answer`) | 5 s | not at all, 1 s, 5 s |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in START@1
in STOP@2
in READY@3
in OVERLOAD@4
in RUNNING@5
in RESET@6
out CONTACTOR@7
out FAULT@8
out STOPPED@9
r#13 START -
r#13 STOP -
r#13 READY +
r#13 OVERLOAD -
r#13 RUNNING -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
not READY nr
BP-004(n=4,make=3) STOP fresh FAULT nr halt
schmitt START s
schmitt s go
dff + go halt CONTACTOR STOPPED
not RUNNING quiet
and CONTACTOR quiet mute
r#13 mute t
ce#2 t -
d t mute
schmitt t t1
schmitt t1 late
or OVERLOAD late bad
not OVERLOAD cool
and RESET cool ok
or ok fresh rest
BP-011(wins=0,make=2) bad rest FAULT .
BP-020(kind=1) CONTACTOR
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-002 Inverter](bp-002-inverter.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

20 components, 44 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 9 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

K1 works the coil of a contactor. STOP beats START. OVERLOAD or a motor that does not run in time after it was told to stop it with FAULT: press RESET, then START anew. Overload relays, fuses and breakers stay where they are; this board only tells them apart from a stop.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Starts, holds, stops**, 10 V, 11 looks, passed:
  `READY=1 wait=0.3 CONTACTOR?0 START^ CONTACTOR?1 K1?1 RUNNING=1 wait=2 CONTACTOR?1 STOP^ CONTACTOR?0 K1?0 STOPPED?1 FAULT?0 START=1 STOP=1 CONTACTOR?0 STOP=0 CONTACTOR?0 START=0 START=1 CONTACTOR?1`
- **Overload**, 10 V, 8 looks, passed:
  `READY=1 wait=0.3 START^ RUNNING=1 OVERLOAD=1 wait=0.1 CONTACTOR?0 FAULT?1 RESET^ FAULT?1 START^ CONTACTOR?0 OVERLOAD=0 RUNNING=0 START^ CONTACTOR?0 RESET^ FAULT?0 CONTACTOR?0 START^ CONTACTOR?1`
- **The motor does not answer**, 10 V, 4 looks, passed:
  `READY=1 wait=0.3 START^ wait=3 CONTACTOR?1 FAULT?0 wait=4 CONTACTOR?0 FAULT?1`
- **Not ready**, 10 V, 4 looks, passed:
  `READY=0 wait=0.3 START^ CONTACTOR?0 READY=1 CONTACTOR?0 START^ CONTACTOR?1 READY=0 CONTACTOR?0`
- **After a power cut**, 10 V, 3 looks, passed:
  `READY=1 wait=0.3 START^ RUNNING=1 CONTACTOR?1 off=1 READY=1 wait=0.5 CONTACTOR?0 K1?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 272 pieces of copper track and 19 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 9 [Carbon resistor](../../items/components/carbon_resistor.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Signal diode](../../items/components/signal_diode.md), 1 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [OR chip](../../items/chips/ic_or.md), 1 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead START to screw 1, STOP to screw 2, READY to screw 3, OVERLOAD to screw 4, RUNNING to screw 5, RESET to screw 6; CONTACTOR to screw 7, FAULT to screw 8, STOPPED to screw 9 can be read there. Its relay module switches K1: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Any motor that is started by hand
- A pump that must not run on after a power cut

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
