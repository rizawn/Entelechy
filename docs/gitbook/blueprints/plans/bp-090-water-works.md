# BP-090 Water works

A source, a tank, two pumps and a valve: always water, never a pump that runs dry.

| | |
|---|---|
| Identifier | `BP-090` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Level sensor](../../items/electronics/level_sensor.md), [Flow sensor](../../items/electronics/flow_sensor.md), [Position sensor](../../items/electronics/position_sensor.md), [Solenoid valve](../../items/electrical/solenoid_valve.md), [Electric pump](../../items/electrical/electric_pump.md) |

## What it is good for

- The water of a whole works

## Limits

The valve opens first and says so, then a pump runs. The second helps when the tank is very low. No flow for the time set while a pump runs: pumps off, alarm, a new try after a rest. Pumps hang on relay contacts.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Fill below, percent | 40 | 10 to 80 |
| Full at, percent | 85 | 20 to 95 |
| No water after, seconds | 6 | 2 to 60 |
| Rest, seconds | 30 | 5 to 600 |

Fill below has to be under full.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in SOURCE 1.1 analog
in TANK 1.2 analog
in FLOW 1.3 analog
in VALVE_OPEN 2.1
out VALVE 3.1
out PUMP1 3.2
out PUMP2 3.3
bit WANT
bit SAFE
num LAST_TANK
WANT set if valid(TANK) & TANK < 40%
WANT reset if TANK > 85% | !valid(TANK)
SAFE = valid(SOURCE) & SOURCE > 10% & !RESTING
VALVE = WANT & SAFE
PUMP1 = VALVE & VALVE_OPEN & !DRY
PUMP2 = PUMP1 & TANK < 20%
DRY on 6s if VALVE & VALVE_OPEN & (FLOW < 5% | !valid(FLOW))
RESTING off 30s if DRY
alarm NO_WATER if RESTING "A pump runs and no water comes"
alarm NO_READING if !valid(TANK) | !valid(SOURCE) "A level cannot be read"
show TANK "Tank"
show SOURCE "Source"
lamp PUMP1 "Pump 1"
lamp PUMP2 "Pump 2"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Fills**
  `SOURCE=80% FLOW=40% TANK=38% VALVE?1 PUMP1?0 VALVE_OPEN=1 PUMP1?1 PUMP2?0 TANK=84% PUMP1?1 TANK=86% PUMP1?0 VALVE?0`
- **Very low: two pumps**
  `SOURCE=80% FLOW=40% VALVE_OPEN=1 TANK=18% PUMP1?1 PUMP2?1`
- **No water comes**
  `SOURCE=80% FLOW=0% VALVE_OPEN=1 TANK=38% PUMP1?1 wait=7 PUMP1?0 NO_WATER?1 wait=30 FLOW=40% wait=2 PUMP1?1`
- **Source empty, sensor cut**
  `SOURCE=5% TANK=38% VALVE_OPEN=1 FLOW=40% PUMP1?0 SOURCE=80% PUMP1?1 TANK=~ PUMP1?0 NO_READING?1`

[All plans](README.md)
