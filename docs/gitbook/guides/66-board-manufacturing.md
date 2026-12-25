# Board manufacturing

**Status: available**, from stage 39.

| Way | Good for |
|---|---|
| By hand at the electronics workbench | one board, a repair |
| The line of Era IV: printer, drill, finisher, placer, oven, tester | when you have it already |
| **Industrial electronics assembler** | orders |

**The assembler** needs three phases and 2.4 kW, a concrete foundation of four cells, and room in front of it.

![The assembler](../img5/world_assembler.png)

1. Walk to it, `E`.
2. **Orders:** choose the board, how many, "Order". Several orders wait in a row.
3. It takes blank, ink, coat, paste and parts from its own box, from arms and belts, or from a **component feeder** beside it, which hands over whatever is lacking.
4. It prints, drills, places, solders and tests each board. A finished board lies in its box until a hand or an arm takes it.
5. An order that is done stops the machine.

![An order](../img5/orders_one.png)

A board is only begun when everything for it is there. "Call it off and take the parts out" ends an order and gives back what was not used yet.

**Each revision is a thing of its own.** Boards of revision 1 and 2 do not share a pile.

**A board that is no longer needed** goes back into the workbench: a desoldering pump gives the parts back. The solder is gone, and so is a part that burnt. The bare board can take the same parts again.

**How much an hour takes:** the planner of the works knows boards too. Choose one, say how many a minute, and it lists machines, blanks, solder and every component.
