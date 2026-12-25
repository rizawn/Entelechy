# Era IV in the code (v0.6.0)

Era IV adds a second scale to the game. The power network of Era III stays as it is and works with steady states, ten times a second. Boards have a solver of their own, in time, with steps down to microseconds. Where a wire leads from one to the other, both see each other as volts behind a resistance.

| Part | File | Job |
|---|---|---|
| Analog circuits | `core/src/analog.c` | nodal analysis in time, Newton's method for diodes and transistors ([ANALOG_ELECTRONICS](ANALOG_ELECTRONICS.md)) |
| Logic | `core/src/digital.c` | gates and memories, event by event ([DIGITAL_LOGIC_ENGINE](DIGITAL_LOGIC_ENGINE.md)) |
| One board | `core/src/board.c` | analog and logic together, step length, budgets |
| Computer E8 | `core/src/computer.c` | instructions, memories, ports ([COMPUTER_ARCHITECTURE](COMPUTER_ARCHITECTURE.md)) |
| Copper | `core/src/route.c` | finds tracks on a grid of one or two layers |
| Bridge | `native/src/mechanical_bridge.cpp` | `plant_step` 7 (board), 8 (logic alone), 9 (computer), 10 (copper) |
| Components, chips | `scripts/electronics/el_parts.gd`, `chips.gd`, `el_chips.gd` | what stands between the pins, gates as text |
| Boards | `bread.gd`, `pcb.gd`, `designs.gd` | breadboard, circuit board, the player's library |
| Running boards | `el_circuit.gd`, `el_house.gd`, `electronics.gd` | one board; a board in a machine; all of them in turn |
| Computers | `processor.gd`, `assembler.gd`, `el_brain.gd`, `el_computer.gd`, `el_program.gd` | E8 and what holds it |
| Tie to the world | `el_ports.gd`, `el_post.gd`, `el_sensors.gd`, `data_net.gd`, `el_station.gd` | supply, posts, relays, sensors, data cables |
| Work of the player | `el_work.gd`, `el_proof.gd`, `el_faults.gd`, `el_examples.gd` | what costs what, tasks, what is wrong, circuits to learn from |
| Machines, items, recipes, stages | `scripts/core/era_four*.gd` | merged into `BuildingDB`, `ItemDB`, `RecipeDB`, `Quests` |
| Screens | `scripts/ui/lab_view.gd` and the pages it holds | breadboard, drawing, circuit board, library, program, data |

## One circuit, three pictures

Breadboard, drawing and circuit board show the same parts and the same nets. There is one netlist; the pictures only place it. A circuit board is right when its copper joins exactly the nets it was given, and that is checked, not assumed.

## Turns

Each board lives through steps of a tenth of a second. The steps of all boards are spread over the ticks between two steps of the power network (`Electronics.begin`, `tick`, `step`), so a hall of boards does not hold up one picture. What is still due when the next step comes is finished first: no board loses time.

## Energy

A housing, bench or computer fills a small store from its posts L and N; the board drinks from that store. Nothing in Era IV makes a joule. A computer without current stands still, and a line that sags lets it start late.

## Safety

Programs of the player are bytes for an invented machine. They reach their two memories and sixteen ports. No instruction opens a file, a network or a program of the PC, and the clocks of one call are bounded. Designs in a save are read strictly; what makes no sense is refused with a reason.

## Saves

Format 7. New, all of it optional keys: boards, instruments, contacts, what a circuit remembers, processors with both memories, texts, the design library, data names and histories. Older saves open unchanged; the original stays beside them.
