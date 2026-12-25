# BP-012 D flip-flop

Takes D over at the moment CLOCK rises and keeps it until the next time. RESET clears it at any moment.

| | |
|---|---|
| Identifier | `BP-012` |
| Kind | Sequential logic |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| D | in | 1 |
| CLOCK | in | 2 |
| RESET | in | 3 |
| Q | out | 4 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Made of (`make`) | NAND chips | NAND chips, a flip-flop chip |

## Schematic

![Drawing of BP-012](img/bp-012.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in D@1
in CLOCK@2
in RESET@3
out Q@4
BP-002(make=2) CLOCK c
BP-002(make=2) D d
BP-003(n=2,make=2) D c s1
BP-003(n=2,make=2) d c z1
BP-004(n=2,make=2) z1 RESET r1
BP-011(wins=1,make=2) s1 r1 m w
BP-003(n=2,make=2) m CLOCK s2
BP-003(n=2,make=2) w CLOCK z2
BP-004(n=2,make=2) z2 RESET r2
BP-011(wins=1,make=2) s2 r2 Q .
```

## Dependencies

Built with: [BP-002 Inverter](bp-002-inverter.md), [BP-001 NAND](bp-001-nand.md), [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md).

## Component list

6 components, 29 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 6 |

## How it behaves

D has to stand still while CLOCK rises. What changes in that very moment is taken old or new, never half. Two latches in a row: the first is open while CLOCK is low, the second while it is high.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Only the edge counts**, 10 V, 10 looks, passed:
  `RESET=1 RESET=0 Q?0 D=1 Q?0 CLOCK=1 Q?1 D=0 Q?1 CLOCK=0 Q?1 CLOCK=1 Q?0 D=1 Q?0 CLOCK=0 Q?0 CLOCK^ Q?1 CLOCK^3 Q?1`
- **Reset wins**, 10 V, 5 looks, passed:
  `D=1 CLOCK^ Q?1 RESET=1 Q?0 CLOCK^ Q?0 RESET=0 Q?0 CLOCK^ Q?1`
- **Without current it forgets**, 10 V, 2 looks, passed:
  `D=1 CLOCK^ Q?1 off=1 RESET=1 RESET=0 Q?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 198 pieces of copper track and 6 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 6 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead D to screw 1, CLOCK to screw 2, RESET to screw 3; Q to screw 4 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- One bit of a register
- Takes a slow signal over in step with the others

## Used in

[BP-013 Register](bp-013-register.md), [BP-014 Counter](bp-014-counter.md), [BP-015 Clock divider](bp-015-clock-divider.md), [BP-036 Shift register](bp-036-shift-register.md), [BP-046 Who may go first](bp-046-who-may-go-first.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-060 Load shedding](bp-060-load-shedding.md), [BP-062 Energy counter](bp-062-energy-counter.md), [BP-070 Monitoring hub](bp-070-monitoring-hub.md)

[All blueprints](README.md)
