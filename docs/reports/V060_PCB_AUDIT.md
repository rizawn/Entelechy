# Circuit boards | 0.6.0

A board of 0.6.0 is the player's own: its parts and its nets come from the circuit on the bench, its copper from the player or the router, its steps of making from the design.

| Asked for | Test | Result |
|---|---|---|
| Drawing and board agree | `test_era4_logic`: 8 circuits, lamp to controller | copper joins exactly what the wires joined |
| Copper | `test_route`, the same 8 | 60 of 60 random boards whole |
| Rules | `Pcb.check` | a missing track, a short between nets and two parts on one place are found and named; the router mends a cut |
| What it costs | recipe of the design | the components on it, the bare board, solder |
| Steps | copper-clad board, etched, drilled, bare, placed, soldered, tested | each is an item with a recipe and a machine; no step can be left out |
| It works | `test_a_made_board_switches_a_relay_contact` | a made board in a housing pulls its relay and lights a lamp over K1, also after loading |
| The design stays as it is | the same | what runs on a board does not touch the library |
| Doubles | `test_a_blueprint_builds_electronics_again` | a plan pays for every part and every board |
| Taking apart | `test_a_finished_board_comes_apart` | good parts and the bare board come back, the burnt diode does not |
| Another world | `test_a_chip_of_ones_own` | designs belong to their world |

**Limits:** two layers of copper, six sizes of board, 100 parts and 200 nets. Copper has no resistance or capacitance: a routed board behaves as its drawing does. Each design adds its steps to the recipe list of that world, up to 200 designs.
