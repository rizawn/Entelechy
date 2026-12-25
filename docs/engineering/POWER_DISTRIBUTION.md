# Distribution

**Cables** (`EraThree.CABLES`) have cores, ohms per metre, rated amperes and volts, and a span. Each core is a branch of its own. A cable warms with the square of its amperes (time constant 20 s) and is burnt at 2.5 times its steady heat; volts more than 10 % above its cover's rating burn it as well.

**Posts.** A cable end belongs to a way: a named group of posts such as "400 V" or "line". `Ports.link_between` compares both ends, so two machines may be joined by several cables at different posts.

**Joints** (poles, busbar, cable pits) join cables post by post. A busbar takes 16 cables.

**Loops** are solved like any other network.

**Texts:** island summary (sources, asked, delivered, lost, free) and, with electrical help switched off, one line for each cable with ohms, amperes, drop and loss.

Measured: 71 m at the same load lose 2.69 W in all three wires together at 400 V and 0.07 W at 3300 V.
