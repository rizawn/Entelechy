# Thermal simulation

Ten steps a second, one `plant_step` of the core for each fire, boiler and connection.

- A vessel holds water (litres) and steam (joules). Pressure is the fill, 0 to 1.
- A fire burns fuel at most as fast as its size allows (`scale`, 1 for the small boiler, 6 for the industrial one). Heat goes into the water first, then makes steam.
- Water used up by boiling is taken from the vessel and counted under `boiled`.
- Low water holds the fire back; full pressure closes the damper.
- A condenser takes the exhaust of the engine it touches, at most 6 kW and 6 kW for each radiator, and gives water back (`condensed`), never more than was boiled.
- A heat exchanger takes a part of the loss of a hot furnace.

Books: `fuel = stored + steam_used + steam_lost + lost + fire_work`. Tests hold it to 50 J on the stand and to 0.01 % over an hour of work.

Left out: temperature of single pipes, pipe friction, bursting. These are numbers of a game and no guide for building a boiler.
