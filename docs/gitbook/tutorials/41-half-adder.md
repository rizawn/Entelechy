# A half adder

One and one is two: write 0, carry 1.

1. New drawing "My half": inputs `A`, `B`, outputs `SUM`, `CARRY`.
2. Your XOR gives SUM, your AND gives CARRY.
3. Table: `SUM = A ^ B; CARRY = A & B`. Close it.

With NAND chips it takes two of them and leaves two gates over. The same as [BP-006](../blueprints/core/bp-006-half-adder.md).
