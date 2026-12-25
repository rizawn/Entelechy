# Protection

One law for all of them (`Circuits._trip`): heat goes towards `(amperes / rated)²` with the device's own time constant and opens it at 1.3.

| Device | Rated A | Time constant s |
|---|---|---|
| cartridge fuse | 5 | 1 |
| panel breaker | 10 | 5 |
| fuse box | 15 | 2 |
| two-pole breaker | 16 | 6 |
| three-pole breaker | 25 | 8 |
| main breaker | 80 | 12 |
| motor overload relay | 2.5, 5, 10, 16 | 30 |

At 1.14 times the rated current a device never opens; at ten times it opens within two steps, a fifth of a second.

A click sets it again. A fuse costs a copper wire. The heat stays in the device for a while, so one that is set again at once opens sooner.

The overload relay opens only its contacts 95-96 and 97-98. It protects a motor when 95-96 lies in the coil circuit of the contactor.

Earth faults, arcs and electric shock are not modelled.
