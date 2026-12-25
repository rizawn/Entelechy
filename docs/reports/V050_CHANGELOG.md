# Changelog of 0.5.0

The list for players is the first entry of [CHANGELOG.md](../../CHANGELOG.md). Below is what a developer has to know.

## Core and bridge

- New `circuit.c/.h`: circuits as phasors by nodal analysis, direct current is the case without an imaginary part. At most 12 288 nodes, 16 384 branches, 512 transformers.
- New `emachine.c/.h` (motors and generators) and `train.c/.h` (motion of a train).
- `plant_dc_solve`, its structures and `PLANT_TWO_SOURCES` are gone from `plant.h`. The 48 V parts of older versions run on the new solver.
- Shaft network: sources `MECH_SOURCE_LINE` (9, motor on a line) and `MECH_SOURCE_RIVER` (10, river turbine). `mech_net` has a new array `line_k`.
- Bridge: inputs of a step are 2 or 3 values a node, the third is the fall of a line source. Call kind 3 is replaced by 4 (circuit), 5 (motors and generators) and 6 (train); the layout of the arrays is described in `native/src/mechanical_bridge.cpp`.
- New native programs `test_circuit` and `test_train`.

## Game

- `pilot_current.gd` is gone. In its place: `circuits.gd`, `circuit_net.gd`, `circuit_text.gd`, `sensors.gd`, `board.gd`, `board_display.gd`.
- Railway: `rails.gd`, `trains.gd`, `train_io.gd`, `train_views.gd`, `rail_use.gd`.
- Content is data, merged like Era II: `era_three.gd` (machines), `era_three_items.gd`, `era_three_parts.gd`, `era_three_recipes.gd`, goals in `circuit_goals.gd`. 168 definitions, 85 of them machines, stages 22 to 28.
- Views and input: `circuit_use.gd`, `board_view.gd`, `wave_view.gd`. Setting `electrical_help`.
- New fields of a machine: `el` (volts, watts, posts), `wire`, `works_as` (the older machine it is), `board`, `senses`, `span`, `shows`, `earth`.
- An electric machine is the older machine with a motor in its own shaft node. Recipes, stalls and books stay the same code.

## Drawing

- `project.godot`: `rendering_device/driver.windows` is `vulkan`, it was `d3d12` since 0.1. Decided by the Founder on 2026-12-25 because of D-021. Godot's own fallback to Direct3D 12 stays on. `--rendering-driver d3d12` still starts the old way.

## Saves

- Format 6. New: posts of a cable end, boards with parts and wires, positions of switches, heat of windings and cables, charge of batteries, trains. `SaveManager` converts 1 to 5 and keeps the original.
- 0.4.0 refuses worlds of 0.5.0.
- No id of an older version was changed or removed.

## Tests and tools

- New suites `test_era3_dc`, `test_era3_ac`, `test_era3_control`, `test_era3_use`, `test_era3_works`, `test_rail`; `era3_case.gd` is their shared stand.
- Survival play `era3_check.gd` with `era3_grid.gd` and `era3_kit.gd`: `era3_check <folder> <first phase> <last phase>`.
- `bench.gd` knows electrical works and a played world. `audit_report.gd`, `gitbook.gd` and `catalog.gd` know Era III.
- Models: `visuals/source/era3_*.forma`, baked and listed in `visuals/PROVENANCE.json` as before.
- Pictures of the survival play are in Git LFS.

## Repaired

D-016 script error when a machine just placed was looked at. D-017 an overload relay called itself a fuse. D-018 newer machines without moving parts when classes loaded in another order. D-019 a load shedder that switched without end. D-020 no train could climb a step of the ground. Details in `docs/qa/DEFECT_LEDGER.md`.

## Size

1228 files changed since 0.4.0, most of them models, icons and book pages. Code and tests: 128 files, 8896 lines added, 686 removed.
