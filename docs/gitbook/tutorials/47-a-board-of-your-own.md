# From an idea to a board at work

Two switches, one lamp, either of them turns it over.

1. **Design.** New drawing: inputs `UP` on screw 1, `DOWN` on screw 2, output `LIT` on screw 3. An XOR, and a **relay module** at LIT. A resistor of 100 kilohm from each input to minus.

![A drawing of one's own](../img5/own_design.png)

2. **Validate.** "Check the drawing": nothing red. Table `LIT = UP ^ DOWN`. Steps `UP=1 DOWN=0 wait=0.2 K1?1 DOWN=1 wait=0.2 K1?0`.
3. **Save.** "Close as a revision". From now on revision 1 never changes.
4. **Convert to a board.** Blueprints: "Make a board of revision 1".
5. **Place.** Circuit boards: drag the parts, `R` turns them. Or "Set the parts".
6. **Route.** Click a pad, lay copper from corner to corner, `L` changes the side. Or "Lay the copper".
7. **Rules.** They have to say that all is kept. "Try its tests on this copper".

![Tests on the copper](../img5/board_tests.png)

8. **Manufacture.** "Release for making". At the industrial electronics assembler: Orders, your board, 1, "Order". It wants a blank, ink, coat, paste, an XOR chip, a relay module and two resistors.
9. **Install.** An electronics housing with 24 V at L and N. Open it, put the board in.
10. **Wire.** An operator panel: its + and - to those of the housing, KEY1 to 1, KEY2 to 2. The line of the lamp through K1 and K1'.
11. **Operate.** Press either key.

**Then change it.** A third key: change the drawing, close revision 2, make a board of it. The boards of revision 1 stay what they are.
