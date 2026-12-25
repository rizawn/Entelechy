# Blueprint library

30 circuits that come with the game. Each is an ordinary drawing: open it at the design desk, change a copy, use it inside your own.

## Fundamental logic

| Blueprint | What it does | Components |
|---|---|---|
| [BP-001 NAND](bp-001-nand.md) | Low only while both inputs are high. Every other gate can be made of it. | 6 |
| [BP-002 Inverter](bp-002-inverter.md) | Turns a signal round. | 1 |
| [BP-003 AND](bp-003-and.md) | High while all of its inputs are. | 1 |
| [BP-004 OR](bp-004-or.md) | High while at least one of its inputs is. | 1 |
| [BP-005 XOR](bp-005-xor.md) | High while its inputs differ. Four NAND do it. | 1 |

## Combinational logic

| Blueprint | What it does | Components |
|---|---|---|
| [BP-006 Half adder](bp-006-half-adder.md) | Adds two bits. | 2 |
| [BP-007 Full adder](bp-007-full-adder.md) | Adds two numbers and the carry from the place before. | 4 |
| [BP-008 Comparator](bp-008-comparator.md) | Tells which of two numbers is greater, or that they are equal. | 7 |
| [BP-009 Selector, 2 to 1](bp-009-selector-2-to-1.md) | Passes A on while SELECT is low and B while it is high. | 1 |
| [BP-010 Decoder, 2 to 4](bp-010-decoder-2-to-4.md) | A number of two bits raises one of four outputs. While ENABLE is low all are low. | 5 |

## Sequential logic

| Blueprint | What it does | Components |
|---|---|---|
| [BP-011 Set-reset latch](bp-011-set-reset-latch.md) | Remembers which of its two inputs was high last. | 1 |
| [BP-012 D flip-flop](bp-012-d-flip-flop.md) | Takes D over at the moment CLOCK rises and keeps it until the next time. RESET clears it at any moment. | 6 |
| [BP-013 Register](bp-013-register.md) | Keeps a number. Takes DATA_IN over when CLOCK rises while ENABLE is high. | 3 |
| [BP-014 Counter](bp-014-counter.md) | Counts how often CLOCK rises while ENABLE is high. After its highest number comes 0; OVERFLOW is high at the highest. | 4 |
| [BP-015 Clock divider](bp-015-clock-divider.md) | Makes a slow clock out of a fast one: half, a quarter, an eighth ... of its pace. | 4 |

## Electronic interfaces

| Blueprint | What it does | Components |
|---|---|---|
| [BP-016 Input conditioner](bp-016-input-conditioner.md) | Makes one clean edge out of a contact that chatters, and tells when a level is neither high nor low. | 11 |
| [BP-017 Regulated supply](bp-017-regulated-supply.md) | Makes a steady voltage out of a higher one, up to one and a half amperes. | 10 |
| [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md) | Two limits instead of one: switches at the first, holds in between, switches back at the second. | 20 |
| [BP-019 Sensor to number](bp-019-sensor-to-number.md) | Turns the voltage of a sensor into a number of four bits, a few times a second. | 8 |
| [BP-020 Relay driver](bp-020-relay-driver.md) | A signal of a few milliamperes works a contact that carries a machine. | 7 |

## Industrial control

| Blueprint | What it does | Components |
|---|---|---|
| [BP-021 Direction control](bp-021-direction-control.md) | Forward or back, never both, and a rest between them. | 15 |
| [BP-022 Pulse width motor control](bp-022-pulse-width-motor-control.md) | Switches a motor on and off many times a second. The share of the time it is on sets its speed. | 23 |
| [BP-023 Protection monitor](bp-023-protection-monitor.md) | Watches volts and amperes of a machine and asks for a stop when they stay wrong. | 29 |
| [BP-024 Water level control](bp-024-water-level-control.md) | Keeps a tank between two levels: starts the pump at the lower one and stops it at the upper one. | 26 |
| [BP-025 Reservoir transfer](bp-025-reservoir-transfer.md) | Moves water from one tank to another, while the first has enough and the second has room. | 40 |

## Factory intelligence

| Blueprint | What it does | Components |
|---|---|---|
| [BP-026 Boiler supervisor](bp-026-boiler-supervisor.md) | Keeps water and pressure of a boiler and asks for a stop when something is wrong. | 70 |
| [BP-027 Cooling control](bp-027-cooling-control.md) | Runs a cooling pump when it gets warm and a fan as well when that is not enough. | 58 |
| [BP-028 Jam detector](bp-028-jam-detector.md) | A piece that lies still on a running belt with room ahead for too long is a jam. | 13 |
| [BP-029 Sorter control](bp-029-sorter-control.md) | Sends each piece where its kind belongs, when there is room. | 13 |
| [BP-030 Batch control](bp-030-batch-control.md) | Lets a machine make so many pieces and then stops it. | 19 |

