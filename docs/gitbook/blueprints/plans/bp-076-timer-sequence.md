# BP-076 Timer sequence

Three stages, each for its time and only when the machine says it is ready.

| | |
|---|---|
| Identifier | `BP-076` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Input module](../../items/electronics/plc_inputs.md), [Output module](../../items/electronics/plc_outputs.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Fill, stir, empty
- Preheat, press, cool

## Limits

A stage ends when its time is up and READY of it is high. If READY does not come within the limit the sequence stops and says so. A power cut ends it.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Stage 1, seconds | 3 | 1 to 120 |
| Stage 2, seconds | 5 | 1 to 120 |
| Stage 3, seconds | 2 | 1 to 120 |
| Longest wait after that, seconds | 20 | 5 to 600 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in START 1.1
in HALT 1.2
in READY1 1.3
in READY2 1.4
in READY3 1.5
out OUT1 2.1
out OUT2 2.2
out OUT3 2.3
out DONE 2.4
sequence RUN if rise(START) stop if HALT reset if ACK
step ONE do OUT1 then TWO when READY1 & RUN.time >= 3s fail after 23s
step TWO do OUT2 then THREE when READY2 & RUN.time >= 5s fail after 25s
step THREE do OUT3 then OVER when READY3 & RUN.time >= 2s fail after 22s
step OVER do DONE then end when RUN.time >= 1s
alarm STUCK if RUN.fault "A stage did not become ready"
show RUN "Stage"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **In order**
  `READY1=1 READY2=1 READY3=1 START^ RUN?ONE OUT1?1 wait=3 wait=0.2 RUN?TWO OUT1?0 OUT2?1 wait=5 wait=0.2 RUN?THREE OUT3?1 wait=2 wait=0.3 DONE?1 wait=1.2 RUN?rest DONE?0`
- **Waits for the machine, then gives up**
  `READY1=0 START^ wait=22 RUN?ONE wait=2 RUN?rest STUCK?1 START^ RUN?rest ACK=1 ACK=0 START^ RUN?ONE`
- **Halt, power cut**
  `START^ RUN?ONE HALT=1 RUN?rest OUT1?0 HALT=0 START^ RUN?ONE off=1 RUN?rest`

[All plans](README.md)
