# BP-036 Shift register

A row of memories: at every CLK each hands its bit to the next one. Or it takes a whole number over at once.

| | |
|---|---|
| Identifier | `BP-036` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SERIAL | in | 1 |
| CLK | in | 2 |
| RESET | in | 3 |
| PARALLEL0 | out | 4 |
| PARALLEL1 | out | 5 |
| PARALLEL2 | out | 6 |
| PARALLEL3 | out | 7 |
| SERIAL_OUT | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Places (`n`) | 4 | 2 to 8 |
| Takes whole numbers (`load`) | no | no, yes, by MODE |
| Made of (`make`) | flip-flop chips | NAND chips, flip-flop chips |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SERIAL@1
in CLK@2
in RESET@3
out PARALLEL0@4
out PARALLEL1@5
out PARALLEL2@6
out PARALLEL3@7
out SERIAL_OUT@8
r#13 RESET -
BP-012(make=3) SERIAL CLK RESET PARALLEL0
BP-012(make=3) PARALLEL0 CLK RESET PARALLEL1
BP-012(make=3) PARALLEL1 CLK RESET PARALLEL2
BP-012(make=3) PARALLEL2 CLK RESET PARALLEL3
and PARALLEL3 PARALLEL3 SERIAL_OUT
```

## Dependencies

Built with: [BP-012 D flip-flop](bp-012-d-flip-flop.md).

## Component list

4 components, 21 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 1 |

## How it behaves

MODE low: SERIAL comes in at PARALLEL0 and all move one place on. MODE high: DATA_IN is taken over. RESET clears it at any moment. It forgets without current.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **One bit goes through**, 10 V, 11 looks, passed:
  `MODE:=0 RESET=1 RESET=0 PARALLEL?0 SERIAL=1 CLK^ PARALLEL?1 SERIAL=0 SERIAL_OUT?0 CLK^ PARALLEL?2 SERIAL_OUT?0 CLK^ PARALLEL?4 SERIAL_OUT?0 CLK^ PARALLEL?8 SERIAL_OUT?1 CLK^ PARALLEL?0 SERIAL_OUT?0`
- **Reset**, 10 V, 4 looks, passed:
  `MODE:=0 SERIAL=1 CLK^4 PARALLEL?15 RESET=1 PARALLEL?0 CLK^ PARALLEL?0 RESET=0 CLK^ PARALLEL?1`
- **Without current it forgets**, 10 V, 2 looks, passed:
  `SERIAL=1 CLK^4 PARALLEL?15 off=1 RESET=1 RESET=0 PARALLEL?0`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 111 pieces of copper track and 2 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [Carbon resistor](../../items/components/carbon_resistor.md), 2 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [AND chip](../../items/chips/ic_and.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SERIAL to screw 1, CLK to screw 2, RESET to screw 3; PARALLEL0 to screw 4, PARALLEL1 to screw 5, PARALLEL2 to screw 6, PARALLEL3 to screw 7, SERIAL_OUT to screw 8 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Knows what lies at each of the last places of a belt
- Sends a number over a single wire

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
