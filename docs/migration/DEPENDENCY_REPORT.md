# Dependencies | 2026-12-25

| Tool | Here | On the old PC | Checked by |
|---|---|---|---|
| Git / LFS | 2.51.0 / 3.7.0 | 2.45.1 / 3.5.1 | fsck of both |
| Godot | 4.7.2 stable, signed; SHA-512 of the download equals the official list | 4.7.2 | import, tests, window, export |
| Export templates | 4.7.2, **installed now** | 4.7.2 | SHA-512 equals the official list; release export |
| MSVC | Build Tools 2019, 19.29.30159 | 19.50 | C17 and C++17, Debug and Release, no warning at /W4 /WX |
| Windows SDK | 10.0.19041 | 26100 | compiles. It has no `stdalign.h`; the project does not use it |
| CMake | 4.0.2, the one inside CLion | 4.5.1 | build. The copy in Build Tools is 3.20, too old for the project (3.25) |
| Ninja | 1.12.1, the one inside CLion | from MinGW | build |
| Python | 3.13.7 | 3.14.6 | Forma script |
| Node.js / npm | 22.19.0 / 10.9.3 | 24.13.0 / 11.6.2 | Forma |
| Forma | `forma-3d` 0.4.6 through npx | through npx | model `wood` baked: **byte for byte the file in the repository** |
| PowerShell | 5.1 | not recorded | the scripts are written for it |
| SCons | not installed | 4.11.1 | not needed: the project has no SCons file |
| Krita, Material Maker | not installed | 5.3.5, 1.8, never used for authoring | not needed by any script |

Installed in this migration: the export templates, nothing else. Only the four files for Windows x64 and `version.txt` were unpacked, 203 MB. The downloaded archive (1.28 GB) is in `C:\IzoLabs\EntelechyCache\downloads` and can be deleted.

CMake and Ninja live inside CLion. If CLion is removed or its version changes, `common.ps1` looks for other ones; Kitware's CMake in `Program Files` is found first.

## Old paths

| Where | Kind | Done |
|---|---|---|
| `native/build.cmd` | build dependency: user folder, Visual Studio 18, `C:\mingw64` | calls `scripts/server/build_native.ps1`, which looks the tools up. Same use as before |
| `tests/validation/native/build.cmd` | the same | the same |
| `docs/plans/era2/DIRECTIVE.md`, `era3/DIRECTIVE.md`, `steambridge/MASTER_PROMPT.md` | historical documents | left as they are |

No old path is left in a script, a setting or a Godot file. One compiler option was added in `tests/validation/native/CMakeLists.txt`: MSVC 19.29 warns about a comparison of two constants that newer versions let pass.
