# BP-075 Start and stop station

Start, stop, and a look whether the machine really runs.

| | |
|---|---|
| Identifier | `BP-075` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Input module](../../items/electronics/plc_inputs.md), [Relay output module](../../items/electronics/plc_relays.md), [Speed sensor](../../items/electronics/speed_sensor.md), [Contactor](../../items/electrical/contactor.md) |

## What it is good for

- The ladder everybody begins with

## Limits

STOP is wired the other way round: it is high while all is well, so a cut wire stops. FEEDBACK has to come in the time set or the start is given up. Its own fuse and overload relay stay where they are.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Has to turn within, seconds | 3 | 1 to 30 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in START 1.1
in STOP_OK 1.2
in FEEDBACK 1.3
out RUN 2.1
bit FAILED
RUN = (START | RUN) & STOP_OK & !FAILED
LATE on 3s if RUN & !FEEDBACK
FAILED set if LATE
FAILED reset if ACK & !START
alarm NO_TURN if FAILED "It was told to run and does not"
lamp RUN "Runs"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Holds itself**
  `STOP_OK=1 START^ RUN?1 FEEDBACK=1 wait=4 RUN?1 STOP_OK=0 RUN?0 STOP_OK=1 RUN?0`
- **Both pressed: stop wins**
  `STOP_OK=0 START=1 RUN?0`
- **It does not turn**
  `STOP_OK=1 START^ RUN?1 wait=4 RUN?0 NO_TURN?1 START^ RUN?0 ACK=1 ACK=0 START^ RUN?1`
- **After a power cut**
  `STOP_OK=1 FEEDBACK=1 START^ RUN?1 off=1 RUN?0`

[All plans](README.md)
