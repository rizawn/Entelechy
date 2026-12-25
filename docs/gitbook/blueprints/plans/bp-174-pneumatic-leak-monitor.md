# BP-174 Pneumatic leak monitor

Listens at night, when all machines stand, how much air still flows.

| | |
|---|---|
| Identifier | `BP-174` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Flow transmitter](../../items/power/flow_transmitter.md), [Pressure transmitter](../../items/power/pressure_transmitter.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Finding out why the compressor never rests

## Limits

It can only tell when nobody draws air on purpose: QUIET has to be high. It knows how much is lost, not where. Without a reading it says that instead of nothing.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Leaks at most, litres a minute | 20 | 5 to 50 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 7 bar 2.2 kW
vessel T P 100 l
meter M P Q 500 l/min
line USE Q AIR 300 l/min
leak HOLE Q 60 l/min
unit PLC plc
in FLOW 1.1 analog
in QUIET 1.2
num LITRES
LITRES = FLOW / 2
bit BAD
SURE on 10s if QUIET & valid(FLOW)
BAD set if SURE & LITRES > 20
BAD reset if SURE & LITRES <= 20
show LITRES "Litres a minute"
alarm LEAK if BAD "Air is lost while all stand"
alarm BLIND if !valid(FLOW) "The flow is not known"
wire A.M PLC.FLOW

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Tight**
  `A.USE=0 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?0 LITRES?0`
- **A hole**
  `A.USE=0 A.HOLE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?1`
- **Work is no leak**
  `A.USE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=0 wait=15 LEAK?0`
- **Mended**
  `A.USE=0 A.HOLE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?1 A.HOLE=0 wait=5 LEAK?0`
- **No reading**
  `PLC.FLOW=~ wait=1 BLIND?1`

[All plans](README.md)
