# A counter

1. "Take a copy to work on" at [BP-014](../blueprints/core/bp-014-counter.md). Four bits count from 0 to 15.
2. "Try it by hand": RESET, then ENABLE on 1, then "Clock" at CLOCK. Below, the line of COUNT0 goes up and down half as often as CLOCK, COUNT1 a quarter as often.

![Counting](../img5/test_counter.png)

3. Your own test: `RESET=1 RESET=0 ENABLE=1 CLOCK^5 COUNT?5 CLOCK^11 COUNT?0`

**Slower clocks.** That is a clock divider, [BP-015](../blueprints/core/bp-015-clock-divider.md): every halving is one bit of a counter.

**In the works:** lead DONE of a machine interface to CLOCK. It counts every piece the machine makes.

**Mind:** without current it forgets, and signals from outside can have more than one edge. Lead them through [BP-016](../blueprints/core/bp-016-input-conditioner.md).
