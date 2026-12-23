# Water

Scripted, in the real simulation. Not played by a person.

| Question | Evidence | Result |
|---|---|---|
| Every part with a water port: water goes in and out only at the ports shown, in 4 directions | `test_audit_water :: test_water_ports_of_every_part_in_every_direction`, 17 kinds | PASS |
| Valves shut, open, and keep their position in a save | `test_every_valve_shuts_opens_and_saves_its_state` | PASS |
| Hose and siphon in eleven situations: primed and not primed from above, equal height with equal and with unequal fill, goal higher, source empty, goal full, valve shut, valve opened again, hose taken off, hose tied and primed again | `test_siphon_in_ten_situations` | PASS |
| Hand pump lifts only while it is worked | `test_hand_pump_lifts_only_while_held` | PASS |
| Beam pump, industrial pump, steam pump | `test_steam`, `test_era2_heat :: test_steam_and_industrial_pumps_lift` | PASS |
| Bucket, half bucket, funnel | `test_steam :: test_bucket_to_crate_by_steam`, `test_audit` | PASS |
| Intake only at the water, meadow refused | `test_audit_parts :: test_wheel_intake_and_tap_at_their_own_places` | PASS |
| Lake to mill without anyone carrying water, 15 minutes | 196.8 l drawn, tank 200 l full, boiler 20 l, engine 229 rpm, 200 ore crushed | PASS |
| Books: poured + drawn + condensed = inside + boiled + spilled + used | checked after every chain and after each of 2800 random steps | PASS |

Decision, not a defect: water does not climb to a pump by itself. The pump stands beside the intake.
Not modelled: friction in pipes, water hammer, freezing.
