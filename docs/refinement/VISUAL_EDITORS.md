# Visual editors

The text of a program stays the program. Every editor here rewrites single lines of that text, so drawing, text, tests, saving and loading can not drift apart, and what an editor can not draw is still there.

| Editor | Where | What it does |
|---|---|---|
| Ladder | controller, page "Ladder" | contacts, branches, coils, timers and counters set with the mouse; an open place is drawn, but can not be loaded |
| Function blocks | controller, page "Blocks" | the same rungs as blocks with wires |
| Structured text | controller, page "Text", first word `PROGRAM` | a documented part of the language, on the same runtime as the lines |
| Operator screen | panel, "Arrange this screen" | shows, lamps, bars and trends are moved and sized on a grid of 12 x 10; only the look changes, so the controller need not stop |
| Teaching a robot | robot, page "Teach" | places seen from above and from the side, what the arm can reach and why not, a preview without moving the real arm |
| Parts and jobs | plans, "The drawing" and "The way of the tool" | the part with its measures, the blank and every step of the job; at a machine tool the step it is at |

## Structured text that is understood

`PROGRAM ... END_PROGRAM`, `VAR`, `VAR RETAIN`, `BOOL`, `INT`, `DINT`, `ARRAY [1..n] OF INT`, places `%IX %QX %IW %QW`, `IF ELSIF ELSE`, `CASE`, `FOR ... TO ... BY` between fixed numbers, `TON TOF TP CTU CTD`, `AND OR NOT MOD MIN MAX ABS RISE FALL`. Lines with `#` are those of the panel, the cable and the alarms.

Limits: 256 rounds of a loop, 1500 rungs after unrolling. Left out: `WHILE`, `REPEAT`, `EXIT`, `XOR`, `REAL`, `STRING`, own functions and types. Numbers are whole. A program that is written in structured text is not turned back into rungs.

No program can read files, reach the network or start anything on the computer: all of them become orders of one small machine with a fixed budget for each round.
