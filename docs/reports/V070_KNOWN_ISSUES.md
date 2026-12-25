# Known issues | 0.7.0

**Not done**
- Two machines the plan named, a coating machine and an inspection station, are steps of the board finisher, the board tester and the industrial assembler instead (`V070_MATERIALS_AUDIT.md`).
- A drawing can have 200 parts, 400 when all modules in it are opened, 8 levels and 64 signals. A board has 12 screws and 4 relay contacts, and 100 parts, 160 on a reinforced one. Larger things need several boards in a rack.
- A plan (blueprint of a site) still leaves rails and trains out.
- What was put off in 0.6.0 stays put off: files, colour and sound of the computer, radio.

**Not proven**
- No person has played or listened to this version. All play is scripted, moves the player instead of walking, and runs machine time faster than real time.
- It ran on one PC only, with an Intel Iris Xe. It was never started on an NVIDIA or AMD card.
- No independent review has come in.

**Limits of the electronics**
- Those of 0.6.0: no noise, no change of parts with temperature, no length of wires, a limited number of solutions for each tenth of a second, one or two tenths of a second from one housing to the next.
- Boards that share a signal need a common minus. A bus cable has it inside; between single signal wires it has to be laid.
- How much heat a part stands depends on what the board is made of. The board itself does not get warm, and its neighbours do not warm it.
- A machine interface can only hold a machine. It cannot start one that has no power, material or room, and it does not replace a breaker, float or safety valve.
- A batch is counted by pieces that came out. A machine that makes several at once may end above the number that was set.

**Work with the library**
- A module inside a drawing keeps its revision until the player takes the newer one. That is on purpose: made boards must not change.
- A bare board keeps its copper. Taking the parts off gives them back, but the board can only become the same board again.
- Saves: format 8. 0.6.0 cannot open them.

**Still open from earlier versions:** the list in `V060_KNOWN_ISSUES.md`, under that heading.
