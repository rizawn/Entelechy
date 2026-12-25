# BP-038 Memory on a bus

Sixteen places of four bits behind four wires that are used both for writing and for reading.

| | |
|---|---|
| Identifier | `BP-038` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| ADDR0 | in | 1 |
| ADDR1 | in | 2 |
| ADDR2 | in | 3 |
| ADDR3 | in | 4 |
| ADDR4 | in | 5 |
| WRITE | in | 6 |
| CLOCK | in | 7 |
| DATA0 | both | 8 |
| DATA1 | both | 9 |
| DATA2 | both | 10 |
| DATA3 | both | 11 |
| READY | out | 12 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in ADDR0@1
in ADDR1@2
in ADDR2@3
in ADDR3@4
in ADDR4@5
in WRITE@6
in CLOCK@7
io DATA0@8
io DATA1@9
io DATA2@10
io DATA3@11
out READY@12
r#13 WRITE -
r#13 CLOCK -
r#13 DATA0 -
r#13 DATA1 -
r#13 DATA2 -
r#13 DATA3 -
not ADDR4 mine
not WRITE reads
BP-003(n=3,make=3) mine WRITE CLOCK we
and mine reads oe
nand WRITE CLOCK calm
and mine calm READY
ic_memory ADDR0 ADDR1 ADDR2 ADDR3 we DATA0 DATA1 DATA2 DATA3 oe DATA3 DATA2 DATA1 DATA0
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md).

## Component list

10 components, 27 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 6 |
| [Memory chip, 16 by 4](../../items/chips/ic_memory.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

ADDR4 high means another memory: this one neither writes nor speaks. While WRITE is high it lets go of DATA, so that whoever writes is alone on the wires. It writes while CLOCK is high; the address has to stand still then. It forgets without current.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Writes and reads**, 10 V, 4 looks, passed:
  `ADDR=3 DATA=10 WRITE=1 CLOCK^ ADDR=12 DATA=5 CLOCK^ DATA=~ WRITE=0 DATA?5 READY?1 ADDR=3 DATA?10 ADDR=12 DATA?5`
- **Only at the clock**, 10 V, 3 looks, passed:
  `ADDR=7 DATA=9 WRITE=1 CLOCK^ DATA=6 DATA=~ WRITE=0 DATA?9 WRITE=1 CLOCK=1 READY?0 CLOCK=0 READY?1`
- **Not its address**, 10 V, 4 looks, passed:
  `ADDR=2 DATA=15 WRITE=1 CLOCK^ ADDR=18 DATA=4 CLOCK^ READY?0 DATA=~ WRITE=0 DATA?0 ADDR=2 DATA?15 READY?1`
- **Two on the wires**, 10 V, 3 looks, passed:
  `ADDR=1 DATA=15 WRITE=1 CLOCK^ DATA=0 WRITE=1 I?<0.1 DATA?0 burnt?0`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 191 pieces of copper track and 9 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 6 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Memory chip, 16 by 4](../../items/chips/ic_memory.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead ADDR0 to screw 1, ADDR1 to screw 2, ADDR2 to screw 3, ADDR3 to screw 4, ADDR4 to screw 5, WRITE to screw 6, CLOCK to screw 7, DATA0 to screw 8, DATA1 to screw 9, DATA2 to screw 10, DATA3 to screw 11; READY to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Keeps how many of each kind went by
- Several memories on the same wires

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
