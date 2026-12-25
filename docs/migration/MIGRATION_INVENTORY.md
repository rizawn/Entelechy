# Inventory | 2026-12-25

## Where things are

| Path | What it is |
|---|---|
| `...\OneDrive\Documents\entelechy\Entelechy` | **The project.** Git root, a clone from GitHub made on 2026-12-25 at 00:24 |
| `...\Entelechy\entelechy` | Godot project |
| `...\Entelechy\core`, `native` | C17 core, bridge |
| `...\OneDrive\Documents\entelechy\new-game-project` | An empty Godot sample made at 00:52. Not part of the project. Left alone |
| `C:\Users\<user>\Entelechy` | A `.git` folder without content, left by a clone that was broken off at 00:19. Left alone |

It is a clone, not a copy of the old folder. So all that was committed and pushed is here with its history, and nothing that git does not carry.

## Here, 5595 files, 348 MB

| | Files |
|---|---|
| GDScript | 171 |
| C17 / C++ / headers | 14 / 2 / 9 |
| Models GLB | 568 |
| Pictures PNG / JPG | 582 / 157 |
| Sounds OGG | 52 |
| Forma sources | 21 |
| Markdown | 976 |
| LFS files | 1424 tracked, 173 MB, none left as a pointer, `git lfs fsck` clean |
| Asset files named in `PROVENANCE.json` | 1347, none missing |

No empty files, no files that exist only in the cloud, no conflict copies.

## Not here, because git never had it

| Missing | Worth | Can it be made again |
|---|---|---|
| `builds/windows/v0.1.0` to `v0.4.0`, the released games | The record of what was released, with checksums | Only similar ones, from the tags. Not byte for byte |
| `build/`, logs and the saves of every phase of the survival play | Evidence | The play can be repeated |
| The Founder's own worlds, `%APPDATA%\Godot\app_userdata\Entelechy` | **Cannot be replaced** | No |
| Saves of eight older worlds used for the migration tests | Test material | No |
| Stashes, branches and changes never pushed | Unknown | Unknown |
| `.godot/`, `entelechy/bin/` | None | Yes, done |

## To check on the old PC

In the old project folder, and in its second worktree if there is one:

```powershell
git status --short; git stash list; git worktree list; git log --oneline --branches --not --remotes
```

If all four print nothing new, no source was lost. Then copy `builds`, `build` and `%APPDATA%\Godot\app_userdata\Entelechy` to a disk outside OneDrive.
