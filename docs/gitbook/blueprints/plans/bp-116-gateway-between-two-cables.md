# BP-116 Gateway between two cables

Stands between two cables and carries over what is on its list, changed into what the other side expects.

| | |
|---|---|
| Identifier | `BP-116` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Network port](../../items/electronics/plc_port.md), [Data cable](../../items/electronics/data_cable.md) |

## What it is good for

- Two halls that should not fill each other's cable
- An old line and a new one

## Limits

Only what is named goes over. A number outside its range is not sent on; FRESH tells the other side that it hears old news.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Least that can be true | 1 | 1 to 100 |
| Most that can be true | 900 | 600 to 1000 |

## The plan

With its usual settings:

```
unit GATE plc 1
node NEAR 2
node FAR 3
num VALUE
bit SOUND
SOUND = valid(NEAR) & NEAR.N_TEMP >= 1 & NEAR.N_TEMP <= 900
VALUE = NEAR.N_TEMP * 2 + 100 if SOUND
FAR.N_DEGREES = VALUE
FAR.FRESH = SOUND
lamp SOUND "Carries over"
alarm NONSENSE if valid(NEAR) & !SOUND "What comes in cannot be true"
unit NEAR plc 2
set N_TEMP 0..1000 = 100 "As this side counts"
bit X
X = N_TEMP > 0
unit FAR plc 3
num N_DEGREES
bit FRESH
bit X
X = FRESH

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Over and changed**
  `wait=3 FAR.N_DEGREES?300 FAR.FRESH?1 NEAR.N_TEMP=250 wait=3 FAR.N_DEGREES?600`
- **Nonsense stays outside**
  `wait=3 NEAR.N_TEMP=0 wait=3 FAR.N_DEGREES?300 FAR.FRESH?0 GATE.NONSENSE?1`
- **One side is dead**
  `wait=3 NEAR.net=0 wait=5 FAR.FRESH?0 FAR.N_DEGREES?300 GATE.NONSENSE?0`

[All plans](README.md)
