# BP-165 Pneumatic compressor

Runs from low to high and then rests, instead of starting every few seconds.

| | |
|---|---|
| Identifier | `BP-165` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air compressor](../../items/power/air_compressor.md), [Air tank](../../items/power/air_tank.md), [Pressure transmitter](../../items/power/pressure_transmitter.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- The beginning of every air line

## Limits

The last bars cost the most: from 7 to 8 bar takes more work than from 0 to 1. Between switching on and off it needs a tank. When it runs too long without getting there, somebody uses more than it makes, or air is leaking.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Starts below, bar | 6 | 2 to 7 |
| Stops above, bar | 7 | 3 to 8 |
| Tank, litres | 100 | 20 to 500 |
| Longest run, seconds | 300 | 30 to 900 |

It has to start below where it stops.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 9 bar 2.2 kW
vessel TANK1 P 100 l
gauge G P
line USE P AIR 200 l/min
unit PLC plc
in BAR 1.1 analog
switch ON "On"
out RUN 2.1
RUN set if ON & BAR < 600 & valid(BAR)
RUN reset if !ON | BAR > 680 | !valid(BAR)
LONG on 300s if RUN
alarm TOO_LONG if LONG "It does not reach its pressure"
show BAR "Hundredths of a bar"
wire A.G PLC.BAR
wire PLC.RUN A.C

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It fills and rests**
  `A.USE=0 ON=1 wait=253 RUN?0 A.P?7~0.4 wait=30 RUN?0`
- **It starts again**
  `A.USE=0 ON=1 wait=253 A.USE=1 A.USE.OPEN=300 wait=70 A.P?>5`
- **More is used than it makes**
  `A.USE.OPEN=1000 ON=1 wait=305 TOO_LONG?1`
- **It costs what it gives**
  `A.USE=0 ON=1 wait=30 A.KJ_IN?>2 A.BALANCE?<0.5`

[All plans](README.md)
