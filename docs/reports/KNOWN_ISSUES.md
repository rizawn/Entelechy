# Known issues | 0.2.0
- Hands are detached or jitter at extreme coordinates (seen at 2,000 km). No origin shifting.
- The camera eye passes through leaves; trees and rocks block walking by simple shapes only.
- From about 3 km up, the edge of the tree impostors is visible as a slightly darker square.
- Impact, step and machine sounds are synthesised, not recorded, and have been checked by level and event, not by ear.
- A tree felled in this session can still show as a distant impostor from more than 500 m away.
- Tested on one PC (Ryzen AI 7 350, RTX 5060 Laptop). Integrated and AMD graphics are untested.
- One save slot, straight chains only, one gearbox type. Machine angles restart on load.

# Known issues | 0.1.0
- QA-W observed duplicate interaction messages, a stale unsaved exit label after saving, zoom and pitch reset on Continue, and an unreliable static memory counter. Debug and crafting panels can overlap. Zoom is slow.
- Single slot. No migration across incompatible save versions. Straight chains only.
- Seed the extension list per README before first editor import to avoid a reported clean-import crash. Use Kitware CMake. GUT not verified, project tests use the custom runner.
- Local evaluation only. Asset license selection and distribution notices pending. No cross-hardware validation.


## RC1 | 2026-12-22 (supersedes earlier status)
Internal use only. Asset terms await Founder confirmation before external distribution. One save slot, straight chains, simplified resistance and low-poly art. Visual angles restart on load. Hover can lag one click. Debug text can hide in small windows. Missing DLL blocks play but may still give process exit 0. No long soak or second PC test.
