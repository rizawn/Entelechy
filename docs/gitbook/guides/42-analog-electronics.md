# Analog electronics

**Status: available**, from stage 30.

A signal is a voltage that means something. Three things are done with it:

- **Hold it.** Four diodes fold alternating current over, a large capacitor fills the gaps, a regulator holds 5, 9 or 12 V. It needs 2 V more than it gives and turns the rest into heat.
- **Make it bigger.** One transistor and four resistors, or an operational amplifier: gain = 1 + R2 / R1 when the signal goes to IN+. The amplifier cannot give more than its supply.
- **Turn it into a number.** The converter chip compares it with fifteen steps of its supply. A thermistor and a resistor in front of it make a thermometer.

**What you take from a divider has to be small** against what flows through it. If a voltage collapses as soon as something hangs on it, put an amplifier between.

**Oscillators:** two transistors that switch each other off, a Schmitt inverter with a resistor and a capacitor, or the timer chip: 1.4 / ((Ra + 2 Rb) x C) hertz.
