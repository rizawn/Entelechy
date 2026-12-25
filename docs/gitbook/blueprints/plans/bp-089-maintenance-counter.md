# BP-089 Maintenance counter

Counts strokes and hours of a machine and says when it is due for a look.

| | |
|---|---|
| Identifier | `BP-089` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Memory module](../../items/materials/plc_memory.md), [Machine interface](../../items/electronics/machine_interface.md), [Operator screen](../../items/electronics/hmi_panel.md) |

## What it is good for

- Presses, crushers, lathes

## Limits

Counts pulses of DONE and the time RUN is high. Keeps both without current if a memory module is there. DONE_KEY sets it back and counts how often that was done.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Due after strokes | 500 | 10 to 9999 |
| Due after minutes | 60 | 1 to 600 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in RUN 1.1
in STROKE 1.2
out DUE 2.1
key DONE_KEY "Looked after"
keep num STROKES
keep num TENTHS
keep num TIMES
num MINUTES
STROKES = STROKES + 1 if rise(STROKE)
TENTHS = TENTHS + SCAN if RUN
TIMES = TIMES + 1 if rise(DONE_KEY)
STROKES = 0 if DONE_KEY
TENTHS = 0 if DONE_KEY
MINUTES = TENTHS / 600
DUE = STROKES >= 500 | MINUTES >= 60
show STROKES "Strokes"
show MINUTES "Minutes"
show TIMES "Looked after"
lamp DUE "Due"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **By strokes**
  `STROKE^499 DUE?0 STROKE^ DUE?1 DONE_KEY^ DUE?0 STROKES?0 TIMES?1`
- **Keeps over a power cut**
  `STROKE^7 off=2 STROKES?7`

[All plans](README.md)
