# BP-221 Industrial mining station

An engine drills iron ore out of a deposit into a store of its own and stops when that is full.

| | |
|---|---|
| Identifier | `BP-221` |
| Kind | Whole works: Whole works |
| Required research | Stage 20, Mining and transport |
| Works with | [Industrial drill](../../items/mining/industrial_drill.md), [Small boiler](../../items/thermal/boiler.md), [Small steam engine](../../items/power/steam_engine.md), [Reinforced crate](../../items/logistics/crate_large.md) |

## What it is good for

- The first link of every chain of metal
- Any other deposit: turn the drill to it and choose what it digs

## Limits

The drill's front has to reach the deposit. A deposit is finite, in the end the drill stands. The store holds what its limit says.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Store | 40 | 10 to 600 |

## Building it

9 by 3 cells, 8 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 1 |
| [Feeder hopper](../../items/logistics/hopper.md) | 1 |
| [Small boiler](../../items/thermal/boiler.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Small steam engine](../../items/power/steam_engine.md) | 1 |
| [Shaft](../../items/power/shaft.md) | 1 |
| [Industrial drill](../../items/mining/industrial_drill.md) | 1 |
| [Reinforced crate](../../items/logistics/crate_large.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
patch iron_ore 7 1
put crate COAL 0 1
put hopper - 1 1 east
put boiler BOILER 2 1 east
put water_tank TANK 2 2
put steam_engine ENGINE 4 1 east
put shaft LINE 5 1 east
put industrial_drill DRILL 7 1 east
put crate_large STORE 8 1 limit=40

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Ore until the store is full**
  `TANK.water=150 COAL=coal*20 wait=540 STORE?iron_ore*40`
- **No steam**
  `TANK.water=150 wait=30 STORE?0 COAL=coal*20 wait=120 STORE?>iron_ore*3`
- **Saved**
  `TANK.water=150 COAL=coal*20 wait=100 save wait=480 STORE?iron_ore*40`

[All plans](README.md)
