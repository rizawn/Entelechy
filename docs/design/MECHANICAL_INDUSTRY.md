# Mechanical industry (v0.3.0)
Updated by `PROJECT_RENAISSANCE.md` (v0.3.5) where stages, inventory and building kit are concerned.

## Roadmap the player follows
The tracker under the status panel shows the goals of the current stage; J opens the journal with all stages and the later eras. Finishing a stage opens the machines of the next. Goals look at what was done and at the running simulation, not at buttons pressed. Creative worlds have everything open and no goals. Settings > Interface can hide the tracker. Definitions: `entelechy/scripts/core/quests.gd`.

| Stage | Opens | Goals |
|---|---|---|
| 1 Primitive workshop | crank, shaft, crusher, load, foundation, post | gather 12 wood, 8 stone, 5 ore; craft crank and crusher |
| 2 Manual mechanics | gear pair, sawmill, beam, roof | run a hand line; crush 6 ore |
| 3 Mechanical transmission | gearbox, junction, pulley, crate, floor, wall, doorway, railing | run through a gear pair; 10 planks; two machines on one source |
| 4 Mechanical control | clutch, brake, flywheel | use a clutch on a turning shaft; brake a line; store 200 J |
| 5 Sustained power | waterwheel | build one; take 80 W; 20 pieces by water |
| 6 Industrial automation | hopper, chute, conveyor | 40 items stored by the line; crusher and sawmill on one wheel; 6 roof pieces |

Eras II (thermal), III (electrical) and IV (electronic) are named in the journal as planned. Nothing of them exists yet.

## Inventory and pointer
I opens the inventory. The mouse pointer is free, the head and the player stand still, machines keep running. I, J or Esc gives the mouse back. Crafting puts a new machine in the first empty hotbar slot; rows can be dragged to any slot, or clicked and assigned with a number key.

## Logistics
Items are whole pieces and are never created or lost, also when a machine is removed or the game is saved. A hopper takes from the crate or machine behind it and drops ahead (no power). A chute slides pieces ahead (no power, at most 3 in a row). A conveyor needs a turning shaft at its side; a row shares one drive. A crate holds 200. A full target blocks the line back to the source. Crushers and sawmills hold up to 99 pieces of input and output; automatic feeding tops the input up to 20.

## Workshop kit
Foundation (levels uneven ground up to 1.5 m), plank floor, wall, doorway, railing, post, beam, roof. Beams and roofs need a wall, post or beam in or next to their cell. Walls stop walking. Removing a part gives it back. Not included: stairs and ramps.

## While you are away
Every machine keeps running in real time, however far the player walks and also when its chunk is unloaded (only the models are hidden). Nothing runs while the game is paused or closed. Progress is not computed for the time the game was closed.
