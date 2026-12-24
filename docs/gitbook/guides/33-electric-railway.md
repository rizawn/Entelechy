# The electric railway

**Status: available**, from stage 28. Signals and automatic runs are basic; see the end of the page.

```
power station → 400 V line → traction substation → rail feeder → contact wire → locomotive → rails → back
```

**Track.** Rails join by themselves where their ends meet. They follow one step of the ground, 25 cm, and a locomotive takes a full wagon over it. It cannot start on two steps in a row, so level those first. There are straight rails, quarter curves with a radius of 2.5 m, switches to the left and right, and buffer stops for the ends.

**Contact wire.** Masts face the rail and hold the wire over its middle, 12 m apart at most. The rail feeder joins the plus of the substation to the wire and its minus to the rails. The rails carry the current back.

**Substation.** 12 kW, 400 V alternating in, 600 V direct out. Its flywheel lends a train the energy for its start.

**Locomotive.** 6 kW, 2 tonnes, about 3 m/s. Click it to get in.

| Key | Does |
|---|---|
| W, S | notch of the controller up and down, 1 to 4 |
| Space | brake |
| R | direction, only at rest |
| E | get out |
| T, from outside | automatic run on or off |

The first notches have resistors in front of the motor: they keep the starting current down and waste part of it. Do not stay on them.

**Wagon.** 800 kg empty, 200 pieces of 5 kg. Cars couple when they meet at walking speed; `[T]` uncouples a wagon that stands.

**Platform.** Stands beside the rail, faces it and holds 400 pieces. It fills the wagon in front of it, or empties it: `[T]` chooses. Arms and belts serve it like a crate.

**Automatic run.** The train goes from platform to platform, waits while its wagons are filled or emptied, turns back at a buffer stop or where the contact wire ends, and stops for another train and for a signal at danger.

**Signal.** Faces the rail on the right of the coming train. With 24 V it shows clear, without current it is at danger.

**Basic only.** There is no built-in block system or timetable. A signal does what the contacts you wire tell it, for example a limit switch at the rail that finds a train in the next section. There are no steam locomotives and no passenger cars.
