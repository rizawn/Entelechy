# Project Renaissance (v0.3.5)
Deepens Era I. No later era was started. Every item and recipe: `MECHANICAL_CONTENT_CATALOG.md`. Why ideas from other games were taken or left: `REFERENCE_ADAPTATION.md`.

## Stages (`scripts/core/quests.gd`)
Goals look at what was done and at the running simulation. The journal (J) draws them as the technology tree. Creative worlds have everything open.

| Stage | Opens, among others | Goals |
|---|---|---|
| 1 Primitive workshop | workbench, crank, shaft, crusher, log wall, stone ramp | 12 wood, 8 stone, 5 ore; workbench, crank, crusher |
| 2 Manual mechanics | gear pair, sawmill, small crate, stairs, ramp, wall, roof | run a hand line; crush 6 ore |
| 3 Mechanical transmission | gearbox, junction, pulley, sifter, grindstone, stone and slope pieces | run through a gear pair; 10 planks; two machines on one source |
| 4 Mechanical control | clutch, brake, flywheel, trip hammer, lathe, bearings, reduction gears | clutch; brake; store 200 J |
| 5 Sustained power | waterwheel | build one; take 80 W; 20 pieces by water |
| 6 Industrial automation | hopper, chute, conveyor, corner, merger | 40 items stored by the line; two machines on one wheel; 6 roof pieces |
| 7 Mechanical factory | rock drill, assembler, splitter, sorter, large crate | 10 plates by hammer; 20 parts by assembler; build 6 pieces it made |

## Production
Ore > crushed ore > copper grit > plate > rod, nails, brackets, blades. Log > planks, timber (and bark) > rods, pegs, gear blanks. Assemblers make walls, frames, gears, crates, shafts and conveyors, so a factory can make what extends it. Copper is native metal hammered cold; heat belongs to Era II.

- A faster machine needs more power. The shaft speed sets the pace, the recipe sets the torque.
- The Factory tab measures the last minute, names what holds production back and where the missing item comes from. The Planner works a wish backwards into machines, raw material and watts.
- Both cover all machines of the world that is open.

## Construction
28 pieces on a 1 m grid, four storeys of 2.5 m. Page up and down choose the storey. Holding the mouse places a line, G or the middle button copies what you look at, Z takes back the last 50 things placed. Three stairs or ramps in a row climb one storey. Pieces above ground need something that carries them.

## Decisions
- **Taking apart** gives a machine or piece back whole, with its contents. It is never split into raw material, so nothing can be gained by making and unmaking.
- **Improvements** are engineering, not boosts: bearings drag less, reduction gears trade speed for torque, a lathe wastes less than hand tools.
- **Manufacturing quality** is not in this version. Without measured tolerances it would only be a label. It belongs with the furnaces and gauges of Era II.
- **Blueprints** are not in this version. When they come: a versioned, validated list of `{kind, rot, dx, dz, storey, gear, recipe}`; never contents, energy or progress; survival worlds pay for every piece; placed all or nothing through `BuildManager.check_place`; local files only.
- **Research** has no currency. Stages open by doing the thing. A research bench and optional challenges are not built.
