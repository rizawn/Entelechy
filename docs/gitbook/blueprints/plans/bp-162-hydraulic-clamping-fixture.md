# BP-162 Hydraulic clamping fixture

A drill that turns only while the piece is held, and a clamp that opens only when the drill has stopped.

| | |
|---|---|
| Identifier | `BP-162` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Hydraulic clamp](../../items/power/hydraulic_clamp.md), [Directional valve](../../items/power/oil_valve.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Drilling, milling, sawing

## Limits

Tight means: the arm has met the piece and presses with at least half of its full force. Pressure lost in the middle of the work stops the machine at once.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds after the work before it opens | 1 | 0 to 10 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 50
pump PUMP TANK P 10 l/min 200 bar 3 kW
relief RV P TANK 120 bar
valve V P TANK A B shut
cylinder ARM A B 50 28 100 mm
wall ARM 60 mm
unit DRILL machine machine_plate
unit PLC plc
in TIGHT 1.1
in OPEN 1.2
in THERE 1.3
in RUNS 1.4
switch ON "On"
out PUMP 2.1
out CLOSE 2.2
out LET 2.3
out DRILL 2.4
REST on 1s if !RUNS & !THERE
PUMP = ON
CLOSE = ON & THERE | TIGHT & !REST
LET = !CLOSE & !OPEN
DRILL = ON & TIGHT
lamp TIGHT "Tight"
LATE on 5s if CLOSE & !TIGHT
alarm NO_GRIP if LATE "The clamp does not get tight"
wire H.ARM.TIGHT PLC.TIGHT
wire H.ARM.HOME PLC.OPEN
wire DRILL.INPUT PLC.THERE
wire DRILL.RUN PLC.RUNS
wire PLC.PUMP H.PUMP
wire PLC.CLOSE H.V.A
wire PLC.LET H.V.B
wire PLC.DRILL DRILL.ENABLE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Held, then worked**
  `DRILL=steel_plate*2 ON=1 wait=1 DRILL.out?0 wait=30 DRILL.out?>0 wait=10 H.ARM.HOME?1`
- **Nothing without a grip**
  `H.RV.SET=10 DRILL=steel_plate*2 ON=1 wait=15 DRILL.out?0 NO_GRIP?1`
- **The pressure is lost**
  `DRILL=steel_plate*2 ON=1 wait=3 H.ARM.TIGHT?1 H.RV.SET=10 wait=1 H.ARM.TIGHT?0 PLC.DRILL?0`

[All plans](README.md)
