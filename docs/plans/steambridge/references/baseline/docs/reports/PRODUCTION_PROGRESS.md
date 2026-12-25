# Genesis board | 2026-12-22
Done: Windows prototype, native motion, 78 gameplay tests, input-driven survival run, save recovery and evidence.
Review: owner asset terms before any public release.
Ready: UI fixes listed in KNOWN_ISSUES.
In Progress: none.
Blocked: public distribution pending approval and notices.
Backlog: GUT, bridge source split, additional hardware profiling.
Directive 01 reopened. See INTEGRATION_REPORT.md. F1 native lifecycle, A1 gameplay, P1 UI, O1 research. Axiom owns canonical integration. Next compare build/continuation/{atlas,prism} against baseline/entelechy, then run native/build.cmd and integrated tests before packaging.

RC1, 22 Dec 2026 02:41 WIB. Axiom merged 23 changed GDScripts from isolated A1 and P1 after baseline comparison. F1 required no C++ changes. Native build exit 0, Debug and Release 3/3 each. Canonical import, run_tests 102/102, visual_check 100/100, windowed --print-fps --smoke 75/75 and Windows release export all exited 0. Evidence build/rc1 including 18 shots. Release DLL matches native Release SHA256 BDC2E0F2BACE1005E380C268FB7B30522C1B5BEC77C9463B5F7FD4BD4FD0D4B8. EXE FF9941FA39855945A59CC99C0147224159A1CC55EEA62366F793EC0CC17E2B51. Copied EXE and DLL to build/rc1/clean. Headless startup confirmed native registration. Separate missing DLL copy logs error despite exit 0. Godot notices downloaded from official 4.7.2-stable tag. No public asset terms approved.
Next Axiom read build/rc1/smoke.log, check fresh A2 input evidence, measure traversal, construction and save/load costs, finish Directive 01 section 22 docs, package notes, manifest and ZIP under builds/windows, verify hashes and attach. Do not re-export unchanged code or start next version.


## RC1 | 2026-12-22 (supersedes earlier status)
Done: RC1 integration, export, input QA and profiling. Review: Founder playtest. Blocked: external distribution. Next: see RELEASE_READINESS. No 0.2 work started.
