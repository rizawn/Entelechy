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

## State

| Part | State |
|---|---|
| `circuit.c`, native tests | written, 32 534 checks pass outside the tree, waits for the branch |
| everything else | not started |

## Resume here (2026-12-24)
- Done: native circuit core, Circuits/CircuitNet/Sensors/CircuitText, all machines, components, items and recipes merged into the registries, stages A to G (Quests 22 to 28), CircuitGoals.
- Registry check: every new id has a recipe and a stage. Named in stage G but not defined yet: rail, rail_curve, rail_switch, rail_buffer, rail_station, rail_signal, catenary_mast, contact_wire, traction_motor, ore_wagon, electric_locomotive.
- Next: CircuitUse (choose the post with [T], first free post by default, pliers, test meter, switch, push, reset, mend, motor kit in place); Ports.link_between has to compare the posts a and b; burnt cables give no refund; Blueprints keep set, link posts and board.
- Then: board (workstation, cabinet) with its view and strict reading in BuildingIo; models and icons for all new ids; views of cables, lamps and meters; fan and forced cooler; railway; audits.
- Not run since the switch to Circuits: world, foundation, build, streaming, industry, view, factory, flow, bench, plans, era2_heat/civil/works/recipes, scene checks.
- Era II (main tree): phase 7 of the survival play passes; phase 8 needed the plan's concrete cast on the spot, era2_check.gd and era2_kit.gd changed for it, rerun of 8 and 9 logs to build/era2/8.log and 9.log.
- Era II phase 8 rerun: 11 passed, 1 failed (plan.built_again). The script let go of the made parts before casting, so tidy() put them in the crates. Order changed in era2_check.gd, not run again yet; phase 9 has to follow a passing phase 8.
- test_items.gd does not end within 100 s in the v0.5.0 tree (no result yet): find out whether it is slow or hangs.
