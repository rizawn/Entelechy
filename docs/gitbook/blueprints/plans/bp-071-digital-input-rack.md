# BP-071 Digital input rack

Eight switched inputs made steady, counted and shown.

| | |
|---|---|
| Identifier | `BP-071` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Controller supply](../../items/electronics/plc_supply.md), [Input module](../../items/electronics/plc_inputs.md), [Output module](../../items/electronics/plc_outputs.md) |

## What it is good for

- The first program for a new rack
- Finds the wire that chatters

## Limits

Everything is read once a round: a pulse shorter than a round can be missed, use a counter module for those. Without current at its module an input is low. BAD: more than so many changes in ten seconds at one input.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Steady for, tenths of a second | 2 | 1 to 20 |
| Changes in ten seconds | 20 | 4 to 99 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in FIELD0 1.1
in FIELD1 1.2
in FIELD2 1.3
in FIELD3 1.4
in FIELD4 1.5
in FIELD5 1.6
in FIELD6 1.7
in FIELD7 1.8
out GOOD0 2.1
out GOOD1 2.2
out GOOD2 2.3
out GOOD3 2.4
out GOOD4 2.5
out GOOD5 2.6
out GOOD6 2.7
out GOOD7 2.8
num CHANGES
bit BAD
UP0 on 20ms if FIELD0
UP1 on 20ms if FIELD1
UP2 on 20ms if FIELD2
UP3 on 20ms if FIELD3
UP4 on 20ms if FIELD4
UP5 on 20ms if FIELD5
UP6 on 20ms if FIELD6
UP7 on 20ms if FIELD7
DOWN0 on 20ms if !FIELD0
DOWN1 on 20ms if !FIELD1
DOWN2 on 20ms if !FIELD2
DOWN3 on 20ms if !FIELD3
DOWN4 on 20ms if !FIELD4
DOWN5 on 20ms if !FIELD5
DOWN6 on 20ms if !FIELD6
DOWN7 on 20ms if !FIELD7
GOOD0 set if UP0
GOOD1 set if UP1
GOOD2 set if UP2
GOOD3 set if UP3
GOOD4 set if UP4
GOOD5 set if UP5
GOOD6 set if UP6
GOOD7 set if UP7
GOOD0 reset if DOWN0
GOOD1 reset if DOWN1
GOOD2 reset if DOWN2
GOOD3 reset if DOWN3
GOOD4 reset if DOWN4
GOOD5 reset if DOWN5
GOOD6 reset if DOWN6
GOOD7 reset if DOWN7
CHANGES = CHANGES + 1 if rise(FIELD0) | fall(FIELD0)
CHANGES = CHANGES + 1 if rise(FIELD1) | fall(FIELD1)
CHANGES = CHANGES + 1 if rise(FIELD2) | fall(FIELD2)
CHANGES = CHANGES + 1 if rise(FIELD3) | fall(FIELD3)
CHANGES = CHANGES + 1 if rise(FIELD4) | fall(FIELD4)
CHANGES = CHANGES + 1 if rise(FIELD5) | fall(FIELD5)
CHANGES = CHANGES + 1 if rise(FIELD6) | fall(FIELD6)
CHANGES = CHANGES + 1 if rise(FIELD7) | fall(FIELD7)
ROUND on 10s if !ROUND
CHANGES = 0 if ROUND
BAD set if CHANGES > 20
BAD reset if ACK
lamp BAD "An input chatters"
show CHANGES "Changes in ten seconds"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Passes on what is steady**
  `wait=0.5 FIELD0=1 wait=3 GOOD0?1 GOOD1?0 FIELD0=0 wait=3 GOOD0?0`
- **Chatters**
  `wait=0.5 FIELD3^20 BAD?1 FIELD3=0 wait=11 CHANGES?0 BAD?1 ACK=1 BAD?0`

[All plans](README.md)
