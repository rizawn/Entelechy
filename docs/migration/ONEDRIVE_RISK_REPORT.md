# OneDrive | 2026-12-25

Checked: all 5595 files are on this disk, none is a placeholder, no conflict copies, LFS and git objects whole. Building, importing and testing in the folder caused no trouble so far.

| Risk | What was done |
|---|---|
| OneDrive writes into `.git` while git does, or restores an older state from another PC | Backup outside OneDrive. Use this folder on one PC only; other PCs clone from GitHub |
| "Free up space" turns files into placeholders | `verify_migration.ps1` finds them. Right click the folder, "Always keep on this device" |
| Many small changing files | Native builds, test data, logs, exports and downloads are in `C:\IzoLabs\EntelechyCache` |
| `.godot`, 147 MB of imported assets | **Stays in the project.** Godot 4.7 has no setting to put it elsewhere, and a junction inside OneDrive was not tried. It is made again by `setup_environment.ps1` |
| `builds/`, about 260 MB for each release | Exports go to the cache first; only a finished release is copied into the project |
| OneDrive as the only backup | `backup_workspace.ps1` writes to `C:\IzoLabs\EntelechyBackup`. That is the same disk: it helps against mistakes and against OneDrive, not against a broken disk |

## Recommended, for the Founder to decide

Move the working folder to `C:\IzoLabs\Entelechy`, with GitHub as the copy elsewhere. Git inside a synchronised folder works until the day two PCs touch it. No script contains the present path, so moving means cloning or copying and running `setup_environment.ps1`.
