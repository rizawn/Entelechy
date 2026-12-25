# When a circuit counts as proved

The same standard for BP-001 to BP-030 and for the drawings of players.

## 1. Structure

No hard finding of `SheetRules`: every module is there and not inside itself, every pin exists, every part that needs a supply has one the right way round, no two outputs drive one net, no output is undriven, no screw is used twice, no input of a chip floats.

## 2. Current

One second with all inputs low and one with all high: the solver finds an answer, no part takes more than it stands, and the circuit draws less than a housing gives.

## 3. Behaviour

At least one test, and all of them pass:

- **Table** for circuits without memory: every row up to eight inputs, 256 fixed ones beyond that.
- **Steps** for everything else: set, wait, pulse, look.

A test looks at what comes out, a level, a number, volts, how often, the state of a contact, and at burnt parts if it asks for them. An official blueprint has a test for its normal work, for its limits, for a sensor that is cut off where it has one, and for a power cut where it remembers something.

## 4. Copper

When it becomes a board: rules of the board, comparison of every pin with the drawing, and the tests of step 3 on nets that were worked out from the copper.

## 5. The world

For blueprints that run a machine: built with real machines, power, water and goods, in `test_era5_control` and in the survival play.

## How it is written down

`docs/qa/V070_OFFICIAL_BLUEPRINT_AUDIT.csv` has a column for each step with PASS, FAIL, BLOCKED, NOT RUN or NOT APPLICABLE. A blueprint is certified when no column says FAIL, BLOCKED or NOT RUN.

## What it does not promise

Tests show what they look at. A table over 256 of 512 rows leaves half unseen. Drift, noise and the age of parts are not in the simulation.
