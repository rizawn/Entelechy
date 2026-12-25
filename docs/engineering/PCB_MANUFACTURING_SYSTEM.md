# Making boards by the order

Era IV makes a board in six machines. Era V adds one that does it all, by order: the **industrial electronics assembler** (`scripts/core/orders.gd`).

## An order

"Which board, which revision, how many", up to 200, and up to 8 orders in a queue. The machine

1. takes the parts of **one** board at a time, from belts, arms and component feeders beside it;
2. begins only when all of them are there;
3. works by its shaft: two by two fields on concrete, 2.4 kW, three phases;
4. lays the board into its box and counts;
5. goes on to the next order when the number is reached.

"Call it off" ends an order; what was taken in and not yet used comes back. It never makes a board that was not asked for.

## What it takes

A clad blank of the kind of the board, etch resist, the coat of that kind, solder paste, and exactly the parts of the drawing. `Crafting` works them out from the design, so a board with one resistor more costs one resistor more.

## Component feeder

120 drawers. It hands over what the machine beside it lacks, one kind after another, without an arm (`feeds`). It takes from belts and arms.

## Used boards

A desoldering pump turns a finished board back into a bare one and its parts. Burnt parts and the solder are lost. **A bare board keeps its copper**, so it can only become the same board again. There is no way to use its blank for another one.

## Conservation

Every part that goes in is in a board, in the box, or was given back. `test_era5_world` counts orders that are finished and called off, `test_era5_custom` what mending and taking apart give back, `test_era5_stress` orders by the dozen.
