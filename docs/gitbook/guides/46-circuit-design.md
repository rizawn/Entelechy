# Circuit design

1. **Say what goes in and what comes out.** Give each a signal screw and a name.
2. **Look into the library.** Most circuits are two of those there, one behind the other.
3. **Build one stage, measure it, then the next.**
4. **Ask what each stage takes** from the one before. An output of a chip gives a few milliamperes; a relay wants 40; a motor wants amperes.
5. **Try it wrong**: input missing, supply too low, load too large. What burns?
6. **Keep it** in the library, then make a board of it.

| From | To | Put between |
|---|---|---|
| chip | lamp | 470 ohm |
| chip | relay, solenoid | NPN transistor with a diode across the coil, or a driver |
| chip | pump, contactor | relay module; its contact is K1 of the housing |
| chip | direct current motor | motor bridge on the board, motor drive in the hall |
| sensor | chip | nothing, or an amplifier |
| slow edge | counter | Schmitt inverter |
