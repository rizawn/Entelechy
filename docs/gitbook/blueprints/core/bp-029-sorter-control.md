# BP-029 Sorter control

Sends each piece where its kind belongs, when there is room.

| | |
|---|---|
| Identifier | `BP-029` |
| Kind | Factory intelligence |
| Required research | Stage 42, Industrial intelligence |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| ITEM_VALID | in | 1 |
| CLASS0 | in | 2 |
| CLASS1 | in | 3 |
| READY1 | in | 4 |
| READY2 | in | 5 |
| READY3 | in | 6 |
| ENABLE | in | 7 |
| ROUTE0 | out | 8 |
| ROUTE1 | out | 9 |
| TRANSFER | out | 10 |
| BLOCKED | out | 11 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Other things go (`rest`) | to 3 | nowhere, to 1, to 2, to 3 |

## Schematic

![Drawing of BP-029](img/bp-029.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in ITEM_VALID@1
in CLASS0@2
in CLASS1@3
in READY1@4
in READY2@5
in READY3@6
in ENABLE@7
out ROUTE0@8
out ROUTE1@9
out TRANSFER@10
out BLOCKED@11
r#13 READY1 -
r#13 READY2 -
r#13 READY3 -
r#13 ITEM_VALID -
r#13 ENABLE -
r#13 CLASS0 -
r#13 CLASS1 -
BP-003(n=2,make=3) ITEM_VALID ENABLE go
BP-010(make=3) CLASS0 CLASS1 go y0 w1 w2 y3
BP-004(n=2,make=3) y0 y3 w3
BP-003(n=2,make=3) w1 READY1 k1
BP-003(n=2,make=3) w2 READY2 k2
BP-003(n=2,make=3) w3 READY3 k3
BP-004(n=2,make=3) k1 k3 ROUTE0
BP-004(n=2,make=3) k2 k3 ROUTE1
BP-004(n=2,make=3) ROUTE0 ROUTE1 TRANSFER
BP-002(make=3) TRANSFER none
BP-003(n=2,make=3) go none BLOCKED
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md), [BP-010 Decoder, 2 to 4](bp-010-decoder-2-to-4.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md).

## Component list

13 components, 35 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 7 |
| [AND chip](../../items/chips/ic_and.md) | 4 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |

## How it behaves

It needs an item reader before and a route gate behind it. CLASS 1 to 3 are the three things chosen at the reader, 0 is anything else. ROUTE is 0 while nothing may pass.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every kind**, 10 V, 10 looks, passed:
  `ENABLE=1 READY1=1 READY2=1 READY3=1 ITEM_VALID=1 CLASS=1 ROUTE?1 TRANSFER?1 BLOCKED?0 CLASS=2 ROUTE?2 TRANSFER?1 BLOCKED?0 CLASS=3 ROUTE?3 TRANSFER?1 BLOCKED?0 CLASS=0 ROUTE?3`
- **Full, then free**, 10 V, 5 looks, passed:
  `ENABLE=1 READY1=1 READY2=0 READY3=1 ITEM_VALID=1 CLASS=2 ROUTE?0 TRANSFER?0 BLOCKED?1 READY2=1 ROUTE?2 BLOCKED?0`
- **Nothing there**, 10 V, 6 looks, passed:
  `ENABLE=1 READY1=1 READY2=1 READY3=1 ITEM_VALID=0 CLASS=1 ROUTE?0 TRANSFER?0 BLOCKED?0 ITEM_VALID=1 ENABLE=0 ROUTE?0 BLOCKED?0 ENABLE=1 ITEM_VALID=~ ROUTE?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 300 pieces of copper track and 15 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 7 [Carbon resistor](../../items/components/carbon_resistor.md), 4 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [OR chip](../../items/chips/ic_or.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead ITEM_VALID to screw 1, CLASS0 to screw 2, CLASS1 to screw 3, READY1 to screw 4, READY2 to screw 5, READY3 to screw 6, ENABLE to screw 7; ROUTE0 to screw 8, ROUTE1 to screw 9, TRANSFER to screw 10, BLOCKED to screw 11 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Ore, coal and stone from one belt
- Parts to three assemblers

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
