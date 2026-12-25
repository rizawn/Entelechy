# NAND logic fundamentals

**Status: available**, from stage 37.

NAND says 0 only when both inputs are 1.

| A | B | NAND |
|---|---|---|
| 0 | 0 | 1 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

Every other gate can be built of it, and so can everything that is built of gates.

| Gate | NANDs | How |
|---|---|---|
| NOT | 1 | both inputs joined |
| AND | 2 | NAND, then NOT |
| OR | 3 | NOT of each input, then NAND |
| XOR | 4 | NAND of both; each input with it; both results together |

**What is inside.** Four MOSFETs. Two P-channel ones beside each other pull the output up when either input is low. Two N-channel ones behind each other pull it down when both are high. At rest no current flows from plus to minus.

**The levels.** With 10 V of supply everything under 3.3 V counts as 0, everything over 6.7 V as 1. Between them stands nothing you may rely on; the desk shows a question mark there.

A **NAND chip** holds four gates. The desk counts gates, and whoever builds the board gets whole chips.

Go on: [NAND from four MOSFETs](../tutorials/35-nand-construction.md).
