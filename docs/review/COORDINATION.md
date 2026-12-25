# Coordination of the principal developer with SENTINEL

Written and kept by the principal developer. SENTINEL reviews on its own: code, tests, play, the move to this PC, defects, separate fixes, architecture, up to 0.7.5. It is one reviewer, not a second developer and not a swarm. Directed by the Founder on 2026-12-25.

**State at 05:05 on 2026-12-25:** `docs/review/sentinel/` does not exist yet. No finding has come in.

## Who writes where

| Place | Written by |
|---|---|
| `docs/review/sentinel/` (HANDOFF, DEFECT_LEDGER, CHECKPOINT, MASTER_TECHNICAL_REVIEW) | SENTINEL only. The developer reads it |
| `docs/review/COORDINATION.md` (this page) | The developer only. Answers to findings are given here |
| `docs/qa/DEFECT_LEDGER.md` | The developer only. An accepted defect of the game gets a D number there, with the finding's own number beside it |
| Everything else in this folder | The developer |

SENTINEL's fixes come as a patch file, or as a branch in a worktree of its own, named in HANDOFF. They are not written into this folder directly.

## Files in work now

Era IV on `dev/v0.6.0-electronics`. Do not change these at the same time:

- `core/`, `native/`, `CMakeLists.txt`
- `entelechy/scripts/`, `entelechy/tests/`, `entelechy/visuals/`
- `docs/plans/era4/`

0.5.0 is closed: `eb7a570` and the commit after it on `migration/windows-server`. **That is what can be reviewed now**, from a clone or a worktree.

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
| T-001 | A survival script that gives up after 4 failures ends with exit code 0, so a caller takes it for a pass. `bridge_kit.gd:47` kills its own process, and Windows reports 0. Not a fault of the game | Seen in Era II phase 1. No earlier pass was wrong: they were read from the line `CAREER RESULT`. **Open:** results are still to be read from that line, not from the exit code |
| T-002 | Era II phase 1 failed in a window and passed without one, from the same world | Probably the window lost the focus and the crank was let go. Not proven. The smoke run on this PC did lose the focus twice in 70 seconds |

## Order of the releases

0.5.0, then 0.6.0, 0.7.0 and 0.7.5, one after the other. Gates of 0.5.0:

1. Survival play, Era I to Era III: **passed**, 88 of 88 steps (`docs/reports/V050_SURVIVAL_ACCEPTANCE.md`)
2. Smoke run and model check with the game's own graphics setting: **passed**, 76 of 76 and 695 of 695
3. Test of the exe with worlds of Era II and Era III: **passed** (`docs/reports/data/v050_exe.txt`)
4. Reports, manifest, certification: **done**
5. Check of the move from a clean clone: **passed** (`docs/migration/MIGRATION_CHECKPOINT.md`)
