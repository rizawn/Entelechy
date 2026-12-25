# Batteries

| Kind | V | kJ | A out | Ohm |
|---|---|---|---|---|
| sealed cell | 12 | 40 | 8 | 0.10 |
| bank | 48 | 1500 | 40 | 0.05 |
| rack | 120 | 6000 | 60 | 0.06 |

Electromotive force `V × (0.9 + 0.2 × state of charge)`. Charging takes at most half of the rated amperes and tapers off at the end. 85 % of the energy is stored; the rest is heat.

**Chargers** are motor and generator in one: they take from an alternating line into a small store and give from it at 80 % of their rating. Battery charger 55 V 1 kW, rotary converter 138 V 4 kW, traction substation 600 V 12 kW with a flywheel of 80 kJ. They ask for less when the line sags, so they do not pull down their own source.

`charge` is a field of the building and is saved. `test_batteries_store_and_give_back_less_than_they_took` in `tests/test_era3_dc.gd` checks the cycle.

These are sealed units of a game. Nothing here describes how a real battery is made.
