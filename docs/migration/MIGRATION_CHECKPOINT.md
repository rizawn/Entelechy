# Move to this PC: checkpoint | 2026-12-25

**The move is verified.** A clone made from nothing builds, imports and passes every automatic test without a file from the old PC. What is missing is listed below; all of it lies on the old PC or needs a person.

## The check that decides

A clean clone of `eb7a570` in `C:\IzoLabs\EntelechyCache\clone\v050`, with a cache of its own, then `scripts/server/verify_migration.ps1 -Full`:

| Step | Result |
|---|---|
| Tools and versions | all required ones found |
| Files on this disk | 8838, none only in the cloud, no conflict copies |
| Git objects, LFS | whole |
| Paths of the old PC in programs | none |
| Native library, Debug and Release | built, 7 of 7 tests each |
| Assets imported from nothing | done |
| Game tests | **323 of 323, 31 of 31 suites, 413 s** |

**The check failed twice before it passed.** Both faults were in `setup_environment.ps1`, which had never been run before:

1. It gave Godot's path to `cmd.exe`, which takes a path with blanks apart. It starts Godot directly now.
2. Godot 4.7.2 itself crashed once in its first import (0xC0000005 inside the engine, by the Windows event log). The same import ran twice from nothing without a crash afterwards. The script now begins again after such a crash, at most twice. The cause inside the engine is not known.

The passing run used the repaired script laid over the clone; it is committed together with this page.

## Requirements of the directive

| Subject | State | Where |
|---|---|---|
| Inventory, git, LFS, worktrees | done | `MIGRATION_INVENTORY`, `GIT_WORKTREE_RECOVERY` |
| Dependencies, native build | done | `DEPENDENCY_REPORT`, `NATIVE_BUILD_REPORT` |
| Claude and connectors | done, no Godot MCP | `MCP_CONFIGURATION_REPORT` |
| OneDrive | works, risks are listed | `ONEDRIVE_RISK_REPORT` |
| Speed of this PC | measured | `SERVER_PERFORMANCE_BASELINE` |
| Backup | `C:\IzoLabs\EntelechyBackup`, **on the same disk** | `scripts/server/backup_workspace.ps1` |
| Survival play, exported game | 88 of 88 steps on this PC; the exe loads, plays, saves and opens again | `docs/reports/V050_*` |
| Production goes on | Era IV | `PRODUCTION_CONTINUITY`, `docs/plans/era4/CHECKPOINT.md` |

## Not done, and why

| What | Why |
|---|---|
| Saves of the Founder | not on this PC. **Do not wipe the old PC before they are copied** |
| Older exe files, `LICENSE.txt` | same |
| Vulkan on the RTX 5060 | needs the old PC |
| A backup on another disk or online | needs a disk or an account of the Founder |
| Push to GitHub | needs the Founder's word |
| Played by a person | never |

## Going on

Branch `migration/windows-server`, this commit, is the parent of `dev/v0.6.0-electronics`. To check this PC again:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\server\verify_migration.ps1 -Full
```
