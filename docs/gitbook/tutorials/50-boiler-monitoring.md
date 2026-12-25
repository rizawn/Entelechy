# A boiler under supervision

Blueprint: [BP-026](../blueprints/core/bp-026-boiler-supervisor.md). It feeds water and coal and shuts both off when something is wrong.

**Build**

- Industrial boiler on a heavy foundation. An electric pump from a tank to its water side.
- A crate with coal and an electric arm from it to the boiler.
- Level, temperature and pressure sensor at the boiler. `T` at the temperature sensor until its scale goes to 400 degrees.

| From | To |
|---|---|
| Level, temperature, pressure | 1, 2, 3 |
| KEY1 | 5 (ENABLE) |
| 8 (WARNING), 9 (SHUTDOWN) | LAMP1, LAMP2 |
| line, pump | through K1 |
| line, arm | through K2 |

**Run it**

1. KEY1 with an empty boiler. It fills up to 8 tenths and gives **no coal**: it was empty when it was switched on, and SHUTDOWN is lit.
2. Look at it, then KEY1 off and on. Coal comes, steam rises. Above the set pressure the arm stands still.
3. Set the sensor to a scale of 100 degrees. The same warmth is now more than the whole scale: WARNING, SHUTDOWN, pump and arm stand.

**What the board is not:** a safety valve. The valve and the float of the boiler work without it and cannot be switched off by it.
