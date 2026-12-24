# Known issues | 0.5.0

**Not done**
- Dams, reservoirs and pumped storage: all lakes share one water level. Water power comes from rivers only.
- Steam locomotives, passenger cars, timetables, a built-in block system. A signal shows what the contacts wired to it say.
- A plan (blueprint) does not take rails and trains along.
- A free editor for machines of one's own.
- Steel ladder, pipe rack, cable support, ventilation opening, conveyor support frame, steam flow meter (asked for in Era II).

**Not proven**
- No person has played or listened to this version. Pace, difficulty, comfort and sound are unknown. All play is scripted, moves the player instead of walking, and runs machine time faster than real time.
- One PC (Ryzen AI 7 350, RTX 5060 Laptop, Windows 11). Integrated and AMD graphics untested. No temperatures measured.
- The solver was compared with circuits worked out by hand and with its own balance of watts, not with a professional circuit simulator.

**Limits of the electrical model**
- Current is worked out ten times a second as a steady state. There are no switching sparks, harmonics or inrush currents.
- Alternators on one line count as in phase; they join only in step. There is no load angle.
- No earth faults and no electric shock. The earth rod is a building rule for 3300 V.
- Trains do not derail. A train does not see a wagon that stands on the other branch of a switch.
- Era III is seven stages in a row.

**Still open from earlier versions**
- Loops of shafts are refused. Water and steam have no pipe friction. Boilers do not explode.
- Goods that an arm moves from crate to crate count again for the goal "products put into crates" (D-010).
- The bag has 36 places and there are now 576 kinds of things. Build large crates early.
- Above about 1000 machines in view the frame rate falls, see the performance report. The first load after installing takes about 20 s.
- English only, no gamepad, no progress for the time the game was closed.
