# Era IV: machines and network parts

Written by `entelechy/tests/gitbook.gd` from the game's registries. Do not edit by hand. 38 entries.

| Name | Id | Stage | Group | Base class | Inertia kg·m² | Friction N·m | Steam W | Recipes | What for |
|---|---|---|---|---|---|---|---|---|---|
| [Silicon furnace](../gitbook/items/thermal/silicon_furnace.md) | `silicon_furnace` | 29 | Processing | 1 | - | - | - | 2 | An arc between two carbon rods. Turns quartz powder and coke into silicon, and melts it again until it is clean. |
| [Crystal grower](../gitbook/items/thermal/crystal_grower.md) | `crystal_grower` | 29 | Processing | 1 | - | - | - | 2 | Pulls one single crystal out of molten silicon, a hair at a time. Its walls want cooling water. |
| [Wafer saw](../gitbook/items/manufacturing/wafer_saw.md) | `wafer_saw` | 29 | Processing | 0 | 2.0 | 0.6 | - | 1 | A thin wheel under running water. Cuts a crystal into round slices. |
| [Wafer polisher](../gitbook/items/manufacturing/wafer_polisher.md) | `wafer_polisher` | 29 | Processing | 0 | 3.0 | 0.6 | - | 1 | Rubs wafers until they are mirrors. |
| [Process chamber](../gitbook/items/thermal/process_chamber.md) | `process_chamber` | 29 | Processing | 0 | - | - | - | 5 | A closed glowing tube. Lets a trace of donor or acceptor material creep into a wafer: that makes its junctions. |
| [Die saw](../gitbook/items/manufacturing/die_saw.md) | `die_saw` | 29 | Processing | 0 | 1.0 | 0.4 | - | 5 | Parts a wafer into its single dies. |
| [Packaging press](../gitbook/items/manufacturing/packaging_press.md) | `packaging_press` | 29 | Processing | 0 | 4.0 | 0.8 | - | 46 | Puts dies on their leads and closes glass or resin around them: diodes, transistors and chips. |
| [Electronics assembler](../gitbook/items/manufacturing/electronics_assembler.md) | `electronics_assembler` | 30 | Processing | 0 | 3.0 | 0.8 | - | 140 | The fourth assembler. Fine grippers for what is too small for the others: resistors, capacitors, sockets and whole modules. |
| [Laminator](../gitbook/items/manufacturing/laminator.md) | `laminator` | 33 | Processing | 0 | 5.0 | 1.0 | - | 4 | Presses glass fibre and resin into boards and copper foil onto them. |
| [Board printer](../gitbook/items/manufacturing/pcb_printer.md) | `pcb_printer` | 33 | Processing | 0 | 1.0 | 0.4 | - | 1 | Prints the tracks of a released design onto a copper-clad board and takes away the copper between them. |
| [Board drill](../gitbook/items/manufacturing/pcb_drill.md) | `pcb_drill` | 33 | Processing | 0 | 1.0 | 0.4 | - | 1 | Drills a hole for every leg and through-hole of a design. |
| [Board finisher](../gitbook/items/thermal/pcb_finisher.md) | `pcb_finisher` | 33 | Processing | 0 | - | - | - | 1 | Bakes a green coat onto a board that leaves only the pads bare. |
| [Component placer](../gitbook/items/manufacturing/component_placer.md) | `component_placer` | 33 | Processing | 0 | 1.5 | 0.5 | - | 1 | Sets every part of a design into its holes, in one run. |
| [Soldering oven](../gitbook/items/thermal/reflow_oven.md) | `reflow_oven` | 33 | Processing | 0 | - | - | - | 1 | Melts the solder of a whole board at once. |
| [Board tester](../gitbook/items/manufacturing/board_tester.md) | `board_tester` | 33 | Processing | 0 | 0.5 | 0.3 | - | 1 | A bed of needles. Compares every connection of a soldered board with its design before it is called finished. |
| [Wafer furnace](../gitbook/items/thermal/wafer_furnace.md) | `wafer_furnace` | 33 | Processing | 0 | - | - | - | 1 | Grows a skin of glass on a polished wafer. Only where that skin is opened later does anything reach the silicon. |
| [Pattern projector](../gitbook/items/manufacturing/pattern_projector.md) | `pattern_projector` | 33 | Processing | 1 | 0.8 | 0.3 | - | 4 | Shrinks the picture on a glass mask and prints it a hundred times onto one wafer. |
| [Die bonder](../gitbook/items/manufacturing/die_bonder.md) | `die_bonder` | 33 | Processing | 0 | 0.8 | 0.3 | - | 3 | Glues a die onto its frame and sews it to the leads with wire as thin as a hair. |
| [Wafer tester](../gitbook/items/manufacturing/chip_tester.md) | `chip_tester` | 33 | Processing | 0 | 0.5 | 0.3 | - | 3 | Needles feel every circuit on a wafer and mark the bad ones. What passed gives a third more good dies. |
| [Electronics workbench](../gitbook/items/electronics/electronics_workbench.md) | `electronics_workbench` | 30 | Electronics | 0 | - | - | - | 183 | Room for a breadboard, instruments and a soldering iron. Click it to build circuits. Its posts lead to the screws of the board, so a real sensor can be tried here. |
| [Electronics housing](../gitbook/items/electronics/electronics_housing.md) | `electronics_housing` | 33 | Electronics | 0 | - | - | - | 0 | Takes a finished board or a breadboard out of the laboratory. 12 to 60 V at L and N; it makes 10 V for its board and for sensors at + and -. Posts 1 to 12 are the screws of the board, K1 to K4 the contacts of its relay modules. |
| [Sensor controller](../gitbook/items/electronics/sensor_controller.md) | `sensor_controller` | 35 | Electronics | 0 | - | - | - | 0 | A small controller for four sensors at posts 1 to 4 with a data cable to tell others about them. No relays. |
| [Pump controller](../gitbook/items/electronics/motor_controller.md) | `motor_controller` | 35 | Electronics | 0 | - | - | - | 0 | A controller with two sensor inputs, one relay contact K1 for a pump or valve, and a signal of 0 to 10 V at post 7 for a motor drive. |
| [Industrial controller](../gitbook/items/electronics/industrial_controller.md) | `industrial_controller` | 35 | Electronics | 0 | - | - | - | 0 | Four sensors at 1 to 4, two switched inputs at 5 and 6, four relay contacts K1 to K4 and a data cable. For a whole machine hall. |
| [Motor drive](../gitbook/items/electronics/motor_drive.md) | `motor_drive` | 35 | Electronics | 0 | - | - | - | 0 | 230 V in, 0 to 130 V direct out for a motor. 0 to 10 V at S set the speed, 10 V at D turn it round. It chops the current instead of burning what is too much. |
| [Temperature sensor](../gitbook/items/electronics/temperature_sensor.md) | `temperature_sensor` | 30 | Electronics | 0 | - | - | - | 0 | A bead in a steel tube. Stands against a furnace, kiln or boiler. |
| [Light sensor](../gitbook/items/electronics/light_sensor.md) | `light_sensor` | 30 | Electronics | 0 | - | - | - | 0 | Measures the light where it stands. |
| [Level sensor](../gitbook/items/electronics/level_sensor.md) | `level_sensor` | 30 | Electronics | 0 | - | - | - | 0 | A float on an arm. Stands against a tank, boiler, crate or silo and tells how full it is. |
| [Pressure sensor](../gitbook/items/electronics/pressure_sensor.md) | `pressure_sensor` | 30 | Electronics | 0 | - | - | - | 0 | A skin of steel that bends. Stands against a boiler or steam line. |
| [Speed sensor](../gitbook/items/electronics/speed_sensor.md) | `speed_sensor` | 30 | Electronics | 0 | - | - | - | 0 | Counts the teeth that pass by. Stands against a turning machine. |
| [Position sensor](../gitbook/items/electronics/position_sensor.md) | `position_sensor` | 30 | Electronics | 0 | - | - | - | 0 | Tells how a lever stands: a valve, switch, clutch or brake, or which gear is in. |
| [Proximity sensor](../gitbook/items/electronics/proximity_sensor.md) | `proximity_sensor` | 30 | Electronics | 0 | - | - | - | 0 | Feels a piece on a belt or a car on a rail without touching it. |
| [Current sensor](../gitbook/items/electronics/current_sensor.md) | `current_sensor` | 30 | Electronics | 0 | - | - | - | 0 | A ring around the cable of the machine behind it. Tells the amperes. |
| [Voltage sensor](../gitbook/items/electronics/voltage_sensor.md) | `voltage_sensor` | 30 | Electronics | 0 | - | - | - | 0 | Tells the volts at the machine behind it. |
| [Flow sensor](../gitbook/items/electronics/flow_sensor.md) | `flow_sensor` | 30 | Electronics | 0 | - | - | - | 0 | Stands against a pump or water pipe and tells how much passes. |
| [Computer](../gitbook/items/electronics/computer.md) | `computer` | 34 | Electronics | 0 | - | - | - | 0 | Case, screen and keys. It computes nothing until a processor and memories are put in. Programs are written, stepped and looked into here. |
| [Monitoring station](../gitbook/items/electronics/monitoring_station.md) | `monitoring_station` | 35 | Electronics | 0 | - | - | - | 0 | Shows and records what controllers send it over the data cable, and sends them orders. |
| [Data hub](../gitbook/items/electronics/data_hub.md) | `data_hub` | 35 | Electronics | 0 | - | - | - | 0 | Joins up to 16 data cables and makes every message fresh again: a cable run is good for 60 m, behind a hub it starts anew. |
