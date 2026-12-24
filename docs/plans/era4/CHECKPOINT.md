# Era IV (v0.6.0) checkpoint

The full request is in `DIRECTIVE.md` (246 sections).

| | |
|---|---|
| Branch | `dev/v0.6.0-electronics` |
| Parent commit | `25b887b` on `migration/windows-server`: 0.5.0 closed, the move verified |
| Stage | 1 to 8 written in the core and in the rules; 10, the screens, in work |

## Where each part is

| Part | Files | State |
|---|---|---|
| Analog solver, events of digital logic, computer E8, copper router | `core/src/{analog,digital,board,computer,route}.c` | written, unit tests pass |
| Bridge | `native/src/mechanical_bridge.cpp`, kinds 7 to 10 | written, tested |
| Components, chips, breadboard, circuit boards, designs, faults, proofs | `entelechy/scripts/electronics/` | written, tested |
| Machines, items, recipes, research | `entelechy/scripts/core/era_four*.gd` | written |
| Electronics in the world: housings, sensors, controllers, computer, station, data cable | `el_house`, `el_brain`, `el_computer`, `el_station`, `data_net`, `el_ports` | written, tested |
| Models | `visuals/source/era4_*.forma`, 38 machines, 154 items | baked; not looked at yet, no icons |
| Screens | `entelechy/scripts/ui/` | in work |

## Decisions

- The power solver `circuit.c` is not touched. Boards have a solver of their own, one step apart, with the energy between them counted.
- One netlist: breadboard, drawing and circuit board are three pictures of the same circuit.
- A processor made of gates would be too slow. The computer runs instructions with a budget; the player builds the parts of a processor from gates first.
- Programs see ports, memory and the data cable of the game, nothing else. No instruction reaches the PC they run on.
- No variable capacitor: only a radio would use it, and there is none in this era.

## Still to do

1. Screens, hints and plates, audio, icons, pictures of the models
2. Audits (sections 169, 182 to 198), affected suites and all suites
3. Survival play (207 to 216), benchmarks (200 to 206)
4. Documents (217 to 223, 237 to 239), export, classification
