# Metallurgy

Ore, crushed ore, concentrate, cast iron, steel, rolled goods: each step is a recipe in a machine with heat (joules) or torque and turns.

- Fire machines have `scale` and `burns`. The blast furnace burns coke and charcoal only.
- Heat is stored in the machine; a cold furnace first warms up. A run takes the heat of its recipe.
- Coke is material and fuel in a blast furnace. What arrives by arm or belt goes to a cold fire first, then into the tray, then keeps the fire supplied (`Logistics.accepts`, `give`).
- Slag, ash, tar and foundry waste come out as goods. Slag and foundry waste go back into use.
- Bronze is three parts of copper and one of tin.

All recipes: [recipe index](ERA_II_RECIPE_INDEX.md).
