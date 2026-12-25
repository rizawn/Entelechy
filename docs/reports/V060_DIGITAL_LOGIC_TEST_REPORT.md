# Digital logic | 0.6.0

| Asked for | Test | Coverage |
|---|---|---|
| Truth tables of all gates | `test_digital`: `test_truth_tables` | 708 rows, with low, high, unknown and open at each input |
| Packaged circuits | `test_era4_logic` | every row where there are up to 4096: adder 512, comparator 256, encoder 256, arithmetic unit 4096 |
| Loose inputs | `test_buses`, `test_what_is_wrong_is_said` | unknown, and the bench says that an input floats |
| Outputs against each other | the same | unknown, counted, said; the outputs heat up |
| Clock edges | flip-flops D, JK, T, registers | nothing before the edge, nothing after it |
| Register storage | 4 and 8 bits | takes, keeps, lets go of the bus |
| Counter | binary to 35, decade to 24 | runs over, carry at 15, waits, loads, resets |
| Bus | transceiver both ways, three-state | one driver at a time |
| Delay | `test_time_and_trouble` | a gate answers after its delay, a chain adds them |
| Loops without end | ring of gates | ends with a report; 0.0 ms a step in the game, the rest of the game runs on |
| Gates from transistors | `test_gates_from_transistors` | NOT, NAND and complementary NOT at 5, 9 and 12 V, all rows |
| Memory without a supply | latch, register | forgotten |

**In survival play:** NOT from transistors, half adder, full adder, adder for four bits, register, counter with its figure display. The figures 3 to 9, then 0, 1, 2 were seen on the bench. A full adder of the player's own became a chip.

**Limits:** a gate has one delay, not a rising and a falling one. Set-up and hold times are not modelled: a flip-flop takes what stands there at the edge. An input between 30 and 70 % of the supply is unknown.
