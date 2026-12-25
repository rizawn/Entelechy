# The electronics of 0.6.0, before Era V was built on them | 0.7.0

What sections 012 to 020 of the request ask for. The judgement is about what the game does, not about how it looks. Tests named here are in `tests/unit` (native) and `entelechy/tests`.

**Words.** *Simulated*: worked out from volts and currents. *Simplified*: worked out, with fewer effects than in life. *Equivalent*: gives the same answers as the circuit it stands for, by another way.

| System | Judgement | Evidence |
|---|---|---|
| Transistors: NPN, PNP, both MOSFETs, power transistor and power MOSFET | simplified: one curve each, warmth counted, no capacitance | `test_transistors`, `test_field_effect`, `test_gate_of_mosfets`, `test_gates_from_transistors`, `test_analog_gain` |
| Diodes, rectifiers, Zener, light-emitting, light-sensitive | simplified: exponential curve, breakdown where the part has one, burns from its watts | `test_diodes`, `test_rectifiers` |
| Resistors, capacitors, coils, transformers | simulated in time | `test_plain`, `test_time`, `test_transformer`, `test_random` |
| Amplifier, comparator, regulator | equivalent: gain and limits, not the transistors inside | `test_amplifier_and_regulator`, `test_limited_supply` |
| Gate chips | equivalent, event by event, with input load, output resistance and delay | `test_truth_tables` (708 rows), `test_gate_chips`, `test_buses` |
| Floating input, two outputs against each other, no supply | worked out: neither high nor low, a fight of currents, silence | `test_circuits`, `test_trouble`, `test_what_is_wrong_is_said` |
| Latch, flip-flop, counter, memory | equivalent; forget without current | `test_memories`, `test_counters`, `test_what_remembers` |
| Breadboard | simulated: rows and rails are the nets | `test_every_example_fits_and_is_clean`, `test_every_part_is_paid_and_comes_back`, `test_adding_a_wire_keeps_what_runs` |
| Circuit boards | drawn by the player, copper is what is worked out, not the list | `test_boards_of_ones_own`, `test_a_made_board_switches_a_relay_contact`, `test_route` |
| Chips of one's own | the player's gates, up to 64 | `test_a_chip_of_ones_own` |
| Computer E8 | equivalent: runs 78 real instructions of an invented machine; its gates are not worked out | `test_moves` to `test_programs`, `test_every_instruction_there_and_back` |
| Controllers | the same processor with ports, converter for volts, timers, PWM, data cable | `test_a_controller`, `test_a_controller_keeps_a_tank_between_two_limits`, `test_ports_and_interrupts` |
| Sensors | read the running world, 1 to 9 V | `test_a_sensor_tells_a_controller_how_full_a_tank_is` |
| Instruments | show what the solver has, only when they stand on the bench | `test_the_bench_feeds_only_what_it_has_instruments_for`, `lab_check.gd` |

Nothing was found that only pretends. Not supported, and said so: noise, change with temperature of a junction, length of wires, an operating system.

## What the audit found and what came of it

Era V was used as the audit: the first drawings put circuits together that 0.6.0 had not been asked for. All of it was repaired before the release of 0.6.0.

| Defect | What it was | Where it showed |
|---|---|---|
| D-026 | a new board was forgotten after the next save | survival play |
| D-027 | four MOSFETs behind a supply with a limit got impossible volts, 59 of 120 combinations | first trial of BP-001 |
| D-028 | a latch of two gates never came to rest after switching on | first trial of BP-011 |
| D-030 | latches made of gates forgot what they held when something was built anywhere | reservoir control in the world |
| D-032 | a board at rest burned its lamp for nothing and could not burn out | measuring a hundred controllers |

## The whole way once, by hand

Section 020 asks for one circuit from parts to a works. It was done in the survival play of 0.6.0, phases 3 to 5 and 7: parts made from sand and copper, a blinker on the breadboard, made a board, copper laid, soldered, put into a housing at the hall, where it flashes a lamp of 55 W over its relay module (`V060_SURVIVAL_ACCEPTANCE.md`).
