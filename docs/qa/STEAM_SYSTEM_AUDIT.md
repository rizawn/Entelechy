# Fire, boilers and steam

| Question | Evidence | Result |
|---|---|---|
| Every steam port in 4 directions | 24 kinds | PASS |
| States are told: low water, no fuel, heating, steam, held back, damper | `test_boiler_states_are_told` | PASS |
| Small boiler never gives more than 2400 W | two cranks, engine, assembler and arm together took 2346 W | PASS |
| Industrial boiler six times that | `test_big_boiler_makes_six_times_the_steam` | PASS |
| Engines at idle and under load | small 232 rpm, 479 of 480 W; industrial 233 rpm, 1734 of 2400 W on the stand; turbine 489 rpm, 3827 of 4500 W on the stand | PASS |
| Two engines on one shaft | 419 W and 419 W at 229 rpm | PASS |
| Condenser returns water, never more than was boiled | 5 minutes: 1.83 l boiled, 1.49 l back | PASS |
| Condensed water goes back into the boiler | `test_condensed_water_goes_back_into_the_boiler` | PASS |
| Heat exchanger works only with lost heat | `test_heat_exchanger_boils_with_lost_heat` | PASS |
| Industrial works at a lake, 10 minutes | 107 l drawn, 3.8 l boiled, engine 237 rpm | PASS |
| Water gone, everything runs down, water back, it runs again | `test_light_goes_out_without_water_and_comes_back` | PASS |
| Energy books | gap under 200 J on the stand; 0.0 J of 14 640 kJ after one hour | PASS |

The engines did not reach their limits on the stand because the brakes there asked for less. The limit itself is tested in the native core.
