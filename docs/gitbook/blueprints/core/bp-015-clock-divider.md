# BP-015 Clock divider

Makes a slow clock out of a fast one: half, a quarter, an eighth ... of its pace.

| | |
|---|---|
| Identifier | `BP-015` |
| Kind | Sequential logic |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| CLOCK_IN | in | 1 |
| ENABLE | in | 2 |
| RESET | in | 3 |
| CLOCK_OUT | out | 4 |
| TICK | out | 5 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Halvings (`n`) | 3 | 1 to 8 |
| Made of (`make`) | chips of their own | NAND chips, chips of their own, counter chips |

## Schematic

![Drawing of BP-015](img/bp-015.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in CLOCK_IN@1
in ENABLE@2
in RESET@3
out CLOCK_OUT@4
out TICK@5
BP-014(n=3,make=3) CLOCK_IN ENABLE RESET . . CLOCK_OUT TICK
```

## Dependencies

Built with: [BP-014 Counter](bp-014-counter.md), [BP-006 Half adder](bp-006-half-adder.md), [BP-005 XOR](bp-005-xor.md), [BP-003 AND](bp-003-and.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md).

## Component list

4 components, 25 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [XOR chip](../../items/chips/ic_xor.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 2 |

## How it behaves

It divides by 2, 4, 8 ... 256. No clock in, no clock out: it stands still where it was.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Divides**, 10 V, 7 looks, passed:
  `RESET=1 RESET=0 ENABLE=1 CLOCK_OUT?0 CLOCK_IN^4 CLOCK_OUT?1 CLOCK_IN^3 CLOCK_OUT?1 TICK?1 CLOCK_IN^ CLOCK_OUT?0 TICK?0 CLOCK_IN^4 CLOCK_OUT?1`
- **Waits without a clock**, 10 V, 3 looks, passed:
  `RESET=1 RESET=0 ENABLE=1 CLOCK_IN^4 wait=2 CLOCK_OUT?1 ENABLE=0 CLOCK_IN^8 CLOCK_OUT?1 RESET=1 CLOCK_OUT?0`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 141 pieces of copper track and 6 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [XOR chip](../../items/chips/ic_xor.md), 1 [AND chip](../../items/chips/ic_and.md), 2 [D flip-flop chip](../../items/chips/ic_flipflop.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead CLOCK_IN to screw 1, ENABLE to screw 2, RESET to screw 3; CLOCK_OUT to screw 4, TICK to screw 5 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Reads a sensor once a second
- Steps through the parts of a process

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
