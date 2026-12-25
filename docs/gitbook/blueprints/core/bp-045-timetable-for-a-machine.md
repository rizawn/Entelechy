# BP-045 Timetable for a machine

Runs a machine every so often for a set time, and once more when somebody asks.

| | |
|---|---|
| Identifier | `BP-045` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| ENABLE | in | 1 |
| READY | in | 2 |
| REQUEST | in | 3 |
| RESET | in | 4 |
| RUN | out | 5 |
| DUE | out | 6 |
| MISSED | out | 7 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Every so many (`every`) | 10 | 2 to 255 |
| Counts in (`unit`) | 1 s | 1 s, 5 s, 10 s |
| Runs for (`length`) | 1 s | 0.1 s, 1 s, 5 s, 10 s, 47 s, 100 s |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in ENABLE@1
in READY@2
in REQUEST@3
in RESET@4
out RUN@5
out DUE@6
out MISSED@7
r#13 ENABLE -
r#13 READY +
r#13 REQUEST -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
or RESET fresh clear
clock#4 c
ic_decade c clear ENABLE . . . . full
or clear turn zero
BP-014(n=8,make=4) c full zero n0 n1 n2 n3 n4 n5 n6 n7 .
dip#10 + + + + t3 t2 t1 t0
dip#0 + + + + t7 t6 t5 t4
r#10 t0 -
r#10 t1 -
r#10 t2 -
r#10 t3 -
r#10 t4 -
r#10 t5 -
r#10 t6 -
r#10 t7 -
BP-008(n=8,make=4) n0 n1 n2 n3 n4 n5 n6 n7 t0 t1 t2 t3 t4 t5 t6 t7 . . less
not less now
dff now c clear turn .
and REQUEST ENABLE ask
or turn ask want
or RUN clear served
BP-011(wins=1,make=2) want served DUE .
dff DUE c clear old .
and turn old again
or again MISSED m
dff m c clear MISSED .
BP-003(n=3,make=3) DUE READY ENABLE go
BP-042(width=1,again=0) go . RUN .
```

## Dependencies

Built with: [BP-014 Counter](bp-014-counter.md), [BP-008 Comparator](bp-008-comparator.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md), [BP-042 Pulse of a set length](bp-042-pulse-of-a-set-length.md).

## Component list

42 components, 89 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 17 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 3 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Decade counter chip](../../items/chips/ic_decade.md) | 1 |
| [Counter chip](../../items/chips/ic_counter.md) | 2 |
| [Switch row](../../items/components/dip_switch.md) | 2 |
| [Comparator chip](../../items/chips/ic_comparator.md) | 2 |
| [Precision resistor](../../items/components/precision_resistor.md) | 3 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 1 |
| [Ceramic capacitor](../../items/components/ceramic_capacitor.md) | 1 |
| [Power MOSFET](../../items/components/power_mosfet.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

The time that counts is that of the works while it is awake and the board has current. While ENABLE is low the clock stands. What is due waits for READY and is done then; when it is due again before that, MISSED is lit until RESET, and it is done once, not twice.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **When it is due**, 10 V, 7 looks, passed:
  `ENABLE=1 READY=1 wait=9.5 RUN?0 wait=1.2 RUN?1 DUE?0 wait=1.5 RUN?0 MISSED?0 wait=7 RUN?0 wait=1.4 RUN?1`
- **Not ready**, 10 V, 10 looks, passed:
  `ENABLE=1 READY=0 wait=11 RUN?0 DUE?1 MISSED?0 wait=10 MISSED?1 RUN?0 READY=1 RUN?1 DUE?0 wait=2 RUN?0 MISSED?1 RESET^ MISSED?0`
- **Asked for**, 10 V, 3 looks, passed:
  `ENABLE=1 READY=1 wait=0.3 REQUEST^ RUN?1 wait=1.5 RUN?0 ENABLE=0 REQUEST^ wait=0.1 RUN?0`
- **Its clock stands**, 10 V, 2 looks, passed:
  `ENABLE=1 READY=0 wait=5 ENABLE=0 wait=10 DUE?0 ENABLE=1 wait=6 DUE?1`
- **After a power cut**, 10 V, 3 looks, passed:
  `ENABLE=1 READY=0 wait=0.3 REQUEST^ DUE?1 off=1 ENABLE=1 wait=0.3 DUE?0 RUN?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 706 pieces of copper track and 99 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 17 [Carbon resistor](../../items/components/carbon_resistor.md), 3 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Decade counter chip](../../items/chips/ic_decade.md), 2 [Counter chip](../../items/chips/ic_counter.md), 2 [Switch row](../../items/components/dip_switch.md), 2 [Comparator chip](../../items/chips/ic_comparator.md), 3 [Precision resistor](../../items/components/precision_resistor.md), 1 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Ceramic capacitor](../../items/components/ceramic_capacitor.md), 1 [Power MOSFET](../../items/components/power_mosfet.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [OR chip](../../items/chips/ic_or.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead ENABLE to screw 1, READY to screw 2, REQUEST to screw 3, RESET to screw 4; RUN to screw 5, DUE to screw 6, MISSED to screw 7 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Blows down a boiler every five minutes
- Empties a buffer now and then
- Turns a pump that stands still too long

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
