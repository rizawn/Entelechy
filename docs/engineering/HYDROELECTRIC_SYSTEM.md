# Hydroelectric power

`hydro_turbine` is a source of the kind MECH_SOURCE_RIVER in the shaft network. Its torque follows from the speed of the stream at its cell (`MechSim.wheel_flow`) and from its own speed; its power grows with the cube of the stream's speed. A turbine less than 4 m from another cannot be placed.

It drives an alternator through a gearbox like any other source. Measured: 112 rpm, at most 1105 W, in 1.45 m/s.

**Deferred:** dams and reservoirs. The world has one water level for every lake, so there is no fall to use. Pumped storage therefore does not exist either; water towers are storage for water, not for energy.
