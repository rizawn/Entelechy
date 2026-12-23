# Current

| Question | Evidence | Result |
|---|---|---|
| Industrial dynamo, reinforced cable, motors | 658 W given, 648 W used, 47.3 V, breaker 13.7 A | PASS |
| Overload lowers the voltage | five motors and six lamps: 412 W wanted, 320 W given, 41.7 V | PASS |
| Fuse and breaker open and are set again | `test_limits`, `test_breaker_opens_and_resets` | PASS |
| A motor cannot feed its own dynamo | `test_a_motor_cannot_feed_its_own_dynamo` | PASS |
| Second source in one net refused | `test_second_dynamo_is_refused` | PASS |
| Poles, switch, lamp, saved cables | `test_thermometer_and_poles`, `test_light_goes_out_without_water_and_comes_back` | PASS |

One voltage a net, one source a net. Alternating current is not part of this era.
