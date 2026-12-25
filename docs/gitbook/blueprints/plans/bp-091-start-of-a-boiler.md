# BP-091 Start of a boiler

Water, then fire, then pressure, then steam to the works, each only when the last is there.

| | |
|---|---|
| Identifier | `BP-091` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Industrial boiler](../../items/thermal/industrial_boiler.md), [Level sensor](../../items/electronics/level_sensor.md), [Pressure sensor](../../items/electronics/pressure_sensor.md), [Magnetic steam valve](../../items/electrical/steam_solenoid_valve.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Starting a power house from cold

## Limits

FUEL holds the arm that brings fuel, FEED the feed pump, STEAM the main valve. Water too low at any time stops the fuel at once. Safety valve and float of the boiler do their work without it.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Water before the fire, percent | 60 | 30 to 90 |
| Pressure before the works, percent | 70 | 20 to 85 |
| Longest for one step, seconds | 300 | 30 to 900 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in LEVEL 1.1 analog
in PRESSURE 1.2 analog
in START 2.1
in STOP 2.2
out FEED 3.1
out FUEL 3.2
out STEAM 3.3
out ON_LINE 3.4
bit SAFE
SAFE = valid(LEVEL) & valid(PRESSURE) & LEVEL > 25% & PRESSURE < 95%
sequence UP if rise(START) stop if STOP | !valid(LEVEL) reset if ACK
step WATER then FIRE when LEVEL >= 60% fail after 300s
step FIRE then OPEN when PRESSURE >= 70% fail after 300s
step OPEN do ON_LINE
FEED set if UP > 0 & LEVEL < 60%
FEED reset if UP == 0 | LEVEL > 68%
FUEL = (FIRE | OPEN) & SAFE & PRESSURE < 90%
STEAM = OPEN & PRESSURE > 35%
alarm FAILED if UP.fault "The start took too long"
alarm DRY if UP > 0 & LEVEL < 25% "Too little water"
show LEVEL "Water"
show PRESSURE "Pressure"
show UP "Step"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From cold**
  `LEVEL=15% PRESSURE=0% START^ UP?WATER FEED?1 FUEL?0 LEVEL=61% UP?FIRE FUEL?1 STEAM?0 PRESSURE=71% UP?OPEN STEAM?1 ON_LINE?1`
- **Too little water**
  `LEVEL=61% PRESSURE=71% START^ wait=0.5 UP?OPEN FUEL?1 LEVEL=20% FUEL?0 DRY?1 FEED?1`
- **Takes too long**
  `LEVEL=15% PRESSURE=0% START^ wait=301 FAILED?1 FUEL?0`
- **Stop, reading lost**
  `LEVEL=61% PRESSURE=50% START^ wait=0.3 FUEL?1 STOP=1 FUEL?0 STOP=0 START^ wait=0.3 FUEL?1 LEVEL=~ FUEL?0 UP?rest`

[All plans](README.md)
