# Analog electronics

`core/src/analog.c` works a board out in time.

- **Unknowns:** volts at every node, and the current of every source, coil and transformer.
- **Time:** backward Euler. It loses a little energy in every step and never makes any.
- **What bends:** Newton's method, with the step of each junction limited so that it cannot jump out of reach.
- **The matrix** is packed into the places that can be filled. Which places those are is worked out once for each layout (`lay_out`), so a board costs what its wires cost and not the square of its size. Where a pivot is too small, rows change places and the rest is solved in full.

| Limit | Value |
|---|---|
| Nodes | 512 |
| Parts of the solver | 2048 (a component is one to nine of them) |
| Pins of one part | 5 |

## Step length

`core/src/board.c` chooses it: long while nothing changes, short at an edge or when Newton's method finds no answer within ten rounds. The number of solutions in one call is bounded and `done` tells how far it came. A board that is faster than its budget is reported as "faster than the simulation can follow".

## Instruments

| Instrument | Shows |
|---|---|
| Laboratory supply | 0 to 30 V with a limit for its current; also ~1 and ~2, 12 V alternating with 50 Hz |
| Digital multimeter | volts between two points, amperes through a part, ohms of a circuit without current |
| Oscilloscope | up to four points over time, 200 readings each in a tenth of a second |
| Function generator | sine or square at the screw GEN |
| Frequency counter | hertz and share of the time a point is high |
| Component tester | how hard every part has to work, truth table of a circuit |
| Logic analyzer | levels of up to eight points over time |

They read the running solution. An instrument that is not on the bench shows nothing.

## Example

The transistor amplifier of the library has 47 kilohm and 10 kilohm at its base, 4.7 kilohm at the collector and 1 kilohm at the emitter. The volts at the collector swing four and a half times as far as those at the base, upside down: the ratio of the two resistors, not a number in a table.
