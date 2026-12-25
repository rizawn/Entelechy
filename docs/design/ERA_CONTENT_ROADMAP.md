# Era content roadmap
Eras I, 1.5, II and III exist in the game. **Everything under Eras IV to VII is PLANNED.** What was once planned for II and III is kept below as it was written; what was built is in the catalogues `docs/engineering/ERA_II_*` and `ERA_III_*`.

| Era | Status | Version |
|---|---|---|
| I Mechanical | Playable, see `MECHANICAL_CONTENT_CATALOG.md` | 0.3.5 |
| 1.5 Steambridge | Playable, stages 8 to 13 in the same catalogue | 0.3.6 |
| II Industrial revolution (was: Thermal) | Playable, stages 14 to 21 | 0.4.0 |
| III Electrical | Playable, stages 22 to 28 | 0.5.0 |
| IV Electronic and digital | PLANNED | 0.6.0 |
| V Chemical and materials, VI Automation, VII Advanced industry | PLANNED | none set |

## II Thermal
| Item | Made from | By | For | Depends on |
|---|---|---|---|---|
| Charcoal | wood | charcoal kiln | first hot fuel | brick |
| Coal, coke | deposit; coal | drill; coke oven | furnace, boiler | rock drill |
| Clay, brick, ceramics | deposit | pottery kiln | furnaces, crucibles, moulds | workbench |
| Refined copper, tin, bronze | grit, tin ore | crucible furnace | castings, better bearings | kiln, bellows |
| Refined iron, basic steel | iron ore, coke | bloomery, forge | shafts for more torque, boiler plate | coke, trip hammer |
| Castings, rolled plate | molten metal | mould, rolling mill | gears, pipes, cylinders | furnace |
| Pump, pipe, boiler | plate, castings | machine shop | steam | steel, rolling mill |
| Steam engine | cylinder, flywheel, valves | assembler | power away from rivers | boiler |
| Precision grades | gauge, lathe | measuring | less loss, tighter fits | steel tools |

## III Electrical
| Item | Made from | By | For | Depends on |
|---|---|---|---|---|
| Wire, cable, insulation | copper rod, resin or rubber | drawing bench | conductors | rolling mill |
| Magnet, coil | steel, wire | winding machine | generators, motors | wire |
| Generator, motor | coil, magnet, bearing | assembler | power over distance | coil, steam engine or waterwheel |
| Battery, switchgear, instruments | lead, acid, castings | workshop | storage, safety, measuring | generator |
| Relay, sensor | coil, contacts | assembler | electromechanical control | switchgear |

## IV Electronic and digital
| Item | Made from | By | For | Depends on |
|---|---|---|---|---|
| Silicon, wafer | sand, coke | arc furnace, crystal puller | semiconductors | electric heat |
| Resistor, capacitor, diode, transistor | carbon, foil, wafer | component line | circuits | clean room |
| Breadboard, printed board | laminate, copper | etching bench | the player's own circuits | components |
| Integrated circuit, memory, processor, microcontroller | wafer | lithography | programmable devices | board, wafer |
| Embedded device, industrial network | controllers, cable | electronics bench | machine control | microcontroller |

## V to VII
| Era | Items | Depends on |
|---|---|---|
| V Chemical and materials | process fluids, polymers, advanced insulation, composites, better batteries, separation and recycling | thermal and electrical plant |
| VI Automation | industrial controllers, actuators, robots, machine communication, production scheduling | digital era |
| VII Advanced industry | rail, large transport, advanced energy, integrated plants, computing centres | all of the above |

What later eras reuse: item and recipe registry, machine buffers, movers, construction kit, stages, diagnostics, save format. Nothing was built ahead for them.
