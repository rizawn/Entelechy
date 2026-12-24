# Controllers, sensors, messages | 0.6.0

| Asked for | Test | Result |
|---|---|---|
| Inputs and outputs | `test_a_controller` | a pin blinks a lamp on a breadboard |
| Pulses | the same | an output is turned up and down between under 2 mA and over 4 mA |
| Sensor | `test_a_sensor_tells_a_controller_how_full_a_tank_is` | tank half full gives 5 V, empty 1 V, a broken sensor 0 V |
| Converter in the controller | the same | reads 127 of 255; the program tells a broken sensor from an empty tank |
| Timer | `test_ports_and_interrupts`, program "pulse" | wakes the program at its time |
| Works a machine | `test_a_controller_keeps_a_tank_between_two_limits` | contact K1 closes when the tank is low, opens when it is full, and opens when the sensor breaks |
| Motor | `test_a_motor_drive_follows_a_signal` | the drive follows 0 to 10 V, the shaft turns |
| Messages | `test_measurements_travel_over_data_cables` | four measurements reach a monitoring station; a cut cable shows as "silent" |
| Program stays | `test_electronics_survive_a_save` | goes on in the instruction where it was |
| Wrong settings | `test_a_file_cannot_smuggle_electronics` | refused or dropped |

**The chain of section 195**, in one test (`test_era4_lab`): river turbine, alternator, transformer, supply, computer, controller, pump, tank. In 150 s the tank reached 74 %, the pump took up to 13 W, the computer 85 W, together 13.8 kJ; the river could have given 1105 W all the time. No water and no energy came from an order: without current the pump stands, whatever the program says.

**Limits:** one kind of cable for messages, one speed. An address is a number from 1 to 250. A message that meets a dead line is lost, not repeated.
