# BP-014 Counter

Counts how often CLOCK rises while ENABLE is high. After its highest number comes 0; OVERFLOW is high at the highest.

| | |
|---|---|
| Identifier | `BP-014` |
| Kind | Sequential logic |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| CLOCK | in | 1 |
| ENABLE | in | 2 |
| RESET | in | 3 |
| COUNT0 | out | 4 |
| COUNT1 | out | 5 |
| COUNT2 | out | 6 |
| COUNT3 | out | 7 |
| OVERFLOW | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bits (`n`) | 4 | 1 to 8 |
| Made of (`make`) | chips of their own | NAND chips, chips of their own, counter chips |

## Schematic

![Drawing of BP-014](img/bp-014.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in CLOCK@1
in ENABLE@2
in RESET@3
out COUNT0@4
out COUNT1@5
out COUNT2@6
out COUNT3@7
out OVERFLOW@8
BP-006(make=3) COUNT0 ENABLE s0 c1
BP-006(make=3) COUNT1 c1 s1 c2
BP-006(make=3) COUNT2 c2 s2 c3
BP-006(make=3) COUNT3 c3 s3 OVERFLOW
BP-012(make=3) s0 CLOCK RESET COUNT0
BP-012(make=3) s1 CLOCK RESET COUNT1
BP-012(make=3) s2 CLOCK RESET COUNT2
BP-012(make=3) s3 CLOCK RESET COUNT3
```

## Dependencies

Built with: [BP-006 Half adder](bp-006-half-adder.md), [BP-005 XOR](bp-005-xor.md), [BP-003 AND](bp-003-and.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md).

## Component list

4 components, 25 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [XOR chip](../../items/chips/ic_xor.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 2 |

## How it behaves

It forgets without current. With more than eight signals out it is a module.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Counts and comes round**, 10 V, 6 looks, passed:
  `RESET=1 RESET=0 COUNT?0 ENABLE=1 CLOCK^ COUNT?1 CLOCK^14 COUNT?15 OVERFLOW?1 CLOCK^ COUNT?0 OVERFLOW?0`
- **Not enabled it waits**, 10 V, 3 looks, passed:
  `RESET=1 RESET=0 ENABLE=1 CLOCK^ ENABLE=0 CLOCK^5 COUNT?1 OVERFLOW?0 RESET=1 COUNT?0`
- **Without current it forgets**, 10 V, 1 look, passed:
  `ENABLE=1 CLOCK^ off=1 RESET=1 RESET=0 COUNT?0`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 170 pieces of copper track and 9 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [XOR chip](../../items/chips/ic_xor.md), 1 [AND chip](../../items/chips/ic_and.md), 2 [D flip-flop chip](../../items/chips/ic_flipflop.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead CLOCK to screw 1, ENABLE to screw 2, RESET to screw 3; COUNT0 to screw 4, COUNT1 to screw 5, COUNT2 to screw 6, COUNT3 to screw 7, OVERFLOW to screw 8 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Counts pieces on a belt
- Counts how often a machine ran
- Lead OVERFLOW to ENABLE of a second one for more bits

## Used in

[BP-015 Clock divider](bp-015-clock-divider.md), [BP-030 Batch control](bp-030-batch-control.md), [BP-041 Timer](bp-041-timer.md), [BP-043 Sequence control](bp-043-sequence-control.md), [BP-045 Timetable for a machine](bp-045-timetable-for-a-machine.md), [BP-046 Who may go first](bp-046-who-may-go-first.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-060 Load shedding](bp-060-load-shedding.md), [BP-062 Energy counter](bp-062-energy-counter.md), [BP-064 Material request](bp-064-material-request.md), [BP-066 Queue of orders](bp-066-queue-of-orders.md), [BP-069 Loading a wagon](bp-069-loading-a-wagon.md)

[All blueprints](README.md)
