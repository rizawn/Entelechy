# Machines of your own

**Status: built, not yet played by a person**, from stage 62.

A machine of your own is a plan of units: motors with gearbox, shaft, screw or belt, oil and air circuits, axes, robots and controllers, and the wires between them.

1. Write it at the design desk, or take a copy of [BP-204](../blueprints/plans/bp-204-custom-motor-gearbox-unit.md) to [BP-210](../blueprints/plans/bp-210-custom-machine-manufacturing-cell.md) and change it.
2. Try it. Its tests run by the same rules as the works.
3. Close a revision. The machine assembly bench can now build it, and says what it costs.
4. Put it on a machine stand and wire the posts of the stand: IN and OUT are what the plan calls `STAND.IN1` and `STAND.OUT1`.

What was built keeps the revision it was built after. While one of them exists its plan cannot be closed again; go on with a copy.

[BP-249](../blueprints/plans/bp-249-custom-machine-assembly-factory.md) is a hall that builds them and lets the first one test the next.
