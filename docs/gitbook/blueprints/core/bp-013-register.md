# BP-013 Register

Keeps a number. Takes DATA_IN over when CLOCK rises while ENABLE is high.

| | |
|---|---|
| Identifier | `BP-013` |
| Kind | Sequential logic |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| DATA_IN0 | in | 1 |
| DATA_IN1 | in | 2 |
| DATA_IN2 | in | 3 |
| DATA_IN3 | in | 4 |
| CLOCK | in | 5 |
| ENABLE | in | 6 |
| RESET | in | 7 |
| DATA_OUT0 | out | 8 |
| DATA_OUT1 | out | 9 |
| DATA_OUT2 | out | 10 |
| DATA_OUT3 | out | 11 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bits (`n`) | 4 | 1 to 8 |
| Made of (`make`) | flip-flop chips | NAND chips, flip-flop chips, a register chip |

## Schematic

![Drawing of BP-013](img/bp-013.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in DATA_IN0@1
in DATA_IN1@2
in DATA_IN2@3
in DATA_IN3@4
in CLOCK@5
in ENABLE@6
in RESET@7
out DATA_OUT0@8
out DATA_OUT1@9
out DATA_OUT2@10
out DATA_OUT3@11
BP-009(n=4,make=3) DATA_OUT0 DATA_OUT1 DATA_OUT2 DATA_OUT3 DATA_IN0 DATA_IN1 DATA_IN2 DATA_IN3 y0 y1 y2 y3 ENABLE
BP-012(make=3) y0 CLOCK RESET DATA_OUT0
BP-012(make=3) y1 CLOCK RESET DATA_OUT1
BP-012(make=3) y2 CLOCK RESET DATA_OUT2
BP-012(make=3) y3 CLOCK RESET DATA_OUT3
```

## Dependencies

Built with: [BP-009 Selector, 2 to 1](bp-009-selector-2-to-1.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md).

## Component list

3 components, 25 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Selector chip](../../items/chips/ic_mux.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 2 |

## How it behaves

With eight bits it is a module. It forgets without current.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Takes and holds**, 10 V, 6 looks, passed:
  `RESET=1 RESET=0 DATA_OUT?0 ENABLE=1 DATA_IN=15 DATA_OUT?0 CLOCK^ DATA_OUT?15 DATA_IN=0 DATA_OUT?15 CLOCK^ DATA_OUT?0 DATA_IN=1 CLOCK^ DATA_OUT?1`
- **Not enabled it keeps**, 10 V, 2 looks, passed:
  `ENABLE=1 DATA_IN=1 CLOCK^ ENABLE=0 DATA_IN=0 CLOCK^3 DATA_OUT?1 RESET=1 DATA_OUT?0`
- **Every number**, 10 V, 14 looks, passed:
  `ENABLE=1 DATA_IN=2 CLOCK^ DATA_OUT?2 DATA_IN=3 CLOCK^ DATA_OUT?3 DATA_IN=4 CLOCK^ DATA_OUT?4 DATA_IN=5 CLOCK^ DATA_OUT?5 DATA_IN=6 CLOCK^ DATA_OUT?6 DATA_IN=7 CLOCK^ DATA_OUT?7 DATA_IN=8 CLOCK^ DATA_OUT?8 DATA_IN=9 CLOCK^ DATA_OUT?9 DATA_IN=10 CLOCK^ DATA_OUT?10 DATA_IN=11 CLOCK^ DATA_OUT?11 DATA_IN=12 CLOCK^ DATA_OUT?12 DATA_IN=13 CLOCK^ DATA_OUT?13 DATA_IN=14 CLOCK^ DATA_OUT?14 DATA_IN=15 CLOCK^ DATA_OUT?15`
- **Without current it forgets**, 10 V, 2 looks, passed:
  `ENABLE=1 DATA_IN=1 CLOCK^ DATA_OUT?1 off=1 RESET=1 RESET=0 DATA_OUT?0`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 136 pieces of copper track and 6 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [Selector chip](../../items/chips/ic_mux.md), 2 [D flip-flop chip](../../items/chips/ic_flipflop.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead DATA_IN0 to screw 1, DATA_IN1 to screw 2, DATA_IN2 to screw 3, DATA_IN3 to screw 4, CLOCK to screw 5, ENABLE to screw 6, RESET to screw 7; DATA_OUT0 to screw 8, DATA_OUT1 to screw 9, DATA_OUT2 to screw 10, DATA_OUT3 to screw 11 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Holds the reading of a sensor
- Keeps how many pieces are wanted
- A place in a computer

## Used in

[BP-019 Sensor to number](bp-019-sensor-to-number.md), [BP-070 Monitoring hub](bp-070-monitoring-hub.md)

[All blueprints](README.md)
