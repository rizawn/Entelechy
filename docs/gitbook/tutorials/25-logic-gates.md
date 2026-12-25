# Building logic gates

**NOT from one transistor**

1. NPN: E to minus, C over 1 kilohm to plus and to screw 2, B over 10 kilohm to screw 1.
2. Screw 1 low: screw 2 high. Screw 1 high: screw 2 low.
3. "Try it" with NOT.

**NAND from two:** put a second transistor between E of the first and minus. Both have to conduct before the output goes down.

**NOT that takes nothing at rest:** P-channel MOSFET above (S at plus), N-channel below (S at minus), both gates at the input, both D at the output. This is how the chips are built inside.

The component tester writes the truth table with "Try all inputs".
