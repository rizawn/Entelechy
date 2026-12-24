# Coordination of the principal developer with SENTINEL

Written and kept by the principal developer. SENTINEL reviews on its own: code, tests, play, the move to this PC, defects, separate fixes, architecture, up to 0.7.5. It is one reviewer, not a second developer and not a swarm. Directed by the Founder on 2026-12-25.

**State at 03:25 on 2026-12-25:** `docs/review/sentinel/` does not exist yet. No finding has come in.

## Who writes where

| Place | Written by |
|---|---|
| `docs/review/sentinel/` (HANDOFF, DEFECT_LEDGER, CHECKPOINT, MASTER_TECHNICAL_REVIEW) | SENTINEL only. The developer reads it |
| `docs/review/COORDINATION.md` (this page) | The developer only. Answers to findings are given here |
| `docs/qa/DEFECT_LEDGER.md` | The developer only. An accepted defect of the game gets a D number there, with the finding's own number beside it |
| Everything else in this folder | The developer |

SENTINEL's fixes come as a patch file, or as a branch in a worktree of its own, named in HANDOFF. They are not written into this folder directly.

## Files in work now

Uncommitted on `migration/windows-server`, base `c070af1`. Do not change these at the same time:

- `entelechy/project.godot`
- `entelechy/tests/`: `bench.gd`, `bridge_late.gd`, `era3_grid.gd`; next `bridge_kit.gd` (T-001)
- `native/build.cmd`, `tests/validation/native/`, `scripts/server/`
- `CHANGELOG.md`, `docs/qa/`, `docs/reports/V050_*`, `docs/gitbook/`, `docs/migration/`, `docs/plans/era4/`, `docs/plans/era5/`

**A clone or worktree of the branch does not have this work**, because it is not committed. Until it is, review it from the backup `C:\IzoLabs\EntelechyBackup\20261225-025848`: `changed\` holds the 42 files as they were at 02:58, to be laid over a checkout of `c070af1`.

## Sharing this PC

It has 4 cores, 16 GB and integrated graphics.

- `C:\IzoLabs\EntelechyCache\BUSY.txt` says who runs what. Read it before a heavy run, add a line, take it out afterwards. A line whose process is gone does not count.
- One game window at a time, and no benchmark while anything else runs. A window that loses the focus pauses the game and spoils a play run.
- Each run has a profile of its own (`APPDATA` and `LOCALAPPDATA` under `C:\IzoLabs\EntelechyCache\qa\<name>`). Never the player's own saves.
- `native/build.cmd`, `build_native.ps1` and `verify_migration.ps1` replace the library in `entelechy/bin`. Only while no Godot runs.
- Stop only processes you started.

## How a finding is taken in

1. Read it, and repeat its evidence here. A finding that cannot be repeated is not accepted on its word.
2. Accept or reject, with the reason.
3. Back up the uncommitted work (`scripts/server/backup_workspace.ps1`).
4. Check that the patch fits the present files, then apply it.
5. A regression test that fails without the change and passes with it. Then its suite, all suites, and the survival play from the phase it belongs to.
6. Fill in the row. Rejected findings stay in the list.

## Findings of SENTINEL

| Finding | Accepted or rejected | Reason | Change | Regression test | Result |
|---|---|---|---|---|---|
| none yet | | | | | |

## Found by the developer, open for review

| Finding | What | State |
|---|---|---|
| T-001 | A survival script that gives up after 4 failures ends with exit code 0, so a caller takes it for a pass. `bridge_kit.gd:47` kills its own process, and Windows reports 0. Not a fault of the game | Seen in Era II phase 1. No earlier pass was wrong: they were read from the line `CAREER RESULT`. To be changed when the running play has ended |
| T-002 | Era II phase 1 failed in a window and passed without one, from the same world | Probably the window lost the focus and the crank was let go. Not proven. The smoke run on this PC did lose the focus twice in 70 seconds |

## Order of the releases

0.5.0 is to be verified first, then 0.6.0, 0.7.0 and 0.7.5, one after the other. No branch or code of a later version exists. Open gates of 0.5.0:

1. Survival play: Era II phases 1 to 7 passed, 8 and 9 and Era III phases 1 to 9 still to come (running)
2. Smoke run and model check with the game's own graphics setting: **passed**, 76 of 76 and 695 of 695
3. Test of the exe: **passed with a world of Era II** (`docs/reports/data/v050_exe.txt`): play, save, close, open, equal, play on. Batteries, boards and trains were not in that world. To be repeated with the world of Era III phase 9
4. Reports, manifest, certification
5. Check of the move with `verify_migration.ps1 -Full`
