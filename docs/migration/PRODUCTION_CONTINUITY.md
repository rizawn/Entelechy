# Going on with production | 2026-12-25

## What the directive of the move assumed, and what is there

The directive describes an older state. The repository is further.

| Reported | Found |
|---|---|
| Era II: survival phase 8 fails on a blueprint, phase 9 not verified | Both pass (`5c1cf87`); 0.4.0 was released as a candidate and tagged (`57b8de8`) |
| Era II: regression, benchmark, export, exe open | Done on the old PC, `docs/reports/V040_*` |
| Era III: about 150 definitions, terminals, boards, railway, models incomplete | 168 definitions, 85 machines, all seven stages in the game, 576 ids audited |
| Era III not merged with the last Era II changes | Merged (`7e6c212`) |
| `test_items.gd` needs more than 100 s | 24.5 s here. The cause was D-015: every slot of the recipe page searched all 506 recipes. Repaired with an index, the limit was not raised |

## Open for the release of 0.5.0

The list of `docs/qa/QA_CONTINUATION_CHECKPOINT.md`, with what this PC could add: see `MIGRATION_CHECKPOINT.md`. New was D-021, the crash with Direct3D 12 on Intel graphics; the game uses Vulkan now.

## Working on this PC

| Script in `scripts/server` | For |
|---|---|
| `check_environment.ps1` | what is installed, what is missing |
| `setup_environment.ps1` | a fresh clone: LFS, library, import |
| `build_native.ps1`, or `native\build.cmd` | compile and native tests |
| `run_tests.ps1` | all 31 suites side by side, about 6 minutes; `-Suite test_rail.gd` for one |
| `verify_migration.ps1`, `-Full` | everything above and git, LFS, OneDrive, old paths |
| `backup_workspace.ps1` | before every risky step and at the end of a day |

Exit codes: 0 good, 1 something does not work, 2 something is not installed.

Checks in a window: one at a time. The game asks for Vulkan by itself.

`exe_check.ps1 -Exe <exe> -World <save>` plays a world in the exported game with real key presses, starts it twice and compares the saves. Hands off keyboard and mouse meanwhile.

## Without the old laptop

- The repository, the tools and the tests need nothing from it. What only it has is listed in `MIGRATION_INVENTORY.md`.
- Long runs: the Claude app keeps the PC awake while it works. Closing the lid still sends it to sleep.
- Every step leaves a log in `C:\IzoLabs\EntelechyCache` and its result in a checkpoint, so a session that ends can be followed by another one.
- After a restart nothing runs by itself, on purpose: no unattended agent, no task with stored rights was set up.
- Nothing is pushed or published without the Founder's word. Until then the only copies of new work are on this disk.
