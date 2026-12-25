# BP-166 Compressed air storage

How long a tank feeds a machine, and what is left when the compressor stands.

| | |
|---|---|
| Identifier | `BP-166` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air tank](../../items/power/air_tank.md), [Air compressor](../../items/power/air_compressor.md), [Pressure transmitter](../../items/power/pressure_transmitter.md) |

## What it is good for

- Choosing the size of a tank

## Limits

A tank gives only what lies above the pressure the machine needs: from 7 down to 5 bar two litres of open air for every litre of tank. It cannot be filled above what the compressor reaches.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Tank, litres | 100 | 50 to 500 |
| Use, litres a minute | 120 | 20 to 400 |
| Needs, bar | 4 | 2 to 6 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 8 bar 2.2 kW
vessel T P 100 l
reducer R P Q 4 bar
line USE Q AIR 120 l/min
gauge G Q

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It fills**
  `A.USE=0 A.C=1 wait=210 A.P?>7 A.P?<8.1`
- **And feeds alone for a while**
  `A.USE=0 A.C=1 wait=210 A.C=0 A.USE=1 wait=13 A.Q?>3 A.P?<7.5`
- **It is not endless**
  `A.USE=0 A.C=1 wait=210 A.C=0 A.USE=1 wait=470 A.P?<4`
- **Nothing is lost**
  `A.USE=0 A.C=1 wait=60 A.BALANCE?<0.5`

[All plans](README.md)
