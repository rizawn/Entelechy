# What 0.7.0 leaves ready for an age of automation

A look ahead, not a promise. Nothing named "missing" here exists in the game.

| Idea | What is there already | What is missing |
|---|---|---|
| Control by a program of steps | three controllers of Era IV with a processor each, four boards in a rack on one backplane, 12 lines | a language of contacts or steps, inputs and outputs that grow with modules, changing a program while it runs |
| Sequences | latches, counters, timers out of parts, BP-030 | a picture of steps and conditions, and a way to look at where a sequence stands |
| Robots | electric arms that take from one place to another, position and proximity sensors | an arm with more than two ends, a path, a grip that chooses, room it may not enter |
| Many controls that talk | data cable, hub, addresses, 20 bytes a step; bus cable for signals | messages with an answer, a time after which silence is a fault, priorities |
| Warehouses that run themselves | crates, silos, route gates, item reader with three kinds, component feeder | places with addresses, a list of what lies where, orders that wait for goods |
| The works as a whole | monitoring stations, planner with measured figures, orders of boards in a queue | orders for any goods, a plan over several machines, a share of power for each |

## What should stay as it is

- One netlist, one solver for boards, one for power. A new control that is not a circuit should read and write the same volts at the same posts.
- Interfaces only hold a machine, they never make it work without power, material and room.
- Programs of players see nothing of the PC.
- Blueprints are data.

## What will get tight

- **Time.** On the four cores of the server a hundred controllers that compute without a rest take longer than the time they live through. Before a works gets a thousand, boards have to be worked out on more than one core. The boards are independent of each other within a step, so that is possible; the static arrays in `core/src/board.c` and `analog.c` would have to go first.
- **Screws.** Twelve screws and four contacts are enough for a pump, not for a line. The rack helps, a module that adds more would help further.
- **Reading along.** With fifty boards nobody opens them one by one. Something has to say which one of them is in trouble.
