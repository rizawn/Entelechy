# Era III (v0.5.0) plan and checkpoint

The full request is in `DIRECTIVE.md` (346 sections). Work starts on `dev/v0.5.0-electrical`, cut from the
commit that v0.4.0 is exported from. Nothing of Era III goes into the game tree before that.

## What is there already

- A pilot current (Era I.5): one 48 V source per group, cables that count out and back as one line,
  conjugate gradients in `plant.c`. Dynamo, motor, converter, lamp, switch, fuse, meter, poles, panel, breaker.
- No terminals, no polarity, no alternating current, no storage, no relays.
- No railway: it was deferred in v0.4.0. Phase G has to build rails, a wagon and cargo handling first.
- One global water level: a lake has no fall. Hydroelectric power can only come from rivers.

## Decisions

1. **One solver, in the core.** `core/src/circuit.c`: every part is a branch with an electromotive force
   behind an impedance, solved as phasors by nodal analysis. Direct current is the case without
   imaginary part. Transformers are ideal ones behind their winding impedance. Sources have current
   limits in both directions. The pilot current moves onto it; its old solver goes away.
2. **Posts.** Every electrical machine has named posts and says which branches lie between them. A cable
   joins posts: one core joins one post to one post, two cores a pair, three cores three phases. Old saves:
   a cable without post names joins the first pair at both ends, which is what it did.
3. **Two sizes of the same thing.** Large equipment stands in the world. Small components (resistor, relay,
   push button, fuse, meter, cell) are mounted on a board. The electrical workstation and the control
   cabinet are both boards: parts, wires between their posts and a terminal strip to the outside. The board
   editor draws symbols, so it is the circuit diagram as well.
4. **Machines keep their shaft model.** An electric crusher is a crusher whose node in the shaft network
   has a motor as its source. Recipes, speeds, stalls and books stay as they are. A conversion kit turns the
   older machine into the electric one in place.
5. **Motors and generators** have back electromotive force and winding resistance (direct current) or slip
   (induction). A few joules lie between shaft and wire, so that nothing is counted twice.
6. **Frequency** comes from speed and poles. A second alternator joins only when it is in step, which here
   means on the same shaft. Everything else is refused with the reason.
7. **Content is data** (`era_three*.gd`), merged like Era II. Seven stages, one per phase.

## Order

core and native tests, posts and cables, boards and components, phase A, B, C, D, E, F, G, presentation,
audit, survival run, book, export.

## Resume here (2026-12-24)

- Content of all seven phases is in the game: 168 definitions, 85 machines, stages 22 to 28. Native tests, all 31 suites, the scene checks and the audit pass.
- Survival play `tests/era3_check.gd <folder> <first> <last>`: phases 1 to 9 passed in the last run of each: direct current, alternating current, distribution, control, electrified works, storage, power station and railway, plan and state, a new process.
- Written: engineering notes, guides, tutorials, catalogues, provenance, pictures, reports of tests, items, play, performance, pictures, known issues, changelog for developers.
- Still open, all on the Windows PC: benchmark of the electrical works with the engines in steam, last run of all tests, export 0.5.0, test of the exe (steps 81 to 88), release report and manifest. The order is in `docs/qa/QA_CONTINUATION_CHECKPOINT.md`.
