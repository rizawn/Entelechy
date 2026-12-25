IZO LABS — ENTELECHY
SERVER MIGRATION, ENVIRONMENT RECOVERY AND PRODUCTION CONTINUITY DIRECTIVE
Windows Server Workstation Migration
01. Mission
Entelechy has been migrated from the Founder's previous Windows laptop to a different Windows PC that will serve as a persistent development server.
Your first responsibility is to inspect, recover, configure and validate the entire migrated development environment.
Do not immediately begin developing the next technological era.
Establish that the migrated repository, dependencies, assets, native code, build pipeline, tests and development checkpoints are intact.
02. New canonical workspace
New project location:
`C:\Users\DIREKTORAT SMK 23\OneDrive\Documents\entelechy`
Previous project location:
`C:\Users\Riza Wahyu Nugraha\Documents\Works\Entelechy`
The previous location is historical information only.
Do not assume that it exists on this machine.
Resolve the actual Git root, Godot project directory, native core, build directories and development worktrees inside the migrated workspace.
All commands must correctly handle spaces in Windows paths.
Use dynamically resolved paths rather than introducing new hardcoded user-profile paths.
03. Operating mode
Operate as the sole principal development agent.
Use Claude Opus and Ponytail where installed and compatible.
Do not use:

* Agent swarms.
* Ruflo.
* Claude Flow.
* Autonomous subagents.
* Blender.
* Unapproved paid services.

Preserve the approved Entelechy development stack.
Do not reinstall working dependencies unnecessarily.
04. Initial server inspection
Inspect and record:

* Windows edition and version.
* CPU model.
* Physical cores and logical processors.
* Available RAM.
* GPU model, if present.
* Graphics driver availability.
* Available disk capacity.
* Filesystem.
* Administrator permissions.
* Network connectivity.
* Current development environment.
* Remote desktop session behavior.
* Existing installed applications.

Do not assume that the new PC has equivalent hardware to the previous laptop.
Classify the machine as:

* HEADLESS DEVELOPMENT SERVER.
* CPU DEVELOPMENT WORKSTATION.
* GPU DEVELOPMENT WORKSTATION.
* HYBRID DEVELOPMENT SERVER.

Use the classification to determine appropriate testing and rendering capabilities.
05. Read-only migration inventory
Before modifying the project, inventory:

* Source files.
* Native C17 source.
* GDExtension bridge.
* Godot scripts and scenes.
* Assets.
* Git repositories.
* Git LFS objects.
* Development worktrees.
* Documentation.
* Save files.
* Test suites.
* Release executables.
* Historical build artifacts.
* Local configuration files.
* Migration checkpoints.

Record missing or suspicious files.
Do not delete any source directory during this inspection.
06. Backup and recovery protection
Preserve all migrated source code and local changes.
Where feasible, create a verified backup outside the OneDrive synchronization directory.
Record:

* Current branches.
* Commit identifiers.
* Uncommitted modifications.
* Untracked source files.
* Existing worktrees.
* Available release builds.

Do not perform destructive operations such as git reset --hard, git clean -fdx, forced checkout, history rewriting or recursive source deletion.
Do not automatically resolve merge conflicts by discarding one version.
If the original PC is unavailable, explicitly report which migration claims cannot be independently verified.
07. OneDrive migration audit
The new repository is located inside a OneDrive-managed directory.
Inspect for:

* Cloud-only files.
* Files On-Demand placeholders.
* Incomplete downloads.
* Synchronization conflicts.
* Duplicate conflict copies.
* File locking.
* Missing Git LFS assets.
* Partially synchronized native libraries.
* Incomplete large assets.
* Git metadata synchronization problems.

Ensure necessary project files are physically available locally before compilation.
Do not assume that a visible file is fully downloaded.
Do not disable OneDrive globally.
Do not delete synchronized source files.
08. OneDrive-safe development architecture
Keep the supplied workspace as the canonical source location unless the Founder explicitly approves relocation.
Where supported, place generated artifacts and high-churn caches in a separate local directory outside OneDrive.
Consider a writable local root such as:
`C:\IzoLabs\EntelechyCache`
If administrator permissions are unavailable, use an appropriate user-local directory.
Move or redirect only safely regenerable artifacts where compatible:

* Native compilation intermediates.
* CMake build directories.
* Temporary test data.
* Export staging directories.
* Generated logs.
* Temporary benchmarks.
* Download caches.

Handle Godot-generated caches according to actual engine support.
Do not introduce junctions or symlinks without validating their behavior.
Do not allow OneDrive to be the only backup mechanism.
09. Git integrity
Run appropriate read-only repository diagnostics.
Inspect:

* git status.
* git branch.
* git log.
* git remote.
* git worktree list.
* git submodule status.
* git lfs status.
* git lfs ls-files.
* git fsck where appropriate.

Verify that the repository is not merely a source copy without valid Git history.
Check whether worktree .git files reference paths on the previous computer.
10. Worktree recovery
Pay particular attention to:
`dev/v0.5.0-electrical`
The previous development setup used a separate worktree for Era III.
Determine whether its working tree and Git metadata were migrated correctly.
If broken references exist:

1. Preserve source files.
2. Identify the corresponding Git directory.
3. Identify the correct branch and commit.
4. Recover the worktree using supported Git procedures.
5. Verify that no local changes are lost.
6. Record the recovery operation.

Do not blindly recreate the worktree or overwrite migrated work.
If missing Git objects or commits require access to the previous PC, document the exact recovery requirement.
Do not invent missing commit history.
11. Legacy path discovery
Search tracked files and local configuration for references to:

* Riza Wahyu Nugraha.
* The previous Entelechy root.
* The previous Codex output directory.
* Old Godot executable paths.
* Old Visual Studio paths.
* Old MCP server paths.
* Old Forma installation paths.
* Old Python virtual environments.
* Old Node.js paths.
* Old asset directories.
* Old build cache paths.

Include:

* PowerShell scripts.
* Batch files.
* CMake configuration.
* SCons configuration.
* GDExtension files.
* Godot project settings.
* Editor configuration.
* Test runners.
* Export scripts.
* MCP configuration.
* Documentation.

Classify each occurrence as:

* Historical documentation.
* Active configuration.
* Generated cache.
* Build dependency.
* Broken runtime reference.

Modify only references that actually require migration.
12. Development dependency verification
Verify installed versions and functionality of:

* Git.
* Git LFS.
* Godot.
* Godot export templates.
* Visual Studio Build Tools.
* MSVC.
* Windows SDK.
* CMake.
* SCons.
* Python.
* Node.js.
* npm.
* PowerShell.
* Claude Code or the existing Claude development environment.
* Forma.
* Forma MCP.
* Godot MCP.
* Material Maker.
* Krita.

Install missing required dependencies only after verifying compatibility and installation permissions.
Prefer official installation sources.
Use the project's existing pinned versions where practical.
Do not automatically upgrade every dependency to the newest version.
13. Godot environment
Locate the actual Godot executable.
The historical project used Godot 4.7.2.
Verify the engine version required by the migrated repository.
Check:

* Engine launch.
* Project recognition.
* Headless launch.
* Script parsing.
* Asset import.
* Native extension loading.
* Rendering backend.
* Export presets.
* Export templates.

If the server lacks suitable GPU support, prioritize headless testing.
Do not switch the entire game to a different renderer merely to make the development server convenient.
A temporary compatibility configuration may be used for appropriate tests if clearly isolated and documented.
14. Native compiler environment
Verify the actual MSVC toolchain.
Compile a minimal native test.
Verify:

* C17 support.
* C++ compiler support.
* Windows SDK headers.
* Linker availability.
* Debug configuration.
* Release configuration.
* CMake generator.
* SCons toolchain discovery.

Locate and repair stale CMake caches that reference the old computer.
Rebuild generated native libraries rather than trusting migrated binaries.
15. Native simulation verification
Run the applicable native test suites.
Cover:

* Mechanical simulation.
* Energy accounting.
* Thermal simulation.
* Fluid simulation.
* Electrical simulation.
* Circuit solver.
* Electromechanical coupling.
* Save compatibility where applicable.

Record actual command, exit code, test counts and duration.
A process exiting successfully does not automatically mean every test passed.
Inspect test summaries and failure output.
16. GDExtension verification
Verify that the newly compiled extension:

* Matches the target architecture.
* Loads in Godot.
* Exposes required native methods.
* Resolves required runtime libraries.
* Passes integration tests.
* Works in Debug and Release.

Detect obsolete binaries from the previous workstation.
17. Claude environment
Inspect the actual Claude installation and development workflow.
Verify:

* Project access.
* Terminal execution.
* File modification permissions.
* Repository discovery.
* Authentication.
* Available model access.
* Ponytail availability.
* Existing project instructions.
* MCP discovery.

Do not copy passwords, browser session cookies or API keys from the previous computer.
Use legitimate authentication procedures.
Never write credentials into project documentation or Git-tracked files.
18. MCP migration
Inventory the existing MCP configuration.
Recover and verify approved integrations:

* Forma MCP.
* Godot MCP.
* Filesystem MCP if required.
* GitHub MCP if configured.
* Context7 if configured.
* CodePawl Free 3D Assets if available.
* Shep MCP if available.
* Obsidian integration if available.

Update obsolete local executable paths.
Preserve unrelated existing MCP settings.
Test each available MCP using a minimal real operation.
Do not report a connector as working solely because it appears in configuration.
19. Asset pipeline
Verify:

* Forma source assets.
* GLB/glTF files.
* Mesh imports.
* Textures.
* Materials.
* Shaders.
* Audio assets.
* Item icons.
* Asset provenance.
* Git LFS tracking.

Where graphics capabilities permit, generate or import a small test asset using the approved pipeline.
Do not introduce Blender as a replacement.
20. Save migration
Locate existing Godot user-data directories.
Do not assume save files are inside the Git repository.
Identify migrated worlds, settings and player data.
Back up saves before any migration.
Test copies of historical worlds.
Never overwrite the only surviving Founder save.
Verify:

* World discovery.
* Save schema compatibility.
* Inventory persistence.
* Construction persistence.
* Machine state.
* Fluid state.
* Electrical state.
* Research progression.
* Blueprint persistence.

21. Production checkpoint recovery
Locate and read:

* Era II production directive.
* Era II functional audit directive.
* Era III DIRECTIVE.md.
* Era III CHECKPOINT.md.
* Factory Gameplay Review Directive.
* Defect ledgers.
* Latest release reports.
* Latest test logs.
* Latest GitBook source.

The previous reported checkpoint was:
Era II v0.4.0:

* Survival phase 7 passed.
* Survival phase 8 had one unresolved blueprint failure.
* The test script ordering was modified but not retested.
* Survival phase 9 remained unverified.
* Final regression, benchmark, export and executable verification were incomplete.

Era III v0.5.0:

* Native circuit core implemented.
* Circuit gameplay layer implemented in part.
* Approximately 150 content definitions registered.
* Seven research stages registered.
* Terminal interactions incomplete.
* Circuit boards incomplete.
* Railway incomplete.
* Models and icons incomplete.
* test_items.gd exceeded its previous 100-second timeout.

Treat these as historical reports, not current facts.
Discover the actual current state.
Do not repeat completed work unnecessarily.
22. Existing production blocker recovery
If still applicable, resolve:

1. Era II survival phase 8.
2. Blueprint reconstruction.
3. Era II survival phase 9.
4. Save/load errors.
5. Full Era II regression.
6. Era II benchmark.
7. Era II Windows export.
8. Actual executable validation.
9. Integration of final Era II changes into Era III.
10. Era III item-test timeout.
11. Era III remaining mandatory development.

Do not start Era IV implementation on an unverified electrical foundation.
23. Test timeout investigation
Investigate test_items.gd if the timeout remains unresolved.
Determine whether it is:

* Slow execution.
* Deadlock.
* Infinite loop.
* Excessive registry processing.
* Repeated asset loading.
* Native integration issue.
* Process termination failure.
* Server hardware limitation.

Add diagnostic timing where justified.
Do not simply increase the timeout and declare the issue solved.
24. Server-specific performance
Establish a hardware-specific baseline.
Measure:

* Native compilation duration.
* Godot startup duration.
* Headless test duration.
* CPU usage.
* Peak RAM usage.
* Disk usage.
* Native solver timing.
* Asset import timing.

Limit build parallelism according to available memory.
Avoid launching unnecessary GUI applications.
Do not assume that the previous RTX 5060 laptop benchmark is directly comparable to this server.
25. Persistent development operation
Configure a reliable development workflow that does not require the Founder's laptop to remain powered on.
Inspect:

* Server power settings.
* Sleep behavior.
* Hibernation.
* Remote access.
* Session persistence.
* Network reconnect behavior.
* Process persistence.
* Available scheduling facilities.

Keep security protections enabled.
Do not expose remote desktop directly to the public internet.
Do not create unrestricted unattended agents.
Do not bypass authentication or AI usage limits.
Do not automatically resume a sensitive operation without the required approval.
Use explicit task queues, logs and checkpoints for authorized development tasks.
26. Server workload strategy
Prioritize:

* Claude-assisted coding.
* Native compilation.
* Headless Godot.
* Automated QA.
* Git operations.
* Documentation.
* Simulation benchmarks.
* Release preparation.

Use graphical testing only when the hardware and remote session support it.
Classify unavailable rendering or interactive testing as NOT VERIFIED.
Arrange separate visual validation when required rather than fabricating results.
27. Migration scripts
Create reusable scripts where appropriate:

* `scripts/server/check_environment.ps1`
* `scripts/server/setup_environment.ps1`
* `scripts/server/verify_migration.ps1`
* `scripts/server/build_native.ps1`
* `scripts/server/run_tests.ps1`
* `scripts/server/backup_workspace.ps1`

Requirements:

* Safe to run repeatedly.
* Correct handling of spaces in paths.
* Clear exit codes.
* Readable diagnostic output.
* No embedded credentials.
* No destructive default behavior.
* No unnecessary reinstallation.
* No automatic external publishing.

The verification script must distinguish missing dependencies from functional failures.
28. Required migration documents
Create:

* `docs/migration/SERVER_ENVIRONMENT_REPORT.md`
* `docs/migration/MIGRATION_INVENTORY.md`
* `docs/migration/GIT_WORKTREE_RECOVERY.md`
* `docs/migration/DEPENDENCY_REPORT.md`
* `docs/migration/ONEDRIVE_RISK_REPORT.md`
* `docs/migration/MCP_CONFIGURATION_REPORT.md`
* `docs/migration/NATIVE_BUILD_REPORT.md`
* `docs/migration/SAVE_MIGRATION_REPORT.md`
* `docs/migration/SERVER_PERFORMANCE_BASELINE.md`
* `docs/migration/PRODUCTION_CONTINUITY.md`
* `docs/migration/MIGRATION_CHECKPOINT.md`

29. Migration acceptance criteria
Migration may be classified as verified only when:

* Canonical source files are accessible locally.
* Git repository integrity is established.
* Required branches are recovered.
* Native code compiles.
* Godot loads the project.
* GDExtension loads.
* Relevant baseline tests execute.
* Required assets are accessible.
* Development checkpoints are recovered.
* Save backups exist where saves are available.
* Critical dependency paths no longer reference the previous PC.
* No known migrated source changes have been discarded.

Document every remaining limitation.
30. Final report and handoff
Write the final migration report in Indonesian.
Include:

* Server specifications.
* Actual canonical project path.
* Git branches and commits.
* Recovered worktrees.
* Missing files.
* Dependencies installed.
* Dependencies already available.
* Repaired paths.
* MCP availability.
* Native test results.
* Godot test results.
* Save migration status.
* Era II actual status.
* Era III actual status.
* Known limitations.
* Next development task.

Use one classification:
MIGRATION VERIFIED.
MIGRATION VERIFIED FOR HEADLESS DEVELOPMENT ONLY.
MIGRATION PARTIALLY VERIFIED.
MIGRATION BLOCKED.
After migration verification, resume the existing production checkpoint.
Complete all outstanding mandatory Era II and Era III release requirements before initiating the Era IV production implementation.
Do not claim that migration succeeded merely because the directory opens.
IZO LABS — ENTELECHY
END OF SERVER MIGRATION DIRECTIVE.
