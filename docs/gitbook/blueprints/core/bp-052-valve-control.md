# BP-052 Valve control

Opens a valve when it is asked to and there is room behind it, and looks whether it really opened.

| | |
|---|---|
| Identifier | `BP-052` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| REQUEST | in | 1 |
| LEVEL | in | 2 |
| POSITION | in | 3 |
| ENABLE | in | 4 |
| RESET | in | 5 |
| VALVE | out | 6 |
| OPEN | out | 7 |
| FULL | out | 8 |
| FAULT | out | 9 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Closes at, tenths of the tank (`full`) | 9 | 2 to 9 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in REQUEST@1
in LEVEL@2
in POSITION@3
in ENABLE@4
in RESET@5
out VALVE@6
out OPEN@7
out FULL@8
out FAULT@9
r#13 REQUEST -
r#13 ENABLE -
r#13 RESET -
r#11 POSITION -
r#13 + p
ce#0 p -
schmitt p fresh
BP-018(low=8,high=9,mode=1) LEVEL + FULL sees . .
not FULL room
not FAULT fine
BP-003(n=5,make=3) REQUEST ENABLE sees room fine VALVE
rp#11 + h
rp#11 h -
rp#13 + z
rp#5 z -
opamp OPEN h POSITION
opamp there z POSITION
xor VALVE OPEN differs
nand there ENABLE x
not x known
not known blind
and blind ENABLE cut
or differs cut wrong
r#14 wrong t
ce#1 t -
d t wrong
schmitt t t1
schmitt t1 long
or RESET fresh clear
BP-011(wins=0,make=2) long clear FAULT .
BP-020(kind=1) VALVE
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

41 components, 79 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 10 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 3 |
| [Precision resistor](../../items/components/precision_resistor.md) | 10 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 5 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 3 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |

## How it behaves

The solenoid valve hangs at K1 and closes by itself without current. A valve that does not do what it is told for two seconds raises FAULT and is closed until RESET. Without a level it stays closed.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Opens and closes**, 10 V, 10 looks, passed:
  `ENABLE=1 LEVEL=80% POSITION=0% wait=0.4 VALVE?0 REQUEST=1 VALVE?1 K1?1 POSITION=100% wait=0.5 OPEN?1 wait=3 FAULT?0 LEVEL=95% wait=0.1 VALVE?0 FULL?1 K1?0 POSITION=0% wait=3 FAULT?0 REQUEST=0 LEVEL=80% VALVE?0`
- **It does not open**, 10 V, 5 looks, passed:
  `ENABLE=1 LEVEL=80% POSITION=0% wait=0.4 REQUEST=1 wait=1 VALVE?1 FAULT?0 wait=3 FAULT?1 VALVE?0 REQUEST=0 wait=0.5 RESET^ FAULT?0`
- **Sensors cut off**, 10 V, 4 looks, passed:
  `ENABLE=1 LEVEL=80% POSITION=0% wait=0.4 REQUEST=1 POSITION=100% wait=0.5 LEVEL=~ wait=0.1 VALVE?0 LEVEL=80% wait=0.1 VALVE?1 POSITION=~ wait=4 FAULT?1 VALVE?0`
- **Without current**, 10 V, 2 looks, passed:
  `ENABLE=1 LEVEL=80% POSITION=0% wait=0.4 REQUEST=1 VALVE?1 off=1 K1?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 541 pieces of copper track and 35 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 10 [Carbon resistor](../../items/components/carbon_resistor.md), 3 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 10 [Precision resistor](../../items/components/precision_resistor.md), 2 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 5 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Signal diode](../../items/components/signal_diode.md), 1 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [OR chip](../../items/chips/ic_or.md), 3 [NAND chip](../../items/chips/ic_nand.md), 1 [XOR chip](../../items/chips/ic_xor.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead REQUEST to screw 1, LEVEL to screw 2, POSITION to screw 3, ENABLE to screw 4, RESET to screw 5; VALVE to screw 6, OPEN to screw 7, FULL to screw 8, FAULT to screw 9 can be read there. Its relay module switches K1: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Cooling water on demand
- Fills a mixing tank to a mark

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
