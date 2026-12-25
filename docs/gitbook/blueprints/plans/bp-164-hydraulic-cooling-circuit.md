# BP-164 Hydraulic cooling circuit

Cools the oil only when it is hot, and stops the pump before the oil gets too thin.

| | |
|---|---|
| Identifier | `BP-164` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Oil cooler](../../items/power/oil_cooler.md), [Temperature sensor](../../items/electronics/temperature_sensor.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- A unit that works all day

## Limits

The cooler takes away in proportion to how hot the oil is, and only out of oil that flows through it. When it does not get cooler the pump stops at the upper limit and stays off until it is cool again.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Cools above, degrees | 45 | 30 to 60 |
| Stops at, degrees | 68 | 50 to 80 |

It has to cool well before it stops.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 40
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P T 160 bar
cooler K T TANK 40 l/min 8 kW
unit PLC plc
in OIL 1.1 analog
switch ON "On"
out PUMP 2.1
out FAN 2.2
bit HOT
FAN set if OIL > 45
FAN reset if OIL < 41
HOT set if OIL > 68 | !valid(OIL)
HOT reset if OIL < 45 & ACK
PUMP = ON & !HOT
show OIL "Oil, degrees"
alarm TOO_HOT if HOT "The oil is too hot: the pump stands"
wire H.TEMP PLC.OIL
wire PLC.PUMP H.PUMP
wire PLC.FAN H.K.WATER

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Cold oil is not cooled**
  `ON=1 wait=5 FAN?0 PUMP?1`
- **It keeps it below the limit**
  `H.TEMP=43 ON=1 wait=400 H.TEMP?>39 H.TEMP?<68 PUMP?1`
- **The cooler is broken**
  `H.TEMP=67 ON=1 H.K.WATER=0 PLC.FAN?1 H.TEMP=69 wait=1 PUMP?0 TOO_HOT?1`
- **The oil only goes round**
  `ON=1 wait=60 H.BALANCE?<0.01`

[All plans](README.md)
