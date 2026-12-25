# Relays and control

A contact part has poles `[common, closed when worked, closed at rest]` and one drive:

| Drive | Worked by |
|---|---|
| hand | a click, stays |
| push | a click, falls back |
| trip | its own heat |
| sense | the machine beside it (`Sensors`) |
| coil | volts between its coil posts |

Coils pull at their pick share of the rated volts and let go at their drop share, with a delay for time relays and load shedders. A latching relay has a second coil.

**One step a move.** Contacts move once in each electrical step, after the circuit was solved with the old positions. A circuit that opens its own coil therefore buzzes ten times a second at most, like the real thing, and cannot hang the game.

**Boards.** Workstation (40 components) and cabinet (24). Components and wires are kept in `board: {parts, wires}` of the building, read back strictly (`building_io.gd`), and copied by blueprints. The strip at the lower edge joins the board to the cables outside.

No programs are stored or run anywhere. Logic is wiring.
