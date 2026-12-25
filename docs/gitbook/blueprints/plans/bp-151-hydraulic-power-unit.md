# BP-151 Hydraulic power unit

A pump, a tank and the valve that protects them: where every hydraulic circuit begins.

| | |
|---|---|
| Identifier | `BP-151` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Hydraulic unit](../../items/power/hydraulic_unit.md), [Relief manifold](../../items/power/relief_manifold.md), [Hydraulic hose](../../items/materials/hydraulic_hose.md), [Hydraulic oil](../../items/materials/hydraulic_oil.md) |

## What it is good for

- Power for a press, a lift or a clamp

## Limits

The pump gives nearly the same flow whatever stands against it; the pressure is what the load makes of it. With nowhere to go the oil runs over the relief valve and all the power becomes heat. All oil comes back to the tank, and none is made.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Litres a minute | 20 | 5 to 40 |
| Relief, bar | 160 | 40 to 170 |
| Tank, litres | 60 | 30 to 200 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 60
pump PUMP TANK P 20 l/min 200 bar 8 kW
relief RV P TANK 160 bar
gauge G P
line OUT P TANK 20 l/min

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Nobody takes anything**
  `H.OUT=0 H.PUMP=1 wait=2 H.P?>159 H.P?<180 H.RV.OPEN?1 H.PUMP.KW?>5`
- **Somebody does**
  `H.PUMP=1 wait=2 H.P?<20 H.OUT.LPM?>16 H.RV.OPEN?0`
- **Stands**
  `H.OUT=0 H.PUMP=0 wait=2 H.P?<1 H.PUMP.KW?0`
- **No oil**
  `H.TANK=1 H.PUMP=1 wait=1 H.PUMP.DRY?1 H.P?<1`
- **Every litre is there**
  `H.PUMP=1 wait=10 H.BALANCE?<0.01 H.KJ_IN?>1`

[All plans](README.md)
