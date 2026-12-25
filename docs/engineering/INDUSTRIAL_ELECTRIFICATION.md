# Electrified machines

`EraThree.ELECTRIFIED` names an older machine, a voltage, watts and a speed. `with_machines` copies the older definition, takes away its shaft ports, and gives it a motor as the source of its own node in the shaft network. So an electric crusher **is** a crusher whose shaft has one member: recipes, stalls, speeds and books are the same code.

- up to 1 kW: 230 V on two wires; above: 400 V on three.
- **Motor kits** swap the kind in place and keep recipe, contents and storage.
- **Furnaces** draw into the fuel store of a fire; they take nothing once it is full.
- **Inserter** draws into the energy store that steam filled before.
- **Conveyor** is a belt whose drum is a motor, and it pulls up to eight belts.

Counters `worked:electric`, `worked:electric_assembler` and `worked:electric_furnace` feed the goals.
