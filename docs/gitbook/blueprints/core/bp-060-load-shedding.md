# BP-060 Load shedding

When the load grows too great it switches off one group after the other, and brings them back one by one.

| | |
|---|---|
| Identifier | `BP-060` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| LOAD | in | 1 |
| SUPPLY_OK | in | 2 |
| ENABLE | in | 3 |
| GROUP0 | out | 4 |
| GROUP1 | out | 5 |
| GROUP2 | out | 6 |
| GROUP3 | out | 7 |
| SHEDDING | out | 8 |
| FAULT | out | 9 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Switches off above, tenths of the scale (`high`) | 8 | 2 to 9 |
| Brings back below, tenths (`low`) | 5 | 1 to 8 |
| One comes back every (`pace`) | 2 s | 2 s, 4 s, 8 s |

Bringing back has to begin below switching off.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in LOAD@1
in SUPPLY_OK@2
in ENABLE@3
out GROUP0@4
out GROUP1@5
out GROUP2@6
out GROUP3@7
out SHEDDING@8
out FAULT@9
r#11 LOAD -
r#13 SUPPLY_OK +
r#13 ENABLE -
r#13 + p
ce#0 p -
schmitt p fresh
rp#2 + a
rp#2 a hi
rp#2 lo b
rp#2 b -
pot#8 lo ph hi
pot#5 lo pl hi
rp#13 + z
rp#5 z -
opamp over ph LOAD
opamp under LOAD pl
opamp valid z LOAD
nand ENABLE SUPPLY_OK dead
or dead fresh clear
clock#2 c
not over quiet
or clear over anew
BP-014(n=2,make=3) c quiet anew . . turn
BP-003(n=3,make=3) turn under valid up
and over valid down
BP-009(n=4,make=3) GROUP0 GROUP1 GROUP2 GROUP3 + GROUP0 GROUP1 GROUP2 m0 m1 m2 m3 up
BP-009(n=4,make=3) m0 m1 m2 m3 GROUP1 GROUP2 GROUP3 - d0 d1 d2 d3 down
dff d0 c clear GROUP0 .
dff d1 c clear GROUP1 .
dff d2 c clear GROUP2 .
dff d3 c clear GROUP3 .
nand GROUP3 + part
and part ENABLE SHEDDING
not valid lost
and lost ENABLE FAULT
BP-020(kind=1) GROUP0
BP-020(kind=1) GROUP1
BP-020(kind=1) GROUP2
BP-020(kind=1) GROUP3
```

## Dependencies

Built with: [BP-014 Counter](bp-014-counter.md), [BP-006 Half adder](bp-006-half-adder.md), [BP-005 XOR](bp-005-xor.md), [BP-003 AND](bp-003-and.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md), [BP-009 Selector, 2 to 1](bp-009-selector-2-to-1.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

37 components, 85 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 8 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Precision resistor](../../items/components/precision_resistor.md) | 6 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 3 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Selector chip](../../items/chips/ic_mux.md) | 2 |
| [Relay module](../../items/components/relay_board.md) | 4 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 3 |

## How it behaves

Contactors of the groups at K1 to K4: group 3 goes first, group 0 last. Twice a second one goes while the load is above its limit; while it is below the lower limit one comes back every so often. After switching on, and while SUPPLY_OK is low, all are off. Without a reading nothing changes and FAULT is on. Fuses and breakers stay what they are.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **One by one**, 10 V, 8 looks, passed:
  `ENABLE=1 SUPPLY_OK=1 LOAD=5% wait=0.4 GROUP?0 SHEDDING?1 wait=2 GROUP?1 K1?1 K2?0 wait=2 GROUP?3 wait=4 GROUP?15 SHEDDING?0`
- **Too much**, 10 V, 8 looks, passed:
  `ENABLE=1 SUPPLY_OK=1 LOAD=5% wait=9 GROUP?15 LOAD=85% wait=0.6 GROUP3?0 GROUP0?1 SHEDDING?1 LOAD=65% wait=4 GROUP3?0 GROUP0?1 LOAD=45% wait=6 GROUP?15 LOAD=85% wait=2.6 GROUP?0`
- **Supply and sensor**, 10 V, 6 looks, passed:
  `ENABLE=1 SUPPLY_OK=1 LOAD=5% wait=9 GROUP?15 LOAD=~ wait=2 GROUP?15 FAULT?1 LOAD=5% SUPPLY_OK=0 wait=0.1 GROUP?0 SUPPLY_OK=1 wait=0.1 GROUP?0 wait=2.5 GROUP?1`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 677 pieces of copper track and 52 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 8 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 6 [Precision resistor](../../items/components/precision_resistor.md), 2 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 3 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 2 [Selector chip](../../items/chips/ic_mux.md), 4 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [NAND chip](../../items/chips/ic_nand.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [XOR chip](../../items/chips/ic_xor.md), 2 [AND chip](../../items/chips/ic_and.md), 3 [D flip-flop chip](../../items/chips/ic_flipflop.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead LOAD to screw 1, SUPPLY_OK to screw 2, ENABLE to screw 3; GROUP0 to screw 4, GROUP1 to screw 5, GROUP2 to screw 6, GROUP3 to screw 7, SHEDDING to screw 8, FAULT to screw 9 can be read there. Its relay modules switch K1 to K4: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Keeps the pumps running when a boiler fails
- Starts a works in steps after a power cut

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
