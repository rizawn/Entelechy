# Genesis roadmap: where it stands

The request is in `DIRECTIVE.md`, the pack it came with lies beside it unchanged. All of it was read on 2026-12-25.

## State found, 2026-12-25 12:45

| Version | The pack says | Found |
|---|---|---|
| 0.5.0 | code exists, not verified | closed: 323 tests, survival play, exe loaded, saved and opened again (`docs/reports/V050_RELEASE_REPORT.md`) |
| 0.6.0 | plan | closed 2026-12-25 13:30, release candidate: 393 of 393 tests, 768 of 768 ids, exe played in two worlds; no review, no person has played it (`docs/reports/V060_RELEASE_REPORT.md`) |
| 0.7.0 | plan | built, commit `d0e6475` on `dev/v0.7.0-materials-circuits`: 30 of 30 core blueprints, 71 new definitions. Survival play, full run and export are open. **Earliest unfinished release** |
| 0.7.5 and later | not begun | not begun |

`docs/review/sentinel` does not exist. No independent review has come in for any version: pending, not done.

The names and numbers BP-001 to BP-030 in the catalog are the same as those in the game.

## Rule since 2026-12-25 afternoon

The Founder: build everything up to 1.0.0 first, no playing for tests, review together afterwards on the main PC and only when the Founder says so. So a version is closed here when it is **built**: it compiles, and the small tests of what was just written pass. Gates that need play, long runs, an exported game or a reviewer stay open for all versions and are listed in `docs/review/MAIN_PC_REVIEW.md` at the end.

| Version | Branch | Built |
|---|---|---|
| 0.7.0 | `dev/v0.7.0-materials-circuits` | yes |
| 0.7.5 | `dev/v0.7.5-industrial-intelligence` | yes |
| 0.8.0 | `dev/v0.8.0-automation` | yes |
| 0.8.5 | `dev/v0.8.5-networks-logistics` | yes |
| 0.9.0 | `dev/v0.9.0-digital-engineering` (the pack proposes `dev/v0.9.0-advanced-industry`) | yes |
| 0.9.5 | `dev/v0.9.5-integration` | yes |
| 1.0.0 | `release/v1.0.0-genesis` | yes. Built, not played, not reviewed: `docs/reports/V100_REPORT.md`, `docs/review/MAIN_PC_REVIEW.md` |

## Order

0.6.0, 0.7.0, 0.7.5, 0.8.0, 0.8.5, 0.9.0, 0.9.5, 1.0.0. One at a time, each on a branch cut from the release before it. Nothing of a later version is written before the gate of the one before it is passed.

## Where the pack and the project differ

| Point | Pack | What is done |
|---|---|---|
| BP-031 to BP-054 | the catalog gives these numbers new meanings, up to BP-070 | The catalog counts. The older list in `docs/plans/era5/V075_BLUEPRINT_EXPANSION_BACKLOG.md` was a plan only, none of it was made, so no published number changes. What it holds beyond the catalog goes into a list of ideas without numbers |
| Name of the class | VERIFIED needs every mandatory gate; human play is a separate category; review may be "explicitly pending" | Each report shows gates G0 to G12 one by one, and says that no person has played it and that no review has come in |
| Where to test | this server, first without a window | Done here. What needs a real graphics card stays open until the main PC has tried it |
| Version numbers of eras | 0.8.0 is Era VI, 0.9.0 Era VII | taken over |
| Count of new definitions | 100 to 150, 50 to 90, 120 to 200 | targets, not quotas. A thing without a use of its own is not made |

## To be decided by the Founder, not needed yet

- The licence text of the project is on the old PC only.
- 1.0.0 cannot be called verified without a person having played it, unless the Founder says so.
