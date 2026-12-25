# BP-069 Loading a wagon

Lets arms load once the wagon stands still, counts the pieces and gives the train leave when it has them.

| | |
|---|---|
| Identifier | `BP-069` |
| Kind | Works and railway |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| WAGON | in | 1 |
| STOCK | in | 2 |
| MOVED | in | 3 |
| ENABLE | in | 4 |
| LOAD | out | 5 |
| DONE | out | 6 |
| PARTIAL | out | 7 |
| VALID | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces for a wagon (`target`) | 40 | 1 to 255 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in WAGON@1
in STOCK@2
in MOVED@3
in ENABLE@4
out LOAD@5
out DONE@6
out PARTIAL@7
out VALID@8
r#11 WAGON -
r#13 STOCK +
r#13 MOVED -
r#13 ENABLE -
r#13 + pp
ce#0 pp -
schmitt pp fresh
rp#11 + h
rp#11 h -
rp#13 + z
rp#5 z -
opamp here h WAGON
opamp VALID z WAGON
r#14 here t
ce#1 t -
d t here
schmitt t t1
schmitt t1 stands
not stands away
or away fresh clear
schmitt MOVED m0
schmitt m0 m1
BP-014(n=8,make=4) m1 less clear n0 n1 n2 n3 n4 n5 n6 n7 .
dip#8 + + + + g3 g2 g1 g0
dip#2 + + + + g7 g6 g5 g4
r#10 g0 -
r#10 g1 -
r#10 g2 -
r#10 g3 -
r#10 g4 -
r#10 g5 -
r#10 g6 -
r#10 g7 -
BP-008(n=8,make=4) n0 n1 n2 n3 n4 n5 n6 n7 g0 g1 g2 g3 g4 g5 g6 g7 . . less
not less all
BP-003(n=4,make=3) stands less STOCK ENABLE LOAD
and stands all DONE
BP-004(n=4,make=3) n0 n1 n2 n3 l0
BP-004(n=4,make=3) n4 n5 n6 n7 l1
or l0 l1 some
BP-003(n=3,make=3) stands some less open
clock#8 c
dff open c fresh was .
and was away gone
and here DONE fresh2
or fresh2 fresh rest
dff gone c fresh gone1 .
BP-011(wins=1,make=2) gone1 rest PARTIAL .
```

## Dependencies

Built with: [BP-014 Counter](bp-014-counter.md), [BP-008 Comparator](bp-008-comparator.md), [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md).

## Component list

39 components, 88 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 14 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Precision resistor](../../items/components/precision_resistor.md) | 4 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 2 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Counter chip](../../items/chips/ic_counter.md) | 2 |
| [Switch row](../../items/components/dip_switch.md) | 2 |
| [Comparator chip](../../items/chips/ic_comparator.md) | 2 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 3 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

WAGON is a proximity sensor at the rail; the wagon has to stand there for two seconds. LOAD leads to ENABLE of a machine interface against the arm, its DONE to MOVED. STOCK says that there is something to load. Leaves the wagon early, loading stops at once, PARTIAL is raised, and whatever the arm holds stays in the arm. The count begins anew with the next wagon.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Loads its number**, 10 V, 10 looks, passed:
  `WAGON=0% STOCK=1 ENABLE=1 wait=0.5 LOAD?0 WAGON=100% wait=1 LOAD?0 wait=3 LOAD?1 MOVED^39 LOAD?1 DONE?0 MOVED^ LOAD?0 DONE?1 MOVED^ DONE?1 WAGON=0% wait=0.2 DONE?0 PARTIAL?0`
- **It leaves early**, 10 V, 7 looks, passed:
  `WAGON=100% STOCK=1 ENABLE=1 wait=4 LOAD?1 MOVED^3 WAGON=0% wait=0.1 LOAD?0 PARTIAL?1 DONE?0 WAGON=100% wait=4 LOAD?1 MOVED^40 DONE?1 PARTIAL?0`
- **Nothing to load, sensor cut off**, 10 V, 4 looks, passed:
  `WAGON=100% STOCK=0 ENABLE=1 wait=4 LOAD?0 STOCK=1 LOAD?1 WAGON=~ wait=0.1 LOAD?0 VALID?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 700 pieces of copper track and 62 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 14 [Carbon resistor](../../items/components/carbon_resistor.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 4 [Precision resistor](../../items/components/precision_resistor.md), 2 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Signal diode](../../items/components/signal_diode.md), 2 [Counter chip](../../items/chips/ic_counter.md), 2 [Switch row](../../items/components/dip_switch.md), 2 [Comparator chip](../../items/chips/ic_comparator.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 3 [OR chip](../../items/chips/ic_or.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead WAGON to screw 1, STOCK to screw 2, MOVED to screw 3, ENABLE to screw 4; LOAD to screw 5, DONE to screw 6, PARTIAL to screw 7, VALID to screw 8 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Forty plates for each wagon
- Unloads the same way: the arm looks the other way

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
