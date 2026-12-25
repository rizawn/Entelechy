# Direct current

A network without an alternator is a direct current network: `hz = 0`, all `x = 0`.

| Part | Model |
|---|---|
| Dynamo, generator | `e = k ω` behind the winding resistance, held at 105 % of rated volts by its regulator above rated speed. Peak current 1.5 to 2 times rated while it is cool |
| Battery | `e = V (0.9 + 0.2 × charge)` behind its resistance; gives up to its rated amperes, takes half of that. 85 % comes back |
| Motor | `e = k ω`, current `(V - e) / r`, torque `k i`. Turns with the polarity. Never feeds the line |
| Steam converter | constant watts from steam, up to 48 V |
| Lamp, heater | resistance `V² / W` |
| Hand generator | 24 V while its crank is held, 40 W |

Alternating consumers on a direct line are left out and say WRONG CURRENT, and the other way round. A line that holds both kinds of source is stopped with MIXED CURRENT; batteries only leave it by themselves.

Tests: `tests/test_era3_dc.gd` and the native `circuit` test.
