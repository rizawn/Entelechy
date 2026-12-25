# Checkpoint of the refinement

| Step | State |
|---|---|
| 1 Faults of the audit | done but A-09 (long files) and A-10 (licence file is only on the main PC) |
| 2 Menus | done |
| 3 Ore fields | done: `scripts/world/fields.gd`, four classes, three layers, quality 0.5 / 1.0 / 1.5, shared store in `depleted` under numbers from 3000; painted in the ground by `terrain.gdshader`; mining view on key N; the map; older worlds keep the ground they know (`skip_3`), save version 9 |
| 5 Fifteen drills | done: `scripts/core/drills.gd` (table, machines, recipes, stages), `scripts/machines/drill_unit.gd` (tiers 10, 11, 12, 14, 15); rates 8 to 600 a minute on normal ore, a better ore gives more; a better drill takes the place of one with the same cells; `tests/test_drills.gd` |
| 6 Belts and states | belts done: `scripts/core/belts.gd`, 30 to 1200 a minute, exact to 3 %, `tests/test_belts.gd`; machines say PROCESSING, WAITING FOR INPUT / POWER / FLUID, OUTPUT BLOCKED, INSUFFICIENT TORQUE, FAULT; a machine names the belt that is too narrow for it.; belts, shafts and pipes are laid by dragging with bend, direction, cost and what is missing (`scripts/interaction/line_use.gd`, `tests/test_lines.gd`); a line from drill to store runs on steam alone and stops and starts again by itself (`tests/test_steam_line.gd`) |
| 7 Templates | done: 67 programs for 33 devices, at least three for each (`scripts/plans/starters*.gd`, catalogue in `PROGRAMMABLE_DEVICES.md`, written by `tests/starters_doc.gd`); page "Templates" at every device (`scripts/ui/starters_page.gd`), settings, what is missing here (`starter_check.gd`), words for the line under the caret (`line_help.gd`), a robot goes on line by line; `tests/test_starters.gd`, three tests in the world in `test_v080_world.gd` and `test_drills.gd`, `tests/starters_check.gd` in a window |
| 8 Ground and concrete | done: `scripts/core/sitework.gd`, `scripts/world/earthworks.gd`, `scripts/build/pouring.gd`, `scripts/interaction/level_use.gd`; see [GROUND_AND_CONCRETE.md](GROUND_AND_CONCRETE.md); `tests/test_ground.gd`, `tests/test_pouring.gd` |
| 9 to 11 | not begun |
