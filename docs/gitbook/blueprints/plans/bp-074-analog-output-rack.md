# BP-074 Analog output rack

Two set points that move no faster than a machine can follow.

| | |
|---|---|
| Identifier | `BP-074` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Analog output module](../../items/electronics/plc_analog_out.md), [Motor drive](../../items/electronics/motor_drive.md), [Governor drive](../../items/electronics/governor_drive.md) |

## What it is good for

- A motor drive that starts softly
- The speed of a turbine

## Limits

Channel 1 gives 0 to 10 V for a motor drive, channel 2 gives 1 to 9 V for a governor drive. Without ENABLE both go to nothing at once.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Change in a tenth of a second, thousandths | 20 | 2 to 200 |
| Never more than, percent | 100 | 10 to 100 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in ENABLE 1.1
out DRIVE 2.1 analog
out SPEED 2.2 signal
set WANT_A 0..1000 = 500 "Drive"
set WANT_B 0..1000 = 500 "Governor"
num A
num B
A = min(A + 20 * SCAN, min(WANT_A, 100%))
A = max(A - 2 * 20 * SCAN, WANT_A) if A > WANT_A
B = min(B + 20 * SCAN, min(WANT_B, 100%))
B = max(B - 2 * 20 * SCAN, WANT_B) if B > WANT_B
A = 0 if !ENABLE
B = 0 if !ENABLE
DRIVE = A
SPEED = B
show A "Drive gets"
show B "Governor gets"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Goes there and stays**
  `ENABLE=1 WANT_A=400 wait=4 DRIVE?400 WANT_A=100 wait=4 DRIVE?100`
- **Not more than it may**
  `ENABLE=1 WANT_A=1000 WANT_B=1000 wait=7 DRIVE?100% SPEED?100%`
- **Off at once**
  `ENABLE=1 wait=3 DRIVE?>10 ENABLE=0 DRIVE?0 SPEED?0`

[All plans](README.md)
