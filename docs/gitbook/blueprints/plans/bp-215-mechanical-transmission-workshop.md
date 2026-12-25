# BP-215 Mechanical transmission workshop

Makes the parts of the next line shaft: gears from planks, shafts from timber and metal couplings.

| | |
|---|---|
| Identifier | `BP-215` |
| Kind | Whole works: Whole works |
| Required research | Stage 7, Mechanical factory |
| Works with | [Lathe](../../items/manufacturing/lathe.md), [Mechanical assembler](../../items/manufacturing/assembler.md), [Storage crate](../../items/logistics/crate.md), [Feeder hopper](../../items/logistics/hopper.md) |

## What it is good for

- Before the second mill is built
- Spare parts for long lines

## Limits

The right end of its shaft wants about 300 W. The couplings come from a workbench, one makes two shafts.

## Building it

21 by 3 cells, 40 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 7 |
| [Feeder hopper](../../items/logistics/hopper.md) | 9 |
| [Lathe](../../items/manufacturing/lathe.md) | 4 |
| [Mechanical assembler](../../items/manufacturing/assembler.md) | 2 |
| [Shaft junction](../../items/power/junction.md) | 6 |
| [Shaft](../../items/power/shaft.md) | 12 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crate TIMBER 0 1
put hopper - 1 1 east
put lathe RODS 2 1 south recipe=turn_rod
put hopper - 3 1 east
put crate STORE 4 1
put hopper - 5 1 east
put lathe PEGS 6 1 south recipe=turn_peg
put hopper - 7 1 east
put assembler GEARER 8 1 south recipe=build_gear
put crate GEARS 8 2
put hopper - 9 1 west
put lathe BLANKS 10 1 south recipe=turn_blank
put hopper - 11 1 west
put crate PLANKS 12 1
put crate TIMBER2 14 1
put hopper - 15 1 east
put lathe RODS2 16 1 south recipe=turn_rod
put hopper - 17 1 east
put assembler SHAFTER 18 1 south recipe=build_shaft
put crate SHAFTS 18 2
put hopper - 19 1 west
put crate COUPLINGS 20 1
put junction J 2 0
fill shaft 3 0 5 0 east
put junction - 6 0
put shaft - 7 0 east
put junction - 8 0
put shaft - 9 0 east
put junction - 10 0
fill shaft 11 0 15 0 east
put junction - 16 0
put shaft - 17 0 east
put junction LAST 18 0
put shaft - 19 0 east
trial
put steam_engine ENGINE 20 0 west
put boiler BOILER 22 0 west

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Gears and shafts**
  `BOILER=coal*4 BOILER.water=20 TIMBER=timber*4 PLANKS=planks*5 TIMBER2=timber*2 COUPLINGS=coupling*4 wait=300 GEARS?>gear_wood*3 SHAFTS?>shaft*5`
- **No couplings, and then some**
  `BOILER=coal*4 BOILER.water=20 TIMBER2=timber*2 wait=120 SHAFTS?0 COUPLINGS=coupling*2 wait=60 SHAFTS?shaft*4`
- **Saved**
  `BOILER=coal*4 BOILER.water=20 TIMBER=timber*4 PLANKS=planks*5 wait=100 save wait=200 GEARS?>gear_wood*3`

[All plans](README.md)
