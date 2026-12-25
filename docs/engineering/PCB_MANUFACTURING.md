# Circuit boards

`scripts/electronics/pcb.gd` holds a design, `core/src/route.c` finds copper, `designs.gd` turns a released design into items and recipes.

## Design

"Make a circuit board of it" takes the nets of the breadboard. They are never changed after that; the player only places parts and lays copper. The edge connector has the fourteen screws of a housing.

- Grid of half the distance of two pins, so one track fits between two of them. Six sizes from 36 by 24 to 150 by 110 steps, one or two layers.
- Up to 100 parts, 200 nets, 6000 pieces of track.
- "Set the parts" places chips first, near what they are tied to. "Lay the copper" searches ways by cost; a net that finds none is moved to the front and the board is begun again, a bounded number of times. "Do it all" tries bigger boards until everything finds a way.
- Hand work and the router use the same grid and the same rules.

**Rules**, shown in words with the place in the drawing: every part on the board and clear of others, no copper of two nets touching, no net in pieces, nothing off the edge. Only a board that keeps all of them can be released. Released copper does not change; a copy can.

## Making

| Step | By machine | By hand |
|---|---|---|
| Fibreglass board | laminator, 2 glass fibre and 1 resin for 2 | - |
| Copper-clad board | laminator, 1 board and 2 copper foil | - |
| Tracks | board printer with etch resist | electronics workbench |
| Holes | board drill | hand drill at the workbench |
| Green coat | board finisher, solder mask | left out |
| Parts | component placer, exactly the parts of the design | together with the solder |
| Solder | soldering oven, solder paste | soldering iron, solder wire |
| Test | board tester | - |

The board tester compares every connection of the soldered board with its design. Etching is abstract: no chemicals, no recipe that would work outside the game.

A finished board stands in a housing or on a bench and runs through the same solver as the breadboard, with its nets worked out from its copper (`Pcb.nodes`), not from the list. If the copper were wrong, it would behave wrong.

A desoldering pump turns a finished board back into a bare board and its parts; the solder is lost.
