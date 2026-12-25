# BP-124 Steam on a screen

Fire, pressure and water of a boiler. What the works does not measure is not on the page, and what it measures is never guessed.

| | |
|---|---|
| Identifier | `BP-124` |
| Kind | Networks and control rooms: Program of a controller |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Fieldbus node](../../items/electronics/bus_node.md), [Temperature sensor](../../items/electronics/temperature_sensor.md), [Pressure sensor](../../items/electronics/pressure_sensor.md), [Level sensor](../../items/electronics/level_sensor.md) |

## What it is good for

- Boiler houses

## Limits

It shows and warns. The boiler has its own controller and its own valve for too much pressure; no key here can pass by them.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pressure that is too high | 900 | 500 to 980 |
| Water that is too low | 300 | 100 to 700 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node BOILER 2
num HEAT
num PRESSURE
num WATER
num MOST_SEEN
key FORGET "Begin the highest again"
bit GOOD
GOOD = valid(BOILER)
HEAT = BOILER.N_IN1 if GOOD & BOILER.OK1
PRESSURE = BOILER.N_IN2 if GOOD & BOILER.OK2
WATER = BOILER.N_IN3 if GOOD & BOILER.OK3
MOST_SEEN = max(MOST_SEEN, PRESSURE)
MOST_SEEN = PRESSURE if FORGET
page "Steam"
bar PRESSURE 0..1000 "Pressure"
bar WATER 0..1000 "Water"
show HEAT "Fire"
show MOST_SEEN "Highest pressure"
alarm HIGH if GOOD & BOILER.OK2 & PRESSURE > 900 "The pressure is too high"
alarm DRY if GOOD & BOILER.OK3 & WATER < 300 "The boiler needs water"
alarm NO_PRESSURE if GOOD & !BOILER.OK2 "The pressure is not measured"
alarm NO_WATER if GOOD & !BOILER.OK3 "The water is not measured"
alarm BLIND if !GOOD "The boiler house does not answer"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **In order**
  `BOILER.OK1=1 BOILER.OK2=1 BOILER.OK3=1 BOILER.N_IN1=600 BOILER.N_IN2=450 BOILER.N_IN3=800 PRESSURE?450 HIGH?0 DRY?0 NO_WATER?0`
- **Too high, and remembered**
  `BOILER.OK1=1 BOILER.OK2=1 BOILER.OK3=1 BOILER.N_IN3=800 BOILER.N_IN2=990 HIGH?1 BOILER.N_IN2=400 HIGH?0 MOST_SEEN?990 FORGET^ MOST_SEEN?400`
- **Not measured**
  `BOILER.OK1=1 BOILER.OK2=0 BOILER.OK3=1 BOILER.N_IN3=800 NO_PRESSURE?1 HIGH?0`
- **Dry**
  `BOILER.OK2=1 BOILER.OK3=1 BOILER.N_IN3=50 DRY?1 BOILER=~ DRY?0 BLIND?1`

[All plans](README.md)
