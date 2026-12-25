# BP-123 Water on a screen

Level, flow and pump of a water works on one page, with the sentence that fits: the well is dry, the pump turns and nothing comes, all is well.

| | |
|---|---|
| Identifier | `BP-123` |
| Kind | Networks and control rooms: Program of a controller |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Fieldbus node](../../items/electronics/bus_node.md), [Level sensor](../../items/electronics/level_sensor.md), [Flow sensor](../../items/electronics/flow_sensor.md) |

## What it is good for

- Pump houses that nobody stands beside

## Limits

It only looks. The controller at the pump keeps the tank by itself, also when this one is off.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Level that is low | 250 | 50 to 650 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node WORKS 2
num LEVEL
num FLOW
num STATE
keep num LITRES
list PAST 60
bit GOOD
GOOD = valid(WORKS) & WORKS.OK1 & WORKS.OK2
LEVEL = WORKS.N_IN1 if GOOD
FLOW = WORKS.N_IN2 if GOOD
NOTHING on 5s if GOOD & WORKS.IN3 & FLOW < 50
LITRES = LITRES + FLOW / 100 if GOOD & rise(SECOND)
PAST shift LEVEL if rise(SECOND) & GOOD
STATE = 0
STATE = 1 if WORKS.IN3
STATE = 2 if NOTHING
STATE = 3 if NOTHING & WORKS.IN4
STATE = 9 if !GOOD
page "Water"
bar LEVEL 0..1000 "Tank"
show FLOW "Flow"
lamp WORKS.IN3 "Pump runs"
show STATE "0 rests, 1 pumps, 2 nothing comes, 3 the well is dry, 9 unknown"
plot PAST "Level, the last minute"
alarm DRY if STATE == 3 "The well is dry"
alarm NO_FLOW if STATE == 2 "The pump turns, but no water comes"
alarm LOW if GOOD & LEVEL < 250 "The tank is low"
alarm BLIND if !GOOD "The water works does not answer"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **All well**
  `WORKS.OK1=1 WORKS.OK2=1 WORKS.N_IN1=700 WORKS.N_IN2=400 WORKS.IN3=1 wait=6 STATE?1 LEVEL?700 LOW?0`
- **Nothing comes**
  `WORKS.OK1=1 WORKS.OK2=1 WORKS.N_IN1=700 WORKS.N_IN2=0 WORKS.IN3=1 wait=6 STATE?2 NO_FLOW?1 DRY?0 WORKS.IN4=1 STATE?3 DRY?1 NO_FLOW?0`
- **Unknown**
  `WORKS.OK1=1 WORKS.OK2=1 WORKS.N_IN1=700 wait=1 WORKS=~ STATE?9 LEVEL?700 LOW?0 BLIND?1`

[All plans](README.md)
