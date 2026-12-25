# Every item | 0.5.0

Summary of `docs/qa/ITEM_FUNCTIONAL_AUDIT.csv`, which `tests/audit_report.gd` writes from the last run of all suites. One line per id is in `docs/qa/FULL_ITEM_FUNCTIONAL_AUDIT.md`.

**576 of 576 ids pass every test that applies to them.** That is a statement about tests. In the survival play fewer were used, see below.

| Era | Ids | Passed |
|---|---|---|
| I | 108 | 108 |
| 1.5 | 92 | 92 |
| II | 208 | 208 |
| III | 168 | 168 |

| Test | Passed | Does not apply |
|---|---|---|
| Can be got | 576 | 0 |
| Recipe | 567 | 9, found in nature |
| Placed | 298 | 278 |
| Clicked | 310 | 266 |
| Works | 576 | 0 |
| Works with others | 576 | 0 |
| Saved and loaded | 576 | 0 |
| Regression | 576 | 0 |

Recipes: 696 of 696 passed (`docs/qa/RECIPE_VALIDATION_REPORT.md`).

## Era III in the survival play

A script built the electrical age with materials it had gathered itself. No person has. It did not use everything:

| Kind | Used in the play | Only in tests |
|---|---|---|
| Pieces that can be placed, 95 | 46 | 49 |
| Materials, parts, components, tools, railway cars, 73 | 58 | 15 |

**Only in tests, can be placed.** The induction motor, limit switch and power factor meter were made, but never put down.

- Motors and storage: induction motor, DC motor, great motor, battery bank, battery charger.
- Switches and meters: limit switch, power factor meter, isolator, 24 V contactor, push buttons, selector switch, pressure, temperature and speed switch, wattmeter, energy meter, waveform analyzer, signal lamp, alarm bell, capacitor bank.
- Lines: transmission tower, cable pit, pole transformer, street lamp.
- Railway: curve, both switches, signal.
- Water, steam and air: solenoid valve, magnetic steam valve, industrial electric pump, high-capacity pump, ventilation fan, forced cooler.
- Electric versions of: melting furnace, crusher, ball mill, rolling mill, lathe, milling machine, drill press, press, saw, wire drawing machine, coil winder, concrete mixer, pipe former, fastener machine, ore washer.

**Only in tests, others:** armoured cable, and fourteen components for the board: bench motor, 10 ohm resistor, rheostat, paper capacitor, indicator lamp for 230 V, buzzer, solenoid, bench transformer, selector, closing push button, industrial relay, latching relay, small contactor, 10 A panel breaker.

"Only in tests" means that the piece was given to a test, connected, run, saved and loaded there. It says nothing about how it feels to earn and use it in a world.

## How to read the evidence column

The table keeps the first six proofs of an id, and the survival play is added last. An id with many tests can therefore have been used in the play without the table saying so: this holds for 6 of the others and 10 of the placed pieces of Era III. The two figures above come from the table together with the scripts `tests/era3_check.gd` and `tests/era3_grid.gd`.
