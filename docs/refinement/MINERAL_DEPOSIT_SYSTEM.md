# Ore in the ground

Code: `scripts/world/fields.gd`, painted by `terrain.gdshader`. Tests: `test_fields.gd`.

- **A field is an area of the ground**, not a heap of things. It follows from the seed of the world: place, outline, mineral, quality, size. Nothing of it is saved but what has been taken out of each layer, one number a layer. A field of millions costs as much memory as one of thousands.
- **Ten minerals** have fields: coal, iron, copper, tin, clay, sand, limestone, gravel, silica, fireclay. Each colours the ground it lies in.
- **Four sizes**, richer ones farther from the start:

| Size | Radius | Near the surface | Deep layer |
|---|---|---|---|
| Open seam | 5.5 to 7 m | 10 000 to 30 000 | none |
| Small field | 7.5 to 10 m | 60 000 to 180 000 | none |
| Field | 10 to 14 m | 240 000 to 600 000 | half of them, 1.2 to 3 million |
| Rich field | 14 to 17 m | 0.6 to 1.5 million | always, 2 to 6 million |

- **Three layers.** Drills of tier 1 to 3 reach the surface, 4 to 12 the intermediate one too, 13 to 15 the deep one. A drill empties the upper layer first.
- **Three qualities**, 0.5, 1.0 and 1.5: that is how much faster or slower the same drill brings pieces up. One piece stays one piece: quality makes no ore out of nothing.
- **One store for all.** Drills on the same field share it. A run takes its pieces out of the store and puts them into the drill in the same step; the last pieces of a store that are less than a run are given too, then the drill says the ground is used up.
- **Nobody searches the world.** A drill finds its field once, when it is placed, and keeps its number.
- **To see it:** mining view on key N, the map, the overlay of drills and fields, the preview while a drill is in the hand.
- **Digging does not touch it.** Levelling moves the surface; the field below keeps its store.

## Worlds of 1.0.0

Chunks that such a world had already seen keep their loose deposits and get no field, so nothing appears under a factory that stands. Land seen for the first time has fields. Drills on the old deposits and on cleared rocks go on at their old pace, without end, as before.

Suspected and not confirmed: nothing. Not implemented: ore that runs under water, tunnels.
