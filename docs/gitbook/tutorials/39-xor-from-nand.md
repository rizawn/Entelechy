# XOR from four NANDs

1. New drawing "My xor": inputs `A`, `B`, output `Y`.
2. Four times your NAND:

| NAND | Inputs | Output |
|---|---|---|
| 1 | A, B | m |
| 2 | A, m | p |
| 3 | B, m | q |
| 4 | p, q | Y |

3. Table: `Y = A ^ B`. Close it.

**Follow one row.** A = 1, B = 0: m is 1, p is NAND(1, 1) = 0, q is NAND(0, 1) = 1, Y is NAND(0, 1) = 1.

**In the works:** two switches on one lamp. Turn either, the lamp changes. The same as [BP-005](../blueprints/core/bp-005-xor.md).
