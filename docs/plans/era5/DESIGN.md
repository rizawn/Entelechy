# Era V, how it is built

Working notes for 0.7.0. The directive is `DIRECTIVE.md`. Drafted while 0.6.0 is being closed; the branch `dev/v0.7.0-materials-circuits` starts from the release commit of 0.6.0.

## What is there already (0.6.0) and stays

Solver (`analog.c`, `digital.c`, `route.c`, `computer.c`), breadboards, boards that a player designs, chips of one's own, programs, housings with 12 screws and 4 relay contacts, sensors, data cable, plans of a factory. None of it is rebuilt.

## One truth: the sheet

A **sheet** is the drawing of a circuit. Connectivity is a net name at each pin; position, turning and lines are only looks.

    sheet:  {parts: [{k, set, x, y, r, n: {pin: net}, text, on, bits, id}], ports: [{n, d: in|out|io, s: screw or 0, x, y}]}
    k: a component of ElParts, a gate ("g:nand" ...), or a module ("m:<design or BP id>", rev, v: {parameter: value})

- `SheetFlat.of(sheet)` opens all modules, packs gates into real chips (four NAND to an `ic_nand`), and gives parts with nodes. The solver, the board, the bill of materials and the breadboard all take this one list.
- Fingerprint: SHA-256 of the flat list with nets renamed in order of appearance. Moving parts does not change it, another value does.
- Limits: 200 parts on a sheet, 400 after opening, 8 levels, 64 ports, 12 screws for a board.

## Text form

`name kind[:value] pin=net ...`, one part a line, `@i<n` repeats a line. Official blueprints are written in it (`blueprint_book*.gd`), docs show it, tests use it. New families for 0.7.5 are data, no code.

## Designs in the world

`session.designs` gets the kind `sheet`:

    {kind: "sheet", name, cat, of, note, tags, fav, used, sheet, tests, revs: [{n, fp, sheet, tests, result}]}

- A draft may be wrong. **Verify** checks structure, electricity and the tests, and freezes a revision. Changing the draft leaves the revision as it is.
- A board made of a revision is a design of the kind `board` with `from`, `rev`, `fp`. Its copper never changes, so a made board keeps its behaviour. A new revision gives a new board.
- Modules name the revision they use. What is in use cannot be deleted.
- Categories: circuit, logic, module, board, firmware, control system, factory. The last two are plans (`Blueprints`), firmware is a program.
- Export and import: one JSON file with the designs it needs, in `user://exchange`. Checked by the same reader as a save. Tests are written in a tiny language of their own, never in a language that could run anything.

## Tests of a circuit

- Table: `Y = !(A & B)` for all inputs up to 10 bits, a random choice above that.
- Steps: `D=1 CLK^ Q?1 wait:0.5 off on A=~ V?>0.7`.
- Run by `SheetBench` on the solver that also runs the board in the world.

## Things in the world

| New | What it is |
|---|---|
| Design desk | drawing, testing, library; no components needed |
| Industrial electronics assembler | takes an order: board, revision, how many; needs every material |
| Component feeder | store beside a placer or assembler, hands over without an arm |
| Control rack | four boards on one backplane, each line of each board can be taken off it |
| Machine interface | stands against a machine: ENABLE, STOP in; RUN, FAULT, INPUT, SPACE, DONE out; switch AUTO, HAND, OFF |
| Item reader | on a belt: PIECE, MOVE, and which of three chosen things it is |
| Route gate | belt with three ways out, chosen by two signals, tells which way has room |
| Operator panel | four keys, four lamps |
| Terminal strip | joins signal wires |
| Bus cable | four signals and minus in one cable |

STOP beats ENABLE, OFF beats both, and no signal can start what has no power, no material or no room.

## Materials

Tar and charcoal give a precursor, that gives pellets, those give flexible, rigid, insulating and heat-proof polymer. Resin the same way. Glass is spun and woven, cloth and resin make four kinds of board; each kind has a largest size, layers and watts it stands. No real substances, amounts or temperatures.

## Stages 36 to 42

Materials; logic from NAND; circuit design; board engineering; logic systems; industrial control; industrial intelligence.
