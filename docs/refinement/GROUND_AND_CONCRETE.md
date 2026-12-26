# Ground and concrete in 1.0.1

Chapters 17 and 18 of the directive.

## Levelling

| Means | Opens with | Square | At most | Rate | Runs on |
|---|---|---|---|---|---|
| Blasting charge | Phase D: Steam conversion | two corners, up to 8 x 8 | 6 m below nature | at once, one charge for each 16 m3 | itself |
| Steam excavator | Mining and transport | 9 x 9 behind it | 8 m | 60 m3 a minute | steam |
| Electric excavator | Electromechanical control | 15 x 15 | 15 m | 150 m3 a minute | 120 V direct current |
| Laser level | Control everywhere | shows 31 x 31 | | | by hand, 60 m |
| Grading rig | The operator | 21 x 21, cuts and fills | 25 m | 300 m3 a minute | 400 V, led over the data cable |
| Earthmover | The precision factory | 31 x 31, cuts and fills | 60 m | 600 m3 a minute | 400 V, led over the data cable |

- **Target.** A charge goes to the height set with spirit level or laser level, otherwise to the height of its first corner. An excavator goes to its own foot; its setting changes that by 0.5 to 3 m up or down. Only these two acts change the target: digging never does.
- **Clamp.** Every means asks `Earthworks.survey` which corners of the ground stand above the target and takes them down to it, never below. Is there none, it refuses, costs nothing and says so: "Nothing here stands above 12.25 m: no charge is needed".
- **What stays.** Ground under buildings, structures and marked concrete sites; ground at the water. The preview counts these places. Trees, bushes and stones in the square are cleared.
- **Yield.** One cubic metre is one soil. An excavator puts it out in front of it, on a belt or into a store, or keeps it for low places. Is its hold full, an excavator goes on and the rest is tipped away: that soil is gone, not kept somewhere. A charge gives what fits into the bag. The program "Dig while the soil has a place" loses none.
- **Persistence.** The ground is one table of changed corners (`GameSession.terrain`). Mesh, walking, building, raycasts and the far land read it, so nothing can disagree. It is saved with the world and does not depend on loaded chunks.
- **The charge is made up**: a sealed cartridge full of steam. No real explosive, mixture or procedure is described anywhere.

Limits: at most 200 000 changed corners in a world (a square of 447 m); holes have no roof (no tunnels); the shading of the map shows the land as nature made it, its height reading shows the real one.

## Concrete

Cement is a powder and an ingredient. Wet concrete is cement, sand, gravel and water out of a mixer (by hand, on the shaft, on current).

```
mixer -> belt -> hopper            (3 m, by its own weight)
      -> belt -> pump -> hose -> pouring boom   (8 m, 4 pieces a second)
      -> belt -> freight platform -> mixer wagon on rails   (4 m beside the track, 120 pieces)
      -> hand, belt end or arm over the formwork
```

- Hopper, pump, boom and mixer wagon take wet concrete and nothing else, also out of a file.
- They pour into formwork that stands ready and has room; a pour that was begun comes before the next one, then the nearest.
- A piece leaves its store in the same step in which it is in the formwork. What does not fit stays where it is. A delivery that is too small leaves the pour partly full, also after loading, and the next one goes on.
- A mixer stops when nobody takes its concrete. A pump stops without hose, current, concrete or room and says which it is.
- Curing takes 180 s at most.
- The pump and the two large excavators are led over the data cable: programs ST-F1 to ST-F3 and ST-G1 to ST-G3.

Not simulated: wet concrete that sets in a store or a wagon; pressure and length of the hose.

## Seen in a survival world

`tests/factory_check.gd`, chapters 3 and 4, in the window, in a world played by script from empty hands to the seventh stage of Era II. Nothing was given.

| | Expected | Found | Result |
|---|---|---|---|
| A slope of 1.50 m, 8 by 8 cells | level | 4 charges, 57 m3 taken away, 57 soil in the bag, 0.00 m between highest and lowest | PASS |
| Wet concrete for a floor of 3 by 3, two pieces a cell | poured by the hopper, none by hand | 18 of 18 after 135 s | PASS |
| The floor | cures, stands, carries a machine | 9 of 9 cells, an industrial tank stands on them | PASS |
| Steam excavator on a hill | digs down to its foot and stops | 173 m3 in 275 s, 173 soil in the crate, then "LEVEL" | PASS |

| Before | After |
|---|---|
| ![](pictures/ground_before.jpg) | ![](pictures/ground_after.jpg) |
| ![](pictures/pour_by_machine.jpg) | ![](pictures/floor_with_a_machine.jpg) |
| ![](pictures/dig_before.jpg) | ![](pictures/dig_after.jpg) |
