# Digital logic

**Status: available**, from stage 32.

High is more than 70 % of the supply, low less than 30 %. Between them a chip does not know.

| Want | Take |
|---|---|
| both, either, not | AND, OR, inverter |
| are they different? | XOR |
| a sum | half adder: XOR for the sum, AND for the carry; full adder: two of them and an OR |
| choose one of two | selector |
| a number to one of eight lines | decoder |
| remember a bit | latch while E is high, flip-flop at the edge of a clock |
| remember four or eight | register |
| count | counter 0 to 15, decade counter 0 to 9, CO to EN of the next |
| many on one line | three-state outputs: only one may be on |

**A clock** comes from the adjustable clock, a crystal clock, the timer chip or your finger on a pulse button.

**A chip of your own:** a breadboard with logic chips only, fed from + and -. "Make a chip of it" turns it into one housing with the screws you used as pins. A packaging press makes it.

Each chip has a page with its gates and its truth table: [Integrated circuits](../items/chips/README.md).
