# BP-232 Custom PCB production module

Six machines in a row make one released board design, from the bare board to the tested one.

| | |
|---|---|
| Identifier | `BP-232` |
| Kind | Whole works: Whole works |
| Required research | Stage 33, Boards and chips |
| Works with | [Board printer](../../items/manufacturing/pcb_printer.md), [Board drill](../../items/manufacturing/pcb_drill.md), [Board finisher](../../items/thermal/pcb_finisher.md), [Component placer](../../items/manufacturing/component_placer.md), [Soldering oven](../../items/thermal/reflow_oven.md), [Board tester](../../items/manufacturing/board_tester.md) |

## What it is good for

- Any board of your own: write its circuit behind make
- Boards for controls, ten and more of one kind

## Limits

All six machines must be set to the same design. After a new revision set them again: half-made boards of the old one stay what they are. The design has to be released first.

## Building it

15 by 4 cells, 18 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

Some machines work after designs of your own library: BP-006 Half adder. The desk takes them over; prove and release them before you build.

| Piece | Number |
|---|---|
| [Component feeder](../../items/logistics/component_feeder.md) | 3 |
| [Board printer](../../items/manufacturing/pcb_printer.md) | 1 |
| [Feeder hopper](../../items/logistics/hopper.md) | 5 |
| [Board drill](../../items/manufacturing/pcb_drill.md) | 1 |
| [Board finisher](../../items/thermal/pcb_finisher.md) | 1 |
| [Component placer](../../items/manufacturing/component_placer.md) | 1 |
| [Soldering oven](../../items/thermal/reflow_oven.md) | 1 |
| [Board tester](../../items/manufacturing/board_tester.md) | 1 |
| [Storage crate](../../items/logistics/crate.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 6 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 2 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 20 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put component_feeder BLANKS 0 1
put pcb_printer PRINTER 1 1 east
put hopper - 2 1 east
put pcb_drill DRILL 3 1 east
put hopper - 4 1 east
put pcb_finisher FINISHER 5 1 east
put component_feeder COAT 5 0
put hopper - 6 1 east
put component_placer PLACER 7 1 east
put component_feeder PARTS 7 0
put hopper - 9 1 east
put reflow_oven OVEN 10 1 east
put hopper - 12 1 east
put board_tester TESTER 13 1 east
put crate BOARDS 14 1
make PRINTER BP-006
make DRILL BP-006
make FINISHER BP-006
make PLACER BP-006
make OVEN BP-006
make TESTER BP-006
put busbar BUS 7 3
put lighting_transformer T1 4 3
put lighting_transformer T2 10 3
cable reinforced_cable BUS "L1-L2" T1 "400 V"
cable reinforced_cable BUS "L2-L3" T2 "400 V"
cable insulated_cable T1 "230 V" PRINTER
cable insulated_cable T1 "230 V" DRILL
cable insulated_cable T1 "230 V" FINISHER
cable insulated_cable T2 "230 V" PLACER
cable insulated_cable T2 "230 V" OVEN
cable insulated_cable T2 "230 V" TESTER
trial
site POWER BP-224 0 5 units=2
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Every board and every part is counted**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 BLANKS=copper_clad_board*6+etch_resist*6 COAT=solder_mask*6 PARTS=solder_paste*6+ic_nand*8 wait=500 BOARDS?any*4 BLANKS?copper_clad_board*0 PARTS?ic_nand*0 PLACER?solder_paste*2`
- **No chips, no boards**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 BLANKS=copper_clad_board*2+etch_resist*2 COAT=solder_mask*2 PARTS=solder_paste*2 wait=400 BOARDS?0 PARTS=ic_nand*4 wait=150 BOARDS?any*2`

[All plans](README.md)
