# Claude and MCP | 2026-12-25

Claude Code runs in the Claude desktop app, signed in with the Founder's account. Reading, writing, terminals and git in the project were used throughout. There is no `claude` command in a terminal. There was no MCP configuration on this PC to repair, and none from the old PC came along: git does not carry it. No password, cookie or key was copied.

| Integration | State | How it was tested |
|---|---|---|
| Forma MCP | **works**, started by `bake_forma.py`, not registered as a connector | baked a model, identical to the one in the repository |
| CodePawl free 3D assets | works | listed its sources, 75 626 assets |
| Shep MCP | works | listed its providers |
| Obsidian | skills are installed; no Obsidian found on this PC | not tested |
| Godot MCP | **not installed** | the tests and the exports use Godot's own command line, so nothing waits for it |
| Context7 | not connected; the app's directory offers it | - |
| GitHub MCP | not configured | git itself reached GitHub when the project was cloned; pushing was not tried |
| Filesystem MCP | not needed, Claude Code has file access | - |
| Ponytail | not found among the skills and plugins of this PC | - |

Forma is a package from npm that is fetched when it is first used. The version is not fixed in `bake_forma.py`; today it is 0.4.6.
