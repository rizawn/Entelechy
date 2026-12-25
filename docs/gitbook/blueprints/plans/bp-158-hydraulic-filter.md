# BP-158 Hydraulic filter

Two gauges tell when a filter is full, before the oil goes past it.

| | |
|---|---|
| Identifier | `BP-158` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Oil filter](../../items/power/oil_filter.md), [Pressure transmitter](../../items/power/pressure_transmitter.md), [Filter element](../../items/materials/filter_element.md) |

## What it is good for

- The way back to the tank

## Limits

It takes in about twenty thousand litres before it is full. Above five bar it lets the oil past, dirty as it is: better a dirty pump than a burst hose. Only the pressure before and behind it tells; nobody looks inside.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Warns at a loss of, bar | 2 | 2 to 4 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 50
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
gauge BEFORE P
filter F P Q 40 l/min
gauge BEHIND Q
line USE Q TANK 20 l/min
unit PLC plc
in BEFORE 1.1 analog
in BEHIND 1.2 analog
num LOSS
LOSS = (BEFORE - BEHIND) / 4
FULL on 5s if LOSS >= 2
alarm SERVICE if FULL "The filter is full"
show LOSS "Loss in bar"
wire H.BEFORE PLC.BEFORE
wire H.BEHIND PLC.BEHIND

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **New**
  `H.PUMP=1 wait=8 H.F.DROP?<2 PLC.SERVICE?0 H.F.LPM?>15`
- **Full**
  `H.F.DIRT=1000 H.PUMP=1 wait=10 H.F.DROP?>2 PLC.SERVICE?1`
- **It fills by itself**
  `H.PUMP=1 wait=60 H.F.DIRT?>0`
- **Past it, not through it**
  `H.F.DIRT=1000 H.PUMP=1 wait=5 H.F.DROP?<8 H.USE.LPM?>15`

[All plans](README.md)
