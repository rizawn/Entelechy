# BP-092 Two cooling pumps in turn

Both pumps get old at the same pace, and when one fails the other takes over.

| | |
|---|---|
| Identifier | `BP-092` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Temperature sensor](../../items/electronics/temperature_sensor.md), [Electric pump](../../items/electrical/electric_pump.md), [Flow sensor](../../items/electronics/flow_sensor.md), [Memory module](../../items/materials/plc_memory.md) |

## What it is good for

- Condenser of a turbine
- Cooling of crystal growers

## Limits

The pumps change after the time set and when one of them brings no water for five seconds. When neither does, FAILED: the machine that is cooled has to be stopped.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Cools above, percent | 50 | 10 to 90 |
| Until below, percent | 40 | 5 to 85 |
| Change after, minutes | 60 | 1 to 600 |

Off has to be below on.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in HEAT 1.1 analog
in FLOW 1.2 analog
out PUMP1 2.1
out PUMP2 2.2
out FAILED 2.3
keep num TENTHS
keep bit SECOND_ONE
bit COOL
bit CHANGE
bit BAD1
bit BAD2
COOL set if HEAT > 50% | !valid(HEAT)
COOL reset if valid(HEAT) & HEAT < 40%
TENTHS = TENTHS + SCAN if COOL
NO_FLOW on 5s if COOL & FLOW < 5% & !CHANGE
BAD1 set if NO_FLOW & !SECOND_ONE
BAD2 set if NO_FLOW & SECOND_ONE
BAD1 reset if ACK
BAD2 reset if ACK
CHANGE = TENTHS >= 36000 | NO_FLOW
TENTHS = 0 if CHANGE
SECOND_ONE = !SECOND_ONE & (CHANGE | BAD1) | SECOND_ONE & !CHANGE & !BAD2 | BAD1 & !BAD2
PUMP1 = COOL & !SECOND_ONE & !BAD1
PUMP2 = COOL & SECOND_ONE & !BAD2
FAILED = BAD1 & BAD2
alarm P1 if BAD1 "Pump 1 brings no water"
alarm P2 if BAD2 "Pump 2 brings no water"
show HEAT "Heat"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Cools**
  `FLOW=50% HEAT=51% PUMP1?1 PUMP2?0 HEAT=39% PUMP1?0`
- **Pump 1 fails**
  `FLOW=0% HEAT=51% PUMP1?1 wait=5.5 FLOW=50% wait=0.3 PUMP1?0 PUMP2?1 P1?1 FAILED?0`
- **Both fail**
  `FLOW=0% HEAT=51% wait=12 FAILED?1 PUMP1?0 PUMP2?0`
- **Reading lost: cools**
  `FLOW=50% HEAT=0% PUMP1?0 HEAT=~ PUMP1?1`

[All plans](README.md)
