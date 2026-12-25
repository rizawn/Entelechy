# Instruction set of the Entelechy E8

Written by `entelechy/tests/gitbook.gd` from the assembler, clocks counted and flags looked at on the machine itself. Do not edit by hand.

One clock for every byte fetched, one for every byte of memory touched, one to do it. Flags: Z the result is 0, N its bit 7, C carry; after SUB, SBC, CMP and CPX, C means that the first was less.

| Instruction | Code | Bytes | Clocks | Flags | What it does |
|---|---|---|---|---|---|
| `NOP` | 00 | 1 | 2 | --- | does nothing |
| `HLT` | 01 | 1 | 2 | --- | stops the machine |
| `EI` | 02 | 1 | 2 | --- | allows interrupts |
| `DI` | 03 | 1 | 2 | --- | forbids interrupts |
| `RTI` | 04 | 1 | 5 | ZNC | goes back from an interrupt |
| `RET` | 05 | 1 | 4 | --- | goes back from JSR |
| `WAI` | 06 | 1 | 2 | --- | sleeps until an interrupt |
| `TAB` | 20 | 1 | 2 | --- | B = A |
| `TBA` | 21 | 1 | 2 | ZN- | A = B |
| `TAX` | 22 | 1 | 2 | --- | X = A |
| `TXA` | 23 | 1 | 2 | ZN- | A = X |
| `INX` | 24 | 1 | 2 | ZN- | X = X + 1 |
| `DEX` | 25 | 1 | 2 | ZN- | X = X - 1 |
| `INC` | 26 | 1 | 2 | ZN- | A = A + 1 |
| `DEC` | 27 | 1 | 2 | ZN- | A = A - 1 |
| `PSH` | 28 | 1 | 3 | --- | puts A on the stack |
| `PUL` | 29 | 1 | 3 | ZN- | takes A off the stack |
| `PSX` | 2A | 1 | 3 | --- | puts X on the stack |
| `PLX` | 2B | 1 | 3 | ZN- | takes X off the stack |
| `NOT` | 50 | 1 | 2 | ZN- | turns every bit of A round |
| `SHL` | 51 | 1 | 2 | ZNC | moves A one bit up, the top bit goes to C |
| `SHR` | 52 | 1 | 2 | ZNC | moves A one bit down, the lowest bit goes to C |
| `ROL` | 53 | 1 | 2 | ZNC | moves A up through C |
| `ROR` | 54 | 1 | 2 | Z-C | moves A down through C |
| `LDA #number` | 10 | 2 | 3 | ZN- | A = value |
| `LDA address` | 11 | 3 | 5 | ZN- | A = value |
| `LDA address,X` | 12 | 3 | 5 | ZN- | A = value |
| `LDB #number` | 13 | 2 | 3 | ZN- | B = value |
| `LDB address` | 14 | 3 | 5 | ZN- | B = value |
| `LDX #number` | 15 | 2 | 3 | ZN- | X = value |
| `LDX address` | 16 | 3 | 5 | ZN- | X = value |
| `STA address` | 18 | 3 | 5 | --- | memory = A |
| `STA address,X` | 19 | 3 | 5 | --- | memory = A |
| `STB address` | 1A | 3 | 5 | --- | memory = B |
| `STX address` | 1B | 3 | 5 | --- | memory = X |
| `ADD #number` | 30 | 2 | 3 | ZNC | A = A + value |
| `ADD address` | 31 | 3 | 5 | ZNC | A = A + value |
| `ADD B` | 32 | 1 | 2 | ZNC | A = A + value |
| `ADD address,X` | 33 | 3 | 5 | ZNC | A = A + value |
| `ADC #number` | 34 | 2 | 3 | ZNC | A = A + value + C |
| `ADC address` | 35 | 3 | 5 | ZNC | A = A + value + C |
| `ADC B` | 36 | 1 | 2 | ZNC | A = A + value + C |
| `ADC address,X` | 37 | 3 | 5 | ZNC | A = A + value + C |
| `SUB #number` | 38 | 2 | 3 | ZNC | A = A - value, C when it went below 0 |
| `SUB address` | 39 | 3 | 5 | ZNC | A = A - value, C when it went below 0 |
| `SUB B` | 3A | 1 | 2 | ZNC | A = A - value, C when it went below 0 |
| `SUB address,X` | 3B | 3 | 5 | ZNC | A = A - value, C when it went below 0 |
| `SBC #number` | 3C | 2 | 3 | ZNC | A = A - value - C |
| `SBC address` | 3D | 3 | 5 | ZNC | A = A - value - C |
| `SBC B` | 3E | 1 | 2 | ZNC | A = A - value - C |
| `SBC address,X` | 3F | 3 | 5 | ZNC | A = A - value - C |
| `AND #number` | 40 | 2 | 3 | ZN- | A = A and value |
| `AND address` | 41 | 3 | 5 | ZN- | A = A and value |
| `AND B` | 42 | 1 | 2 | ZN- | A = A and value |
| `AND address,X` | 43 | 3 | 5 | ZN- | A = A and value |
| `OR #number` | 44 | 2 | 3 | ZN- | A = A or value |
| `OR address` | 45 | 3 | 5 | ZN- | A = A or value |
| `OR B` | 46 | 1 | 2 | ZN- | A = A or value |
| `OR address,X` | 47 | 3 | 5 | ZN- | A = A or value |
| `XOR #number` | 48 | 2 | 3 | ZN- | A = A xor value |
| `XOR address` | 49 | 3 | 5 | ZN- | A = A xor value |
| `XOR B` | 4A | 1 | 2 | ZN- | A = A xor value |
| `XOR address,X` | 4B | 3 | 5 | ZN- | A = A xor value |
| `CMP #number` | 4C | 2 | 3 | ZNC | compares A: Z when equal, C when A is less |
| `CMP address` | 4D | 3 | 5 | ZNC | compares A: Z when equal, C when A is less |
| `CMP B` | 4E | 1 | 2 | ZNC | compares A: Z when equal, C when A is less |
| `CMP address,X` | 4F | 3 | 5 | ZNC | compares A: Z when equal, C when A is less |
| `CPX #number` | 55 | 2 | 3 | ZNC | compares X |
| `JMP address` | 60 | 3 | 4 | --- | goes on at the address |
| `JZ address` | 61 | 3 | 4 | --- | goes there when Z is set |
| `JNZ address` | 62 | 3 | 4 | --- | goes there when Z is not set |
| `JC address` | 63 | 3 | 4 | --- | goes there when C is set (after CMP: A was less) |
| `JNC address` | 64 | 3 | 4 | --- | goes there when C is not set |
| `JN address` | 65 | 3 | 4 | --- | goes there when bit 7 was set |
| `JNN address` | 66 | 3 | 4 | --- | goes there when bit 7 was not set |
| `JSR address` | 67 | 3 | 6 | --- | calls a part of the program that ends with RET |
| `IN port` | 70 | 2 | 4 | ZN- | A = what stands at the port |
| `OUT port` | 71 | 2 | 4 | --- | port = A |

78 instructions with all their ways to address. Any other byte stops the machine with "no such instruction".

An address is stored with its low byte first. `address,X` adds the index to it.

## Ports

| Port | Microcontroller |
|---|---|
| 0 | Pins P0 to P7, one bit each. IN reads them, OUT sets those that are outputs |
| 1 | OUT: which pins are outputs, one bit each. After switching on all are inputs |
| 2 | IN: volts at A0, 0 to 255 for nothing to the full supply |
| 3 | IN: A1 |
| 4 | IN: A2 |
| 5 | IN: A3 |
| 6 | OUT: pulses at P6, share of the time it is high, 0 off to 255 |
| 7 | OUT: the same at P7 |
| 8 | OUT: which pins ask for an interrupt when they rise |
| 12 | IN: next byte from the data cable, 0 when there is none. OUT: send a byte |
| 13 | IN: how many bytes wait. OUT: the address to send to, 0 for all |
| 14 | IN: hundredths of a second, going round at 256. OUT: ask for an interrupt every so many, 0 never |
| 15 | OUT: write a sign to whoever looks at the terminal. IN: the next key, 0 when none |

In a computer port 15 is the screen and the keyboard, 12 and 13 the data cable, 14 the timer; the others hold what was written to them.

## Why it stands still

- Halted
- Stopped: no such instruction
- Stopped: no memory at this address
- Stopped: tried to write to the program memory
- Stopped: the stack is full or empty
