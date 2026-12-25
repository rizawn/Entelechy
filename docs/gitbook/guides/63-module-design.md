# Module design

**Status: available**, from stage 38.

A closed revision can stand in another drawing as one block with its inputs and outputs. Inside it stays the circuit you proved, down to the last resistor.

**A good module**

- does one thing,
- has names that say what goes in: `LEVEL`, not `IN3`,
- pulls its open inputs to the side that does no harm,
- has a test for a cut cable and one for a power cut.

**Revisions.** A drawing uses a certain revision of a module. When you close a new one, nothing changes by itself: choose it at the block, and run the tests again.

**Inside each other.** Modules may hold modules. A module cannot hold itself, at any depth: the desk refuses the circle.

**What it costs.** Look at Parts: the list counts everything inside. Two half adders with one gate each left over still cost two chips.

**More signals than screws.** A housing has 12 screws. What has more is a module and nothing else, for instance an adder of four bits.

"Look inside" opens a block to read. "Open it here" takes it apart into its own parts.
