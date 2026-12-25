# Water after the electrical work | 0.5.0

Water is what the electrical part of the game leans on: boilers, condensers, pumps, float switches. All older water tests were run again on 2026-12-24 without a change to them, and new ones added.

| Question | Evidence | Result |
|---|---|---|
| Ports of every part, four directions | `test_audit_water`, 10 of 10 | pass |
| Hose and siphon in ten situations, hand pump, valves with their position in a save | same suite | pass |
| Lake to mill without a hand, 15 minutes | 196.8 l drawn, 2.8 l boiled, 200 ore crushed, tank 200 l | same as 0.4.0 |
| Industrial works at the lake, 10 minutes | 107.0 l drawn, 3.8 l boiled, engine 237 rpm | same |
| Condenser, 5 minutes | 1.49 of 1.83 l back | same |
| One hour of a factory with 34 machines | energy book closes to 0.0 J of 14 640 kJ | same |
| Random building, four seeds of 700 steps | no litre and no piece gained or lost | pass |
| Steam and water suites of Era 1.5 and II | `test_steam` 19, `test_era2_heat` 9 | pass |

New in this version:

| Part | Evidence |
|---|---|
| Three electric pumps | 22, 80, 215 l in 20 s; what leaves the lake tank arrives |
| Solenoid valve | shut without current, open with it: `test_solenoid_valve_and_sensors` |
| Float switch with pump | 200 l tank full after 155 s, stops and starts by itself |
| Forced cooler | wins more water back at a condenser |
| River turbine | takes work from the stream, no water: 112 rpm, at most 1105 W |

No change was made to how water flows. Known limits stay: no friction in pipes, no water hammer, all lakes on one level.
