# Logic, from the transistor up

Every gate of the library begins at [BP-001](BLUEPRINT_MASTER_INDEX.md), and that one is made of transistors.

| Storey | Blueprints | Made of |
|---|---|---|
| 0 | BP-001 NAND | four MOSFETs, or two transistors and resistors, or a NAND chip |
| 1 | BP-002 NOT, BP-003 AND, BP-004 OR, BP-005 XOR | BP-001 only, or the chip of that name |
| 2 | BP-006 half adder, BP-007 adder, BP-008 comparator, BP-009 selector, BP-010 decoder | storey 1 |
| 3 | BP-011 latch, BP-012 flip-flop, BP-013 register, BP-014 counter, BP-015 divider | storeys 1 and 2 |

The setting "made of" (`make`) chooses the way: transistors, NAND chips or the chip of its own. All ways of a blueprint have to pass the same tests, on the same solver. That is the "documented verified equivalent" of the plan: a chip `ic_xor` stands for four NANDs because both give the same table, and the test says so.

## Two solvers, one circuit

- **Transistors** are worked out as currents and volts (`analog.c`). A NAND of MOSFETs gives 9.9 V, not "1"; load it too much and the volts fall.
- **Chips** are worked out as events (`digital.c`), with inputs that load a net and outputs that drive it through a resistance.

Both meet at nets. Below 3 V a net is a no, above 6 V a yes at a supply of 10 V. Between them it is neither, and a gate that hears neither answers neither.

## Memory

A latch is two NANDs that hold each other. It is no special case: there is no hidden bit. Hence it forgets without current, may come up either way, and can be drawn wrongly so that it swings. Blueprints that must begin at a known side carry a small circuit of a resistor and a capacitor that resets them.

`board.c` decides a draw: two gates that wait for each other in the very first moment are let off one after the other (D-028).

## From a table to gates

`logic_table.gd` takes up to six inputs, finds the fewest terms by the way of Quine and McCluskey and writes them as a sum of products or in NAND gates alone. "Does not matter" rows are used. The drawing is compared with the table on the solver before it is handed over. The result is short, not proven to be the shortest.

## Proof

`tests/test_era5_sheets.gd`, and `tests/sheet_test.gd` for every setting of every blueprint. Tables are tried in full up to eight inputs; with more, 256 rows are picked, the same ones each time.
