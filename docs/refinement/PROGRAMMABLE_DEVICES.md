# Programmable devices and their templates

Written by `tests/starters_doc.gd` out of the data of the game. Every template is tried by `tests/test_starters.gd` on every device it is listed for, with its settings as they come and with each of them once lower and once higher.

How to get there in the game: stand at the device, open it, press **Templates**. *Take it over* writes the text into the editor and loads nothing. *Keep as my own* puts a copy into the library; the original never changes.

## Microcontroller

A whole E8 in one housing: 1024 bytes of program, 128 of data, eight pins that go both ways, four that measure. Programmed at a terminal.

| | |
|---|---|
| Stable id | `microcontroller` |
| Program | Assembler of the 8-bit processor |
| Posts | through the board it sits on |
| Data cable | no |
| Technology | Control everywhere |

### ST-B1 — Blink

P0 blinks once a second, P6 grows bright and dark again. The first program for every new board: it shows that supply, program and pins are right. *First steps.*

- Needs: Supply; A lamp with its resistor at P0
- Gives: P0 and P6
- When something is missing: Dark: look at the supply first, then whether the program was loaded.
- Tried for: It blinks

### ST-B5 — Tell four readings

Sends what stands at A0 to A3 to everyone on the data cable, once a second. *First steps.*

- Needs: Supply; Sensors at A0 to A3; A data cable
- Gives: A message: 255, then four numbers
- When something is missing: A broken sensor is sent as 0, and who listens can tell.
- Tried for: What it sends

### ST-B2 — Keep between two marks

A sensor at A0 starts and stops what hangs at P0. Between the two marks all stays as it is, so nothing flutters. *With a condition.*

- Needs: Supply; A sensor of 1 to 9 V at A0; A pump at relay K1 (P0); on a bare board a transistor or relay at P0
- Gives: P0, and the same at P6 for a motor drive
- Settings: Begins below, % 5 to 80, usually 25; Stops at, % 20 to 99, usually 90
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. Then it stays off: never fill what cannot be seen.
- Tried for: Between the marks all stays; A cut wire

### ST-B3 — Run for a while

A pulse at P4 switches P0 on for five seconds. It uses an interrupt, so no pulse is missed. *With a condition.*

- Needs: Supply; A button or sensor at P4
- Gives: P0
- When something is missing: Another pulse meanwhile begins the five seconds anew.
- Tried for: Five seconds; Anew

### ST-BA — Stop at a limit

K1 is on until a sensor passes its limit. Then it goes off and stays off until the controller is switched off and on. *With a condition.*

- Needs: Supply; A sensor for heat, speed or pressure at A0; The machine at relay K1 (P0)
- Gives: K1 (P0)
- Settings: Limit, % 5 to 99, usually 80
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. That stops it as well.
- Tried for: Once is enough; A cut wire

### ST-B4 — Count and stop

Counts the pulses at P4 and switches P0 off after twelve. An order over the data cable begins again. *Several things together.*

- Needs: Supply; A proximity sensor at P4; The belt at relay K1 (P0)
- Gives: P0; The number over the data cable
- When something is missing: No pulses: it runs on, for it has seen nothing. After a power cut it begins at zero.
- Tried for: Twelve; An order begins again

## Sensor controller

A small controller for four sensors at posts 1 to 4 with a data cable to tell others about them. No relays.

| | |
|---|---|
| Stable id | `sensor_controller` |
| Program | Assembler of the 8-bit processor |
| Posts | L, N, +, -, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 |
| Data cable | yes, by its address |
| Technology | Control everywhere |

### ST-B1 — Blink

P0 blinks once a second, P6 grows bright and dark again. The first program for every new board: it shows that supply, program and pins are right. *First steps.*

- Needs: Supply; A lamp with its resistor at P0
- Gives: P0 and P6
- When something is missing: Dark: look at the supply first, then whether the program was loaded.
- Tried for: It blinks

### ST-B5 — Tell four readings

Sends what stands at A0 to A3 to everyone on the data cable, once a second. *First steps.*

- Needs: Supply; Sensors at A0 to A3; A data cable
- Gives: A message: 255, then four numbers
- When something is missing: A broken sensor is sent as 0, and who listens can tell.
- Tried for: What it sends

### ST-B2 — Keep between two marks

A sensor at A0 starts and stops what hangs at P0. Between the two marks all stays as it is, so nothing flutters. *With a condition.*

- Needs: Supply; A sensor of 1 to 9 V at A0; A pump at relay K1 (P0); on a bare board a transistor or relay at P0
- Gives: P0, and the same at P6 for a motor drive
- Settings: Begins below, % 5 to 80, usually 25; Stops at, % 20 to 99, usually 90
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. Then it stays off: never fill what cannot be seen.
- Tried for: Between the marks all stays; A cut wire

### ST-B3 — Run for a while

A pulse at P4 switches P0 on for five seconds. It uses an interrupt, so no pulse is missed. *With a condition.*

- Needs: Supply; A button or sensor at P4
- Gives: P0
- When something is missing: Another pulse meanwhile begins the five seconds anew.
- Tried for: Five seconds; Anew

### ST-B6 — Lamp when something is wrong

Looks at four sensors. P0 is on while one of them is too high, P1 while one is broken. *With a condition.*

- Needs: Supply; Sensors at A0 to A3; bridge an input nobody uses to one in use; Lamps at P0 and P1
- Gives: P0 too high; P1 broken
- Settings: Too high above, % 5 to 99, usually 80
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. P1 says so.
- Tried for: All well; One too high; One broken

### ST-B7 — Four limits

Four sensors, four outputs: each is on while its sensor is above the mark. An order over the data cable stops or releases all. *Several things together.*

- Needs: Supply; Sensors at A0 to A3; What they switch at P0 to P3 (relays K1 to K4)
- Gives: P0 to P3; Readings and outputs over the data cable
- Settings: On above, % 10 to 95, usually 30; Off below, % 1 to 90, usually 20
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. Its output is off then.
- Tried for: Each by itself; Stop all

## Pump controller

A controller with two sensor inputs, one relay contact K1 for a pump or valve, and a signal of 0 to 10 V at post 7 for a motor drive.

| | |
|---|---|
| Stable id | `motor_controller` |
| Program | Assembler of the 8-bit processor |
| Posts | L, N, +, -, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, K1, K1' |
| Data cable | yes, by its address |
| Technology | Control everywhere |

### ST-B8 — Start and stop

A button starts the machine at relay K1 and it stays on until the other one is pressed. *First steps.*

- Needs: Supply; START: 5 V while it is pressed; STOP: 5 V while nobody presses it, so a cut wire stops too
- Gives: K1 (P0)
- Settings: START at pin P 1 to 5, usually 1; STOP at pin P 1 to 5, usually 2
- When something is missing: A cut wire at STOP: it stops. After a power cut it waits for START.
- Tried for: It stays on; Both: stop wins

### ST-B2 — Keep between two marks

A sensor at A0 starts and stops what hangs at P0. Between the two marks all stays as it is, so nothing flutters. *With a condition.*

- Needs: Supply; A sensor of 1 to 9 V at A0; A pump at relay K1 (P0); on a bare board a transistor or relay at P0
- Gives: P0, and the same at P6 for a motor drive
- Settings: Begins below, % 5 to 80, usually 25; Stops at, % 20 to 99, usually 90
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. Then it stays off: never fill what cannot be seen.
- Tried for: Between the marks all stays; A cut wire

### ST-BA — Stop at a limit

K1 is on until a sensor passes its limit. Then it goes off and stays off until the controller is switched off and on. *With a condition.*

- Needs: Supply; A sensor for heat, speed or pressure at A0; The machine at relay K1 (P0)
- Gives: K1 (P0)
- Settings: Limit, % 5 to 99, usually 80
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. That stops it as well.
- Tried for: Once is enough; A cut wire

### ST-B4 — Count and stop

Counts the pulses at P4 and switches P0 off after twelve. An order over the data cable begins again. *Several things together.*

- Needs: Supply; A proximity sensor at P4; The belt at relay K1 (P0)
- Gives: P0; The number over the data cable
- When something is missing: No pulses: it runs on, for it has seen nothing. After a power cut it begins at zero.
- Tried for: Twelve; An order begins again

### ST-B9 — Hold a speed

Gives a motor drive more or less until the speed at A0 is the one at A1. *Several things together.*

- Needs: Supply; A speed sensor at A0; The wanted speed as 0 to 10 V at A1; P6 to S of a motor drive
- Gives: P6, 0 to 10 V
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. Then it stops: without a reading it would race.
- Tried for: More when too slow; Less when too fast; No reading

## Industrial controller

Four sensors at 1 to 4, two switched inputs at 5 and 6, four relay contacts K1 to K4 and a data cable. For a whole machine hall.

| | |
|---|---|
| Stable id | `industrial_controller` |
| Program | Assembler of the 8-bit processor |
| Posts | L, N, +, -, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, K1, K1', K2, K2', K3, K3', K4, K4' |
| Data cable | yes, by its address |
| Technology | Control everywhere |

### ST-B8 — Start and stop

A button starts the machine at relay K1 and it stays on until the other one is pressed. *First steps.*

- Needs: Supply; START: 5 V while it is pressed; STOP: 5 V while nobody presses it, so a cut wire stops too
- Gives: K1 (P0)
- Settings: START at pin P 1 to 5, usually 1; STOP at pin P 1 to 5, usually 2
- When something is missing: A cut wire at STOP: it stops. After a power cut it waits for START.
- Tried for: It stays on; Both: stop wins

### ST-BB — Go when all is ready

Lets a machine run while it has material and room, and calls when it reports a fault. *First steps.*

- Needs: Supply; Post 5 (P4): INPUT of a machine interface; Post 6 (P5): its SPACE; Post 7 (P6): its FAULT
- Gives: K1 (P0) to its ENABLE; K2 (P1) to a lamp or horn
- When something is missing: A cut wire reads low: the machine stands.
- Tried for: Both or nothing; A fault

### ST-B6 — Lamp when something is wrong

Looks at four sensors. P0 is on while one of them is too high, P1 while one is broken. *With a condition.*

- Needs: Supply; Sensors at A0 to A3; bridge an input nobody uses to one in use; Lamps at P0 and P1
- Gives: P0 too high; P1 broken
- Settings: Too high above, % 5 to 99, usually 80
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. P1 says so.
- Tried for: All well; One too high; One broken

### ST-BC — Forward and back

Turns a motor either way by two contactors. They are never on together, and it stands a second before it turns the other way. *With a condition.*

- Needs: Supply; Post 5 (P4): FORWARD, post 6 (P5): BACK; Post 7 (P6): STOP, 5 V while nobody presses it
- Gives: K1 (P0) forward; K2 (P1) back
- When something is missing: Both pressed, STOP pressed or its wire cut: the motor stands.
- Tried for: One way and the other; Stop; Both

### ST-B4 — Count and stop

Counts the pulses at P4 and switches P0 off after twelve. An order over the data cable begins again. *Several things together.*

- Needs: Supply; A proximity sensor at P4; The belt at relay K1 (P0)
- Gives: P0; The number over the data cable
- When something is missing: No pulses: it runs on, for it has seen nothing. After a power cut it begins at zero.
- Tried for: Twelve; An order begins again

### ST-B7 — Four limits

Four sensors, four outputs: each is on while its sensor is above the mark. An order over the data cable stops or releases all. *Several things together.*

- Needs: Supply; Sensors at A0 to A3; What they switch at P0 to P3 (relays K1 to K4)
- Gives: P0 to P3; Readings and outputs over the data cable
- Settings: On above, % 10 to 95, usually 30; Off below, % 1 to 90, usually 20
- When something is missing: Below half a volt the sensor counts as broken or its wire as cut. Its output is off then.
- Tried for: Each by itself; Stop all

## Computer

Case, screen and keys. It computes nothing until a processor and memories are put in. Programs are written, stepped and looked into here.

| | |
|---|---|
| Stable id | `computer` |
| Program | Assembler of the 8-bit processor |
| Posts | L, N |
| Data cable | yes, by its address |
| Technology | The computer |

### ST-E1 — Add two numbers

Adds two numbers, keeps the sum in memory and shows it. *First steps.*

- Needs: Processor, program chip and data memory in their sockets; 230 V
- Gives: A line on the screen
- When something is missing: A sum above 255 does not fit into eight bits and begins again at 0.
- Tried for: It computes

### ST-E2 — Show a measurement

Waits for a message on the data cable and shows its first measurement. *With a condition.*

- Needs: Processor, program chip and data memory in their sockets; 230 V; A data cable to a controller that runs "Tell four readings"
- Gives: The number on the screen
- When something is missing: Nobody speaks: the screen stays as it is.
- Tried for: What comes

### ST-E3 — Watch and give orders

Reads the first measurement of a controller and tells the other controllers to stop when it is too high, and to go on when it is not. *Several things together.*

- Needs: Processor, program chip and data memory in their sockets; 230 V; A data cable to a sensor controller with "Tell four readings" and an industrial controller with "Four limits"
- Gives: Order 1 go, order 2 stop, to all on the cable
- Settings: Stop above, % 5 to 99, usually 80
- When something is missing: Nobody speaks: no order goes out and the others stay as they are. A dead sensor gives the order to stop.
- Tried for: Go and stop; A dead sensor

## Controller processor

The head of a modular controller. Put its modules in a row to its right, side by side and turned the same way: that row is the backplane. Runs a program of rungs ten times a second.

| | |
|---|---|
| Stable id | `plc_cpu` |
| Program | Rungs of the modular controller |
| Posts | +, - |
| Data cable | yes, by its address |
| Technology | Modular controllers |

### ST-D1 — Drill without a break

Lets a drill dig while there is ore, current and room, and says what is missing when it stands. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Is the belt full the drill waits by itself; is the ground used up it says so.
- Tried for: On and off; It does not answer; What is wrong

### ST-F1 — Pump concrete

Lets a concrete pump work while there is formwork to fill, and says what is missing when it stands. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the pump
- Settings: Address of the pump 1 to 250, usually 5
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No formwork left: the pump waits by itself and nothing is lost.
- Tried for: On and off; It does not answer; What is wrong

### ST-G1 — Level a square

Lets an excavator cut and fill until its square is level, and says how much is still to do. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The level set at the excavator, or from here
- Gives: ENABLE and N_SET of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Level: 0 its foot, 1 to 4 below, 5 to 8 above 0 to 8, usually 0
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It stops by itself at its level and never goes below it.
- Tried for: On and off; Done; It does not answer

### ST-H1 — Keys and lamps

A page with two keys and a lamp: what a panel is for. *First steps.*

- Needs: The panel in the row of a controller, or on 10 V beside it; An output module
- Gives: 1.1 RUN
- When something is missing: Is the panel taken away the machine goes on as it was; the controller decides, not the screen.
- Tried for: Start and stop; Both at once

### ST-K1 — Carry from one place to another

One key, one trip: so many pieces from one place of the crane to another. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: One job of the crane for each press
- Settings: Address of the crane 1 to 250, usually 8; From place 1 to 99, usually 2; To place 1 to 99, usually 1; Pieces 1 to 40, usually 20
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Nothing at the first place or no room at the second: the crane brings back what it holds and the alarm comes.
- Tried for: One trip; Nothing there; Cut off on the way

### ST-L1 — Free or not

The arm of a signal says clear while nothing stands at the sensor behind it. *First steps.*

- Needs: A controller with its supply and a relay module, on a data cable; A fieldbus node with a proximity sensor over the track at input 1; The signal at relay 1.1 with 24 V
- Gives: 1.1 CLEAR to the signal
- Settings: Address of the node 1 to 250, usually 7
- When something is missing: No answer, a cut wire or no current: the signal says stop.
- Tried for: A train passes; A cut wire; No answer

### ST-M1 — Work while there is work

Lets a machine work while it has material and room. *First steps.*

- Needs: A controller with its supply, an input and an output module; INPUT, SPACE and FAULT of a machine interface at 1.1, 1.2 and 1.3
- Gives: 2.1 GO to its ENABLE
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Told to stop, the machine finishes the run it is in and takes nothing new.
- Tried for: All is there; A fault; Not switched on

### ST-P1 — Start and stop

START switches a machine on and it stays on, STOP or a fault switches it off. STOP always wins. *First steps.*

- Needs: A controller with its supply, an input and an output module; Buttons at 1.1 START and 1.2 STOP; STOP is high while nobody presses it; FAULT of the machine at 1.3
- Gives: 2.1 RUN to ENABLE of a machine interface or to a contactor; 2.2 its lamp
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. After a power cut it waits for START.
- Tried for: It stays on; Both pressed: stop wins; A fault; After a power cut

### ST-S1 — Sort by kind

What the item reader knows as its class 1 goes straight on, all else to the left. *First steps.*

- Needs: A controller with its supply, an input and an output module; An item reader behind the gate: VALID at 1.1, CLASS0 at 1.2; READY2 and READY1 of the gate at 1.3 and 1.4
- Gives: 2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Has a way no room the piece waits at the gate; it never goes the wrong way.
- Tried for: Two kinds; Never the wrong way

### ST-T1 — Load until it is worth it

Holds a train at the platform until enough is in it, or until it has waited long enough. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The freight port beside a station with a store
- Gives: HOLD, GO and the direction of the port
- Settings: Pieces that are worth a trip 5 to 200, usually 50; Seconds it waits at most 10 to 900, usually 60
- When something is missing: Does the device not answer, no new order is given and the alarm says so. A train that carries nothing is not sent.
- Tried for: Full enough; Long enough; Nothing there

### ST-T2 — Unload until it is empty

Empties a train into the store and holds it while the store has no room. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The freight port beside a station with a store
- Gives: HOLD, GO and the direction of the port
- Settings: Seconds it waits for room at most 10 to 3000, usually 120
- When something is missing: Does the device not answer, no new order is given and the alarm says so. After the longest wait the train leaves with the rest, and the alarm says so.
- Tried for: Empty, then off; No room; It cannot wait for ever

### ST-V1 — Send a vehicle

One key sends the first vehicle to a stop and lets it load, unload or just stand there. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; Lanes with stops, and a vehicle on them
- Gives: One order of the vehicle for each press
- Settings: Address of the control 1 to 250, usually 9; To stop 1 to 99, usually 2; There 0 to 2, usually 0; Pieces to load 1 to 40, usually 20
- When something is missing: Does the device not answer, no new order is given and the alarm says so. No way to the stop or an empty battery: the alarm says which.
- Tried for: It goes there; It unloads; No such stop

### ST-D2 — Drill what the store needs

Digs until the store in front of the drill has enough, and begins again when it has sunk to the lower mark. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the drill
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5; Begin again at 0 to 4000, usually 50; Enough 10 to 5000, usually 150
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-F2 — Pump whole loads

Waits until the hopper of the pump holds a good load, pumps it out and waits for the next, so the pump does not start for every piece. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the pump
- Settings: Address of the pump 1 to 250, usually 5; Begin with 2 to 80, usually 40
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. What is in the hopper stays there.
- Tried for: A load at a time; It does not answer; Not switched on

### ST-G2 — Dig while the soil has a place

Rests while the store in front of the excavator is full, so that no soil is tipped away, and goes on when there is room. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the excavator
- Gives: ENABLE of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Go on at 0 to 4000, usually 100; Rest at 10 to 5000, usually 400
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-H2 — A reading and its mark

Shows a reading as a bar and a line over time, with a mark one can move and an alarm above it. *With a condition.*

- Needs: The panel in the row of a controller; An analog input module with any sensor at 1.1
- Gives: Nothing is switched
- Settings: Too high above, % 5 to 100, usually 80
- When something is missing: A broken sensor gives its own alarm and no false number.
- Tried for: Above the mark; Broken

### ST-H3 — Alarms that have to be seen

Alarms stay on the page until somebody has seen them. *With a condition.*

- Needs: The panel in the row of a controller; What is watched at the inputs
- Gives: A lamp or a horn
- Settings: The horn 0 to 1, usually 0
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. 
- Tried for: Seen, over; Gone before it was seen; Ten seconds

### ST-K2 — Empty a place

Goes on carrying as long as something lies at the first place, trip after trip, and rests when it is empty. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: Jobs of the crane
- Settings: Address of the crane 1 to 250, usually 8; From place 1 to 99, usually 1; To place 1 to 99, usually 2
- When something is missing: Does the device not answer, no new order is given and the alarm says so. No room at the second place: the crane brings the pieces back and tries again; nothing is lost.
- Tried for: Until it is empty; Not switched on

### ST-L2 — One train in a section

A train that comes in shuts the section behind it, and opens it again when its last wagon has left. *With a condition.*

- Needs: A controller with its supply, a relay and a memory module, on a data cable; A fieldbus node with a proximity sensor at the beginning of the section at input 1 and one at its end at input 2; The signal at relay 1.1 with 24 V
- Gives: 1.1 CLEAR to the signal
- Settings: Address of the node 1 to 250, usually 7
- When something is missing: No answer, a cut wire or no current: the signal says stop. That a train is in there is kept through a power cut. It is made for one direction.
- Tried for: In and out; Blind means stop; Freed by hand

### ST-M2 — Make a lot

Counts the runs of a machine and stops it when the number you asked for is made. *With a condition.*

- Needs: A controller with its supply, a counter module, an input and an output module; DONE of a machine interface at 1.1; INPUT and SPACE at 2.1 and 2.2
- Gives: 3.1 GO to its ENABLE
- Settings: Pieces 1 to 10000, usually 20; Pieces from one run 1 to 40, usually 1
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. A run that has begun is finished and counted.
- Tried for: So many and no more; It stops; Broken off; Material runs out

### ST-P2 — A belt that waits

Lets a belt run while something comes and there is room behind it, and stops it when nothing has come for a while. *With a condition.*

- Needs: A controller with its supply, an input and an output module; A proximity sensor in front of the belt at 1.1; FULL of the store or machine behind it at 1.2
- Gives: 2.1 BELT to ENABLE of the machine interface at the belt
- Settings: Seconds it runs on after the last piece 1 to 120, usually 10
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Is the store behind it full, the belt stands and nothing is lost.
- Tried for: Runs while something comes; Full behind it; Not switched on

### ST-P3 — Keep a tank full

Fills a tank up to one mark and does not begin again before it has sunk to the other, so the pump does not flutter. *With a condition.*

- Needs: A controller with its supply, an analog input and a relay module; A level sensor at 1.1
- Gives: 2.1 PUMP to the contactor of a pump
- Settings: Begin below, % 5 to 80, usually 30; Stop at, % 20 to 95, usually 90
- When something is missing: A broken sensor or a cut wire: the pump stands and the alarm comes. Without current it stands as well.
- Tried for: Between the marks all stays; The sensor breaks; Not switched on

### ST-P4 — Keep a tank full, in structured text

The same as "Keep a tank full", written with IF and names under VAR. It counts how often the pump has started as well. *With a condition.*

- Needs: A controller with its supply, an analog input and a relay module; A level sensor at 1.1
- Gives: 2.1 PUMP to the contactor of a pump
- Settings: Begin below, % 5 to 80, usually 30; Stop at, % 20 to 95, usually 90
- When something is missing: A broken sensor or a cut wire: the pump stands and the alarm comes. Without current it stands as well.
- Tried for: Between the marks all stays; The sensor breaks; Not switched on

### ST-S2 — Left and right in turn

Sends one piece to the left, the next to the right. *With a condition.*

- Needs: A controller with its supply, an input and an output module; An item reader behind the gate: VALID at 1.1; READY1 and READY3 of the gate at 1.2 and 1.3
- Gives: 2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Is the way full whose turn it is, the piece waits, so both get the same.
- Tried for: In turn; It waits for its turn

### ST-S3 — The best way first

Everything goes straight on. Only when that way is full does it go to the right. *With a condition.*

- Needs: A controller with its supply, an input and an output module; An item reader behind the gate: VALID at 1.1; READY2 and READY3 of the gate at 1.2 and 1.3
- Gives: 2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Are both ways full the piece waits.
- Tried for: Ahead while there is room; Around; Both full

### ST-T3 — Leave by the clock

Loads, and lets a train go at fixed times, full or not. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The freight port beside a station with a store
- Gives: HOLD, GO and the direction of the port
- Settings: Address of the port 1 to 250, usually 10; A train every so many seconds 20 to 3000, usually 120
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Is no train there at its time the time is simply over; the next one waits for the next time.
- Tried for: It waits for its time; Then the next

### ST-V2 — To and fro

The first vehicle loads at one stop and unloads at the other, again and again. It never drives away empty. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; Lanes with two stops, a store beside each, and a vehicle
- Gives: Orders of the vehicle
- Settings: Address of the control 1 to 250, usually 9; Load at stop 1 to 99, usually 1; Unload at stop 1 to 99, usually 2; Pieces in a load 1 to 40, usually 20
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Nothing to load: it waits at the first stop. No room: it waits at the second one with its load. What it does next depends on what it carries, so it finds its way again after a power cut.
- Tried for: Two loads; Nothing to load: it waits; Not switched on

### ST-D3 — Drill a lot

Brings up as many pieces as you ask for, counts what really came, and stops. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill; MADE, what came up of this lot
- Settings: Address of the drill 1 to 250, usually 5; Pieces 1 to 100000, usually 100
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It counts on after a silence. A run that has begun is finished, so a few more than asked for can come. With a memory module the lot goes on after a power cut.
- Tried for: So many and no more; Another lot; A silence in between

### ST-F3 — Pour so many

Pumps as many pieces as a floor needs, counts what really went through, and stops. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the pump; MADE, what went through for this floor
- Settings: Address of the pump 1 to 250, usually 5; Pieces 1 to 10000, usually 50
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It counts on after a silence. With a memory module the pour goes on after a power cut.
- Tried for: So many and no more; Another floor; A silence in between

### ST-G3 — Slowly at the end

Digs at full speed as long as there is much to do, goes to half speed for the last part, and spares current. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE and SLOW of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Half speed for the last m3 1 to 5000, usually 60
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Without current it stands and goes on by itself afterwards.
- Tried for: Fast, then slow, then done; Not switched on; It does not answer

### ST-K3 — Fetch by kind

Fetches so many plates to place 1, wherever in the racks they lie. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; Racks at the rail of the crane, and a crate or belt at its place 1
- Gives: Jobs of the crane
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Not enough in the racks: it brings what there is, waits and says so. For another kind write its name in the line that begins with item.
- Tried for: Two trips; Just enough; Cut off on the way; Saved on the way

### ST-L3 — Single track from both ends

Two trains want over the same piece of track from both ends. Who comes first goes first; never do both signals say clear. *Several things together.*

- Needs: A controller with its supply, a relay and a memory module, on a data cable; A fieldbus node: input 1 and 2 are sensors in front of the two signals, input 3 and 4 the two ends of the single track; The signals at relays 1.1 and 1.2 with 24 V
- Gives: 1.1 CLEAR_A and 1.2 CLEAR_B to the two signals
- Settings: Address of the node 1 to 250, usually 7
- When something is missing: No answer, a cut wire or no current: both say stop.
- Tried for: First come, first served; Both at once; Blind means stop

### ST-M3 — Two machines in a row

The first machine only makes as much as the second one uses up: a sensor at the store between them tells. *Several things together.*

- Needs: A controller with its supply, an input, an analog input and an output module; INPUT and SPACE of both interfaces at 1.1 to 1.4; A level sensor at the crate between them at 2.1
- Gives: 3.1 MAKES and 3.2 USES to the two ENABLE
- Settings: Enough between them, % 10 to 95, usually 60
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Does the sensor break, the first machine stops and the second uses up what lies there.
- Tried for: The first waits for the second; The sensor breaks

### ST-V3 — Bring what is called for

Two workshops call, one vehicle brings each of them a load out of the depot, in the order they called. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; Lanes with three stops: a store at the first, a workshop at each of the others
- Gives: Orders of the vehicle
- Settings: Address of the control 1 to 250, usually 9; Stop of the depot 1 to 99, usually 1; First workshop 1 to 99, usually 2; Second workshop 1 to 99, usually 3; Pieces in a load 1 to 40, usually 10
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Up to six calls wait in a list. Is the depot empty the vehicle waits there. With a memory module the calls are still there after a power cut.
- Tried for: Each gets its own; Nobody calls

## Smart drill

Looks along its belt into the crate at the end. Open it to say when it shall rest; it goes on by itself when half of that is gone.

| | |
|---|---|
| Stable id | `smart_drill` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Data cable | no |
| Technology | Industrial control |

### ST-D1 — Drill without a break

Lets a drill dig while there is ore, current and room, and says what is missing when it stands. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Is the belt full the drill waits by itself; is the ground used up it says so.
- Tried for: On and off; It does not answer; What is wrong

### ST-D2 — Drill what the store needs

Digs until the store in front of the drill has enough, and begins again when it has sunk to the lower mark. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the drill
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5; Begin again at 0 to 4000, usually 50; Enough 10 to 5000, usually 150
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-D3 — Drill a lot

Brings up as many pieces as you ask for, counts what really came, and stops. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill; MADE, what came up of this lot
- Settings: Address of the drill 1 to 250, usually 5; Pieces 1 to 100000, usually 100
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It counts on after a silence. A run that has begun is finished, so a few more than asked for can come. With a memory module the lot goes on after a power cut.
- Tried for: So many and no more; Another lot; A silence in between

## Controlled drill

Made for a controller: ENABLE and SLOW tell it what to do, RUN, FAULT, FULL and a pulse for every load tell what it does. Without wires it just works.

| | |
|---|---|
| Stable id | `plc_drill` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Data cable | yes, by its address |
| Technology | The operator |

### ST-D1 — Drill without a break

Lets a drill dig while there is ore, current and room, and says what is missing when it stands. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Is the belt full the drill waits by itself; is the ground used up it says so.
- Tried for: On and off; It does not answer; What is wrong

### ST-D2 — Drill what the store needs

Digs until the store in front of the drill has enough, and begins again when it has sunk to the lower mark. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the drill
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5; Begin again at 0 to 4000, usually 50; Enough 10 to 5000, usually 150
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-D3 — Drill a lot

Brings up as many pieces as you ask for, counts what really came, and stops. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill; MADE, what came up of this lot
- Settings: Address of the drill 1 to 250, usually 5; Pieces 1 to 100000, usually 100
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It counts on after a silence. A run that has begun is finished, so a few more than asked for can come. With a memory module the lot goes on after a power cut.
- Tried for: So many and no more; Another lot; A silence in between

## Multi-head drill

Three heads side by side. A head that stands beside the ore, or for which there is no current, brings up nothing.

| | |
|---|---|
| Stable id | `multi_drill` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Data cable | yes, by its address |
| Technology | Arms for every task |

### ST-D1 — Drill without a break

Lets a drill dig while there is ore, current and room, and says what is missing when it stands. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Is the belt full the drill waits by itself; is the ground used up it says so.
- Tried for: On and off; It does not answer; What is wrong

### ST-D2 — Drill what the store needs

Digs until the store in front of the drill has enough, and begins again when it has sunk to the lower mark. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the drill
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5; Begin again at 0 to 4000, usually 50; Enough 10 to 5000, usually 150
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-D3 — Drill a lot

Brings up as many pieces as you ask for, counts what really came, and stops. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill; MADE, what came up of this lot
- Settings: Address of the drill 1 to 250, usually 5; Pieces 1 to 100000, usually 100
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It counts on after a silence. A run that has begun is finished, so a few more than asked for can come. With a memory module the lot goes on after a power cut.
- Tried for: So many and no more; Another lot; A silence in between

## CNC mining rig

Drives a rock crown that you make yourself on a CNC lathe. The crown wears by what it brings up; without one the rig stands still.

| | |
|---|---|
| Stable id | `cnc_rig` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Data cable | yes, by its address |
| Technology | Tools that follow a drawing |

### ST-D1 — Drill without a break

Lets a drill dig while there is ore, current and room, and says what is missing when it stands. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Is the belt full the drill waits by itself; is the ground used up it says so.
- Tried for: On and off; It does not answer; What is wrong

### ST-D2 — Drill what the store needs

Digs until the store in front of the drill has enough, and begins again when it has sunk to the lower mark. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the drill
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5; Begin again at 0 to 4000, usually 50; Enough 10 to 5000, usually 150
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-D3 — Drill a lot

Brings up as many pieces as you ask for, counts what really came, and stops. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill; MADE, what came up of this lot
- Settings: Address of the drill 1 to 250, usually 5; Pieces 1 to 100000, usually 100
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It counts on after a silence. A run that has begun is finished, so a few more than asked for can come. With a memory module the lot goes on after a power cut.
- Tried for: So many and no more; Another lot; A silence in between

## Extraction station

A works for itself, with four heads. Ask it for a number of pieces, by hand or over the data cable, and it brings up just that, as far as ground, current and room allow.

| | |
|---|---|
| Stable id | `extraction_station` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Data cable | yes, by its address |
| Technology | The precision factory |

### ST-D1 — Drill without a break

Lets a drill dig while there is ore, current and room, and says what is missing when it stands. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Is the belt full the drill waits by itself; is the ground used up it says so.
- Tried for: On and off; It does not answer; What is wrong

### ST-D2 — Drill what the store needs

Digs until the store in front of the drill has enough, and begins again when it has sunk to the lower mark. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the drill
- Gives: ENABLE of the drill
- Settings: Address of the drill 1 to 250, usually 5; Begin again at 0 to 4000, usually 50; Enough 10 to 5000, usually 150
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-D3 — Drill a lot

Brings up as many pieces as you ask for, counts what really came, and stops. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the drill; MADE, what came up of this lot
- Settings: Address of the drill 1 to 250, usually 5; Pieces 1 to 100000, usually 100
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It counts on after a silence. A run that has begun is finished, so a few more than asked for can come. With a memory module the lot goes on after a power cut.
- Tried for: So many and no more; Another lot; A silence in between

## Grading rig

Cuts and fills: earth from the high places of 21 by 21 cells goes into the low ones. A controller sets level and speed over the data cable.

| | |
|---|---|
| Stable id | `grading_rig` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Data cable | yes, by its address |
| Technology | The operator |

### ST-G1 — Level a square

Lets an excavator cut and fill until its square is level, and says how much is still to do. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The level set at the excavator, or from here
- Gives: ENABLE and N_SET of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Level: 0 its foot, 1 to 4 below, 5 to 8 above 0 to 8, usually 0
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It stops by itself at its level and never goes below it.
- Tried for: On and off; Done; It does not answer

### ST-G2 — Dig while the soil has a place

Rests while the store in front of the excavator is full, so that no soil is tipped away, and goes on when there is room. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the excavator
- Gives: ENABLE of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Go on at 0 to 4000, usually 100; Rest at 10 to 5000, usually 400
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-G3 — Slowly at the end

Digs at full speed as long as there is much to do, goes to half speed for the last part, and spares current. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE and SLOW of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Half speed for the last m3 1 to 5000, usually 60
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Without current it stands and goes on by itself afterwards.
- Tried for: Fast, then slow, then done; Not switched on; It does not answer

## Earthmover

Moves a hill: 600 cubic metres a minute, 31 by 31 cells, up to 60 m deep. Cuts, fills, and stops when all is level.

| | |
|---|---|
| Stable id | `earthmover` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Data cable | yes, by its address |
| Technology | The precision factory |

### ST-G1 — Level a square

Lets an excavator cut and fill until its square is level, and says how much is still to do. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The level set at the excavator, or from here
- Gives: ENABLE and N_SET of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Level: 0 its foot, 1 to 4 below, 5 to 8 above 0 to 8, usually 0
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It stops by itself at its level and never goes below it.
- Tried for: On and off; Done; It does not answer

### ST-G2 — Dig while the soil has a place

Rests while the store in front of the excavator is full, so that no soil is tipped away, and goes on when there is room. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; A crate at the end of the belt in front of the excavator
- Gives: ENABLE of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Go on at 0 to 4000, usually 100; Rest at 10 to 5000, usually 400
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No crate at the end of the belt: it does not dig, for nobody could count.
- Tried for: Between the marks; No crate; It does not answer

### ST-G3 — Slowly at the end

Digs at full speed as long as there is much to do, goes to half speed for the last part, and spares current. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE and SLOW of the excavator
- Settings: Address of the excavator 1 to 250, usually 5; Half speed for the last m3 1 to 5000, usually 60
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. Without current it stands and goes on by itself afterwards.
- Tried for: Fast, then slow, then done; Not switched on; It does not answer

## Concrete pump

Presses wet concrete through a hose to a pouring boom, 4 pieces a second. Only concrete: water runs through it without use.

| | |
|---|---|
| Stable id | `concrete_pump` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Data cable | yes, by its address |
| Technology | Electrified industry |

### ST-F1 — Pump concrete

Lets a concrete pump work while there is formwork to fill, and says what is missing when it stands. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the pump
- Settings: Address of the pump 1 to 250, usually 5
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. No formwork left: the pump waits by itself and nothing is lost.
- Tried for: On and off; It does not answer; What is wrong

### ST-F2 — Pump whole loads

Waits until the hopper of the pump holds a good load, pumps it out and waits for the next, so the pump does not start for every piece. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the pump
- Settings: Address of the pump 1 to 250, usually 5; Begin with 2 to 80, usually 40
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. What is in the hopper stays there.
- Tried for: A load at a time; It does not answer; Not switched on

### ST-F3 — Pour so many

Pumps as many pieces as a floor needs, counts what really went through, and stops. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: ENABLE of the pump; MADE, what went through for this floor
- Settings: Address of the pump 1 to 250, usually 5; Pieces 1 to 10000, usually 50
- When something is missing: Does the device not answer, nothing is ordered and the alarm says so. It counts on after a silence. With a memory module the pour goes on after a power cut.
- Tried for: So many and no more; Another floor; A silence in between

## Machine interface

Stands against a machine or belt. ENABLE and STOP decide whether it may work; RUN, FAULT, INPUT, SPACE and DONE tell how it does. A key on it: automatic, by hand or off.

| | |
|---|---|
| Stable id | `machine_interface` |
| Program | Rungs of the modular controller, through the outputs of a controller |
| Posts | +, -, ENABLE, STOP, RUN, FAULT, INPUT, SPACE, DONE |
| Data cable | no |
| Technology | Industrial control |

### ST-M1 — Work while there is work

Lets a machine work while it has material and room. *First steps.*

- Needs: A controller with its supply, an input and an output module; INPUT, SPACE and FAULT of a machine interface at 1.1, 1.2 and 1.3
- Gives: 2.1 GO to its ENABLE
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Told to stop, the machine finishes the run it is in and takes nothing new.
- Tried for: All is there; A fault; Not switched on

### ST-M2 — Make a lot

Counts the runs of a machine and stops it when the number you asked for is made. *With a condition.*

- Needs: A controller with its supply, a counter module, an input and an output module; DONE of a machine interface at 1.1; INPUT and SPACE at 2.1 and 2.2
- Gives: 3.1 GO to its ENABLE
- Settings: Pieces 1 to 10000, usually 20; Pieces from one run 1 to 40, usually 1
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. A run that has begun is finished and counted.
- Tried for: So many and no more; It stops; Broken off; Material runs out

### ST-M3 — Two machines in a row

The first machine only makes as much as the second one uses up: a sensor at the store between them tells. *Several things together.*

- Needs: A controller with its supply, an input, an analog input and an output module; INPUT and SPACE of both interfaces at 1.1 to 1.4; A level sensor at the crate between them at 2.1
- Gives: 3.1 MAKES and 3.2 USES to the two ENABLE
- Settings: Enough between them, % 10 to 95, usually 60
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Does the sensor break, the first machine stops and the second uses up what lies there.
- Tried for: The first waits for the second; The sensor breaks

## Route gate

Holds one piece until it is told where to: ROUTE 1 left, 2 ahead, 3 right, 0 stay. READY 1 to 3 tell which way has room. [T] shows programs to begin with.

| | |
|---|---|
| Stable id | `route_gate` |
| Program | Rungs of the modular controller, through the outputs of a controller |
| Posts | +, -, ROUTE0, ROUTE1, READY1, READY2, READY3 |
| Data cable | no |
| Technology | Industrial intelligence |

### ST-S1 — Sort by kind

What the item reader knows as its class 1 goes straight on, all else to the left. *First steps.*

- Needs: A controller with its supply, an input and an output module; An item reader behind the gate: VALID at 1.1, CLASS0 at 1.2; READY2 and READY1 of the gate at 1.3 and 1.4
- Gives: 2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Has a way no room the piece waits at the gate; it never goes the wrong way.
- Tried for: Two kinds; Never the wrong way

### ST-S2 — Left and right in turn

Sends one piece to the left, the next to the right. *With a condition.*

- Needs: A controller with its supply, an input and an output module; An item reader behind the gate: VALID at 1.1; READY1 and READY3 of the gate at 1.2 and 1.3
- Gives: 2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Is the way full whose turn it is, the piece waits, so both get the same.
- Tried for: In turn; It waits for its turn

### ST-S3 — The best way first

Everything goes straight on. Only when that way is full does it go to the right. *With a condition.*

- Needs: A controller with its supply, an input and an output module; An item reader behind the gate: VALID at 1.1; READY2 and READY3 of the gate at 1.2 and 1.3
- Gives: 2.1 and 2.2 to ROUTE0 and ROUTE1 of the gate
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. Are both ways full the piece waits.
- Tried for: Ahead while there is room; Around; Both full

## Operator screen

Shows what the program of a controller wants shown: readings, lamps, alarms, keys and set points. In the row of its controller, or anywhere at its data cable.

| | |
|---|---|
| Stable id | `hmi_panel` |
| Program | Rungs of the modular controller, from the controller of its row |
| Posts | +, - |
| Data cable | yes, by its address |
| Technology | The operator |

### ST-H1 — Keys and lamps

A page with two keys and a lamp: what a panel is for. *First steps.*

- Needs: The panel in the row of a controller, or on 10 V beside it; An output module
- Gives: 1.1 RUN
- When something is missing: Is the panel taken away the machine goes on as it was; the controller decides, not the screen.
- Tried for: Start and stop; Both at once

### ST-H2 — A reading and its mark

Shows a reading as a bar and a line over time, with a mark one can move and an alarm above it. *With a condition.*

- Needs: The panel in the row of a controller; An analog input module with any sensor at 1.1
- Gives: Nothing is switched
- Settings: Too high above, % 5 to 100, usually 80
- When something is missing: A broken sensor gives its own alarm and no false number.
- Tried for: Above the mark; Broken

### ST-H3 — Alarms that have to be seen

Alarms stay on the page until somebody has seen them. *With a condition.*

- Needs: The panel in the row of a controller; What is watched at the inputs
- Gives: A lamp or a horn
- Settings: The horn 0 to 1, usually 0
- When something is missing: A cut wire reads low: it does not start. Without current every output is off. 
- Tried for: Seen, over; Gone before it was seen; Ten seconds

## Control station

A desk with a computer that runs the same programs as a controller, has two screens and forgets nothing. It has no modules: it sees and does everything over the data cable.

| | |
|---|---|
| Stable id | `control_station` |
| Program | Rungs of the modular controller |
| Posts | L, N, +, - |
| Data cable | yes, by its address |
| Technology | The control room |

### ST-C1 — Do the machines run

One line for each of three machines: runs, stands, broken, or nobody knows. *First steps.*

- Needs: The control station on a data cable; Three fieldbus nodes with RUN of a machine at input 1 and FAULT at input 2
- Gives: Nothing is switched
- Settings: Address of the first 1 to 250, usually 2; Address of the second 1 to 250, usually 3; Address of the third 1 to 250, usually 4
- When something is missing: Who does not answer is shown as unknown, never as running.
- Tried for: What it shows; Silent is not well

### ST-C2 — Water and energy

Tank, flow and load as bars and lines over time, with a warning before the tank is empty. *With a condition.*

- Needs: The control station on a data cable; A fieldbus node with a level sensor at input 1, a flow sensor at 2 and a current sensor at 3
- Gives: Nothing is switched
- Settings: Address of the node 1 to 250, usually 2; Warn below, % 5 to 90, usually 20
- When something is missing: A sensor that gives nothing is an alarm. The lines keep what was measured last.
- Tried for: What it shows; A sensor breaks

### ST-C3 — What the works makes

Counts what a line made, how much in a minute, what is in store, and why it stands. *Several things together.*

- Needs: The control station on a data cable; The controller of the line at address 2 with N_MADE, N_STOCK, INPUT, SPACE and BROKEN
- Gives: Nothing is switched
- Settings: Pieces a minute it should make 1 to 600, usually 6
- When something is missing: Without an answer the line is shown as unknown and nothing is counted.
- Tried for: What was made; A minute later; Why it stands; Begins to count again

## Wall display

Three metres of screen for a whole hall. Shows what the program of a controller or control station wants shown.

| | |
|---|---|
| Stable id | `wall_display` |
| Program | Rungs of the modular controller, from the control station it hangs on |
| Posts | L, N, +, - |
| Data cable | yes, by its address |
| Technology | The control room |

### ST-C1 — Do the machines run

One line for each of three machines: runs, stands, broken, or nobody knows. *First steps.*

- Needs: The control station on a data cable; Three fieldbus nodes with RUN of a machine at input 1 and FAULT at input 2
- Gives: Nothing is switched
- Settings: Address of the first 1 to 250, usually 2; Address of the second 1 to 250, usually 3; Address of the third 1 to 250, usually 4
- When something is missing: Who does not answer is shown as unknown, never as running.
- Tried for: What it shows; Silent is not well

### ST-C2 — Water and energy

Tank, flow and load as bars and lines over time, with a warning before the tank is empty. *With a condition.*

- Needs: The control station on a data cable; A fieldbus node with a level sensor at input 1, a flow sensor at 2 and a current sensor at 3
- Gives: Nothing is switched
- Settings: Address of the node 1 to 250, usually 2; Warn below, % 5 to 90, usually 20
- When something is missing: A sensor that gives nothing is an alarm. The lines keep what was measured last.
- Tried for: What it shows; A sensor breaks

### ST-C3 — What the works makes

Counts what a line made, how much in a minute, what is in store, and why it stands. *Several things together.*

- Needs: The control station on a data cable; The controller of the line at address 2 with N_MADE, N_STOCK, INPUT, SPACE and BROKEN
- Gives: Nothing is switched
- Settings: Pieces a minute it should make 1 to 600, usually 6
- When something is missing: Without an answer the line is shown as unknown and nothing is counted.
- Tried for: What was made; A minute later; Why it stands; Begins to count again

## Cartesian robot

Three straight axes. Reaches 2.6 m ahead and 1.6 m to each side, from above, up to 10 kg. The robot to begin with.

| | |
|---|---|
| Stable id | `cartesian_robot` |
| Program | Robot language, one line one deed |
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, IN5, IN6, OUT1, OUT2, OUT3, OUT4, OUT5, OUT6 |
| Data cable | yes, by its address |
| Technology | The first arm |

### ST-R1 — Right to front

Takes whatever lies at its right and puts it down in front, again and again. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from RIGHT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; Nothing there, then something; No room: it holds on; Saved on the way

### ST-R2 — Left to front

The same from the other side: only the place it takes from has changed. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from LEFT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; No room: it holds on; The current goes

### ST-R3 — Front to both sides in turn

Takes from in front and gives to the left and to the right in turn. When one side is full the other one gets it. *With a condition.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Half of the pieces lie LEFT, half RIGHT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. One side full: after two seconds the piece goes to the other side. Both full: it keeps the piece and tries again.
- Tried for: Twenty stay twenty; One side is full; It knows whose turn it is; The current goes; Both full

### ST-R4 — A lot when it is told

Waits for RUN from a controller, carries a lot from right to front, then says DONE. *Several things together.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places; RUN of a controller at its post 1; Its post DONE to an input of the controller
- Gives: A lot of pieces at FRONT; DONE is on until RUN goes off
- Settings: Pieces in a lot 1 to 200, usually 5; Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. A cut wire to RUN: it does not begin.
- Tried for: One order, one lot; No order

## SCARA robot

Two flat joints and a quick hand. The fastest for small parts: 2.1 m around, from above, up to 6 kg.

| | |
|---|---|
| Stable id | `scara_robot` |
| Program | Robot language, one line one deed |
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, IN5, IN6, OUT1, OUT2, OUT3, OUT4, OUT5, OUT6 |
| Data cable | yes, by its address |
| Technology | Arms for every task |

### ST-R1 — Right to front

Takes whatever lies at its right and puts it down in front, again and again. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from RIGHT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; Nothing there, then something; No room: it holds on; Saved on the way

### ST-R2 — Left to front

The same from the other side: only the place it takes from has changed. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from LEFT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; No room: it holds on; The current goes

### ST-R3 — Front to both sides in turn

Takes from in front and gives to the left and to the right in turn. When one side is full the other one gets it. *With a condition.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Half of the pieces lie LEFT, half RIGHT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. One side full: after two seconds the piece goes to the other side. Both full: it keeps the piece and tries again.
- Tried for: Twenty stay twenty; One side is full; It knows whose turn it is; The current goes; Both full

### ST-R4 — A lot when it is told

Waits for RUN from a controller, carries a lot from right to front, then says DONE. *Several things together.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places; RUN of a controller at its post 1; Its post DONE to an input of the controller
- Gives: A lot of pieces at FRONT; DONE is on until RUN goes off
- Settings: Pieces in a lot 1 to 200, usually 5; Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. A cut wire to RUN: it does not begin.
- Tried for: One order, one lot; No order

## Four-axis robot

Strong and simple, its tool always points down. 80 kg, 3 m around: for pallets, crates and whole machines.

| | |
|---|---|
| Stable id | `palletizer_robot` |
| Program | Robot language, one line one deed |
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, IN5, IN6, OUT1, OUT2, OUT3, OUT4, OUT5, OUT6 |
| Data cable | yes, by its address |
| Technology | Arms for every task |

### ST-R1 — Right to front

Takes whatever lies at its right and puts it down in front, again and again. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from RIGHT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; Nothing there, then something; No room: it holds on; Saved on the way

### ST-R2 — Left to front

The same from the other side: only the place it takes from has changed. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from LEFT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; No room: it holds on; The current goes

### ST-R3 — Front to both sides in turn

Takes from in front and gives to the left and to the right in turn. When one side is full the other one gets it. *With a condition.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Half of the pieces lie LEFT, half RIGHT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. One side full: after two seconds the piece goes to the other side. Both full: it keeps the piece and tries again.
- Tried for: Twenty stay twenty; One side is full; It knows whose turn it is; The current goes; Both full

### ST-R4 — A lot when it is told

Waits for RUN from a controller, carries a lot from right to front, then says DONE. *Several things together.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places; RUN of a controller at its post 1; Its post DONE to an input of the controller
- Gives: A lot of pieces at FRONT; DONE is on until RUN goes off
- Settings: Pieces in a lot 1 to 200, usually 5; Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. A cut wire to RUN: it does not begin.
- Tried for: One order, one lot; No order

## Six-axis robot

Reaches in from every side, so it can also load a machine through its door. 2.4 m around, up to 20 kg.

| | |
|---|---|
| Stable id | `sixaxis_robot` |
| Program | Robot language, one line one deed |
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, IN5, IN6, OUT1, OUT2, OUT3, OUT4, OUT5, OUT6 |
| Data cable | yes, by its address |
| Technology | Arms for every task |

### ST-R1 — Right to front

Takes whatever lies at its right and puts it down in front, again and again. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from RIGHT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; Nothing there, then something; No room: it holds on; Saved on the way

### ST-R2 — Left to front

The same from the other side: only the place it takes from has changed. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from LEFT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; No room: it holds on; The current goes

### ST-R3 — Front to both sides in turn

Takes from in front and gives to the left and to the right in turn. When one side is full the other one gets it. *With a condition.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Half of the pieces lie LEFT, half RIGHT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. One side full: after two seconds the piece goes to the other side. Both full: it keeps the piece and tries again.
- Tried for: Twenty stay twenty; One side is full; It knows whose turn it is; The current goes; Both full

### ST-R4 — A lot when it is told

Waits for RUN from a controller, carries a lot from right to front, then says DONE. *Several things together.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places; RUN of a controller at its post 1; Its post DONE to an input of the controller
- Gives: A lot of pieces at FRONT; DONE is on until RUN goes off
- Settings: Pieces in a lot 1 to 200, usually 5; Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. A cut wire to RUN: it does not begin.
- Tried for: One order, one lot; No order

## Gantry robot

A bridge on two feet, five metres apart. Everything below it is free, and it lifts 120 kg.

| | |
|---|---|
| Stable id | `gantry_robot` |
| Program | Robot language, one line one deed |
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, IN5, IN6, OUT1, OUT2, OUT3, OUT4, OUT5, OUT6 |
| Data cable | yes, by its address |
| Technology | Arms for every task |

### ST-R1 — Right to front

Takes whatever lies at its right and puts it down in front, again and again. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from RIGHT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; Nothing there, then something; No room: it holds on; Saved on the way

### ST-R2 — Left to front

The same from the other side: only the place it takes from has changed. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from LEFT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; No room: it holds on; The current goes

### ST-R3 — Front to both sides in turn

Takes from in front and gives to the left and to the right in turn. When one side is full the other one gets it. *With a condition.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Half of the pieces lie LEFT, half RIGHT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. One side full: after two seconds the piece goes to the other side. Both full: it keeps the piece and tries again.
- Tried for: Twenty stay twenty; One side is full; It knows whose turn it is; The current goes; Both full

### ST-R4 — A lot when it is told

Waits for RUN from a controller, carries a lot from right to front, then says DONE. *Several things together.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places; RUN of a controller at its post 1; Its post DONE to an input of the controller
- Gives: A lot of pieces at FRONT; DONE is on until RUN goes off
- Settings: Pieces in a lot 1 to 200, usually 5; Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. A cut wire to RUN: it does not begin.
- Tried for: One order, one lot; No order

## Inspection robot

A light arm with a camera. Lifts nothing worth the name, looks at everything within 1.7 m.

| | |
|---|---|
| Stable id | `inspection_robot` |
| Program | Robot language, one line one deed |
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, IN5, IN6, OUT1, OUT2, OUT3, OUT4, OUT5, OUT6 |
| Data cable | yes, by its address |
| Technology | The cell that runs itself |

### ST-R1 — Right to front

Takes whatever lies at its right and puts it down in front, again and again. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from RIGHT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; Nothing there, then something; No room: it holds on; Saved on the way

### ST-R2 — Left to front

The same from the other side: only the place it takes from has changed. *First steps.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Pieces from LEFT lie at FRONT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2; After each piece 0 to 1, usually 1
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts.
- Tried for: Eight go over; No room: it holds on; The current goes

### ST-R3 — Front to both sides in turn

Takes from in front and gives to the left and to the right in turn. When one side is full the other one gets it. *With a condition.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places
- Gives: Half of the pieces lie LEFT, half RIGHT
- Settings: Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. One side full: after two seconds the piece goes to the other side. Both full: it keeps the piece and tries again.
- Tried for: Twenty stay twenty; One side is full; It knows whose turn it is; The current goes; Both full

### ST-R4 — A lot when it is told

Waits for RUN from a controller, carries a lot from right to front, then says DONE. *Several things together.*

- Needs: Current: 230 V at L and N; Its tool at the flange; A crate, belt or machine at each of its places; RUN of a controller at its post 1; Its post DONE to an input of the controller
- Gives: A lot of pieces at FRONT; DONE is on until RUN goes off
- Settings: Pieces in a lot 1 to 200, usually 5; Cells ahead of the places at its sides 0 to 4, usually 1; Cells to the side 1 to 3, usually 1; Cells ahead of the place in front 1 to 4, usually 2
- When something is missing: Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press "On after a fault" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts. A cut wire to RUN: it does not begin.
- Tried for: One order, one lot; No order

## Stacker crane

Stands at the head of its aisle and carries up to 40 pieces from one place to another. A controller gives it jobs by number, so none is done twice.

| | |
|---|---|
| Stable id | `stacker_crane` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, - |
| Data cable | yes, by its address |
| Technology | The warehouse |

### ST-K1 — Carry from one place to another

One key, one trip: so many pieces from one place of the crane to another. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: One job of the crane for each press
- Settings: Address of the crane 1 to 250, usually 8; From place 1 to 99, usually 2; To place 1 to 99, usually 1; Pieces 1 to 40, usually 20
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Nothing at the first place or no room at the second: the crane brings back what it holds and the alarm comes.
- Tried for: One trip; Nothing there; Cut off on the way

### ST-K2 — Empty a place

Goes on carrying as long as something lies at the first place, trip after trip, and rests when it is empty. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]
- Gives: Jobs of the crane
- Settings: Address of the crane 1 to 250, usually 8; From place 1 to 99, usually 1; To place 1 to 99, usually 2
- When something is missing: Does the device not answer, no new order is given and the alarm says so. No room at the second place: the crane brings the pieces back and tries again; nothing is lost.
- Tried for: Until it is empty; Not switched on

### ST-K3 — Fetch by kind

Fetches so many plates to place 1, wherever in the racks they lie. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; Racks at the rail of the crane, and a crate or belt at its place 1
- Gives: Jobs of the crane
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Not enough in the racks: it brings what there is, waits and says so. For another kind write its name in the line that begins with item.
- Tried for: Two trips; Just enough; Cut off on the way; Saved on the way

## Vehicle control

Put it beside a lane: it speaks to every vehicle on the lanes joined to it. A controller tells it which vehicle goes to which stop.

| | |
|---|---|
| Stable id | `agv_control` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | L, N, +, - |
| Data cable | yes, by its address |
| Technology | Vehicles without drivers |

### ST-V1 — Send a vehicle

One key sends the first vehicle to a stop and lets it load, unload or just stand there. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; Lanes with stops, and a vehicle on them
- Gives: One order of the vehicle for each press
- Settings: Address of the control 1 to 250, usually 9; To stop 1 to 99, usually 2; There 0 to 2, usually 0; Pieces to load 1 to 40, usually 20
- When something is missing: Does the device not answer, no new order is given and the alarm says so. No way to the stop or an empty battery: the alarm says which.
- Tried for: It goes there; It unloads; No such stop

### ST-V2 — To and fro

The first vehicle loads at one stop and unloads at the other, again and again. It never drives away empty. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; Lanes with two stops, a store beside each, and a vehicle
- Gives: Orders of the vehicle
- Settings: Address of the control 1 to 250, usually 9; Load at stop 1 to 99, usually 1; Unload at stop 1 to 99, usually 2; Pieces in a load 1 to 40, usually 20
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Nothing to load: it waits at the first stop. No room: it waits at the second one with its load. What it does next depends on what it carries, so it finds its way again after a power cut.
- Tried for: Two loads; Nothing to load: it waits; Not switched on

### ST-V3 — Bring what is called for

Two workshops call, one vehicle brings each of them a load out of the depot, in the order they called. *Several things together.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; Lanes with three stops: a store at the first, a workshop at each of the others
- Gives: Orders of the vehicle
- Settings: Address of the control 1 to 250, usually 9; Stop of the depot 1 to 99, usually 1; First workshop 1 to 99, usually 2; Second workshop 1 to 99, usually 3; Pieces in a load 1 to 40, usually 10
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Up to six calls wait in a list. Is the depot empty the vehicle waits there. With a memory module the calls are still there after a power cut.
- Tried for: Each gets its own; Nobody calls

## Freight port

Put it beside a loading platform. Tells a controller what the train there carries and what lies on the platform, and holds the train until it may leave.

| | |
|---|---|
| Stable id | `freight_port` |
| Program | Rungs of the modular controller, over the data cable |
| Posts | +, - |
| Data cable | yes, by its address |
| Technology | One works from many |

### ST-T1 — Load until it is worth it

Holds a train at the platform until enough is in it, or until it has waited long enough. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The freight port beside a station with a store
- Gives: HOLD, GO and the direction of the port
- Settings: Pieces that are worth a trip 5 to 200, usually 50; Seconds it waits at most 10 to 900, usually 60
- When something is missing: Does the device not answer, no new order is given and the alarm says so. A train that carries nothing is not sent.
- Tried for: Full enough; Long enough; Nothing there

### ST-T2 — Unload until it is empty

Empties a train into the store and holds it while the store has no room. *First steps.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The freight port beside a station with a store
- Gives: HOLD, GO and the direction of the port
- Settings: Seconds it waits for room at most 10 to 3000, usually 120
- When something is missing: Does the device not answer, no new order is given and the alarm says so. After the longest wait the train leaves with the rest, and the alarm says so.
- Tried for: Empty, then off; No room; It cannot wait for ever

### ST-T3 — Leave by the clock

Loads, and lets a train go at fixed times, full or not. *With a condition.*

- Needs: A controller with its supply on the same data cable, and the address set at the device with [T]; The freight port beside a station with a store
- Gives: HOLD, GO and the direction of the port
- Settings: Address of the port 1 to 250, usually 10; A train every so many seconds 20 to 3000, usually 120
- When something is missing: Does the device not answer, no new order is given and the alarm says so. Is no train there at its time the time is simply over; the next one waits for the next time.
- Tried for: It waits for its time; Then the next

## Rail signal

Faces the rail on the right of the coming train. With 24 V it shows clear; without current it is at danger and automatic trains wait. [T] shows programs to begin with.

| | |
|---|---|
| Stable id | `rail_signal` |
| Program | Rungs of the modular controller, through the outputs of a controller |
| Posts | 1, 2 |
| Data cable | no |
| Technology | Power for a country |

### ST-L1 — Free or not

The arm of a signal says clear while nothing stands at the sensor behind it. *First steps.*

- Needs: A controller with its supply and a relay module, on a data cable; A fieldbus node with a proximity sensor over the track at input 1; The signal at relay 1.1 with 24 V
- Gives: 1.1 CLEAR to the signal
- Settings: Address of the node 1 to 250, usually 7
- When something is missing: No answer, a cut wire or no current: the signal says stop.
- Tried for: A train passes; A cut wire; No answer

### ST-L2 — One train in a section

A train that comes in shuts the section behind it, and opens it again when its last wagon has left. *With a condition.*

- Needs: A controller with its supply, a relay and a memory module, on a data cable; A fieldbus node with a proximity sensor at the beginning of the section at input 1 and one at its end at input 2; The signal at relay 1.1 with 24 V
- Gives: 1.1 CLEAR to the signal
- Settings: Address of the node 1 to 250, usually 7
- When something is missing: No answer, a cut wire or no current: the signal says stop. That a train is in there is kept through a power cut. It is made for one direction.
- Tried for: In and out; Blind means stop; Freed by hand

### ST-L3 — Single track from both ends

Two trains want over the same piece of track from both ends. Who comes first goes first; never do both signals say clear. *Several things together.*

- Needs: A controller with its supply, a relay and a memory module, on a data cable; A fieldbus node: input 1 and 2 are sensors in front of the two signals, input 3 and 4 the two ends of the single track; The signals at relays 1.1 and 1.2 with 24 V
- Gives: 1.1 CLEAR_A and 1.2 CLEAR_B to the two signals
- Settings: Address of the node 1 to 250, usually 7
- When something is missing: No answer, a cut wire or no current: both say stop.
- Tried for: First come, first served; Both at once; Blind means stop

## CNC lathe

Cuts round parts out of a bar, step after step as their job says. Tools go in by hand and wear by what they cut. A worn one gives misfit parts, a blunt one breaks. Pour cutting fluid in: dry tools last a third.

| | |
|---|---|
| Stable id | `cnc_lathe` |
| Program | Job of a machine tool, step after step |
| Posts | L, N, +, -, START, STOP, CLAMPED, RESET, READY, RUN, DONE, ALARM |
| Data cable | no |
| Technology | Tools that follow a drawing |

### ST-N1 — Turn a shaft

One tool: face the end, turn the bar down, cut the part off. *First steps.*

- Needs: Current at the machine; The tools of the list in its magazine; Its material in the machine or on a belt into it
- Gives: A shaft of your measures
- Settings: Diameter, mm 8 to 100, usually 30; Length, mm 20 to 500, usually 100
- When something is missing: It stops with a number and says why: no material, a tool missing, worn or broken, current gone in the cut. A piece that was begun is lost then, and the machine waits for a reset.
- Tried for: A part comes out and stock is used; No material; A blunt tool: the part is wrong; The tool breaks; The current goes in the cut

### ST-N2 — Turn and drill

Two tools: the machine stands still while it changes from one to the other. *With a condition.*

- Needs: Current at the machine; The tools of the list in its magazine; Its material in the machine or on a belt into it
- Gives: A spacer with a bore
- Settings: Worn, in thousandths 100 to 900, usually 600
- When something is missing: It stops with a number and says why: no material, a tool missing, worn or broken, current gone in the cut. A piece that was begun is lost then, and the machine waits for a reset.
- Tried for: Two tools, one part; It stands while it changes; A worn one: it asks before it starts; The place is empty

### ST-N3 — Rough first, then fine

Takes most of the material in one pass and the last of it in a second one, for a part that has to be measured finely. *Several things together.*

- Needs: Current at the machine; The tools of the list in its magazine; Its material in the machine or on a belt into it
- Gives: A shaft within five hundredths
- Settings: Diameter, mm 12 to 90, usually 30; Length, mm 20 to 400, usually 100
- When something is missing: It stops with a number and says why: no material, a tool missing, worn or broken, current gone in the cut. A piece that was begun is lost then, and the machine waits for a reset.
- Tried for: A good one; No material; Two in a row

## CNC mill

Cuts plates, pockets, holes and gears out of a block. What it cuts comes out as steel scrap. It starts by itself, or on a signal at START when that is wired.

| | |
|---|---|
| Stable id | `cnc_mill` |
| Program | Job of a machine tool, step after step |
| Posts | L, N, +, -, START, STOP, CLAMPED, RESET, READY, RUN, DONE, ALARM |
| Data cable | no |
| Technology | Tools that follow a drawing |

### ST-N4 — Plate with four holes

Mills a plate flat and to size, then drills four holes where the drawing says. *First steps.*

- Needs: Current at the machine; The tools of the list in its magazine; Its material in the machine or on a belt into it
- Gives: A plate with holes
- Settings: Width, mm 60 to 300, usually 120; Height, mm 60 to 300, usually 80; Thickness, mm 4 to 40, usually 10; Hole, mm 5 to 20, usually 9; From the edge, mm 15 to 25, usually 15
- When something is missing: It stops with a number and says why: no material, a tool missing, worn or broken, current gone in the cut. A piece that was begun is lost then, and the machine waits for a reset.
- Tried for: Four holes in their places; The drill is missing: it stops before the hole; Held and let go on

### ST-N5 — Round with a bore

Follows an outline around a disc and drills its middle. Steel, bronze or polymer. *With a condition.*

- Needs: Current at the machine; The tools of the list in its magazine; Its material in the machine or on a belt into it
- Gives: A disc with a bore
- Settings: Size, mm 20 to 200, usually 90; Thickness, mm 4 to 50, usually 12; Material 0 to 2, usually 0; Bore, mm 8 to 60, usually 20
- When something is missing: It stops with a number and says why: no material, a tool missing, worn or broken, current gone in the cut. A piece that was begun is lost then, and the machine waits for a reset.
- Tried for: Round, and with its bore; Two in a row; No room for it

### ST-N6 — Cut a gear

Three tools: outline, bore, then every gap between the teeth by itself. *Several things together.*

- Needs: Current at the machine; The tools of the list in its magazine; Its material in the machine or on a belt into it
- Gives: A gear
- Settings: Teeth 14 to 60, usually 24; Module, mm 1 to 5, usually 2; Bore, mm 6 to 60, usually 20; Width, mm 5 to 40, usually 20
- When something is missing: It stops with a number and says why: no material, a tool missing, worn or broken, current gone in the cut. A piece that was begun is lost then, and the machine waits for a reset.
- Tried for: A gear; The cutter is blunt; Three tools, one after the other

## Polymer printer

Lays a part down out of wire, layer on layer. It needs no tools and no clamp, and more time. Half a minute without current and the part comes loose.

| | |
|---|---|
| Stable id | `polymer_printer` |
| Program | Job of a machine tool, step after step |
| Posts | L, N, +, -, START, STOP, CLAMPED, RESET, READY, RUN, DONE, ALARM |
| Data cable | no |
| Technology | Printed and measured |

### ST-N7 — Print a bracket

Prints an angle with two holes, as full inside as it has to be. *First steps.*

- Needs: Current at the printer; Print wire in it
- Gives: A bracket
- Settings: Width, mm 40 to 200, usually 60; Height, mm 40 to 200, usually 50; Thickness, mm 3 to 20, usually 6; Full inside, % 10 to 100, usually 40
- When something is missing: No wire: it does not begin. Half a minute without current: the print comes loose and is lost.
- Tried for: A bracket out of wire; No wire: it does not begin; A short failure does no harm

### ST-N8 — Print a housing

Prints a box with walls of your thickness. *With a condition.*

- Needs: Current at the printer; Print wire in it
- Gives: A housing
- Settings: Length, mm 60 to 200, usually 100; Width, mm 40 to 200, usually 80; Height, mm 40 to 150, usually 50; Wall, mm 2 to 8, usually 3
- When something is missing: No wire: it does not begin. Half a minute without current: the print comes loose and is lost.
- Tried for: A box; Too long without current; Saved in the middle

### ST-N9 — Print a drilling jig

Prints a plate with holes that shows where to drill, and lays it on the tray of a measuring station. *Several things together.*

- Needs: Current at the printer; Print wire in it; A measuring station behind it that is set to this part, if it is to be checked
- Gives: A jig on TRAY
- Settings: Width, mm 60 to 200, usually 120; Height, mm 60 to 200, usually 80; Hole, mm 5 to 20, usually 9
- When something is missing: No wire: it does not begin. Half a minute without current: the print comes loose and is lost.
- Tried for: Printed and found good; Something else on the table; The printer lost its zero

## Machine stand

Bears a machine of your own. Material comes from behind, what is made leaves to the front and what is bad to the right. Signals go to IN1 to IN4 and come from OUT1 to OUT4. Without a wire at IN1 it is told to run. [T] shows programs to begin with.

| | |
|---|---|
| Stable id | `machine_stand` |
| Program | Plan of a machine of one's own |
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, OUT1, OUT2, OUT3, OUT4 |
| Data cable | no |
| Technology | Machines of your own |

### ST-O1 — Belt that brings so many

A belt with a motor, a gearbox and a small controller: one signal, so many things. *First steps.*

- Needs: Build it at the assembly bench, then put it on the stand; Current at the stand; A signal at IN1
- Gives: OUT1 when it is ready
- Settings: Things at a time 1 to 20, usually 5; Ratio, 1 to 5 to 60, usually 15; Speed, % 30 to 100, usually 100
- When something is missing: Nothing on the belt: it waits and does not count.
- Tried for: As many as were asked for; And again; Its speed is that of drum and ratio; Nothing comes: it waits and does not count

### ST-O2 — Out and back by a screw

Goes out while IN1 is on, back when it is off, and stops at both ends. *With a condition.*

- Needs: Build it at the assembly bench, then put it on the stand; Current at the stand; A signal at IN1
- Gives: OUT1 when it is out; OUT2 when its motor saved itself
- Settings: Pitch, mm 1 to 20, usually 5; Way, mm 50 to 1500, usually 400; Load, N 0 to 5000, usually 500
- When something is missing: Too heavy: the motor switches itself off and OUT2 says so. Without current it stays where it is.
- Tried for: Out, and it stops there; Back again; It stays without current; Too heavy: it does not go

### ST-O3 — A press of its own

Pump, cylinder and controller in one frame: a panel for every sheet. *Several things together.*

- Needs: Build it at the assembly bench, then put it on the stand; Current at the stand; Sheets in it and a signal at IN1
- Gives: Panels
- Settings: Bore, mm 80 to 200, usually 125; Pressure, bar 60 to 190, usually 160
- When something is missing: Without enough pressure the ram stands on the piece and the controller calls.
- Tried for: Three sheets, three panels; Nothing under it: it rests; Not enough pressure: it says so; Saved in the stroke

## Not programmable

These look as if they were, and are not: the **measuring station** (it is told which part is good by a click with one in the hand), the **item reader** (its three things are chosen on it), the **operator panel** (its keys are signals), the **monitoring station** (it only listens), the **zone marker** (it has a number).
