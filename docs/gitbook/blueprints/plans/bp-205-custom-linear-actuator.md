# BP-205 Custom linear actuator

Goes out and back by a screw, stops at both ends and stays where it is without current.

| | |
|---|---|
| Identifier | `BP-205` |
| Kind | Machines of your own: Machine of one's own |
| Required research | Stage 62, Machines of your own |
| Works with | [Machine assembly bench](../../items/manufacturing/machine_bench.md), [Machine stand](../../items/power/machine_stand.md), [Motor of a machine](../../items/materials/drive_kit.md), [Ball screw](../../items/materials/ball_screw.md), [Linear rail](../../items/materials/linear_rail.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- A gate
- A stop on a belt

## Limits

Force and speed share the power of the motor through the pitch. The controller switches the motor off at its end; if it did not, the nut would stand against it until the motor saves itself.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pitch, mm | 5 | 1 to 20 |
| Way, mm | 400 | 50 to 1500 |
| Load, N | 500 | 0 to 5000 |

Too much for this motor: a finer pitch.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit D drive
motor M 0.75 kW 1450 rpm
gearbox 1:3 95 %
screw 5 mm 400 mm
unit C plc
in GO_OUT 1.1
in HOME 1.2
in AT_END 1.3
in TRIP 1.4
out MOTOR 2.1
out BACK 2.2
out OUT_THERE 2.3
MOTOR = ((GO_OUT & !AT_END) | (!GO_OUT & !HOME)) & !TRIP
BACK = !GO_OUT
OUT_THERE = AT_END
wire STAND.IN1 C.GO_OUT
wire D.HOME C.HOME
wire D.END C.AT_END
wire D.TRIP C.TRIP
wire C.MOTOR D.M
wire C.BACK D.M.REV
wire C.OUT_THERE STAND.OUT1
wire C.TRIP STAND.OUT2

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Out, and it stops there**
  `D.LOAD=500 STAND.IN1=1 wait=68 D.END?1 STAND.OUT1?1 D.MMS?0~0.5 D.TRIP?0`
- **Back again**
  `STAND.IN1=1 wait=68 STAND.IN1=0 wait=68 D.HOME?1 D.MMS?0~0.5`
- **It stays without current**
  `STAND.IN1=1 wait=1 STAND.power=0 wait=1 D.MMS?0 D.MM?>1 STAND.power=1 wait=68 D.END?1`
- **Too heavy: it does not go**
  `D.LOAD=400000 STAND.IN1=1 wait=3 D.MM?<1 wait=60 D.TRIP?1 STAND.OUT2?1`

[All plans](README.md)
