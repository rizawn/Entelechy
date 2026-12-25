# Integrated circuits

## From wafer to chip

| Step | Machine | Note |
|---|---|---|
| Skin of glass | wafer furnace | 4 polished wafers at once, 40 kJ |
| Mask | electronics workbench | needs an inspection lens; one for logic and memory, two for processors |
| Print the pattern | pattern projector | logic, memory or processor |
| Let the traces in | process chamber | 60, 80, 100 kJ and cooling water |
| Test and part | wafer tester | 12 logic, 8 memory or 4 processor dies |
| or only part | die saw | 9, 6 or 3: the bad ones are found out by packing |
| Mount | die bonder | lead frame and bonding wire |
| Pack | packaging press | resin for chips, ceramic for a processor |

The better yield of a tested wafer is a fixed number, not luck: the same work gives the same goods.

## By hand

A chip can be built from single transistors on a ceramic plate before the first wafer line stands: six for an inverter, 24 for an adder, 80 for a memory. That is why one wants a wafer line.

## What is in the box

33 packaged circuits: gates, three-state buffer, selector, decoder, encoder, display decoder, adder, comparator, arithmetic unit, latches, flip-flops, registers, counters, shift register, memory of 16 by 4 bits, bus, clock distributor, timer, both converters, crystal clock, adjustable clock and the microcontroller. All but the converters, the clocks and the microcontroller are plain gates ([DIGITAL_LOGIC_ENGINE](DIGITAL_LOGIC_ENGINE.md)); the converter from volts to a number is fifteen comparators and gates, the way back a ladder of resistors.

Program and data memories of a computer (1024 and 512 bytes a chip) and the processor are not simulated gate by gate: they are part of the E8 ([COMPUTER_ARCHITECTURE](COMPUTER_ARCHITECTURE.md)). The player builds adder, register, arithmetic unit and memory from gates first, as goals of the stages.

A chip of the player's own has up to 64 gates and 18 signal pins and is pressed from logic dies like the others.
