# The electric railway

**Track** (`rails.gd`). Pieces have legs with ends; ends that meet within 30 cm of height join. A place on the track is `[cell, leg, metres, direction]`, so a train does not depend on physics bodies. Pieces: rail 1 m, curve and switches with a radius of 2.5 m, buffer stop.

**Trains** (`trains.gd`, `train.c`). A train is a list of cars. Mass, slope, rolling (0.06 N/kg), brakes (1.8 N/kg) and the motors' force go into the core, which gives back speed, way, work and heat. Cars couple when they touch at walking speed.

**Current.** A locomotive's motor is a part of the circuit that is wired anew in each step to the mast wire above it and to the rail feeder of its track. Four notches put 45, 20, 8 and 0 ohm in front of it. The gear gives 3 m/s at rated speed, and the pull to take a full wagon over a step of the ground (25 cm). Notch 0 opens the circuit.

**Chain:** power station → 400 V → traction substation (600 V direct) → rail feeder → contact wire → locomotive → wagon → platform. It is played as a whole in the survival run, with ore and refined copper of the player's own mine. **An automatic train** stops at platforms, at a dead signal, behind another train, and turns back where the track or the contact wire ends.

**Cargo.** A platform is a crate of 400 pieces. It hands pieces to the wagon that stands in front of it one by one, or takes them. The goal counts pieces that an electric train carried 20 m or more.

**Automatic runs.** From platform to platform, back at buffer stops, stop before another car and before a signal at danger.

**Status of signals: basic.** A signal shows clear with 24 V and danger without. There is no built-in block system, no interlocking of switches and no timetable. Blocks can be wired from limit switches and relays.

**Not in it:** steam locomotives, passenger cars, driving over unloaded land without rails, derailing.

Saved: every car with place, direction, load, heat; every train with speed, notch, brake and automatic run (`train_io.gd`).
