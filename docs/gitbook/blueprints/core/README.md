# Blueprint library

70 circuits that come with the game. Each is an ordinary drawing: open it at the design desk, change a copy, use it inside your own.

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

## Advanced logic

| Blueprint | What it does | Components |
|---|---|---|
| [BP-031 Arithmetic unit, 8 bits](bp-031-arithmetic-unit-8-bits.md) | Two numbers of eight bits and an order what to do with them: the part of a computer that calculates. | 31 |
| [BP-032 Subtractor](bp-032-subtractor.md) | Takes B from A by borrowing, place by place, as on paper. No adder is in it. | 5 |
| [BP-033 Priority encoder](bp-033-priority-encoder.md) | Four may ask at once: it gives the number of the one that comes first, and VALID when anybody asks at all. | 7 |
| [BP-034 Comparator with sign](bp-034-comparator-with-sign.md) | Compares two numbers, with a sign or without: MODE says how they are meant. | 2 |
| [BP-035 Logic to be set](bp-035-logic-to-be-set.md) | Four terms of three inputs and two outputs made of them. Switches on the board say what it does: one board, many functions. | 65 |
| [BP-036 Shift register](bp-036-shift-register.md) | A row of memories: at every CLK each hands its bit to the next one. Or it takes a whole number over at once. | 4 |
| [BP-037 Address decoder](bp-037-address-decoder.md) | Which of four devices an address belongs to. Each has a range of its own, from a first to a last address. | 56 |
| [BP-038 Memory on a bus](bp-038-memory-on-a-bus.md) | Sixteen places of four bits behind four wires that are used both for writing and for reading. | 10 |
| [BP-039 Fixed memory](bp-039-fixed-memory.md) | Eight numbers of four bits set with switches: they stand there without current and nothing can write over them. | 49 |
| [BP-040 Instruction decoder](bp-040-instruction-decoder.md) | Reads an instruction of the E8 and says what it is going to need, and whether there is such an instruction. | 19 |

## Time and order

| Blueprint | What it does | Components |
|---|---|---|
| [BP-041 Timer](bp-041-timer.md) | Counts time from START on and says when it is up. | 25 |
| [BP-042 Pulse of a set length](bp-042-pulse-of-a-set-length.md) | However long the trigger lasts, what comes out is as long as you set it. | 15 |
| [BP-043 Sequence control](bp-043-sequence-control.md) | One step after the other. The next begins when the one before has said that it is done. | 19 |
| [BP-044 Three machines in a row](bp-044-three-machines-in-a-row.md) | Lets three machines work one after the other on the same order, each only when it has its material. | 30 |
| [BP-045 Timetable for a machine](bp-045-timetable-for-a-machine.md) | Runs a machine every so often for a set time, and once more when somebody asks. | 42 |
| [BP-046 Who may go first](bp-046-who-may-go-first.md) | Four want the same thing. One gets it and keeps it until it lets go, then the next. | 17 |
| [BP-047 Interlock for three motors](bp-047-interlock-for-three-motors.md) | Only one of three motors may run, and the next one starts only when the one before really stands. | 26 |
| [BP-048 Two belts at one speed](bp-048-two-belts-at-one-speed.md) | Measures how fast the first belt runs and turns the drive of the second until it runs as fast. | 37 |
| [BP-049 Stall detector](bp-049-stall-detector.md) | Tells a motor that is stuck from one that is still starting, and from one that has no current. | 22 |
| [BP-050 Motor starter](bp-050-motor-starter.md) | START and STOP for a motor behind a contactor. It holds itself, and it does not start again by itself. | 20 |

## Machines and utilities

| Blueprint | What it does | Components |
|---|---|---|
| [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md) | Fills three tanks one after the other from one source, and leaves the source its reserve. | 93 |
| [BP-052 Valve control](bp-052-valve-control.md) | Opens a valve when it is asked to and there is room behind it, and looks whether it really opened. | 41 |
| [BP-053 Flow monitor](bp-053-flow-monitor.md) | Tells a pipe in which nothing is wanted from one in which nothing comes. | 28 |
| [BP-054 Cooling for three branches](bp-054-cooling-for-three-branches.md) | Three machines share one cooling pump. When it cannot serve them all, the first ones come first. | 92 |
| [BP-055 Condenser control](bp-055-condenser-control.md) | Runs the forced cooler of a condenser while there is steam and pumps the water that was won back away. | 53 |
| [BP-056 Feed water for a boiler](bp-056-feed-water-for-a-boiler.md) | Keeps the water of a boiler between two marks and notices when the pump brings none. | 41 |
| [BP-057 Fuel feed](bp-057-fuel-feed.md) | Lets an arm bring fuel while it is wanted, and notices when none arrives. | 27 |
| [BP-058 Generator control](bp-058-generator-control.md) | Holds the speed of an engine and its generator while the load changes, and says when the engine can give no more. | 62 |
| [BP-059 Battery charging](bp-059-battery-charging.md) | Charges a battery when it is low, stops when it is full and never from a source that does not fit. | 47 |
| [BP-060 Load shedding](bp-060-load-shedding.md) | When the load grows too great it switches off one group after the other, and brings them back one by one. | 37 |
| [BP-061 Backup supply](bp-061-backup-supply.md) | Goes over to a second source when the first one fails and comes back when it is steady again. Never both. | 65 |
| [BP-062 Energy counter](bp-062-energy-counter.md) | Volts times amperes, added up over time: how much a machine really took. | 57 |

## Works and railway

| Blueprint | What it does | Components |
|---|---|---|
| [BP-063 Store control](bp-063-store-control.md) | Fills a store when it runs low and gives out of it only above a reserve. | 37 |
| [BP-064 Material request](bp-064-material-request.md) | Orders what is missing and remembers what is on its way, so that nothing is ordered twice. | 26 |
| [BP-065 Several lines](bp-065-several-lines.md) | Runs as many of three lines as are needed, and takes another one when one of them cannot. | 19 |
| [BP-066 Queue of orders](bp-066-queue-of-orders.md) | Up to eight orders wait in a row; whoever is free takes the first. | 22 |
| [BP-067 Occupied track](bp-067-occupied-track.md) | Watches a section of track with a sensor at each end: from the first car that comes in until the last has left at the other end. | 28 |
| [BP-068 Signals of a single track](bp-068-signals-of-a-single-track.md) | Two trains want over the same piece of track from both ends: only one signal ever shows clear. | 24 |
| [BP-069 Loading a wagon](bp-069-loading-a-wagon.md) | Lets arms load once the wagon stands still, counts the pieces and gives the train leave when it has them. | 39 |
| [BP-070 Monitoring hub](bp-070-monitoring-hub.md) | Four readings, four lamps and one horn. What is new blinks until somebody has seen it. | 53 |

