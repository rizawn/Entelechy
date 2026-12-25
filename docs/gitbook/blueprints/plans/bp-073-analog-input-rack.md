# BP-073 Analog input rack

Four readings, smoothed, each with a sign whether it can be trusted.

| | |
|---|---|
| Identifier | `BP-073` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Analog input module](../../items/electronics/plc_analog_in.md), [Level sensor](../../items/electronics/level_sensor.md), [Pressure sensor](../../items/electronics/pressure_sensor.md), [Operator screen](../../items/electronics/hmi_panel.md) |

## What it is good for

- Tank, pressure, heat and current on one panel

## Limits

1 to 9 V are 0 to 100%. Below half a volt the wire is cut: the reading is not used and VALID goes low. Smoothing makes it slower: a jump is there to nine tenths after two and a half times the setting.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Smoothing, tenths of a second | 4 | 1 to 20 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in RAW0 1.1 analog
in RAW1 1.2 analog
in RAW2 1.3 analog
in RAW3 1.4 analog
num V0
num V1
num V2
num V3
num SUM0
num SUM1
num SUM2
num SUM3
out VALID 2.1
SUM0 = SUM0 + RAW0 - SUM0 / 4 if valid(RAW0)
SUM1 = SUM1 + RAW1 - SUM1 / 4 if valid(RAW1)
SUM2 = SUM2 + RAW2 - SUM2 / 4 if valid(RAW2)
SUM3 = SUM3 + RAW3 - SUM3 / 4 if valid(RAW3)
V0 = SUM0 / 4
V1 = SUM1 / 4
V2 = SUM2 / 4
V3 = SUM3 / 4
VALID = valid(RAW0) & valid(RAW1) & valid(RAW2) & valid(RAW3)
show V0 "Channel 1"
show V1 "Channel 2"
show V2 "Channel 3"
show V3 "Channel 4"
alarm CUT if !VALID "A reading is missing"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Follows**
  `RAW0=50% RAW1=0% RAW2=100% RAW3=25% wait=4 V0?50% V1?0% V2?100% V3?25% VALID?1`
- **Keeps the last when a wire is cut**
  `RAW0=50% wait=4 V0?50% RAW0=~ wait=2 V0?50% VALID?0 CUT?1 RAW0=60% wait=4 V0?60% VALID?1`

[All plans](README.md)
