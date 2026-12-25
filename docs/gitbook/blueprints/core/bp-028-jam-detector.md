# BP-028 Jam detector

A piece that lies still on a running belt with room ahead for too long is a jam.

| | |
|---|---|
| Identifier | `BP-028` |
| Kind | Factory intelligence |
| Required research | Stage 41, Industrial control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| ITEM_PRESENT | in | 1 |
| ITEM_MOVE | in | 2 |
| CONVEYOR_ENABLE | in | 3 |
| DESTINATION_READY | in | 4 |
| JAM_WARNING | out | 5 |
| UPSTREAM_STOP | out | 6 |
| READY | out | 7 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Waits (`wait`) | 5 s | 1 s, 5 s, 11 s, 50 s |

## Schematic

![Drawing of BP-028](img/bp-028.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in ITEM_PRESENT@1
in ITEM_MOVE@2
in CONVEYOR_ENABLE@3
in DESTINATION_READY@4
out JAM_WARNING@5
out UPSTREAM_STOP@6
out READY@7
r#13 ITEM_PRESENT -
r#13 ITEM_MOVE -
r#13 CONVEYOR_ENABLE -
r#13 DESTINATION_READY +
BP-002(make=3) ITEM_MOVE still
BP-003(n=4,make=3) ITEM_PRESENT CONVEYOR_ENABLE DESTINATION_READY still stuck
BP-002(make=3) stuck fine
r#13 + t
ce#2 t -
r#3 t e
nmos fine e -
schmitt t t1
schmitt t1 JAM_WARNING
BP-002(make=3) DESTINATION_READY full
BP-003(n=2,make=3) ITEM_PRESENT full held
BP-004(n=2,make=3) JAM_WARNING held UPSTREAM_STOP
BP-002(make=3) JAM_WARNING well
BP-003(n=2,make=3) CONVEYOR_ENABLE well READY
```

## Dependencies

Built with: [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md).

## Component list

13 components, 32 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 6 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [N-channel MOSFET](../../items/components/nmos_transistor.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |

## How it behaves

A short halt is no jam. A full destination is none either: it only holds what comes behind. The warning goes away by itself once the piece moves.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **A piece is stuck**, 10 V, 3 looks, passed:
  `CONVEYOR_ENABLE=1 DESTINATION_READY=1 wait=0.3 ITEM_PRESENT=1 wait=3 JAM_WARNING?0 wait=4 JAM_WARNING?1 ITEM_PRESENT=0 wait=0.2 JAM_WARNING?0`
- **No room, no current**, 10 V, 4 looks, passed:
  `CONVEYOR_ENABLE=1 DESTINATION_READY=0 ITEM_PRESENT=1 wait=8 JAM_WARNING?0 UPSTREAM_STOP?1 DESTINATION_READY=1 CONVEYOR_ENABLE=0 wait=8 JAM_WARNING?0 READY?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 206 pieces of copper track and 5 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 6 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [N-channel MOSFET](../../items/components/nmos_transistor.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [OR chip](../../items/chips/ic_or.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead ITEM_PRESENT to screw 1, ITEM_MOVE to screw 2, CONVEYOR_ENABLE to screw 3, DESTINATION_READY to screw 4; JAM_WARNING to screw 5, UPSTREAM_STOP to screw 6, READY to screw 7 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Stops the belt before it
- Rings a bell when a machine is stuck

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
