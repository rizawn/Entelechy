# BP-062 Energy counter

Volts times amperes, added up over time: how much a machine really took.

| | |
|---|---|
| Identifier | `BP-062` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| VOLTAGE | in | 1 |
| CURRENT | in | 2 |
| RESET | in | 3 |
| PULSE | out | 4 |
| ALARM | out | 5 |
| ROLLED | out | 6 |
| ENERGY0 | out | 7 |
| ENERGY1 | out | 8 |
| ENERGY2 | out | 9 |
| ENERGY3 | out | 10 |
| ENERGY4 | out | 11 |
| ENERGY5 | out | 12 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Alarm at (`budget`) | 40 | 1 to 63 |
| Counts (`slow`) | all of them | all of them, every second, every fourth |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in VOLTAGE@1
in CURRENT@2
in RESET@3
out PULSE@4
out ALARM@5
out ROLLED@6
out ENERGY0@7
out ENERGY1@8
out ENERGY2@9
out ENERGY3@10
out ENERGY4@11
out ENERGY5@12
r#11 VOLTAGE -
r#11 CURRENT -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
or RESET fresh clear
schmitt o q
rp#17 q o
cf#4 o -
opamp vb vb VOLTAGE
rp#11 vb m
rp#12 + m
rp#12 m -
opamp part o m
rp#14 CURRENT i
rp#11 i -
r#9 i j
not part rest
nmos rest j -
opamp g e j
r#7 g gb
npn gb x e
rp#15 e ref
rp#12 + r1
rp#9 r1 r2
rp#13 r1 r2
rp#3 r2 r3
rp#3 r3 -
opamp ref ref r3b
rp#11 r3 r3b
cf#4 + x
schmitt x low
not low lift
pmos lift x1 +
r#1 x1 x
BP-014(n=6,make=3) low + clear ENERGY0 ENERGY1 ENERGY2 ENERGY3 ENERGY4 ENERGY5 top
and low low PULSE
dff + n5 clear ROLLED .
not ENERGY5 n5
dip#8 + + + + t3 t2 t1 t0
dip#2 + + . . . . t5 t4
r#10 t0 -
r#10 t1 -
r#10 t2 -
r#10 t3 -
r#10 t4 -
r#10 t5 -
BP-008(n=6,make=3) ENERGY0 ENERGY1 ENERGY2 ENERGY3 ENERGY4 ENERGY5 t0 t1 t2 t3 t4 t5 . . less
not less enough
or enough ROLLED ALARM
```

## Dependencies

Built with: [BP-014 Counter](bp-014-counter.md), [BP-006 Half adder](bp-006-half-adder.md), [BP-005 XOR](bp-005-xor.md), [BP-003 AND](bp-003-and.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md), [BP-008 Comparator](bp-008-comparator.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md).

## Component list

57 components, 136 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 13 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Precision resistor](../../items/components/precision_resistor.md) | 13 |
| [Film capacitor](../../items/components/film_capacitor.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 4 |
| [N-channel MOSFET](../../items/components/nmos_transistor.md) | 1 |
| [NPN transistor](../../items/components/npn_transistor.md) | 1 |
| [P-channel MOSFET](../../items/components/pmos_transistor.md) | 1 |
| [Switch row](../../items/components/dip_switch.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 3 |
| [XOR chip](../../items/chips/ic_xor.md) | 3 |
| [AND chip](../../items/chips/ic_and.md) | 6 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 4 |

## How it behaves

With both sensors at the end of their scale it counts five and a half times a second. With scales of 500 V and 10 A one count is about 920 joules; it is right within a tenth. It counts to 63 and starts at 0 again, and ROLLED stays high from then on. Without current the count is gone. It works with direct current and with a load that takes no more current than it uses.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Nothing taken, nothing counted**, 10 V, 2 looks, passed:
  `RESET^ VOLTAGE=0% CURRENT=100% wait=3 ENERGY?0 VOLTAGE=100% CURRENT=0% wait=3 ENERGY?0`
- **Known powers**, 10 V, 2 looks, passed:
  `RESET^ VOLTAGE=100% CURRENT=100% wait=0.2 ENERGY0?2.7Hz VOLTAGE=50% wait=0.1 ENERGY0?1.3Hz`
- **Comes round**, 10 V, 5 looks, passed:
  `RESET^ VOLTAGE=100% CURRENT=100% wait=9 ROLLED?0 ENERGY5?1 wait=5 ROLLED?1 ALARM?1 RESET^ ROLLED?0`

## Making the board

Laid out by itself it takes a board of 150 by 110 steps, with 1065 pieces of copper track and 173 vias.

One board from the industrial electronics assembler: 9 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 3 [Solder paste](../../items/materials/solder_paste.md), 13 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 13 [Precision resistor](../../items/components/precision_resistor.md), 2 [Film capacitor](../../items/components/film_capacitor.md), 4 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [N-channel MOSFET](../../items/components/nmos_transistor.md), 1 [NPN transistor](../../items/components/npn_transistor.md), 1 [P-channel MOSFET](../../items/components/pmos_transistor.md), 2 [Switch row](../../items/components/dip_switch.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [OR chip](../../items/chips/ic_or.md), 3 [Inverter chip](../../items/chips/ic_inverter.md), 3 [XOR chip](../../items/chips/ic_xor.md), 6 [AND chip](../../items/chips/ic_and.md), 4 [D flip-flop chip](../../items/chips/ic_flipflop.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead VOLTAGE to screw 1, CURRENT to screw 2, RESET to screw 3; PULSE to screw 4, ALARM to screw 5, ROLLED to screw 6, ENERGY0 to screw 7, ENERGY1 to screw 8, ENERGY2 to screw 9, ENERGY3 to screw 10, ENERGY4 to screw 11, ENERGY5 to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- What a hundred boards cost in energy
- Rings when a budget is spent

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
