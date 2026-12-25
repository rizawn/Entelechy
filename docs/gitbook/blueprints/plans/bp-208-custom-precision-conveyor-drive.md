# BP-208 Custom precision conveyor drive

A belt that brings exactly as many things as were asked for, at the speed that was asked for.

| | |
|---|---|
| Identifier | `BP-208` |
| Kind | Machines of your own: Machine of one's own |
| Required research | Stage 62, Machines of your own |
| Works with | [Machine assembly bench](../../items/manufacturing/machine_bench.md), [Machine stand](../../items/power/machine_stand.md), [Motor of a machine](../../items/materials/drive_kit.md), [Conveyor](../../items/logistics/conveyor.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Before a machine that wants one at a time
- Counting

## Limits

It counts what leaves the belt. Things lie forty centimetres apart, so its speed says how many come in a minute; where the end is full the belt keeps them.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Things at a time | 5 | 1 to 20 |
| Ratio, 1 to | 15 | 5 to 60 |
| Speed, % | 100 | 30 to 100 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit D drive
motor M 0.75 kW 1450 rpm
gearbox 1:15 94 %
belt 100 mm 2 m IN OUT
unit C plc
in GO 1.1
in COUNT 5.1 count
out MOTOR 2.1
out READY 2.2
out SPEED 4.1 signal
num UNTIL
bit RUN
UNTIL = COUNT + 5 if rise(GO)
RUN set if rise(GO)
RUN reset if COUNT >= UNTIL
MOTOR = RUN
SPEED = 100%
READY = !RUN
wire STAND.IN1 C.GO
wire D.COUNT C.COUNT
wire C.MOTOR D.M
wire C.SPEED D.M.SPEED
wire C.READY STAND.OUT1

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **As many as were asked for**
  `IN=copper_plate*10 STAND.IN1=1 wait=47 STAND.IN1=0 OUT?5 STAND.OUT1?1 D.RUNS?0`
- **And again**
  `IN=copper_plate*10 STAND.IN1=1 wait=47 STAND.IN1=0 wait=1 STAND.IN1=1 wait=47 OUT?10`
- **Its speed is that of drum and ratio**
  `STAND.IN1=1 wait=3 D.RPM?96~8`
- **Nothing comes: it waits and does not count**
  `STAND.IN1=1 wait=20 OUT?0 STAND.OUT1?0`

[All plans](README.md)
