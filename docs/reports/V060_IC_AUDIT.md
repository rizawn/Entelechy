# Packaged circuits | 0.6.0

33 kinds: 25 chips of gates, timer, amplifiers, regulator and the like, and the microcontroller. No logic chip has a rule of its own; each one is the gates written in `chips.gd`, and the same text draws its inside in the handbook.

| Asked for | Test | Result |
|---|---|---|
| Making | `test_era4_audit`, survival phase 4 | every chip has a recipe out of dies, frame, wire and moulding compound |
| Function | `test_era4_logic` | each logic chip against arithmetic written a second time by other means |
| Pins | `test_era4_circuits` | the examples use them by number; a chip put in the wrong way round is named |
| Current | the same | a complementary inverter at rest takes less than 0.1 mW; every change costs |
| Timing | `test_oscillators` | the timer and the clock chip swing as often as their parts say |
| Supply | `ElParts` | below 3 V nothing, above 18 V burnt; memory and processor chips 4.5 to 5.5 V in a computer |
| Load | `test_board` | an output sags with its load and heats up |
| A chip of one's own | `test_a_chip_of_ones_own` | full adder: 5 gates, all 8 rows, recipe, item, save; analog parts and empty boards are refused |

**Limits:** up to 18 pins and 64 gates for a chip of one's own. The number of dies a chip needs grows with its gates.
