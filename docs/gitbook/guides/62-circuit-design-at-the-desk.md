# Circuit design at the desk

**Status: available**, from stage 37. Build a **design desk**; it needs 230 V and 60 W. Paper costs nothing: parts are only needed for what is built.

| Page | For |
|---|---|
| Blueprints | the library, your drawings, copies, files |
| Drawing | the circuit |
| Tests | what it has to do, trying it by hand, closing a revision |
| Logic | from a table to gates |
| Circuit boards | copper |

![The drawing page](../img5/draw_nor.png)

**Draw**

1. Blueprints: "Begin a new drawing", or "Take a copy to work on" at one that is there.
2. Drawing: choose Components, Gates or Your modules at the left, click where it shall stand. `R` turns it.
3. Pull a line from pin to pin. Plus and minus are named, not drawn.
4. Inputs and outputs get a name, and a screw if they shall lead out of a housing.
5. "Check the drawing": red has to be put right, yellow is advice.

**Test**

- **Table:** `S = A ^ B; C = A & B`. Every row is tried up to eight inputs; with more of them 256 rows are picked, always the same ones. `only A < 10` leaves rows out.
- **Steps:** `A=1 wait=0.2 Y?1 CLOCK^3 COUNT?3 LEVEL=30% Y?>6V burnt?0`.
- **Try it by hand:** every input has 0, 1, open, a pulse, a clock and a slider. "Make a test of this" writes down what you did.

![A closed revision](../img5/test_closed.png)

**Close.** "Close as a revision" works when no rule is broken and every test passes. A revision never changes again. To go on, change the drawing and close the next one; both can be made and compared.

**Files.** "Write to a file" puts a design into a folder that "Show the folder" opens. A file from somebody else is read as a drawing only: nothing in it can run, it is checked like one of yours, and a program that comes with it does not start by itself.
