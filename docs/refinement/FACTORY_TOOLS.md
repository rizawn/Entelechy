# Planner, settings, overlays and statistics

**The plan** (tab Planner) counts from the recipes the machines use: runs a minute, machines, power, what has to be brought in. "Other way" takes the next recipe that makes the same good, the last one is to bring it in. A good that would go into itself is cut there, named, and brought in.

**What stands** holds the plan against the world. Every step says how many machines stand, what is wanted, what they could do at the speed they have now and what they did in the last minute, and why the first of them does not work. The narrowest step is named.

**Curves** (tab Factory, click a good): what was made and used in every ten seconds of the last ten minutes. The last bar is the present, the mean is the history. At most 60 values are kept for a good, and a good without any for ten minutes is forgotten. The curves are not saved with the world.

**Settings given on**: G or the middle mouse button takes a machine into the hand and remembers its settings. Every machine of that kind placed afterwards is set like it, and H sets one that stands already. Given on are recipe, gear, limit, filter, reach, mode and program. Never given on are what is inside, progress, energy, boards, tools, addresses and wires. A new recipe gives back what was in the machine, as it always did.

**Overlays** (N forward, Shift+N back, or the bar over the slots): shafts, steam, water, current, ore fields, item direction, signals, machine state, bottlenecks, worksite. One at a time, none by default, within 45 m for the last five. Green works, yellow waits, red needs help. Each one asks the running simulation; the worksite asks the same question as placing a workbench there.

**At a machine**: what went in and out in the last minute, how busy it was, and the power it asks for.

Known limit: machines are counted by the recipe they are set to, so one that serves two lines counts for both plans.
