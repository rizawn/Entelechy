# BP-033 Priority encoder

Four may ask at once: it gives the number of the one that comes first, and VALID when anybody asks at all.

| | |
|---|---|
| Identifier | `BP-033` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| REQUEST0 | in | 1 |
| REQUEST1 | in | 2 |
| REQUEST2 | in | 3 |
| REQUEST3 | in | 4 |
| ENABLE | in | 5 |
| ADDR0 | out | 6 |
| ADDR1 | out | 7 |
| VALID | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Comes first (`first`) | REQUEST3 | REQUEST3, REQUEST0 |
| Made of (`make`) | chips of their own | NAND chips, chips of their own |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in REQUEST0@1
in REQUEST1@2
in REQUEST2@3
in REQUEST3@4
in ENABLE@5
out ADDR0@6
out ADDR1@7
out VALID@8
r#13 REQUEST0 -
r#13 REQUEST1 -
r#13 REQUEST2 -
r#13 REQUEST3 -
BP-004(n=2,make=3) REQUEST2 REQUEST3 hi
BP-002(make=3) REQUEST2 n2
BP-003(n=2,make=3) REQUEST1 n2 lo
BP-004(n=2,make=3) lo REQUEST3 odd
BP-004(n=3,make=3) hi REQUEST1 REQUEST0 any
BP-003(n=2,make=3) any ENABLE VALID
BP-003(n=2,make=3) odd VALID ADDR0
BP-003(n=2,make=3) hi VALID ADDR1
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md).

## Component list

7 components, 21 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 4 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |

## How it behaves

ADDR is 0 when nobody asks too: look at VALID. Who comes first never changes; taking turns is BP-046.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every request**, 10 V, 32 rows, passed:
  `VALID = ENABLE & (REQUEST > 0); ADDR = VALID * ((REQUEST > 7) * 3 + (REQUEST > 3) * (REQUEST < 8) * 2 + (REQUEST > 1) * (REQUEST < 4))`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 149 pieces of copper track and 6 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 4 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [AND chip](../../items/chips/ic_and.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead REQUEST0 to screw 1, REQUEST1 to screw 2, REQUEST2 to screw 3, REQUEST3 to screw 4, ENABLE to screw 5; ADDR0 to screw 6, ADDR1 to screw 7, VALID to screw 8 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Which of four machines gets the next piece
- Which alarm is shown first

## Used in

[BP-070 Monitoring hub](bp-070-monitoring-hub.md)

[All blueprints](README.md)
