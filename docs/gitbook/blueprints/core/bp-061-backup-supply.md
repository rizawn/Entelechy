# BP-061 Backup supply

Goes over to a second source when the first one fails and comes back when it is steady again. Never both.

| | |
|---|---|
| Identifier | `BP-061` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| MAINS | in | 1 |
| BACKUP | in | 2 |
| ENABLE | in | 3 |
| USE_MAINS | out | 4 |
| USE_BACKUP | out | 5 |
| CALL | out | 6 |
| TRANSFER | out | 7 |
| FAULT | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Good above, tenths of the scale (`good`) | 4 | 2 to 8 |
| Bad below, tenths (`bad`) | 3 | 1 to 7 |

Bad has to be below good.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in MAINS@1
in BACKUP@2
in ENABLE@3
out USE_MAINS@4
out USE_BACKUP@5
out CALL@6
out TRANSFER@7
out FAULT@8
r#13 ENABLE -
BP-018(low=3,high=4,mode=1) MAINS ENABLE m . . .
BP-018(low=3,high=4,mode=1) BACKUP ENABLE k . . .
r#13 + p
ce#0 p -
schmitt p fresh
r#13 m t
ce#3 t -
d t m
schmitt t t1
schmitt t1 steady
not m gone
and gone k away
or USE_BACKUP away set
nor steady fresh held
and set held s
or steady fresh back
BP-011(wins=1,make=2) s back LEFT .
not LEFT home
and m home want
not want nw
and nw k alt
BP-021(pause=1,relays=1) want alt ENABLE - USE_MAINS USE_BACKUP .
and gone ENABLE x
and LEFT ENABLE y
or x y CALL
nor USE_MAINS USE_BACKUP none
and none ENABLE TRANSFER
nor m k neither
and neither ENABLE FAULT
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-021 Direction control](bp-021-direction-control.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

65 components, 117 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 17 |
| [Precision resistor](../../items/components/precision_resistor.md) | 12 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 4 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 6 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 6 |
| [Signal diode](../../items/components/signal_diode.md) | 3 |
| [Relay module](../../items/components/relay_board.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 5 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 2 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [NAND chip](../../items/chips/ic_nand.md) | 3 |
| [NOR chip](../../items/chips/ic_nor.md) | 1 |

## How it behaves

Contactor of the mains at K1, of the backup at K2, and a second of rest between them: the two sources never meet. CALL asks the backup to get ready. The mains have to be steady for ten seconds before it goes back. FAULT: neither is any good. Give both contactors a mechanical interlock as well if you have one.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Over and back**, 10 V, 16 looks, passed:
  `ENABLE=1 MAINS=95% BACKUP=95% wait=2 USE_MAINS?1 USE_BACKUP?0 K1?1 CALL?0 MAINS=0% wait=0.2 USE_MAINS?0 USE_BACKUP?0 TRANSFER?1 CALL?1 wait=2 USE_BACKUP?1 K2?1 K1?0 TRANSFER?0 MAINS=95% wait=5 USE_BACKUP?1 USE_MAINS?0 wait=9 USE_MAINS?1 USE_BACKUP?0`
- **The mains flicker**, 10 V, 3 looks, passed:
  `ENABLE=1 MAINS=95% BACKUP=95% wait=2 MAINS=0% wait=2 USE_BACKUP?1 MAINS=95% wait=6 MAINS=0% wait=1 MAINS=95% wait=6 USE_BACKUP?1 USE_MAINS?0`
- **Nothing left**, 10 V, 6 looks, passed:
  `ENABLE=1 MAINS=0% BACKUP=0% wait=2 USE_MAINS?0 USE_BACKUP?0 FAULT?1 CALL?1 BACKUP=95% wait=2 USE_BACKUP?1 FAULT?0`
- **Between good and bad**, 10 V, 3 looks, passed:
  `ENABLE=1 MAINS=95% BACKUP=95% wait=2 MAINS=35% wait=1 USE_MAINS?1 MAINS=~ wait=2 USE_MAINS?0 USE_BACKUP?1`

## Making the board

Laid out by itself it takes a board of 110 by 76 steps, with 1063 pieces of copper track and 126 vias.

One board from the industrial electronics assembler: 5 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 3 [Solder paste](../../items/materials/solder_paste.md), 17 [Carbon resistor](../../items/components/carbon_resistor.md), 12 [Precision resistor](../../items/components/precision_resistor.md), 4 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 6 [Operational amplifier](../../items/components/operational_amplifier.md), 6 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 3 [Signal diode](../../items/components/signal_diode.md), 2 [Relay module](../../items/components/relay_board.md), 2 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 5 [AND chip](../../items/chips/ic_and.md), 2 [Inverter chip](../../items/chips/ic_inverter.md), 2 [OR chip](../../items/chips/ic_or.md), 3 [NAND chip](../../items/chips/ic_nand.md), 1 [NOR chip](../../items/chips/ic_nor.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead MAINS to screw 1, BACKUP to screw 2, ENABLE to screw 3; USE_MAINS to screw 4, USE_BACKUP to screw 5, CALL to screw 6, TRANSFER to screw 7, FAULT to screw 8 can be read there. Its relay modules switch K1 to K2: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Battery and inverter behind the pumps
- An engine that starts when the river turbine stops

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
