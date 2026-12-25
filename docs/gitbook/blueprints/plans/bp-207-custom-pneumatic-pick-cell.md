# BP-207 Custom pneumatic pick cell

Its own compressor, an arm that slides and jaws that close: takes things over, one by one.

| | |
|---|---|
| Identifier | `BP-207` |
| Kind | Machines of your own: Machine of one's own |
| Required research | Stage 62, Machines of your own |
| Works with | [Machine assembly bench](../../items/manufacturing/machine_bench.md), [Machine stand](../../items/power/machine_stand.md), [Air compressor](../../items/power/air_compressor.md), [Air jaws](../../items/materials/air_jaws.md), [Air cylinder](../../items/materials/air_cylinder.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Between two belts that do not meet

## Limits

It waits until there is enough air to hold on to a piece. Without air the jaws open; what they held lies on the floor.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Way, mm | 600 | 200 to 1200 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor COMP AIR P 250 l/min 8 bar 2.2 kW
vessel T P 20 l
gauge G P
valve ARM_V P AIR A B spring
valve3 JAW_V P AIR G
cylinder ARM A B 32 12 600 mm
jaws HAND G ARM IN OUT 4 bar
unit C plc
in GO 1.1
in HOME 1.2
in THERE 1.3
in HELD 1.4
in BAR 3.1 analog
out COMP 2.1
out CARRY 2.2
out GRIP 2.3
bit ENOUGH
ENOUGH set if BAR > 60%
ENOUGH reset if BAR < 45%
COMP set if BAR < 65%
COMP reset if BAR > 75%
REST off 1s if THERE
GRIP set if GO & HOME & ENOUGH & !REST
GRIP reset if THERE
CARRY = HELD & (GRIP | !HOME)
wire STAND.IN1 C.GO
wire A.ARM.HOME C.HOME
wire A.ARM.END C.THERE
wire A.HAND.HELD C.HELD
wire A.G C.BAR
wire C.COMP A.COMP
wire C.CARRY A.ARM_V.A
wire C.GRIP A.JAW_V.A
wire C.CARRY STAND.OUT1
wire C.ENOUGH STAND.OUT2

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It takes three over**
  `IN=copper_plate*3 A.T.BAR=7 STAND.IN1=1 wait=60 OUT?copper_plate*3 IN?0 A.FELL?0`
- **From an empty tank it fills first**
  `IN=copper_plate STAND.IN1=1 wait=5 OUT?0 STAND.OUT2?0 wait=80 OUT?1`
- **Nothing there: it waits**
  `A.T.BAR=7 STAND.IN1=1 wait=10 A.ARM.HOME?1 OUT?0`
- **The current goes on the way: the jaws open**
  `IN=copper_plate A.T.BAR=7 STAND.IN1=1 wait=0.4 A.HAND.HELD?1 STAND.power=0 wait=5 A.HAND.HELD?0 OUT?0`

[All plans](README.md)
