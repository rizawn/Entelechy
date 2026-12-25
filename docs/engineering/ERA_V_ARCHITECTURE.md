# Era V in the code (v0.7.0)

Era V adds a layer above the boards of Era IV: a drawing. The player draws a circuit, tests it, closes it as a revision, makes boards of it and lets a machine build them. Below that nothing is new: a board of Era V runs on the same solvers as one of Era IV.

| Part | File | Job |
|---|---|---|
| Drawing | `scripts/electronics/sheet.gd` | parts, pins, nets, ports: the one truth |
| As text | `sheet_text.gd` | one part a line, both ways |
| Modules | `modules.gd` | where a drawing finds the drawings inside it |
| Opened | `sheet_flat.gd` | modules become parts, gates become chips, nets become numbers |
| Rules | `sheet_rules.gd` | what is wrong before anyone tests |
| Tests | `sheet_bench.gd`, `sheet_logic.gd` | tables and steps on the solver of the world |
| Logic from tables | `logic_table.gd` | fewest terms, gates or NAND only |
| Looks | `sheet_layout.gd`, `sheet_lines.gd`, `sheet_shape.gd` | places, ways of lines, sizes of symbols |
| Library | `sheet_designs.gd`, `designs.gd` | drafts, revisions, boards, files to share |
| Official blueprints | `blueprint_book.gd`, `blueprints_logic.gd`, `blueprints_control.gd` | BP-001 to BP-030 as text |
| Boards | `pcb.gd` | five kinds of board, places, copper, rules |
| Orders | `scripts/core/orders.gd` | what the industrial electronics assembler has to make |
| Rack | `el_rack.gd` | four boards on one backplane |
| Devices | `el_gadgets.gd` | interface, reader, gate, panel, tower, terminal |
| Machines, items, recipes, stages | `scripts/core/era_five*.gd` | merged into `BuildingDB`, `ItemDB`, `RecipeDB`, `Quests` |
| Pages | `scripts/ui/designs_page.gd`, `sheet_page.gd`, `test_page.gd`, `logic_page.gd`, `device_page.gd`, `order_box.gd` | the design desk and what is set at devices |

## One way through

```
drawing -> opened -> rules -> tests -> revision -> board design -> copper -> tests on copper -> released
                                          |                                                       |
                                          +-> module in another drawing                           +-> order -> board -> housing or rack
```

Whoever needs a circuit takes it from `SheetFlat.of`: the solver, the board, the breadboard and the bill of materials. They cannot disagree with the drawing, because none of them reads it by itself.

## What did not change

The solvers `analog.c`, `digital.c`, `board.c` have no kind of circuit in them that Era V added. A blueprint is no special case: nothing in the game asks whether a circuit is official. A goal such as "prove an XOR" looks at the signals and the tests, not at where the drawing came from.

`core/src/analog.c` and `core/src/board.c` were repaired (D-027, D-028), which also reached 0.6.0.

## Order of a step

`Electronics` works the boards between two steps of the power network, a tenth of a second apart. `ElGadgets.step` then reads the volts the network had last at the posts of every device, decides what the device tells, and which machines are held. A signal therefore takes a step from a device to a board and a step back.

## Bounds

| What | At most |
|---|---|
| Parts in one drawing | 200 |
| Ports in one drawing | 64, 12 of them with a screw on a board |
| Parts after opening all modules | 400 |
| Modules inside of modules | 8 deep |
| Designs in a world | 200 |
| Revisions of a drawing | 40; the oldest one nobody uses makes room |
| Rows of a table that are tried | 256 |
| Words in a test of steps | 400, each of at most 30 s |
| Parts on a board | 100, 160 on a reinforced one |
| Boards in one order, orders in a queue | 200, 8 |
| File with designs | 2 MB |

## Saves

Format 8. New: designs of the kind `sheet`, `from`, `rev` and `fp` of a board, marks and last used designs, racks, orders, settings of devices, kinds of board. Older saves open unchanged; the original stays beside them.
