# BP-163 Several cylinders on one pump

Shares the litres of one pump among cylinders: the clamp first, the others when it holds.

| | |
|---|---|
| Identifier | `BP-163` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Hydraulic unit](../../items/power/hydraulic_unit.md), [Directional valve](../../items/power/oil_valve.md), [Flow transmitter](../../items/power/flow_transmitter.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- One hydraulic unit for a whole cell

## Limits

One pump gives its flow only once. Without order the lightest load takes it all and the others wait. Here one moves at a time, by rank; the clamp keeps its pressure through a check valve while the others work.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 80
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 150 bar
check CV P PC 60 l/min
valve V1 PC TANK A1 B1 shut
valve V2 P TANK A2 B2 shut
valve V3 P TANK A3 B3 shut
cylinder CLAMP A1 B1 50 28 100 mm
wall CLAMP 60 mm
cylinder LEFT A2 B2 50 28 400 mm
load LEFT 8 kN
cylinder RIGHT A3 B3 50 28 400 mm
load RIGHT 2 kN
unit PLC plc
in TIGHT 1.1
in LEFT_OUT 1.2
in RIGHT_OUT 1.3
switch ASK_LEFT "Left out"
switch ASK_RIGHT "Right out"
switch ON "On"
out PUMP 2.1
out CLAMP 2.2
out LEFT 2.3
out RIGHT 2.4
PUMP = ON
CLAMP = ON
LEFT = TIGHT & ASK_LEFT & !LEFT_OUT
RIGHT = TIGHT & ASK_RIGHT & !RIGHT_OUT & (LEFT_OUT | !ASK_LEFT)
wire H.CLAMP.TIGHT PLC.TIGHT
wire H.LEFT.END PLC.LEFT_OUT
wire H.RIGHT.END PLC.RIGHT_OUT
wire PLC.PUMP H.PUMP
wire PLC.CLAMP H.V1.A
wire PLC.LEFT H.V2.A
wire PLC.RIGHT H.V3.A

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One after the other**
  `PLC.ON=1 PLC.ASK_LEFT=1 PLC.ASK_RIGHT=1 wait=1 H.LEFT.MM?>50 H.RIGHT.MM?<5 wait=8 H.LEFT.END?1 H.RIGHT.END?1`
- **Without an order the light one goes first**
  `H.PUMP=1 PLC.ON=1 PLC.ASK_RIGHT=1 wait=5 H.RIGHT.END?1 H.LEFT.MM?<5`
- **The clamp first**
  `PLC.ON=1 PLC.ASK_LEFT=1 H.LEFT.MM?<1`
- **The clamp stays tight**
  `PLC.ON=1 PLC.ASK_LEFT=1 PLC.ASK_RIGHT=1 wait=2 H.CLAMP.TIGHT?1 wait=2 H.CLAMP.TIGHT?1 wait=3 H.CLAMP.TIGHT?1`
- **No litre is given twice**
  `PLC.ON=1 PLC.ASK_LEFT=1 PLC.ASK_RIGHT=1 wait=6 H.BALANCE?<0.01`

[All plans](README.md)
