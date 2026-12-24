# The Entelechy E8

An invented machine, small enough to be understood whole. It runs in the core (`core/src/computer.c`); the same code runs in a microcontroller, in the three controllers and in the computer.

| | |
|---|---|
| Data | 8 bits |
| Address | 12 bits: 000 to 7FF program memory, 800 to FFF data memory, as much as is fitted |
| Registers | A accumulator, B second operand, X index, PC, SP; IR and MAR to look at |
| Flags | Z zero, N bit 7, C carry; after SUB, SBC, CMP and CPX, C means "was less" |
| Stack | grows down from the end of the data memory |
| Clock | 20 000 clocks a second |
| Ports | 16, see [EMBEDDED_SYSTEMS](EMBEDDED_SYSTEMS.md) |

## Time

An instruction takes one clock for each byte fetched, one for each byte of memory touched and one to do it: `INC` 2, `LDA #5` 3, `LDA 0x800` 5. The full table with counted clocks is in [INSTRUCTION_SET_REFERENCE](INSTRUCTION_SET_REFERENCE.md).

## Fetch, decode, do

1. The byte at PC goes to IR, PC moves on. Bytes that belong to it follow.
2. The byte alone decides what is done and where the operand comes from. A byte without a meaning stops the machine.
3. Memory outside of what is fitted, writing to program memory and a stack that is overrun stop the machine too, each with its own reason on the page.

## Interrupts

The timer (port 14) and pins that are allowed to (port 8) ask for one. After `EI` the machine puts PC and the flags on the stack and goes on at address 004; `RTI` goes back. `WAI` sleeps until one comes.

## The computer as a machine

| Part | What it does |
|---|---|
| Motherboard, supply, case, keyboard, screen tube | make the machine |
| Processor chip | needed: without it nothing is computed |
| 1 or 2 program memories | 1024 bytes each, needed |
| 0 to 4 data memories | 512 bytes each; without one there is no stack |
| Serial interface | joins a data cable |

It takes 85 W at 230 V. Its supply fills first, then the machine starts at address 000 with whatever stands in its program memory. Without current everything in data memory is gone.

## What it is not

There is no operating system, no file and no colour. Nothing in the machine is a script that pretends: the letters on the screen are bytes a program sent to port 15. A gate model of the processor would be thousands of gates for each machine and is left out for speed; its registers and buses are shown instead, step by step.

**Bounds.** At most 20 000 clocks in one call, 2048 bytes of each memory, queues of 64 bytes. An endless loop costs the same as any other program: measured 0.035 ms of the PC for a tenth of a second.
