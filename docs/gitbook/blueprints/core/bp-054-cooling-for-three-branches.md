# BP-054 Cooling for three branches

Three machines share one cooling pump. When it cannot serve them all, the first ones come first.

| | |
|---|---|
| Identifier | `BP-054` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| TEMP0 | in | 1 |
| TEMP1 | in | 2 |
| TEMP2 | in | 3 |
| COOLANT | in | 4 |
| FLOW | in | 5 |
| ENABLE | in | 6 |
| VALVE0 | out | 7 |
| VALVE1 | out | 8 |
| VALVE2 | out | 9 |
| PUMP | out | 10 |
| FAN | out | 11 |
| WARNING | out | 12 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Cool enough below, tenths (`off`) | 3 | 1 to 8 |
| Too warm above, tenths (`on`) | 5 | 2 to 9 |
| Branches at once (`most`) | 2 | 1 to 3 |

Cool enough has to be below too warm.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in TEMP0@1
in TEMP1@2
in TEMP2@3
in COOLANT@4
in FLOW@5
in ENABLE@6
out VALVE0@7
out VALVE1@8
out VALVE2@9
out PUMP@10
out FAN@11
out WARNING@12
r#11 FLOW -
BP-018(low=3,high=5,mode=1) TEMP0 ENABLE h0 v0 . .
BP-018(low=3,high=5,mode=1) TEMP1 ENABLE h1 v1 . .
BP-018(low=3,high=5,mode=1) TEMP2 ENABLE h2 v2 . .
BP-018(low=1,high=2,mode=1) COOLANT ENABLE wet cv . .
or h0 h1 e01
and h0 h1 b01
and h2 e01 b2
or b01 b2 FAN
not b01 f2
and h0 wet VALVE0
BP-003(n=3,make=3) h1 wet + VALVE1
BP-003(n=3,make=3) h2 wet f2 VALVE2
BP-004(n=3,make=3) VALVE0 VALVE1 VALVE2 PUMP
BP-004(n=3,make=3) h0 h1 h2 warm
not wet dry
and warm dry short
rp#10 + y
rp#6 y1 -
rp#5 y y1
opamp still FLOW y
and PUMP still idle
r#13 idle t
ce#2 t -
d t idle
schmitt t t1
schmitt t1 long
BP-003(n=4,make=3) v0 v1 v2 cv all
not all lost
BP-004(n=3,make=3) short long lost w
and w ENABLE WARNING
BP-020(kind=1) PUMP
BP-020(kind=1) VALVE0
BP-020(kind=1) VALVE1
BP-020(kind=1) VALVE2
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

92 components, 165 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 18 |
| [Precision resistor](../../items/components/precision_resistor.md) | 27 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 8 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 13 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 5 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 4 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 5 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 2 |
| [OR chip](../../items/chips/ic_or.md) | 4 |
| [NAND chip](../../items/chips/ic_nand.md) | 4 |

## How it behaves

Pump at K1, valves at K2 to K4. Never more branches at once than you allow. FAN is high as soon as two are warm. No coolant: everything stays shut and WARNING is on; the same when the pump runs for five seconds and nothing flows, or a sensor is cut off.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **The first ones first**, 10 V, 11 looks, passed:
  `ENABLE=1 COOLANT=90% FLOW=60% TEMP0=5% TEMP1=5% TEMP2=95% wait=0.5 VALVE?4 PUMP?1 FAN?0 TEMP1=95% wait=0.2 VALVE?6 FAN?1 TEMP0=95% wait=0.2 VALVE?3 K2?1 K3?1 K4?0 TEMP1=5% wait=0.2 VALVE?5 WARNING?0`
- **Hysteresis**, 10 V, 5 looks, passed:
  `ENABLE=1 COOLANT=90% FLOW=60% TEMP0=95% TEMP1=5% TEMP2=5% wait=0.5 VALVE?1 TEMP0=40% wait=0.2 VALVE?1 TEMP0=5% wait=0.2 VALVE?0 PUMP?0 TEMP0=40% wait=0.2 VALVE?0`
- **No coolant, no flow**, 10 V, 8 looks, passed:
  `ENABLE=1 COOLANT=90% FLOW=60% TEMP0=95% TEMP1=5% TEMP2=5% wait=0.5 PUMP?1 COOLANT=2% wait=0.2 PUMP?0 VALVE?0 WARNING?1 COOLANT=90% wait=0.2 PUMP?1 WARNING?0 FLOW=0% wait=3 WARNING?0 wait=4 WARNING?1`
- **Sensor cut off**, 10 V, 2 looks, passed:
  `ENABLE=1 COOLANT=90% FLOW=60% TEMP0=95% TEMP1=95% TEMP2=5% wait=0.5 TEMP0=~ wait=0.2 VALVE?2 WARNING?1`

## Making the board

Laid out by itself it takes a board of 150 by 110 steps, with 1164 pieces of copper track and 112 vias.

One board from the industrial electronics assembler: 9 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 4 [Solder paste](../../items/materials/solder_paste.md), 18 [Carbon resistor](../../items/components/carbon_resistor.md), 27 [Precision resistor](../../items/components/precision_resistor.md), 8 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 13 [Operational amplifier](../../items/components/operational_amplifier.md), 5 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Signal diode](../../items/components/signal_diode.md), 4 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 5 [AND chip](../../items/chips/ic_and.md), 2 [Inverter chip](../../items/chips/ic_inverter.md), 4 [OR chip](../../items/chips/ic_or.md), 4 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead TEMP0 to screw 1, TEMP1 to screw 2, TEMP2 to screw 3, COOLANT to screw 4, FLOW to screw 5, ENABLE to screw 6; VALVE0 to screw 7, VALVE1 to screw 8, VALVE2 to screw 9, PUMP to screw 10, FAN to screw 11, WARNING to screw 12 can be read there. Its relay modules switch K1 to K4: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Crystal growers and silicon furnaces on one ring
- Three halls with one cooling pond

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
