# Arithmetic circuits

1. **Half adder:** screws 1 and 2 to an XOR (sum, screw 3) and to an AND (carry, screw 4).
2. **Full adder:** the sum of the first half adder and screw 3 go into a second one. Both carries go into an OR.
3. **Four bits:** one adder chip. CI to minus. A at screws 1 to 4, B at 5 to 8, sum at 9 to 12.
4. **Subtract:** turn every bit of B round with XOR gates and set CI high: A + not B + 1 = A - B. One line for "subtract" goes to the other input of all four XOR gates and to CI.

Try 9 + 8: the sum shows 1 and CO is high. 17 does not fit into four bits. Lead CO to CI of a second chip and it does.
