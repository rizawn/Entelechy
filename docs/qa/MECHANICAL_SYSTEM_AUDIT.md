# Shafts

| Question | Evidence | Result |
|---|---|---|
| Hand crank with 1, 2, 3 crushers | 51.7, 29.1, 6.4 rpm; 67, 75, 24 W. The same as in 0.3.6: the hand has not been made stronger | PASS |
| Behind a 2:1 gear pair | 62.3, 50.4, 38.5 rpm | PASS |
| Every gear part has the ratio it names | `test_gear_parts_have_their_ratio` | PASS |
| Clutch, torque limiter | six brakes of 300 N·m: engine 165 rpm, behind the limiter 0 rpm | PASS |
| Flywheel stores and returns, creates nothing | `test_flywheel_and_tachometer`, `test_sim :: test_flywheel_stores_energy` | PASS |
| Loops refused, second source adds | `test_sim`, native `test_sources_add`, `test_sources_conserve` | PASS |
| Water wheel needs running water | `test_industry` | PASS |
| Removed part leaves no ghost in the network | every machine in 4 directions | PASS |
