# Saves | 2026-12-25

**There are no saves of the Founder on this PC.** `%APPDATA%\Godot\app_userdata` holds only the folders of an empty sample project; there is none for Entelechy. Git never carried the saves. They are still on the old PC, in `C:\Users\<old user>\AppData\Roaming\Godot\app_userdata\Entelechy`, unless they were deleted there.

Nothing could be overwritten, and nothing was: every test ran with a user folder of its own under `C:\IzoLabs\EntelechyCache`.

## What was tested without them

| Subject | By | Result |
|---|---|---|
| Finding worlds, formats 1 to 6, damaged files, the original kept beside the new file | `test_save.gd` | 16 of 16 |
| The two worlds in the repository: `qa_world.json` of 0.4.0 and `qa_world_050.json` of 0.5.0, with every machine | `test_audit_stress.gd` | 9 of 9 |
| Inventory, building parts, machines, water, steam | `test_audit_*.gd`, `test_steam.gd` | pass |
| Electrical state, boards, batteries | `test_era3_*.gd` | pass |
| Railway | `test_rail.gd` | 16 of 16 |
| Plans | `test_plans.gd` | 3 of 3 |
| Saving, closing and opening again in a window | `play_check`, `founder_check`, smoke | pass |

**Not verified:** any world the Founder really played, and the eight older worlds that were converted on the old PC (`docs/reports/V050_SAVE_MIGRATION_REPORT.md`).

## Bringing them over

1. On the old PC copy the whole folder `Entelechy` from the path above, with the game closed.
2. Here keep one copy untouched in `C:\IzoLabs\EntelechyBackup\saves-old-pc`.
3. Put a second copy to `%APPDATA%\Godot\app_userdata\Entelechy` and start the game.

The game converts older worlds when they are opened and keeps the original as `<name>.v<format>-original`. From then on `backup_workspace.ps1` takes the saves along.
