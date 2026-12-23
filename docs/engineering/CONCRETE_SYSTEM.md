# Concrete

`session.sites` holds every open site: kind, cells, height of each cell, formwork, cages, pieces poured, smoothed, seconds left. States: planned, formwork, partly, poured, curing, cured. A site is not a building part before it is stripped; machines cannot stand on it.

Curing time goes by volume in cells of half a metre: 1 cell 5 s, 2 cells 10 s, 4 cells 15 s, 6 cells 20 s, 9 cells 25 s, 16 cells 35 s, 25 cells 45 s, 64 cells 75 s, 100 cells 100 s, 225 cells 150 s, 400 cells 180 s; straight lines between them; never under 5 s nor over 180 s. The clock runs with the world, near or far from the player.

Pouring goes through one function for hands, belts and arms (`Concrete.pour`). It takes nothing before formwork and cages are in, and never more than there is room.

Saves check every field of a site and refuse impossible states: cages without formwork, concrete without cages, two sites in one cell, more than 180 s left.
