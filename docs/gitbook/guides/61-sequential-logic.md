# Sequential logic

**Status: available**, from stage 40.

A circuit that leads its output back to its input can remember.

| Circuit | Remembers | Blueprint |
|---|---|---|
| Latch | one yes or no, set and reset by levels | [BP-011](../blueprints/core/bp-011-set-reset-latch.md) |
| D flip-flop | one bit, taken over when CLOCK rises | [BP-012](../blueprints/core/bp-012-d-flip-flop.md) |
| Register | a number | [BP-013](../blueprints/core/bp-013-register.md) |
| Counter | how often CLOCK rose | [BP-014](../blueprints/core/bp-014-counter.md) |
| Clock divider | every second, fourth, eighth pulse | [BP-015](../blueprints/core/bp-015-clock-divider.md) |

**The edge.** A flip-flop looks at D only while CLOCK goes from 0 to 1. Before and after, D may do what it likes.

**After a power cut** all of them are empty or stand anywhere. Every official one has a RESET; give it once at the start. The control blueprints do that by themselves with a capacitor that is empty at first.

**Signals from outside** may be neither high nor low for a moment, or come and go several times. A counter counts every one of them. Lead such a signal through an input conditioner first, [BP-016](../blueprints/core/bp-016-input-conditioner.md).

**Loops.** A gate whose output comes back to its own input through no memory swings or stands in between. The desk warns of it.
