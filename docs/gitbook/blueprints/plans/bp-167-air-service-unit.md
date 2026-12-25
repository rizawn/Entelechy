# BP-167 Air service unit

Whatever the tank does, behind it there is always the same pressure.

| | |
|---|---|
| Identifier | `BP-167` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air service unit](../../items/power/air_service_unit.md), [Air tank](../../items/power/air_tank.md), [Pressure transmitter](../../items/power/pressure_transmitter.md) |

## What it is good for

- In front of every machine that lives on air
- A gripper that shall not crush

## Limits

It can only take pressure away. When the tank falls below its setting, or more is drawn than it lets through, the pressure behind it falls too.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Behind it, bar | 5 | 1 to 7 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 9 bar 2.2 kW
vessel T P 50 l
reducer R P Q 5 bar
line USE Q AIR 100 l/min
line BIG Q AIR 1500 l/min

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Steady while the tank rises**
  `A.USE=0 A.BIG=0 A.C=1 A.T.BAR=7.5 wait=2 A.Q?5~0.3 wait=30 A.Q?5~0.3 A.P?>7.5`
- **Steady while somebody draws**
  `A.USE=0 A.BIG=0 A.C=1 A.T.BAR=8 wait=2 A.USE=1 A.USE.OPEN=300 wait=5 A.Q?5~0.4`
- **Too much is drawn**
  `A.USE=0 A.BIG=0 A.C=1 A.T.BAR=8 wait=2 A.BIG=1 wait=5 A.Q?<5`
- **It cannot make pressure**
  `A.USE=0 A.BIG=0 A.C=0 wait=2 A.Q?<0.1`

[All plans](README.md)
