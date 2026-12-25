# Computer architecture

**Status: available**, from stage 34. The computer is an **E8**, eight bits of data, twelve of address.

| Part | Job |
|---|---|
| Processor chip | fetches a byte, finds out what it means, does it, goes on |
| Program memory, 1 or 2 | 1024 bytes each, stay without current |
| Data memory, up to 4 | 512 bytes each, empty after switching on |
| Serial interface | joins a data cable |
| Motherboard, supply, case, keys, picture tube | go into the machine when it is built |

**Registers:** A counts, B helps, X points into lists, PC knows the next instruction, SP the top of the stack. **Flags:** Z zero, N top bit, C carry or "was less".

**Memory:** 000 to 7FF program, 800 to FFF data.

**Fit it out:** click the computer and put processor and memories into their sockets. Tie 230 V to it, 85 W. Load a program, switch it on. The page shows registers, memory and the instruction it is at; "One instruction" goes on by a single step.

**It stops** at HLT, at a byte that is no instruction, at an address without memory, when it writes to its program and when the stack runs over. The page says which.

A program that never ends does no harm. The machine has 20 000 clocks a second and not one more.

All instructions: [Assembly programming](51-assembly-programming.md).
