# Electronic components

## Era IV, Electronic and Digital Age

| Item | Stage | What for |
|---|---|---|
| [Jumper wire](jumper_wire.md) | 30 | Short wires with stiff ends for a breadboard. |
| [Carbon resistor](carbon_resistor.md) | 30 | 10 ohm to 1 megohm, 0.25 W, within 5 %. Limits a current or halves a voltage. |
| [Precision resistor](precision_resistor.md) | 30 | Metal film, as exact as it says. For dividers in front of a converter and for the gain of an amplifier. |
| [Power resistor](power_resistor.md) | 30 | Wire in a ceramic block, 10 W. Where a carbon resistor would burn. |
| [Variable resistor](trimmer_resistor.md) | 30 | Turn it while the circuit runs, 100 ohm to 100 kilohm. For timing and for finding the right value. |
| [Potentiometer 10 kilohm](potentiometer.md) | 30 | Its wiper W takes any share of the voltage between 1 and 2. |
| [Thermistor](thermistor.md) | 30 | 10 kilohm at 25 degrees, less when it is hotter: 3.6 kilohm at 50, 0.7 at 100. |
| [Photoresistor](photoresistor.md) | 30 | A megohm in the dark, 1 kilohm in daylight. |
| [Ceramic capacitor](ceramic_capacitor.md) | 30 | 100 picofarad to 100 nanofarad, 50 V. For quick things: put one beside every chip. |
| [Film capacitor](film_capacitor.md) | 30 | 0.1 to 2.2 microfarad, 250 V, either way round. For timing that has to be right. |
| [Electrolytic capacitor](electrolytic_capacitor.md) | 30 | 1 to 1000 microfarad, 25 V. Much in little room, but the plus has to be the plus: turned round it bursts. |
| [Reservoir capacitor](reservoir_capacitor.md) | 30 | 4700 to 47,000 microfarad, 40 V. Smooths what comes out of a rectifier and carries a board over a short gap. |
| [Signal inductor](signal_inductor.md) | 30 | 0.1 to 10 millihenry on a ferrite rod, 0.3 A. With a capacitor it makes a circuit that rings. |
| [Power inductor](power_inductor.md) | 30 | 1 or 5 millihenry on a ferrite ring, 6 A. Keeps a switched current flowing. |
| [Board transformer](board_transformer.md) | 30 | Two windings, 2 to 1: 24 V alternating between 1 and 2 give 12 V between 3 and 4. Up to 2 A. |
| [Signal diode](signal_diode.md) | 29 | Lets current through from A to K, 0.2 A, and keeps about 0.65 V for itself. |
| [Rectifier diode](rectifier_diode.md) | 29 | 1.5 A and 400 V. Four of them turn alternating into direct current. |
| [Power diode](power_diode.md) | 29 | 12 A in a housing that is screwed to metal. For supplies and across the coils of motors and relays. |
| [Zener diode](zener_diode.md) | 29 | Backwards it opens at the volts printed on it and holds them. 1.3 W, and it needs a resistor before it. |
| [Light-emitting diode](led.md) | 29 | Red, yellow or green. Bright at 10 to 20 milliamperes: always with a resistor, 470 ohm at 9 V. |
| [Photodiode](photodiode.md) | 29 | Backwards it lets through as much current as light falls on it, 1 milliampere in daylight. Quicker and straighter than a photoresistor. |
| [NPN transistor](npn_transistor.md) | 29 | A small current into B lets one 200 times as big flow from C to E. 0.4 A, 0.6 W. |
| [PNP transistor](pnp_transistor.md) | 29 | The other way round: a small current out of B lets one flow from E to C. For switching the plus side. |
| [Power transistor](power_transistor.md) | 29 | NPN for 10 A and 40 W on its plate, but it wants a fiftieth of that at its base. |
| [N-channel MOSFET](nmos_transistor.md) | 29 | Volts at G, against S, open the way from D to S. The gate takes no current once it is charged. 0.5 A. |
| [P-channel MOSFET](pmos_transistor.md) | 29 | Opens when G is below S. With an N-channel one it makes the gate that takes no current at rest. |
| [Power MOSFET](power_mosfet.md) | 29 | N-channel, 20 A. At 10 V on its gate only a hundredth of an ohm is left. Switches motors for no current at all. |
| [Voltage regulator](voltage_regulator.md) | 30 | Holds 5, 9 or 12 V at OUT up to 1.5 A, as long as IN is 2 V higher. What is too much it turns into heat. |
| [Operational amplifier](operational_amplifier.md) | 30 | Makes the difference between IN+ and IN- a hundred thousand times bigger. Two resistors tell it how much of that is wanted. |
| [Switch row](dip_switch.md) | 31 | Four small switches in one housing, each between its number and the one across. |
| [Pulse button](pulse_button.md) | 32 | The clock for your finger: OUT rises once for each press, without the chatter of a bare contact. |
| [Signal relay 12 V](signal_relay.md) | 30 | 12 V, 40 milliamperes: one transistor can work it. Leads 11 to 14, at rest to 12, 2 A. Put a diode across its coil. |
| [Lamp row](led_array.md) | 31 | Eight red lamps with their resistors built in, for eight bits at a look. |
| [Seven-segment display](seven_segment.md) | 32 | Seven strokes a to g with resistors built in. A display decoder drives it. |
| [Two-figure display](binary_display.md) | 32 | Eight bits in, two figures from 00 to FF out. A line that floats shows as a dash. |
| [Character display](character_display.md) | 32 | Two lines of sixteen signs. Each time STB rises it takes the sign at D0 to D7; 10 begins a new line, R clears it. |
| [Driver, four ways](line_driver.md) | 33 | Four strong transistors: a chip's high at 1 pulls 1Y to GND with up to 1 A, for lamps, solenoids and relays. Tie V+ to the plus of the load: diodes lead its kick there. |
| [Motor bridge](motor_bridge.md) | 33 | Four power transistors in an H. IN1 high drives the motor one way, IN2 the other, both or none brake it. Switched quickly, the share of time sets the speed. 6 A. |
| [Relay module](relay_board.md) | 33 | A signal at IN closes a contact for 10 A and 400 V. The first on a board works posts K1 of its housing, the next K2, up to K4. |
| [Serial interface](serial_interface.md) | 35 | Joins the controller whose SER leads to it to a data cable at the housing. Without it ports 12 and 13 stay silent. |

