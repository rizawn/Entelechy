# A pump that runs by itself

You need a source of water, a tank, an electric pump, a float switch, a control transformer, a control cabinet and a contactor.

1. Source, pump and tank in a row, so that their water sides meet. The float switch stands against the tank and faces it.
2. Set the float with `[T]`, for example 75 %.
3. **24 V:** from the control transformer to float post 11, and from float post 12 to the coil A1 of a relay in the cabinet. A2 goes back to the transformer. Post 12 has current while the tank is **not** full.
4. **230 V:** through the relay's contact 11-14 to coil A1 of the contactor, and from A2 back.
5. **Power:** 230 V to the contactor, from the contactor to the pump.
6. A fuse and a switch in the 24 V circuit of the cabinet, and an indicator lamp beside the relay, show what it is doing.

The pump runs until the float rises, stops, and starts again when the tank has fallen to about a third of the set level. Because of that gap it does not switch on and off all the time.
