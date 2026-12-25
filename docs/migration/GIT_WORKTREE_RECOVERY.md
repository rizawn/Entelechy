# Git and worktrees | 2026-12-25

| Check | Result |
|---|---|
| Root | `...\OneDrive\Documents\entelechy\Entelechy`, a full clone, not shallow |
| `git fsck --full` | clean |
| Commits | 51, tags v0.1.0 to v0.4.0 |
| Status before any work | clean, on `claude/ecstatic-galileo-f0ug7c` at `c070af1` |
| Remote | GitHub, `rizawn/Entelechy` |
| Submodules, stashes | none |
| Worktrees | one, the root. No `.git/worktrees`, so no reference to the old PC |
| Real history | yes, back to `a82361e`, v0.2.0 |

## Branches

| Branch | Commit | |
|---|---|---|
| `main` | `a82361e` | v0.2.0 |
| `dev/v0.4.0-industrial` | `57b8de8` | tag v0.4.0 |
| `dev/v0.5.0-electrical` | `90236b8` | last game code of 0.5.0 |
| `claude/ecstatic-galileo-f0ug7c` | `c070af1` | the same code and four commits of reports |
| `migration/windows-server` | from `c070af1` | this migration |

The first three existed only as branches of the remote and got local ones that follow them. Each lies in a straight line behind the next, so nothing had to be merged.

## The worktree of Era III

The old PC kept `dev/v0.5.0-electrical` in a second worktree. A clone does not take worktrees along, and there is nothing to repair here: the branch is whole on the remote. It was not made again, because one folder is enough while only one thing is worked on, and a second one inside OneDrive doubles what has to be synchronised. If one is wanted, outside OneDrive:

```powershell
git worktree add C:\IzoLabs\worktrees\v0.5.0 dev/v0.5.0-electrical
```

**Cannot be proven from here:** whether that worktree held changes that were never committed. The commands for the old PC are in `MIGRATION_INVENTORY.md`.
