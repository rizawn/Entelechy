# Fluid networks

Pipes that touch with ports form one vessel. A wide main and a thin pipe are two vessels with an edge between them. Valves, hoses and check valves are edges that can close.

- Water flows by height of its surface: `foot + base + fill * span`. Tanks are high, pipes flat.
- A hose carries water only when it is filled, and over a crest only as a siphon.
- Pumps move water from the vessel at their back to the one at their front, as long as the lift is within reach.
- Steam flows from the fuller to the emptier vessel. A main has six times the flow of a pipe.

The ports a player sees, the lips on the model and the ports the simulation uses are the same list, `BuildingDB.pipe_sides`. `test_audit_water.gd` puts a full vessel against every side of every part in all four directions and compares.

Books: `poured + drawn_water + condensed = in vessels + boiled + spilled + used by machines`.
