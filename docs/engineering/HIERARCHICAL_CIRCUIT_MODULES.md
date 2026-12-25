# Circuits inside circuits

A module on a drawing is a box with the ports of another drawing as its pins. `SheetFlat.of` opens it when somebody needs the real circuit.

## Opening

1. Nets of a module get its path as a prefix: `M1/carry`. `+` and `-` stay what they are.
2. A port of the inner drawing becomes the net the pin outside hangs on.
3. Inner modules are opened in the same way, up to 8 deep, up to 400 parts in all.
4. Single gates are packed into chips. Gates of different modules share one chip: four NANDs out of four boxes are one NAND chip. Unused inputs of a chip are tied down.

Every part remembers where it came from (`M1/M2/R3`), so a rule, a burnt part or a probe can name the box and the part inside it.

## No circles

`Modules.circle` looks for a drawing that contains itself, over any number of steps, and names the way: "It contains itself: adder in sum in adder". The library does not offer such a module in the first place.

## Why modules cost nothing

There is no part called "adder". A module becomes its parts, on the board, in the bill and in the solver. A drawing made of modules and the same drawing opened by hand have the same fingerprint apart from the order of parts, and give the same volts.

## Where to look

`tests/sheet_test.gd`: an adder of four bits from full adders from XORs from NANDs from MOSFETs. `tests/test_era5_sheets.gd` and `tests/test_era5_custom.gd`: modules of one's own, on one board, and with a revision changed below them.
