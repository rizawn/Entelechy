# Shaft and wire

The shaft networks step 60 times a second, the circuits 10 times. Between them lies a small store of joules in every motor and generator.

1. `circuits.gd` reads the speed of each shaft and the volts of the last step.
2. `emach_step` turns the rating plate and that state into a branch for the circuit and a torque line `t0 - k ω` for the shaft. Both come from the same constants, so volts times amperes less winding heat is torque times speed.
3. The circuit is solved. A **generator** may only give what its store holds; the shaft fills that store by carrying a torque.
4. A **motor** puts what it took into its store; the shaft takes the work out. If the shaft took more than was paid, the motor carries a debt and pulls again only when that is covered.

So neither side can take what the other has not given, whatever the order of the steps.

**Books** (`session.ledger`): `current_made`, `current_used`, `wire_loss` and the shaft side are counted. A closed loop motor → generator → motor runs down (directive §250): `test_no_machine_feeds_itself` in `tests/test_era3_ac.gd`.

Heat: rated current for good warms a winding to 1 with a time constant of 60 s; at 2.5 it is burnt. A fan beside it allows a fifth more.
