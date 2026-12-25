# BP-030 Batch control

Lets a machine make so many pieces and then stops it.

| | |
|---|---|
| Identifier | `BP-030` |
| Kind | Factory intelligence |
| Required research | Stage 42, Industrial intelligence |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| EVENT | in | 1 |
| START | in | 2 |
| STOP | in | 3 |
| RESET | in | 4 |
| MACHINE_OK | in | 5 |
| PRODUCTION_ENABLE | out | 6 |
| BATCH_COMPLETE | out | 7 |
| WARNING | out | 8 |
| COUNT0 | out | 9 |
| COUNT1 | out | 10 |
| COUNT2 | out | 11 |
| COUNT3 | out | 12 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces wanted (`target`) | 8 | 0 to 255 |
| Bits of the count (`n`) | 4 | 4, , , , 8 |
| Display on the board (`show`) | no | no, yes |

## Schematic

![Drawing of BP-030](img/bp-030.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in EVENT@1
in START@2
in STOP@3
in RESET@4
in MACHINE_OK@5
out PRODUCTION_ENABLE@6
out BATCH_COMPLETE@7
out WARNING@8
out COUNT0@9
out COUNT1@10
out COUNT2@11
out COUNT3@12
r#13 EVENT -
r#13 START -
r#13 STOP -
r#13 RESET -
r#13 MACHINE_OK +
dip#8 + + + + t3 t2 t1 t0
r#10 t0 -
r#10 t1 -
r#10 t2 -
r#10 t3 -
r#13 + p
ce#0 p -
schmitt p fresh
schmitt EVENT e1
schmitt e1 e2
BP-004(n=2,make=3) RESET fresh clear
BP-014(n=4,make=4) e2 less clear COUNT0 COUNT1 COUNT2 COUNT3 .
BP-008(n=4,make=4) COUNT0 COUNT1 COUNT2 COUNT3 t0 t1 t2 t3 . . less
BP-002(make=3) less BATCH_COMPLETE
BP-004(n=3,make=3) STOP clear BATCH_COMPLETE halt
BP-011(wins=1,make=2) START halt run .
BP-003(n=2,make=3) run MACHINE_OK PRODUCTION_ENABLE
BP-002(make=3) MACHINE_OK bad
BP-003(n=2,make=3) run bad WARNING
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-014 Counter](bp-014-counter.md), [BP-008 Comparator](bp-008-comparator.md), [BP-002 Inverter](bp-002-inverter.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-003 AND](bp-003-and.md).

## Component list

19 components, 45 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 10 |
| [Switch row](../../items/components/dip_switch.md) | 1 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Counter chip](../../items/chips/ic_counter.md) | 1 |
| [Comparator chip](../../items/chips/ic_comparator.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |

## How it behaves

Every piece that comes out is counted up to the target, also the second of a pair: DONE of a machine interface pulses once for each. What a machine has begun it finishes, so a machine that makes twelve at once may end a run or two above the target. Without current the count is gone and it stands. A target of 0 is complete at once.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Makes its number**, 10 V, 13 looks, passed:
  `MACHINE_OK=1 wait=0.5 PRODUCTION_ENABLE?0 COUNT?0 START^ PRODUCTION_ENABLE?1 EVENT^7 COUNT?7 PRODUCTION_ENABLE?1 BATCH_COMPLETE?0 EVENT^ COUNT?8 PRODUCTION_ENABLE?0 BATCH_COMPLETE?1 START^ PRODUCTION_ENABLE?0 RESET^ COUNT?0 BATCH_COMPLETE?0 START^ PRODUCTION_ENABLE?1`
- **Stops and goes on**, 10 V, 8 looks, passed:
  `MACHINE_OK=1 wait=0.5 START^ EVENT^ STOP^ PRODUCTION_ENABLE?0 COUNT?1 START^ PRODUCTION_ENABLE?1 COUNT?1 MACHINE_OK=0 PRODUCTION_ENABLE?0 WARNING?1 MACHINE_OK=1 PRODUCTION_ENABLE?1 WARNING?0`
- **More comes than was wanted**, 10 V, 3 looks, passed:
  `MACHINE_OK=1 wait=0.5 START^ EVENT^27 COUNT?8 BATCH_COMPLETE?1 PRODUCTION_ENABLE?0`
- **After a power cut**, 10 V, 2 looks, passed:
  `MACHINE_OK=1 wait=0.5 START^ EVENT^ off=1 MACHINE_OK=1 wait=0.5 COUNT?0 PRODUCTION_ENABLE?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 357 pieces of copper track and 25 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 10 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Switch row](../../items/components/dip_switch.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Counter chip](../../items/chips/ic_counter.md), 1 [Comparator chip](../../items/chips/ic_comparator.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [NAND chip](../../items/chips/ic_nand.md), 1 [AND chip](../../items/chips/ic_and.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead EVENT to screw 1, START to screw 2, STOP to screw 3, RESET to screw 4, MACHINE_OK to screw 5; PRODUCTION_ENABLE to screw 6, BATCH_COMPLETE to screw 7, WARNING to screw 8, COUNT0 to screw 9, COUNT1 to screw 10, COUNT2 to screw 11, COUNT3 to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Twenty boards and no more
- Parts for one order

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
