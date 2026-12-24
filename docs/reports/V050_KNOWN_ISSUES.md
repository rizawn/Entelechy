# Known issues | 0.5.0

**Not done**
- Dams, reservoirs and pumped storage: all lakes share one water level. Water power comes from rivers only.
- Steam locomotives, passenger cars, timetables, a built-in block system. A signal shows what the contacts wired to it say.
- A plan (blueprint) does not take rails and trains along.
- A free editor for machines of one's own.
- Steel ladder, pipe rack, cable support, ventilation opening, conveyor support frame, steam flow meter (asked for in Era II).

**Not finished before the release**
- The exported game was not yet tested (steps 81 to 88 of the survival acceptance).

**Not proven**
- No person has played or listened to this version. Pace, difficulty, comfort and sound are unknown. All play is scripted, moves the player instead of walking, and runs machine time faster than real time.
- 49 of the 95 placeable pieces of Era III and 15 of its 73 other things were used in tests only, not in the survival play. List in `V050_FULL_ITEM_AUDIT.md`.
- Two PCs, both with Windows 11: Ryzen AI 7 350 with RTX 5060 Laptop, and Core i7-1165G7 with Iris Xe. The first has only run the game with Direct3D 12, the second is the only one on which Vulkan, the present setting, was tried. AMD graphics untested. No temperature or power draw measured. The native core and the headless tests also pass on Linux; the game is not offered there.
- The played world ran at 5.69 ms a frame on High in one run and at 11.53 ms in another. The cause was not traced.
- The solver was compared with circuits worked out by hand and with its own balance of watts, not with a professional circuit simulator.

**Limits of the electrical model**
- Current is worked out ten times a second as a steady state. There are no switching sparks, harmonics or inrush currents.
- Alternators on one line count as in phase; they join only in step. There is no load angle.
- No earth faults and no electric shock. The earth rod is a building rule for 3300 V.
- Trains do not derail. A train does not see a wagon that stands on the other branch of a switch.
- Era III is seven stages in a row.

**Small faults that were seen and left**
- The build preview and the panel show the speed of the river for the waterwheel only, not for the river turbine.
- The text of the electric inserter says a third of the power of a steam arm. By the data it is about half, 120 W against 250 W.
- While riding the train, the prompt still asks to put the locomotive on the rails.
- The dots of the posts hide small components on a board. The upper hoops of the industrial tank stand in the air. The box of the graph can stay empty.
- More about these pictures in `V050_VISUAL_VALIDATION.md`.

**Still open from earlier versions**
- Loops of shafts are refused. Water and steam have no pipe friction. Boilers do not explode.
- Goods that an arm moves from crate to crate count again for the goal "products put into crates" (D-010).
- The bag has 36 places and there are now 576 kinds of things. Build large crates early.
- On integrated graphics (Iris Xe) 1000 electrical machines in view run at 21 frames a second with the Laptop preset and 13 on High. On the RTX 5060 the frame rate falls above about 1000 machines. See the performance report. The first load after installing takes about 20 s.
- English only, no gamepad, no progress for the time the game was closed.
