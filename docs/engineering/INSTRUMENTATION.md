# Instrumentation

Every instrument reads the numbers of the simulation. There is no value that exists only for the display.

| Instrument | Source |
|---|---|
| Tachometer | `sim.readings(cell)`: speed, torque, power |
| Steam gauge | `PlantSim.pressure` of its line |
| Pyrometer | heat of the machine it touches |
| Water meter | `plant.seen`: fill, height, flow |
| Distribution panel | `current.island`: supply, demand, given, lost, voltage |
| Works page | `session.ledger` and a history of ten minutes |
| Factory page | counters of made, used and stored goods; bottlenecks |

Electrical meters came with Era III. Not built as a separate part: steam flow meter. The panels show its value.
