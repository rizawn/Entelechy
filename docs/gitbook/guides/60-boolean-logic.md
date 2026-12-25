# Boolean logic

**Status: available**, from stage 37.

**Writing it down.** The table of a test takes sentences like these:

| Sign | Means | Example |
|---|---|---|
| `!A` | not | `Y = !A` |
| `A & B` | and | `C = A & B` |
| `A \| B` | or | `Y = A \| B` |
| `A ^ B` | either, not both | `S = A ^ B` |
| `==` `<` `>` | compares numbers | `EQUAL = A == B` |
| `+` `-` `*` | counts | `SUM = A + B` |

Ports called `A0` to `A3` are together the number `A`.

**Shorter.** The page **Logic** of the design desk makes a drawing out of a table: fill in what the output shall do, press "Draw it", choose any gates or NAND gates only. It also looks for gates that do nothing. The answer is short, not surely the shortest.

![The page Logic](../img5/logic_drawn.png)

**Rules that save chips**

- `!(A & B)` is `!A | !B`, and `!(A | B)` is `!A & !B`.
- Two NOT behind each other do nothing.
- A gate left over in a chip costs nothing: look at the parts list before you add a chip.
