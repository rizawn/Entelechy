# Programs | 0.6.0

| Program | Result expected | Result |
|---|---|---|
| 200 + 100 in two bytes | 44 and 1 | as expected, halts |
| Counts from 0 to 9 on the screen | "0123456789", 42 clocks | as expected |
| 13 times 11 by adding, with a call | 143 | as expected |
| Fills a table and adds it up | 136 | as expected |
| Fibonacci, thirteenth | 233 | as expected |
| Text on the screen | "Hi; there, you" | as expected |
| 27 + 15, typed at the keys of a computer in the game | "027+015=042" and 42 in memory | as expected, still there after loading |
| A circle without end | the game goes on | uses its clocks and no more |
| A full stack | stops with its reason | as expected |

- **Every program in the book** (14) is read by the assembler and runs for five seconds without a fault: `test_every_program_in_the_book_is_right`. The programs printed in the handbook are taken out of its pages and tried as well: `test_programs_in_the_handbook_are_right`.
- **Mistakes in a text** have a line number and a sentence: value too large, unknown word, missing value, unknown label, port that does not exist, label twice. 300 texts of random signs were given to the assembler; it answered each one.
- **Budget:** a machine gets 20 000 clocks a second, and what was not given is not made up for. 100 programs without an end cost 3.9 ms for a tenth of a second.
- **What a program can reach:** its two memories, its 16 ports, the keys and the screen of its own computer. It has no way to the files, the network or the programs of the PC. `test_a_file_cannot_smuggle_electronics` feeds damaged memories, endless numbers and texts of 100 000 signs from a save: dropped or cut short.
- **Power gone:** data memory is empty, the program stays, and it starts from the beginning.
