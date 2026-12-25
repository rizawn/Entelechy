# Changelog of 0.6.0

The list for players is the entry of 0.6.0 in [CHANGELOG.md](../../CHANGELOG.md). Below is what a developer has to know.

## Core and bridge

- New `analog.c` (circuits over time, with transistors), `digital.c` (events of gates), `board.c` (both on one board), `computer.c` (the E8) and `route.c` (copper on a board). The power solver `circuit.c` was not touched.
- Bridge: call kinds 7 (board), 8 and 9 (processor), 10 (router). The layout of the arrays is described in `native/src/mechanical_bridge.cpp`.
- New native programs `test_analog`, `test_digital`, `test_board`, `test_computer`, `test_route`.

## Game

- `entelechy/scripts/electronics/` is new: components and chips as data (`el_parts`, `chips`, `el_chips`), breadboard (`bread`), circuit boards (`pcb`, `el_wafer`), designs of one's own (`designs`), faults in words (`el_faults`), what counts as proof for a goal (`el_proof`), and what stands in the world (`el_house`, `el_brain`, `el_computer`, `el_station`, `data_net`, `el_ports`, `el_sensors`).
- Content is data, merged like the eras before: `era_four.gd`, `era_four_items.gd`, `era_four_recipes.gd`, `era_four_goals.gd`. Stages 29 to 35.
- A board and the power network are worked out by turns. Each shows itself to the other as volts behind a resistance (`el_post.gd`), and the energy between them is booked.
- Screens: `lab_view` with its pages. A page is a `Control` of its own.

## Saves

- Format 7. New: designs, boards with their parts, what a circuit and a processor remember, addresses, fields of a monitoring station. `SaveManager` converts 1 to 6 and keeps the original.
- 0.5.0 refuses worlds of 0.6.0. No id of an older version was changed or removed.

## Tests and tools

- New suites `test_era4_circuits`, `test_era4_logic`, `test_era4_world`, `test_era4_work`, `test_era4_lab`, `test_era4_audit`; `lab_check.gd` drives the screens with keys and mouse; `bench_electronics.gd` measures boards and processors.
- Survival play: `era4_check.gd` for phases 1 to 6, `era4_control.gd` for 7 to 9, `era4_kit.gd`.
- `scripts/server/exe_check.ps1` also compares designs, programs, screens and memories, and whether programs go on.
- Models: `visuals/source/era4_*.forma`. Sounds: `visuals/source/bake_audio_lab.py`.

## Repaired

D-022 to D-035 and D-037, see `docs/qa/DEFECT_LEDGER.md`. D-030, D-032 and D-033 were found while 0.7.0 was written: latches made of gate chips forgot what they held as soon as anything was built anywhere, a quiet board burned its lamp without current, and works with idle motors were called overloaded.
