# Integrated circuits

## Era IV, Electronic and Digital Age

| Item | Stage | What for |
|---|---|---|
| [Inverter chip](ic_inverter.md) | 32 | Six NOT gates: Y is high when A is low. |
| [Schmitt inverter chip](ic_schmitt.md) | 32 | Six NOT gates that change over at two thirds and back at one third of the supply. Makes clean edges out of slow ones, and with a resistor and a capacitor a clock. |
| [AND chip](ic_and.md) | 32 | Four AND gates: Y is high when both are. |
| [OR chip](ic_or.md) | 32 | Four OR gates: Y is high when one or both are. |
| [NAND chip](ic_nand.md) | 32 | Four NAND gates: Y is low only when both are high. Every other gate can be built from these. |
| [NOR chip](ic_nor.md) | 32 | Four NOR gates: Y is high only when both are low. Two of them crossed remember one bit. |
| [XOR chip](ic_xor.md) | 32 | Four XOR gates: Y is high when A and B differ. The sum of two bits. |
| [XNOR chip](ic_xnor.md) | 32 | Four XNOR gates: Y is high when A and B are the same. |
| [Three-state buffer chip](ic_buffer.md) | 32 | Four gates that pass A on while E is high and let go of the line while it is low. |
| [Selector chip](ic_mux.md) | 32 | Four times two to one: Y follows A while S is low and B while S is high. E has to be high. |
| [Decoder chip](ic_decoder.md) | 32 | Three bits choose one of eight outputs. E as the data input makes it a distributor. |
| [Encoder chip](ic_encoder.md) | 32 | The number of the highest input that is high, in three bits. ANY tells whether there is one. |
| [Display decoder chip](ic_display_decoder.md) | 32 | Four bits to the seven strokes of a figure, 0 to F. |
| [Adder chip](ic_adder.md) | 32 | Two numbers of four bits and a carry. CO leads to CI of the next one. |
| [Comparator chip](ic_comparator.md) | 32 | Tells whether four bits A are less than B, equal or greater. |
| [Arithmetic chip](ic_alu.md) | 33 | Four bits: S = 0 add, 1 subtract (CI high), 2 and, 3 or, 4 xor, 5 not A, 6 shift A up, 7 pass B. Two side by side make eight bits. |
| [Latch chip](ic_latch.md) | 32 | Two set-reset latches and two that follow D while E is high and hold it while E is low. |
| [D flip-flop chip](ic_flipflop.md) | 32 | Two memories that take D at the moment C rises. N back to D halves a clock. |
| [JK flip-flop chip](ic_jk.md) | 32 | At the edge J sets, K resets, both turn it round, none keep it. |
| [Register chip, 4 bits](ic_register.md) | 32 | Takes D at the edge while LD is high and shows it while OE is high. |
| [Register chip, 8 bits](ic_register_8.md) | 32 | Eight bits with one clock. Its outputs let go of the bus while OE is low. |
| [Counter chip](ic_counter.md) | 32 | 0 to 15, or from where LD puts it. CO is high at 15: lead it to EN of the next. With LD it is a program counter. |
| [Decade counter chip](ic_decade.md) | 32 | 0 to 9. CO is high at 9. |
| [Shift register chip](ic_shift.md) | 32 | Eight bits that move one place at each edge while E is high. |
| [Memory chip, 16 by 4](ic_memory.md) | 33 | Sixteen places of four bits, each bit a latch. Writes while WE is high, forgets without current. |
| [Bus chip](ic_bus.md) | 32 | Eight lines, both ways: from A to B while DIR is high. E low separates both sides. |
| [Clock distributor chip](ic_clock_buffer.md) | 32 | One clock in, five strong ones out at the same moment. |
| [Timer chip](ic_timer.md) | 30 | Sets OUT when TR falls below a third of the supply, resets it when TH rises above two thirds; DIS empties the capacitor. A delay, a pulse or a clock, as you wire it. |
| [Converter chip, analog to digital](ic_adc.md) | 30 | Fifteen comparators: IN as a share of the supply in sixteenths, at once. 0 at nothing, 15 from 94 % on. |
| [Converter chip, digital to analog](ic_dac.md) | 30 | Eight bits as a share of the supply in 256ths, over 10 kilohm. An amplifier behind it carries a load. |
| [Crystal clock](crystal_clock.md) | 30 | A clock that a quartz keeps to a thousandth. |
| [Adjustable clock](clock_module.md) | 30 | A clock you turn, 0.5 to 200 Hz. |
| [Microcontroller](microcontroller.md) | 35 | A whole E8 in one housing: 1024 bytes of program, 128 of data, eight pins that go both ways, four that measure. Programmed at a terminal. |

