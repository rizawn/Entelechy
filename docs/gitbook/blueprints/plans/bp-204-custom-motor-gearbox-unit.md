# BP-204 Custom motor-gearbox unit

A motor, a ratio and a shaft: what it turns and what it bears.

| | |
|---|---|
| Identifier | `BP-204` |
| Kind | Machines of your own: Machine of one's own |
| Required research | Stage 62, Machines of your own |
| Works with | [Machine assembly bench](../../items/manufacturing/machine_bench.md), [Machine stand](../../items/power/machine_stand.md), [Motor of a machine](../../items/materials/drive_kit.md), [Precision gear](../../items/materials/precision_gear.md) |

## What it is good for

- Anything that wants to turn slowly and strongly

## Limits

A ratio of ten gives ten times the torque at a tenth of the speed, less what the gears lose. Asked for more than two and a half times its torque it stands, gets hot and switches itself off.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Motor, kW | 2 | 1 to 11 |
| Ratio, 1 to | 10 | 1 to 60 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit D drive
motor M 2 kW 1450 rpm
gearbox 1:10 94 %
shaft
wire STAND.IN1 D.M
wire STAND.IN2 D.M.REV
wire D.RUNS STAND.OUT1
wire D.TRIP STAND.OUT2

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Its speed is that of the motor by the ratio**
  `STAND.IN1=1 wait=3 D.RPM?145~9 STAND.OUT1?1`
- **Under its load a little slower**
  `D.LOAD=120 STAND.IN1=1 wait=5 D.RPM?<145 D.RPM?>119 D.TRIP?0`
- **What goes in is work or heat**
  `D.LOAD=100 STAND.IN1=1 wait=20 D.KJ_OUT?>20 D.KJ_HEAT?>1`
- **Backwards**
  `STAND.IN2=1 STAND.IN1=1 wait=3 D.RPM?<0`
- **Far too much: it stands and saves itself**
  `D.LOAD=1200 STAND.IN1=1 wait=3 D.RPM?0 wait=60 STAND.OUT2?1`
- **No current**
  `STAND.IN1=1 wait=3 STAND.power=0 wait=5 D.RPM?0`

[All plans](README.md)
