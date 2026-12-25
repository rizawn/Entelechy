# BP-122 Power on a screen

Volts and amperes of generation and load become watts, a sum of energy and a line over the last minutes.

| | |
|---|---|
| Identifier | `BP-122` |
| Kind | Networks and control rooms: Program of a controller |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Fieldbus node](../../items/electronics/bus_node.md), [Current sensor](../../items/electronics/current_sensor.md), [Voltage sensor](../../items/electronics/voltage_sensor.md) |

## What it is good for

- Generators and the main line of a works

## Limits

The sensors tell shares of their range: set RANGE_V and RANGE_A to it. What was not measured is not added up; GAPS counts those seconds.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Volts at full reading | 500 | 10 to 5000 |
| Amperes at full reading | 50 | 1 to 500 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node GEN 2
node LOAD 3
num MADE_W
num USED_W
num LEFT_W
keep num WATT_S
keep num WH
keep num GAPS
list PAST 60
bit GOOD
GOOD = valid(GEN) & valid(LOAD) & GEN.OK1 & GEN.OK2 & LOAD.OK1
MADE_W = GEN.N_IN1 * 500 / 1000 * GEN.N_IN2 * 50 / 1000 if GOOD
USED_W = GEN.N_IN1 * 500 / 1000 * LOAD.N_IN1 * 50 / 1000 if GOOD
LEFT_W = MADE_W - USED_W
WATT_S = WATT_S + USED_W if GOOD & rise(SECOND)
WH = WH + WATT_S / 3600 if WATT_S >= 3600
WATT_S = WATT_S mod 3600 if WATT_S >= 3600
GAPS = GAPS + 1 if !GOOD & rise(SECOND)
PAST shift USED_W if rise(SECOND) & GOOD
page "Power"
show MADE_W "Generated" in "W"
show USED_W "Used" in "W"
show WH "Used in all" in "Wh"
show GAPS "Seconds without a reading"
trend MADE_W, USED_W "Generation and load"
plot PAST "Load, the last minute"
OVER on 5s if GOOD & LEFT_W < 0 - MADE_W / 10
alarm TOO_MUCH if OVER "More is used than generated"
alarm BLIND if !GOOD "A meter does not answer"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Watts**
  `GEN.OK1=1 GEN.OK2=1 LOAD.OK1=1 GEN.N_IN1=500 GEN.N_IN2=400 LOAD.N_IN1=200 MADE_W?>0 BLIND?0 TOO_MUCH?0`
- **By the numbers**
  `GEN.OK1=1 GEN.OK2=1 LOAD.OK1=1 GEN.N_IN1=460 GEN.N_IN2=400 LOAD.N_IN1=200 USED_W?2300 MADE_W?4600 wait=10 WH?>5 WH?<8`
- **Blind is not zero**
  `GEN.OK1=1 GEN.OK2=1 LOAD.OK1=1 GEN.N_IN1=460 LOAD.N_IN1=200 wait=2 LOAD=~ LOAD.N_IN1=0 wait=5 USED_W?>0 BLIND?1 GAPS?>3`
- **Too much**
  `GEN.OK1=1 GEN.OK2=1 LOAD.OK1=1 GEN.N_IN1=460 GEN.N_IN2=200 LOAD.N_IN1=400 wait=6 TOO_MUCH?1`

[All plans](README.md)
