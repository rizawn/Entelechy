# NOT from a NAND

1. New drawing "My not": input `A`, output `Y`.
2. "Your modules": your NAND. Lead A to **both** inputs, its output to Y.
3. Table: `Y = !A`. Two rows. Close it.

**Why it works.** NAND says 0 only when both are 1. With both joined, "both" is just A.

**On a board** take a NAND chip instead, it holds four gates. Three are left over for something else. The same as [BP-002](../blueprints/core/bp-002-inverter.md).
