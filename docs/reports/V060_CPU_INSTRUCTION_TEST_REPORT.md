# Processor, instruction by instruction | 0.6.0

The computer and the controller run the same machine, `core/src/computer.c`: 8-bit, registers A, B, X, a stack, flags Z, C and N, 2 KB for the program, 2 KB for data, 16 ports. `docs/engineering/INSTRUCTION_SET_REFERENCE.md` lists each instruction with the clocks a running machine counted.

**78 of 78 instruction codes are tested.** `test_computer` ends with a failure when a code that the machine knows has no test; `test_every_instruction_there_and_back` tries all 256 codes and finds that the assembler writes exactly those the machine knows.

| Asked for | Test | What is checked |
|---|---|---|
| Normal and edge values | `test_moves`, `test_reckoning` | 0, 1, 127, 128, 255 for moving, counting, turning, adding, subtracting, comparing |
| Registers | every row | A, B, X, program counter, last instruction |
| Flags | every row | zero, carry, negative; turning takes the carry with it |
| Memory | `test_memory` | direct, over X, stack; program memory cannot be written |
| Wrong address | the same | reading or writing where nothing is stops the machine with "no memory" |
| Program counter | every row | goes on by the length of the instruction; past the end it stops |
| Jumps on a condition | `test_jumps` | each of them taken and not taken |
| Halt | the same | stays halted, uses no clocks |
| Stack | `test_programs` in the game | a full stack stops the machine |
| Ports, keys, screen, messages | `test_ports_and_interrupts` | port 16 does not exist and says so |
| Interrupts | the same | to address 4 and back with the flags as before; not while they are off; the timer wakes a sleeping machine |

23 640 checks, 0 failed.
