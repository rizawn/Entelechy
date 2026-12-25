# Era IV (v0.6.0) checkpoint

The full request is in `DIRECTIVE.md` (246 sections).

| | |
|---|---|
| Branch | `dev/v0.6.0-electronics` |
| Parent commit | `25b887b` on `migration/windows-server`: 0.5.0 closed, the move verified |
| Stage | 12 of 12: release built, tested by script |
| Classification | ERA IV — RELEASE CANDIDATE. What is missing for more: `docs/reports/V060_RELEASE_REPORT.md` |
| Last verified build | `builds/windows/v0.6.0/Entelechy.exe`, hashes in `docs/reports/V060_RELEASE_MANIFEST.md` |
| Last successful tests | all suites, native tests in Debug and Release, survival phases 1 to 9, exported exe: `docs/reports/V060_TEST_REPORT.md` |
| Open defects | D-010, accepted |
| Next required action | none in 0.6.0. A person plays it. Work goes on in 0.7.0, `docs/plans/era5` |

## Where each part is

| Part | Files |
|---|---|
| Analog solver, events of digital logic, computer E8, copper router | `core/src/{analog,digital,board,computer,route}.c` |
| Bridge | `native/src/mechanical_bridge.cpp`, kinds 7 to 10 |
| Components, chips, breadboard, circuit boards, designs, faults, proofs | `entelechy/scripts/electronics/` |
| Machines, items, recipes, research | `entelechy/scripts/core/era_four*.gd` |
| Electronics in the world: housings, sensors, controllers, computer, station, data cable | `el_house`, `el_brain`, `el_computer`, `el_station`, `data_net`, `el_ports` |
| Models | `visuals/source/era4_*.forma` |
| Screens | `entelechy/scripts/ui/lab_view.gd` and its pages |
| Documents | `docs/engineering/ERA_IV_*.md`, `docs/gitbook`, `docs/reports/V060_*.md` |

## Decisions

- The power solver `circuit.c` is not touched. Boards have a solver of their own, one step apart, with the energy between them counted.
- One netlist: breadboard, drawing and circuit board are three pictures of the same circuit.
- A processor made of gates would be too slow. The computer runs instructions with a budget; the player builds the parts of a processor from gates first.
- Programs see ports, memory and the data cable of the game, nothing else. No instruction reaches the PC they run on.
- No variable capacitor: only a radio would use it, and there is none in this era.
