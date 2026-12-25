# Building a register

1. Two D flip-flop chips. Each D takes a signal screw 1 to 4, each Q leads to 6 to 9.
2. All four C to screw 5, all R to minus.
3. Set the four inputs. Nothing happens at the outputs.
4. Screw 5 low, then high: the outputs take over. Change the inputs again: the outputs stay.
5. "Try it" with "Register".

The register chip does the same with two more pins: LD says whether it listens, OE whether it speaks. With OE several registers share four lines. That is a bus.
