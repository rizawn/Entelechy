# Boards from drawings

`SheetDesigns.board` makes a board design of a revision: the same parts, the same nets, nothing placed. From there on the page of Era IV works on it (`pcb.gd`, `core/src/route.c`), with more sizes and kinds of board. See [PCB_MANUFACTURING](PCB_MANUFACTURING.md) for places, copper and rules.

## Before

`board_fault` says no when a port has no screw (a board has 12 and the supply), when something in the drawing stands beside a board and not on it, or when there are more parts than the largest board holds.

## After

Three looks before "Release for making" is open:

1. **Rules** of the board: room, distances, no net in pieces, no two joined, nothing off the edge.
2. **Against the drawing** (`compare_board`): every part and every pin, worked out from the copper. It names the pin that is joined otherwise.
3. **Its tests on the copper** (`test_board`): the tests of the revision run once more, but the nets now come from the copper (`Pcb.nodes`) and not from the drawing.

So a board can only be released when it does what the drawing did.

## Changing it

Moving a part or a track of an open board is free. A released board is closed; a copy can be opened. A new revision of the drawing makes a new board design, and the old boards remain.

## Limits

One or two layers. The router tries bigger boards by itself, but it is no expert: some boards of 80 and more parts need the larger size where a person might find a way on the smaller one. All tracks are equally wide, and no track burns: a real board would want wide ones for a motor.
