# A register

Four bits that are taken over at the same moment.

1. "Take a copy to work on" at [BP-013](../blueprints/core/bp-013-register.md), four bits.
2. Look inside one of the **D flip-flops**, [BP-012](../blueprints/core/bp-012-d-flip-flop.md): two latches behind each other. The first is open while CLOCK is low, the second while it is high. So only the edge counts.
3. "Try it by hand": ENABLE on 1, DATA_IN 5, nothing happens. "Pulse" at CLOCK: DATA_OUT is 5.
4. ENABLE on 0, another number, pulse: it keeps the 5.
5. Your own test: `ENABLE=1 DATA_IN=9 CLOCK^ DATA_OUT?9 ENABLE=0 DATA_IN=3 CLOCK^ DATA_OUT?9`

**In the works:** it holds the reading of a sensor while something else works with it.
