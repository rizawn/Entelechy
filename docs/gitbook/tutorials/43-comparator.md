# A comparator

Is A greater than B, equal, or less?

**One bit first**

1. New drawing: inputs `A`, `B`, outputs `MORE`, `SAME`, `LESS`.
2. MORE is A AND NOT B. LESS is B AND NOT A. SAME is NOT (A XOR B).
3. Table: `MORE = A > B; SAME = A == B; LESS = A < B`.

**Four bits** is [BP-008](../blueprints/core/bp-008-comparator.md). It begins at the highest place: the first place where they differ decides.

1. "Take a copy to work on". Inputs `A0` to `A3` and `B0` to `B3`.
2. Tests: 256 rows, every pair of numbers.
3. "Try it by hand": set A to 9 and B to 7 bit by bit and watch GREATER.

**In the works:** pieces counted against pieces wanted. That is what the batch control does with it.
