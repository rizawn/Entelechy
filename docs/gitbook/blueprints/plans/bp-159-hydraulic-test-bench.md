# BP-159 Hydraulic test bench

Presses a part to its test pressure, shuts it off and watches whether it holds.

| | |
|---|---|
| Identifier | `BP-159` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Hydraulic unit](../../items/power/hydraulic_unit.md), [Pressure transmitter](../../items/power/pressure_transmitter.md), [Flow transmitter](../../items/power/flow_transmitter.md), [Relief manifold](../../items/power/relief_manifold.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Hoses and cylinders before they are built in

## Limits

It tells good from bad only when the test pressure was reached. A part that never gets there is bad as well, and it says which of the two it was. Nothing here gives leave to test real parts.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Test pressure, bar | 150 | 50 to 180 |
| Holds for, seconds | 5 | 2 to 60 |
| May lose, bar | 10 | 2 to 40 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 50
pump PUMP TANK P 6 l/min 200 bar 3 kW
relief RV P TANK 165 bar
check CV P Q 40 l/min
gauge G Q
valve3 OFF TANK Q0 VENT
line OPEN Q TANK 20 l/min
leak BAD Q 2 l/min
unit PLC plc
in BAR 1.1 analog
key GO "Test"
out PUMP 2.1
out LET_GO 2.2
bit HOLDING
bit SAYS
num SEEN
bit GOOD
bit BAD
sequence T if GO reset if ACK
step PRESS do PUMP then WAIT when BAR >= 600 fail after 20s
step WAIT then HOLD when T.time >= 1s
step HOLD do HOLDING then SAY when T.time >= 5s
step SAY do LET_GO, SAYS then end when T.time >= 2s
SEEN = BAR if HOLDING
GOOD set if rise(SAYS) & SEEN >= 560
BAD set if rise(SAYS) & SEEN < 560 | T.fault
GOOD reset if GO
BAD reset if GO
lamp GOOD "Good"
lamp BAD "Bad"
alarm NEVER if T.fault "It never reached the pressure"
wire H.G PLC.BAR
wire PLC.PUMP H.PUMP
wire PLC.LET_GO H.OPEN

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A good part**
  `GO^ wait=17 GOOD?1 BAD?0 H.Q?<5`
- **It leaks**
  `H.BAD=1 GO^ wait=35 GOOD?0 BAD?1`
- **The pump draws air**
  `H.TANK=1 GO^ wait=25 GOOD?0 BAD?1 NEVER?1`
- **Two after each other**
  `GO^ wait=17 GOOD?1 GO^ GOOD?0 wait=17 GOOD?1`

[All plans](README.md)
