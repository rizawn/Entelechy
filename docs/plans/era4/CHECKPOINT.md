# Era IV (v0.6.0) plan and checkpoint

The full request is in `DIRECTIVE.md` (246 sections). **No code of Era IV exists.** Section 003 asks for a verified 0.5.0 first; the gates are listed below.

| | |
|---|---|
| Branch | `dev/v0.6.0-electronics`, not made yet. It is cut from the released 0.5.0 |
| Parent commit | open: the commit of the 0.5.0 release |
| Stage | 0, baseline and migration |
| Last verified build and tests | `docs/migration/MIGRATION_CHECKPOINT.md` |

## Gates of section 003

| Gate | State on 2026-12-25 |
|---|---|
| Migration sufficiently verified | see `docs/migration/MIGRATION_CHECKPOINT.md` |
| 0.4.0 requirements | released as a candidate; its railway was made in 0.5.0 |
| Electrical solver, terminals, boards, manufacturing | tests pass on this PC |
| Water and steam regression, older saves | tests pass on this PC |
| 0.5.0 requirements, exported game verified | see the migration checkpoint |

## What the present solver can and cannot do

Read in `core/src/circuit.c`, 380 lines. Nodal analysis with phasors, sparse elimination, up to 12 288 nodes and 16 384 branches, no allocation, one static work space.

- Every branch is linear, `e` behind `r + jx`. The only thing that is not linear is the current limit of a source: solve, hold or free the branch, solve again, at most 24 rounds. That loop is the place where diodes and transistors can go.
- It is a steady state. A capacitor is only a reactance. Rectifiers with smoothing, RC timing and oscillators (sections 035, 048, 049) cannot come out of it.
- Parts have two ends, transformers four. A transistor needs a source that is controlled from a third terminal, which makes the matrix unsymmetrical; `factor` relies on symmetry.
- One alternating frequency for each island.

## Proposal for stage 1, to be checked by tests before anything is built on it

1. `circuit.c` stays as it is for power. Its results and saves must not change by one digit.
2. A second solver, `analog.c`, for boards: small circuits (some hundred nodes), real numbers, in steps of time. Capacitors and coils by backward Euler, diodes and transistors by Newton's method with limited steps, an unsymmetrical matrix. A bounded number of rounds; if it does not settle it says so.
3. A board meets the network at its terminal strip as a load or a source, one step apart, with the energy between them counted, as motors do it with the shaft today.
4. `digital.c`: events in a queue with four states (0, 1, unknown, high impedance), a delay for every part, a budget of events for each tick.
5. The computer runs on instructions with a budget, not on gates, once the player has built the parts out of gates.

Compared by hand in the tests: divider, RC charge at one and five time constants, half wave and bridge with capacitor, zener, transistor as a switch and as an amplifier, NOT gate of transistors.

## Next

The directive of Era V (`docs/plans/era5`) builds on this era; its checkpoint lists what it asks of the design here.

Close the gates. Then stage 1 with `analog.c` and its unit tests, before any item is registered.
