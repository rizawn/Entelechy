# Embedded systems

A microcontroller is a whole E8 in one housing: 1024 bytes of program, 128 of data, eight pins both ways (P0 to P7), four that measure (A0 to A3), a timer and a serial line. It stands on a breadboard or circuit board like any chip, or comes ready built in a controller.

| Port | IN | OUT |
|---|---|---|
| 0 | levels at P0 to P7 | levels of those that are outputs |
| 1 | - | which pins are outputs |
| 2 to 5 | volts at A0 to A3, 0 to 255 for nothing to the full supply | - |
| 6, 7 | - | share of the time P6, P7 are high |
| 8 | - | which pins may interrupt when they rise |
| 12, 13 | next byte of the data cable, how many wait | send a byte, to whom |
| 14 | hundredths of a second | interrupt every so many |
| 15 | next key of the terminal | write a sign |

## Ready built

| Machine | Posts | Relays | Program it comes with |
|---|---|---|---|
| Sensor controller | 1 to 4 sensors, 5 to 12 pins | none | tells its readings |
| Pump controller | 1, 2 sensors, 7 for a motor drive | K1 | keeps a tank between 25 and 90 % |
| Industrial controller | 1 to 4 sensors, 5, 6 inputs | K1 to K4 | four limits and a master switch |
| Electronics housing | whatever the board in it leads out | up to 4 relay modules | whatever is on the board |

All take 12 to 60 V, which is what a control transformer gives, and make 10 V for sensors.

## Between volts and numbers

A sensor gives 1 V at nothing and 9 V at the end of its scale. A dead sensor or a cut cable gives 0 V, so a program can tell it from an empty tank: every program of the book does. With a supply of 10 V one volt is 25.5 steps, so an empty tank reads 26 and a full one 230.

Outputs give 10 V behind 100 ohm. That is enough for a chip or the input of a motor drive, not for a motor: a relay or a drive carries the power.

## Signal posts

A post belongs to a board and to the power network at once. Each side is solved by itself and sees the other as volts behind a resistance taken from the last two answers (`el_post.gd`). At rest both agree exactly.

## Energy

A controller takes 1 W asleep and up to 0.4 W more while it computes; relays and sensors come on top. What the board drinks leaves the store that its posts L and N fill.
