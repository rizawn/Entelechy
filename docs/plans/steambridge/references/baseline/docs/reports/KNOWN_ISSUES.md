# Known issues | 0.3.5
- Not yet played or listened to by a person. All checks are scripts.
- Not built: blueprints, research bench, optional challenges, manufacturing quality, inclined conveyors, gable walls.
- One power source per network; loops are refused. Belts join parallel pulleys on one level only.
- Machines stand on the ground or on a foundation, not on upper floors.
- Above about 1000 machine components in view the frame rate falls below 70 FPS on the test PC. Changing a line that large causes a hitch of about 0.1 s.
- Trees and rocks do not stop the walker, only walls and other building pieces do. The camera eye passes through leaves.
- The world map shows forests only when zoomed in. A tree felled in this session can still show as a distant impostor from more than 500 m away.
- Roof ridges do not turn by themselves; rotate them along the roof with R.
- Hands jitter far from the start (beyond roughly 20 to 100 km). No origin shifting.
- Rivers exist only in worlds created with 0.3.0 or later. Their banks look stepped from 500 m up.
- From 60 km up, the finer terrain in the middle is faintly visible as a square.
- No progress for the time the game was closed.
- All machine, tool, water and interface sounds are synthesised and checked by level and event, not by ear.
- Tested on one PC (Ryzen AI 7 350, RTX 5060 Laptop). Integrated and AMD graphics are untested. English only, no gamepad.

# Known issues | 0.3.0
- One save slot. One power source per network; loops are refused. Belts join parallel pulleys on one level only.
- Above about 500 machines in view the frame rate falls (1000: about 30 FPS on the test PC). Changing a line that large causes a short hitch.
- Rivers exist only in worlds created with 0.3.0. Their banks look stepped from 500 m up, and from 10 km they are thin lines.
- From 60 km up, the finer terrain in the middle is faintly visible as a square.
- Bushes cannot be cleared; build beside them.
- No stairs or ramps. No progress for the time the game was closed.
- Hands are detached or jitter at extreme coordinates (seen at 2,000 km). No origin shifting.
- The camera eye passes through leaves; trees and rocks do not stop the walker.
- All machine, tool and water sounds are synthesised and have been checked by level and event, not by ear.
- A tree felled in this session can still show as a distant impostor from more than 500 m away.
- Tested on one PC (Ryzen AI 7 350, RTX 5060 Laptop). Integrated and AMD graphics are untested.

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
