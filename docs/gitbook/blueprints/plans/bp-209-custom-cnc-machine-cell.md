# BP-209 Custom CNC machine cell

Spindle, axes, a clamp with its own oil and a controller: plates with holes, piece after piece, each one measured.

| | |
|---|---|
| Identifier | `BP-209` |
| Kind | Machines of your own: Machine of one's own |
| Required research | Stage 62, Machines of your own |
| Works with | [Machine assembly bench](../../items/manufacturing/machine_bench.md), [Machine stand](../../items/power/machine_stand.md), [CNC mill](../../items/manufacturing/cnc_mill.md), [Measuring station](../../items/power/measuring_station.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Hydraulic cylinder](../../items/materials/hydraulic_cylinder.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- A machine tool for one part

## Limits

It only does what is written in it: a cut that leaves the block, a hole deeper than the drill or a tool that is not there stop it before anything is spoiled. A part that is out of measure goes into the bin.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Width, mm | 100 | 60 to 200 |
| Height, mm | 80 | 60 to 200 |
| Thickness, mm | 10 | 5 to 30 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
block steel 104 84 12
make plate steel width=100 height=80 thickness=10 holes=4 hole=9 edge=15
from IN
to TRAY
tool 1 end_mill
tool 2 twist_drill
clamp
T1
face 2
outline 100 80 10
T2
hole 15 15 9 10
hole 85 15 9 10
hole 15 65 9 10
hole 85 65 9 10
release
unit G gauge
make plate steel width=100 height=80 thickness=10 holes=4 hole=9 edge=15
from TRAY
to OUT
bad BIN
check
unit H oil 50
pump PUMP TANK P 10 l/min 200 bar 4 kW
relief RV P TANK 100 bar
valve V P TANK A B spring
cylinder JAW A B 50 28 100 mm
wall JAW 60 mm
unit C plc
in GO 1.1
in READY 1.2
in ALARM 3.1 analog
out START 2.1
out PUMP 2.2
out FAULT 2.3
out MEASURE 2.4
PUMP = GO | !READY
START = GO & READY & !FAULT
FAULT = ALARM > 0 & ALARM != 1
MEASURE = GO
wire STAND.IN1 C.GO
wire STAND.IN2 M.RESET
wire M.READY C.READY
wire M.ALARM C.ALARM
wire C.START M.START
wire C.MEASURE G.START
wire C.PUMP H.PUMP
wire M.CLAMP H.V.A
wire H.JAW.TIGHT M.CLAMPED
wire M.RUN STAND.OUT1
wire C.FAULT STAND.OUT2

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A part out of a block**
  `IN=steel_stock*8 STAND.IN1=1 wait=600 OUT?>0 BIN?0 STAND.OUT2?0`
- **No material: no part, and no fault**
  `STAND.IN1=1 wait=10 OUT?0 STAND.OUT2?0`
- **The drill is missing: it refuses**
  `IN=steel_stock*40 M.T2=-1 STAND.IN1=1 wait=600 M.ALARM?3 STAND.OUT2?1 OUT?0`
- **Worn tools: the part is found out**
  `IN=steel_stock*8 M.T1=900 STAND.IN1=1 wait=600 OUT?0 BIN?>0`
- **No oil: no cut**
  `IN=steel_stock*40 H.TANK=0 STAND.IN1=1 wait=20 M.ALARM?2 STAND.OUT2?1 M.SPIN?0`

[All plans](README.md)
