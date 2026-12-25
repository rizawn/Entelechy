# Robots

**Status: built, not yet played by a person**, from stage 49.

| Arm | Good at |
|---|---|
| cartesian, gantry | straight ways over a field |
| SCARA | quick work on a table: laying parts on a board |
| six-axis | reaching into machines, heavy pieces |
| palletizer | stacks |
| inspection arm | looking at pieces with a camera |

**It works from where it stands.** `place FEEDER crate 1 2` is one metre ahead and two to its right. Turn the arm and all its places turn with it.

**It says what is wrong and stands still.** A place that is not there, a wall in its way, the wrong tool, a missing piece. After you have looked, click it: it goes on at `RECOVER:`, or from the beginning. After a loss of current it never moves by itself; [BP-109](../blueprints/plans/bp-109-robot-recovery-routine.md) shows how it brings back what it still holds.

**One hand, one tool.** `change assembly_tool at RACK` swaps it at a tool rack. A machine interface tells it when a press is done and keeps the press still while the arm is in it: [BP-108](../blueprints/plans/bp-108-robot-machine-tending.md).

**Two arms, one place.** A zone marker with a number belongs to whoever claims it first.

Whole cells: [BP-110](../blueprints/plans/bp-110-integrated-controller-and-robot-production-cell.md), [BP-240](../blueprints/plans/bp-240-robotic-pcb-assembly-line.md), [BP-241](../blueprints/plans/bp-241-robotic-machine-tending-cell.md).
