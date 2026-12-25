# BP-093 Loads one after the other

After a power cut the machines come back one by one, and only as many as the current is enough for.

| | |
|---|---|
| Identifier | `BP-093` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Current sensor](../../items/electronics/current_sensor.md), [Voltage sensor](../../items/electronics/voltage_sensor.md), [Contactor](../../items/electrical/contactor.md), [Relay output module](../../items/electronics/plc_relays.md) |

## What it is good for

- A hall behind one generator

## Limits

Each load is let in when the voltage is good and the used share leaves room for it. The last one goes first when it gets too much. LOAD is a current sensor at the main line.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Next one below, percent | 70 | 20 to 90 |
| Too much above, percent | 90 | 30 to 99 |
| Between two, seconds | 4 | 3 to 60 |

The first limit has to be below the second.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in VOLTS 1.1 analog
in LOAD 1.2 analog
in WANT0 2.1
in WANT1 2.2
in WANT2 2.3
in WANT3 2.4
out LET0 3.1
out LET1 3.2
out LET2 3.3
out LET3 3.4
num ON
bit GOOD
num ASKED
GOOD = valid(VOLTS) & valid(LOAD) & VOLTS > 40%
CALM on 4s if GOOD & LOAD < 70% & !CALM
HEAVY on 1s if GOOD & LOAD > 90% & !HEAVY
ON = min(ON + 1, 4) if CALM
ON = max(ON - 1, 0) if HEAVY
ON = 0 if !GOOD
LET0 = GOOD & WANT0 & ON > 0
LET1 = GOOD & WANT1 & ON > 1
LET2 = GOOD & WANT2 & ON > 2
LET3 = GOOD & WANT3 & ON > 3
show LOAD "Load"
show ON "Released"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One by one**
  `VOLTS=80% LOAD=10% WANT0=1 WANT1=1 WANT2=1 WANT3=1 LET0?0 wait=5 LET0?1 LET1?0 wait=4 LET1?1 wait=9 LET3?1`
- **Too much**
  `VOLTS=80% LOAD=10% WANT0=1 WANT1=1 WANT2=1 WANT3=1 wait=19 LET3?1 LOAD=91% wait=1.5 LET3?0 LET2?1 LOAD=71% wait=8 LET3?0`
- **Current gone**
  `VOLTS=80% LOAD=10% WANT0=1 wait=5 LET0?1 VOLTS=0% LET0?0 VOLTS=80% LET0?0 wait=5 LET0?1`

[All plans](README.md)
