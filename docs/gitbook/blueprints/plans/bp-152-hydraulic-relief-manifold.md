# BP-152 Hydraulic relief manifold

Holds the pressure of a line below what the weakest part can bear, and shows what that costs.

| | |
|---|---|
| Identifier | `BP-152` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Relief manifold](../../items/power/relief_manifold.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Pressure transmitter](../../items/power/pressure_transmitter.md) |

## What it is good for

- Beside every pump
- Before a part for lower pressure

## Limits

It opens at its setting and is wide open a tenth above it. What goes over it is lost: litres times bar are watts, and the oil gets warm. It needs its line back to the tank; when that is shut nothing protects any more except the motor of the pump, which then stands.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Opens at, bar | 100 | 40 to 170 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 50
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P T 100 bar
line BACK T TANK 60 l/min
line LOAD P TANK 6 l/min

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Below its setting it is shut**
  `H.LOAD.OPEN=1000 H.RV.SET=195 H.PUMP=1 wait=2 H.RV.OPEN?0`
- **Above it, it opens**
  `H.LOAD=0 H.PUMP=1 wait=2 H.RV.OPEN?1 H.RV.LPM?>18 H.P?>100 H.P?<112`
- **What is let go becomes heat**
  `H.LOAD=0 H.PUMP=1 wait=60 H.TEMP?>21 H.KJ_OUT?0 H.KJ_HEAT?>50`
- **The way back is shut**
  `H.LOAD=0 H.BACK=0 H.PUMP=1 wait=3 H.P?>195 H.P?<201 H.PUMP.STUCK?1`

[All plans](README.md)
