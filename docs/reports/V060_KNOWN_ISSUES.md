# Known issues | 0.6.0

**Not done**
- An operating system, files, colour or sound for the computer. No radio and no variable capacitor, which only a radio would use.
- The bench has no undo. Taking a part off gives it back.
- A plan (blueprint) does not take rails and trains along.
- From earlier versions: dams, reservoirs and pumped storage; steam locomotives, passenger cars, timetables, a built-in block system; steel ladder, pipe rack, cable support, ventilation opening, conveyor support frame, steam flow meter.

**Not proven**
- No person has played or listened to this version. Pace, difficulty, comfort and sound are unknown. All play is scripted, moves the player instead of walking, and runs machine time faster than real time.
- This version ran on one PC only: Core i7-1165G7 with Iris Xe, Windows 11, Vulkan. It was never started on the RTX 5060 or on AMD graphics. No temperature or power draw measured.
- The electronics were compared with circuits worked out by hand, not with a professional circuit simulator.
- What the survival play used and what was used in tests only is listed in `V060_FULL_ITEM_AUDIT.md`.

**Limits of the electronics**
- No noise, no change with temperature, no capacitance of junctions, no length of wires. A transistor is one simple model with rounded figures.
- A board gets a limited number of solutions for each tenth of a second. One that swings too fast runs behind and says so.
- A board and the power network are worked out by turns, ten times a second. A signal needs one or two tenths of a second from one housing to the next. Fast signals belong on one board.
- Two boards that share a signal need a wire between their minus posts as well, as in life. The game does not say so when it is missing.
- The processor of a computer is not worked out gate by gate. The player builds its parts from gates as tasks; the machine runs instructions.
- Chips and wafers are made with abstract recipes. They do not describe a real process, on purpose.

**Still open from earlier versions**
- Current of the power network is a steady state: no sparks, harmonics or inrush. Alternators on one line count as in phase.
- Loops of shafts are refused. Water and steam have no pipe friction. Boilers do not explode. Trains do not derail.
- Goods that an arm moves from crate to crate count again for the goal "products put into crates" (D-010).
- The bag has 36 places and there are now 768 kinds of things. Build large crates early.
- The build preview and the panel show the speed of the river for the waterwheel only. While riding the train, the prompt still asks to put the locomotive on the rails.
- English only, no gamepad, no progress for the time the game was closed. The first load after installing takes about 20 s.
- Frame rates on integrated graphics: `V060_PERFORMANCE_REPORT.md`.
