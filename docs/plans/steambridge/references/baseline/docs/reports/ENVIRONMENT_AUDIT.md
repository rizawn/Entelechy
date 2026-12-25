# 2026-12-22 | See TEST_REPORT for runtime evidence.

PASS Axiom version probes node -v v24.13.0, npm/npx -v 11.6.2, git --version 2.45.1, git lfs version 3.5.1. Version only. Forge reports Python 3.14.6 and SCons 4.11.1 in separate environments. NOT TESTED SCons compilation. PASS MSVC 19.50 SDK 26100, Kitware CMake/CTest 4.5.1 via native/build.cmd. FAIL MinGW cmake --version missing CMAKE_ROOT. Use Kitware absolute path.

NOT TESTED Krita 5.3.5 and Material Maker 1.8 authoring (Prism metadata only). OPTIONAL Terrain3D v1.1.0 per Oracle, no runtime test. godot-cpp absent locally, direct engine header used.
Windows 4.7.2 templates present at integration. Release export and external launch passed. See TEST_REPORT.
