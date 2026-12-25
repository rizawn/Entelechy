# Smart factories

Let machines decide where they stand, and let one place know about all of them.

| Hall | Sensor | Controller does |
|---|---|---|
| Water | level at the tank | pump on and off, or its speed |
| Boiler | level, pressure | feed water, let go of the fire |
| Furnace | temperature | holds the line of the heater through K1 |
| Belt | proximity | counts pieces, stops at the wanted number |
| Store | level at a crate | stops the machine that fills it |
| Power | voltage, current | drops what can wait |

**Rules that save a night**

1. Two limits, never one: on below 25 %, off above 90 %. With one limit a pump flutters.
2. A dead sensor has to mean "off".
3. Keep the emergency stop of Era III in the line. A program may be wrong.
4. Each hall works alone. The data cable tells; it does not have to be there.
5. Put the controllers on a battery: they take a watt each.

A blueprint copies controllers with their programs and boards with their design.
