# Direct current engineering

**Status: available**, from stage 22.

Volts push, ohms hold back, amperes are what comes of it: `amperes = volts / ohms`. Watts are volts times amperes.

A circuit has to close. Current leaves the plus post, passes the load and comes back to the minus post. A cable with two cores carries both ways at once. A control wire has one core, so you need two of them.

| | Series | Parallel |
|---|---|---|
| Wiring | one after the other | side by side, on the same two wires |
| Amperes | the same everywhere | add up |
| Volts | are shared out | the same for all |
| One part burns out | all go dark | the others stay on |

**Why 120 V:** the older current of 48 V needs 2.5 times the amperes for the same watts. A cable turns `amperes² × ohms` into heat, so it loses about six times as much.

| Source | Volts | Watts | At |
|---|---|---|---|
| Hand generator, on a board | 24 | 40 | while you hold the crank |
| Sealed cell, on a board | 12 | up to 96 | 40 kJ, comes empty |
| Small dynamo, industrial dynamo | 48 | 320, 2400 | 120 rpm |
| Direct current generator | 120 | 1500 | 150 rpm |

A generator holds its volts at its speed. Below that speed the volts fall with it. Asked for more than its shaft gives, it slows the shaft down and the volts sag for everyone on the line.

Direct and alternating current do not mix on one line. The machine that does not fit says WRONG CURRENT and takes nothing.

Next: [the first circuit](../tutorials/09-first-dc-circuit.md), [series and parallel](../tutorials/10-series-and-parallel.md).
