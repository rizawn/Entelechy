# A full adder

It adds three bits: A, B and the carry from the place to the right.

1. New drawing "My full": inputs `A`, `B`, `CARRY_IN`, outputs `SUM`, `CARRY_OUT`.
2. First half adder: A and B. Second: the sum of the first and CARRY_IN. Its sum is SUM.
3. An OR of both carries is CARRY_OUT.
4. Table, as one sentence that has to be true in every row: `SUM + 2 * CARRY_OUT == A + B + CARRY_IN`. 8 rows. Close it.

**Four bits.** Four of them behind each other, CARRY_OUT to the next CARRY_IN. In the library set "Bits" to 4 at [BP-007](../blueprints/core/bp-007-full-adder.md). That one has more signals than a housing has screws and is used inside other drawings.

You have now built an adder down to the MOSFET, and every storey of it is proved.
