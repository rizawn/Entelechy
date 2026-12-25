# Native build | 2026-12-25

`native\build.cmd`, exit code 0, 31 s from nothing. MSVC 19.29.30159 x64, `/std:c17`, `/W4 /WX`, static runtime. The compiler, the generator and the build folder are new; no cache or library of the old PC was there to be reused.

| Test | Debug | Release | Covers |
|---|---|---|---|
| mechanics | 0.21 s | 0.08 s | shafts, gears, energy |
| network | 1.43 s | 0.90 s | mechanical networks, sources, motors |
| plant | 0.45 s | 0.37 s | water, steam, boilers, fire |
| circuit | 1.01 s | 0.15 s | electrical solver, AC and DC |
| train | 0.18 s | 0.08 s | railway |
| godot import | 7.56 s | 7.47 s | the library loads in the editor |
| godot runtime | 0.36 s | 0.41 s | classes and methods of the bridge |
| **Passed** | **7 of 7** | **7 of 7** | |

The unit tests count as passed only when their own summary says "0 failed".

The early validation project, `tests/validation/native/build.cmd`: 3 of 3 in Debug and Release.

Library installed to `entelechy/bin/mechanical_bridge.dll`, x64, 153 088 bytes, SHA-256 `D78BD29BF33625620439785721374BCB3F8A5B521EF0B5A7609C4BAC19F1B61A`. It depends on `KERNEL32.dll` only, so nothing has to be installed beside it.

While writing `build_native.ps1` its first version said "ALL OK" after a failed compile: `cmd` loses the exit code of `exit /b` behind `||`. It now also asks for a file that is written only after the last test. Proven with the build that failed.
