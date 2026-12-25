# IZO LABS — ENTELECHY
# GENESIS PRODUCTION ROADMAP — v0.7.5 THROUGH v1.0.0

## Authority and mission
You are the principal production developer of Entelechy, an original engineering sandbox and factory-building game. Implement the six releases in this pack in dependency order, not concurrently. The objective is to let players engineer their own technology and use it to expand a functioning industrial ecosystem. A release is a playable, tested artifact, not a content registry or a successful compilation.

Canonical Windows workspace: `C:\Users\DIREKTORAT SMK 23\OneDrive\Documents\entelechy`. Resolve actual Git root, Godot root and worktrees before acting. This is a supplied path, not proof that files exist. Read the previous directives, latest checkpoints, migration reports, test results and Sentinel handoffs. Preserve existing architecture: C17 core, C++ GDExtension, typed GDScript, Godot, MSVC/CMake/SCons, Git/LFS, Forma and approved MCP tools. Verify installed versions. Use Ponytail if available. No swarm, Blender, paid service or external publishing without Founder approval.

## Required reading order
1. [Production contract](PRODUCTION_CONTRACT.md) — applies to every version.
2. [Blueprint catalog](catalog/BLUEPRINT_CATALOG.md) — 250 target families; 30 existing planned core references, 220 later proposals. [CSV](catalog/BLUEPRINT_CATALOG.csv) is a design ledger, not import-ready game data.
3. [QA and release standard](qa/RELEASE_GATES.md).
4. [v0.7.5](directives/V075.md), [v0.8.0](directives/V080.md), [v0.8.5](directives/V085.md), [v0.9.0](directives/V090.md), [v0.9.5](directives/V095.md), [v1.0.0](directives/V100.md), in sequence.

## Baseline gate
The last Founder-supplied status dated 2026-12-25 02:50 WIB stated v0.5.0 code exists but survival and executable verification are incomplete, v0.6 and v0.7 are plans, v0.7.5 not started. This is historical evidence only. Discover the actual state. Do not assume a later version has been completed. Preserve uncommitted work and missing personal saves/historical builds; the same-disk backup is not protection against disk failure. Complete all outstanding approved earlier release gates before implementing v0.7.5. Planning and review may proceed without merging future implementation into earlier branches.

## Execution loop
For each version: establish frozen parent release commit; review dependencies and scope; record decisions; implement one vertical slice; expand mandatory content; run unit, integration and actual gameplay tests; reproduce and fix failures; re-run regressions; obtain independent review from Sentinel if available; update GitBook; export, launch, save, exit, relaunch, reload, compare normalized state; record exact build hash and release classification. Only a VERIFIED release may serve as parent of the next production branch. If blocked, checkpoint and report the blocker, not a fictitious completion. Do not auto-start a new version when approval or a mandatory gate is missing. Continue within an authorized session while resources permit. Never bypass AI usage limits.

## Role split
Principal developer owns implementation and integration. Sentinel is one independent reviewer, not a swarm. Sentinel works from a coordinated snapshot or isolated worktree; no overlapping edits, caches or test saves. Use docs/review/sentinel/HANDOFF.md, DEFECT_LEDGER.md and CHECKPOINT.md where present. Findings identify source revision, actual expected/observed behavior, reproduction, patch and regression evidence. Principal developer reviews and integrates accepted patches. If reviewer is unavailable, mark independent review pending, do not impersonate it.

## Deliverables and outcome
For each version create docs/plans/<version>/CHECKPOINT.md, requirement traceability, actual content registry export, blueprint validation ledger, test logs, survival evidence, performance report, GitBook source, release manifest, changelog and known issues. Use existing conventions if different. Proposed release outputs builds/windows/vX.Y.Z/Entelechy.exe. Preserve old builds. Final Founder report in Indonesian: exact commits, implemented versus planned content, actual verified blueprint families and variants, resource conservation, QA coverage/pass rate, independent review, human/automated evidence, known limitations, build path and SHA-256. Never call an incomplete release verified. Do not begin post-1.0 expansion automatically.
