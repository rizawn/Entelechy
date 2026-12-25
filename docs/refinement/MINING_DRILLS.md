# The fifteen drills

Written by `tests/refinement_doc.gd` out of the data of the game. The rates of the plan (8 to 600 a minute) were kept as they are.

*Measured*: pieces a minute on iron ore, calculated for quality 1.0, in a simulated minute by `test_drills.gd` (steam and 400 V in the housing, energy kept up) and `test_drill_rates.gd` (a real engine, battery, alternator or oil unit on the shaft). A drill with a shaft follows its speed: what is faster or slower than the table gives more or less.

| Tier | Drill | Opens with | Nominal a minute | Measured | driven by | at rpm (table) | Layers | Store | Speaks to a controller |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Shaft drill `drill` | Mechanical factory | 8 | 22.0 | steam engine | 187.1 (64) | surface | 0 | no |
| 2 | Steam piston drill `steam_piston_drill` | Phase D: Steam conversion | 12 | 12.0 | steam | 60.0 (60) | surface | 0 | no |
| 3 | Steam drill `steam_drill` | Mining and transport | 20 | 20.0 | steam | 60.0 (60) | surface | 120 | no |
| 4 | Reinforced steam drill `reinforced_drill` | Mining and transport | 30 | 28.0 | steam | 60.0 (60) | surface, middle | 150 | no |
| 5 | Industrial drill `industrial_drill` | Mining and transport | 45 | 76.0 | industrial engine | 150.3 (90) | surface, middle | 150 | no |
| 6 | Direct current drill `dc_drill` | Direct current | 60 | 72.0 | battery rack | 170.2 (150) | surface, middle | 150 | no |
| 7 | Geared electric drill `geared_drill` | Electromechanical control | 90 | 96.0 | battery rack | 165.9 (150) | surface, middle | 200 | no |
| 8 | Electric mining drill `electric_drill` | Electrified industry | 120 | 112.0 | three phase alternator | 229.1 (240) | surface, middle | 150 | no |
| 9 | Precision drill `precision_drill` | Control everywhere | 150 | 136.0 | three phase alternator | 136.5 (150) | surface, middle | 250 | no |
| 10 | Smart drill `smart_drill` | Industrial control | 180 | 180.0 | 400 V | 180.0 (180) | surface, middle | 300 | no |
| 11 | Controlled drill `plc_drill` | The operator | 240 | 240.0 | 400 V | 180.0 (180) | surface, middle | 300 | yes |
| 12 | Multi-head drill `multi_drill` | Arms for every task | 300 | 304.0 | 400 V | 150.0 (150) | surface, middle | 400 | yes |
| 13 | Hydraulic deep drill `hydraulic_drill` | Oil under pressure | 360 | 312.0 | hydraulic unit | 153.5 (180) | surface, middle, deep | 400 | no |
| 14 | CNC mining rig `cnc_rig` | Tools that follow a drawing | 480 | 480.0 | 400 V | 180.0 (180) | surface, middle, deep | 500 | yes |
| 15 | Extraction station `extraction_station` | The precision factory | 600 | 608.0 | 400 V | 150.0 (150) | surface, middle, deep | 900 | yes |

## Recipes

- **Shaft drill**, at the workbench: 2 machine frame, 2 wooden gear, 2 blade, 1 shaft
- **Steam piston drill**, at the workbench: 2 machine frame, 2 blade, 2 iron rod, 1 piston, 1 cylinder, 1 heat-proof seal, 1 steam pipe
- **Steam drill**, at the workbench: 1 machine frame, 1 drill head, 1 cylinder casting, 1 industrial piston, 1 valve body
- **Reinforced steam drill**, at the workbench: 1 steel machine frame, 2 drill head, 1 cylinder casting, 1 industrial piston, 2 industrial bearing, 1 steel shaft, 1 valve body
- **Industrial drill**, at the workbench: 2 steel machine frame, 2 drill head, 4 machined gear, 2 industrial bearing, 1 machine casing
- **Direct current drill**, at the workbench: 2 steel machine frame, 2 drill head, 2 direct current motor, 3 machined gear, 2 industrial bearing, 1 terminal strip
- **Geared electric drill**, at the workbench: 2 steel machine frame, 3 drill head, 1 heavy direct current motor, 1 industrial gearbox, 1 steel shaft, 2 industrial bearing
- **Electric mining drill**, at the workbench: 1 industrial drill, 1 motor kit, 400 v, 2 steel bolts
- **Precision drill**, at the workbench: 2 steel machine frame, 3 drill head, 1 motor kit, 400 v, 4 precision gear, 4 industrial bearing, 1 sensor controller, 1 current sensor, 1 speed sensor
- **Smart drill**, at the workbench: 3 steel machine frame, 3 drill head, 1 motor kit, 400 v, 1 motor drive, 1 electronics enclosure, 1 machine interface, 2 heat sink, 4 industrial bearing
- **Controlled drill**, at the workbench: 3 steel machine frame, 4 drill head, 2 motor kit, 400 v, 1 motor drive, 1 input board, 1 output board, 1 load sensor, 4 industrial bearing
- **Multi-head drill**, at the workbench: 6 steel machine frame, 9 drill head, 1 great three-phase motor, 3 reduction gear, 3 steel shaft, 1 input board, 1 output board, 8 industrial bearing
- **Hydraulic deep drill**, at the workbench: 5 steel machine frame, 8 drill head, 2 hydraulic motor, 2 hydraulic cylinder, 1 valve block, 4 hydraulic hose, 6 industrial bearing
- **CNC mining rig**, at the workbench: 1 machine bed, 2 feed axis, 1 main spindle, 2 servo drive, 6 precision gear, 6 steel machine frame, 1 electronics enclosure
- **Extraction station**, at the workbench: 1 multi-head drill, 4 hydraulic cylinder, 12 machine plate, 1 controller processor, 1 network board, 1 large display, 4 servo drive, 8 steel machine frame

## What each is for

- **Shaft drill**: The first drill: a shaft turns it, whatever turns the shaft. It takes ore from the surface of a field, or works on under a cleared rock or ore deposit, slowly and without end.
- **Steam piston drill**: A piston on a tripod hammers its bit into soft ore. Needs only a steam pipe, no shaft.
- **Steam drill**: A steel bit that turns by steam alone, no shaft needed. Takes hard ore from the surface.
- **Reinforced steam drill**: The first that goes below the surface: it reaches the intermediate layer. Steam alone, but much of it.
- **Industrial drill**: Two heads on a line shaft, down to the intermediate layer. Its front cell has to stand on the ore.
- **Direct current drill**: Two wires instead of a boiler. With less than 120 V it turns slower and brings up less.
- **Geared electric drill**: A gearbox gives its bit the strength for hard ground. Direct current, 120 V.
- **Electric mining drill**: Two heads on a line shaft, down to the intermediate layer. Its front cell has to stand on the ore. Goes where no steam pipe would reach.
- **Precision drill**: Measures while it drills: load, speed and what lies in the layers it does not reach. Needs no program.
- **Smart drill**: Looks along its belt into the crate at the end. Open it to say when it shall rest; it goes on by itself when half of that is gone.
- **Controlled drill**: Made for a controller: ENABLE and SLOW tell it what to do, RUN, FAULT, FULL and a pulse for every load tell what it does. Without wires it just works.
- **Multi-head drill**: Three heads side by side. A head that stands beside the ore, or for which there is no current, brings up nothing.
- **Hydraulic deep drill**: Oil turns it, slow and strong, down to the deep layer. One hydraulic unit of 20 litres a minute brings it close to its full speed; all the oil comes back.
- **CNC mining rig**: Drives a rock crown that you make yourself on a CNC lathe. The crown wears by what it brings up; without one the rig stands still.
- **Extraction station**: A works for itself, with four heads. Ask it for a number of pieces, by hand or over the data cable, and it brings up just that, as far as ground, current and room allow.
