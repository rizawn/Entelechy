# Survival acceptance | 0.6.0

The 74 steps of the directive (sections 209 to 216). Played by script, not by a person: `entelechy/tests/era4_check.gd` and `era4_control.gd`, on 2026-12-25, without a window. The world is the one the Era III play ended with. It was begun empty, seed 42, and played from the first stone through Era I, 1.5, II and III by `career_check.gd`, `bridge_check.gd`, `era2_check.gd`, `era3_check.gd` and `era3_grid.gd`.

The script moves the player instead of walking and lets machine time run faster than the clock on the wall. It digs, processes, casts and crafts every piece, and it clicks the same pages a player clicks. Nothing is given, creative mode is never on.

| Phase | Checks | Machine time | Log |
|---|---|---|---|
| 1 Semiconductors | 20 of 20 | 8066 s | `p1.txt` |
| 2 Analog, 3 Laboratory, 4 Logic | all | with phase 5 in one log | `p2.txt` |
| 5 Boards and chips | all of the stage, in three attempts, see below | 16 944 s | `p5.txt`, `p5b.txt` |
| 6 Computer | 10 of 10 | 4505 s | `p6.txt` |
| 7 Control everywhere | all of the stage, expansion repeated in phase 8 | | `p7.txt` |
| 8 Expansion, plan, power cut | 16 of 16 | 14 753 s | `p8b.txt` |
| 9 A new process that only loads | 7 of 7 | 286 s | `p9b.txt` |

Logs: `C:\IzoLabs\EntelechyCache\qa\era4` and `era4b` on the build PC. They are not in Git.

| Step | Result | Evidence |
|---|---|---|
| 1 to 4 Sand, quartz, silicon, refined silicon | done | phase 1: 12 quartz powder out of washed sand; the furnace took up to 6669 W and never saw less than 232 V |
| 5 Wafers | done | phase 1: 8 wafers sawn from one crystal |
| 6 to 8 Parts, diodes, transistors | done | phase 1: 8 rectifier diodes, 8 transistors |
| 9 Parts made by machine | done | phase 8: the electronics assembler made 180 resistors in 350 s between two crates, no hand on them. A pump controller let it go when the crate was full and started it again when there was room |
| 10 Passive parts | done | phase 2: resistors, capacitors, thermistor for the circuits below |
| 11 Regulated supply | done | phase 2: 12 V alternating in, 9.00 V steady out, 9 parts and 20 wires |
| 12, 13 A transistor circuit, measured | done | phase 2: amplifier, 0.40 V at the generator, 1.74 V at the collector, read off the oscilloscope |
| 14, 15 A sensor, a number out of volts | done | phase 2: 4.00 V from the thermistor, the lamps show 0111 |
| 16 to 19 Workbench, breadboard, parts, a circuit that works | done | phase 2: lamp at 15.6 mA and 9.00 V |
| 20 Find a fault | done | phase 3: a lamp put in the wrong way round; the bench names it: "Light-emitting diode 2 is the wrong way round: current goes in at A" |
| 21 Keep the circuit | done | phase 3: 1 design in the library |
| 22, 23 NOT from a transistor, basic gates | done | phase 4 |
| 24 to 26 Half adder, full adder, four bits | done | phase 4: the adder of four bits is a chip of the player's own design |
| 27 to 29 Register, counter, figures | done | phase 4: figures seen on the display 3 4 5 6 7 8 9 0 1 2 |
| 30 to 33 Blank, design, rules | done | phase 5: 6 parts, 0 faults |
| 34 to 36 Made, assembled, at work | done | phase 5: etched, drilled and soldered by hand; in the housing its relay makes a lamp flash, 55 W and 0 W |
| 37 A chip | done | phase 5: from a patterned wafer to a tested chip; one chip of the player's own does what three did |
| 38 Boards again and again | done | phase 5: 3 boards through printer, drill, finisher, placer, oven, tester |
| 39 to 45 Processor, memories, motherboard, computer | done | phase 6 |
| 46 to 50 Current, start, program, result | done | phase 6: the screen says `1+..+10=055` after 117 instructions |
| 51 to 55 Controller, sensor, contact, pump | done | phase 7: the tank is 41 % full, 4.3 V at the sensor, the program reads it |
| 56, 57 A program works a machine | done | phase 7: pump on at 34 l, off at 187 l after 120 s; 10 switchings |
| 58 to 60 Data cable, station, real measurements | done | phase 7: the screen says 61 %, 97 %, 176 °C; at the boiler it is 60.7 %, 96.8 %, 177.0 °C |
| 61 Tank filled by itself | done | phases 7 and 9 |
| 62 Boiler watched | done | phase 7, still so after the power cut in phase 8 |
| 63 A production machine under control | done | phase 8, see step 9 |
| 64 Electronics made without a hand | done | phase 8, see step 9 |
| 65 More controllers | done | phase 8: 2 more, by machine |
| 66 Expanded with a plan | done | phase 8: 6 machines drawn as a plan and built a second time; the copy knew its recipe |
| 67 Power cut | done | phase 8: the computer goes dark and loses its data memory; with current again it starts from its program memory and computes `055` again; 4 programs kept; the station hears its controllers again |
| 68 Save | done | phase 8, 9: 369 machines, not one different after loading; stage, 3 designs, 4 programs the same |
| 69 to 74 The exported game: leave, start again, load, production, programs, water | passed: the end of this play and its state after phase 9 of Era III, each opened, played, saved, closed and opened again by the exe. The mines of the last world are worked out, so production was shown in the other one. `data/v060_exe.txt` |

## What failed on the way

The cause was found each time before a phase was played again. The logs of the failed attempts are kept beside the good ones.

| Attempt | What failed | Cause |
|---|---|---|
| Phase 5, first (`p2.txt`) | the finished board was "missing" when it should go into its housing | the game: a save forgot the newest design (D-026), repaired |
| Phase 5, third (`p5b.txt`), last part | parts for a computer | script: it had put the chips it needed next into a crate. Phase 6 was played by itself afterwards, 10 of 10 |
| Phase 7, first (`p7_try1.txt`) | the pump would not start | script: it took 120 l out of a tank of 187 l and waited for a level that is lower than what was left |
| Phase 7, second (`p7_try2.txt`) | the monitoring station heard nothing | script: it had put the hub for the data cable into a crate and wanted to place it from its hand |
| Phase 7, third (`p7.txt`), after the stage was done | the line of resistors had no current | script: sensor cable was to be made at an assembler that was cut off from the current at that moment. Played again as part of phase 8 |
| Phase 8, first (`p8.txt`) | a plan could not be built, no controller was made | script: its yard of crates grew over a machine at work and took its load along; it looked for goods in the machine that arms had already taken to the crates |

Phases 1 to 4 were played before D-026 to D-033 were repaired, phases 5 to 9 after D-026, phases 8 and 9 with everything but D-033, which changes one word on the screen. D-037, about the first tenth of a second after loading, was repaired after the play. The later repairs are covered by tests of their own and by the full run of all suites.

## What this does not show

That a person finds the way, enjoys it, or can read the screens. No person has played Era IV yet. The same script wrote the circuits, so it says nothing about how hard they are to think up.
