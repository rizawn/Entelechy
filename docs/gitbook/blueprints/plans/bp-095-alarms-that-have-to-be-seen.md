# BP-095 Alarms that have to be seen

Six faults, each with its words, a horn until somebody has looked, a lamp until it is over.

| | |
|---|---|
| Identifier | `BP-095` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Operator screen](../../items/electronics/hmi_panel.md), [Signal tower](../../items/electronics/signal_tower.md) |

## What it is good for

- The board at the door of a hall

## Limits

Seen is not gone: ACK never clears a fault. What came and went before anybody looked still waits to be seen. The horn may be silenced for a while by the setting, the lamp may not.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| The horn | until it is seen | until it is seen, for ten seconds only |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in F0 1.1
in F1 1.2
in F2 1.3
in F3 1.4
in F4 1.5
in F5 1.6
in KEY 1.7
out LAMP 2.1
out HORN 2.2
bit NEW
keep num COUNT
alarm FAULT1 if F0 "Fault 1"
alarm FAULT2 if F1 "Fault 2"
alarm FAULT3 if F2 "Fault 3"
alarm FAULT4 if F3 "Fault 4"
alarm FAULT5 if F4 "Fault 5"
alarm FAULT6 if F5 "Fault 6"
NEW = FAULT1.new & !KEY | FAULT2.new & !KEY | FAULT3.new & !KEY | FAULT4.new & !KEY | FAULT5.new & !KEY | FAULT6.new & !KEY
ACK_OUT pulse 200ms if rise(KEY)
HORN = NEW
LAMP = NEW & SECOND | !NEW & (FAULT1 | FAULT2 | FAULT3 | FAULT4 | FAULT5 | FAULT6)
COUNT = COUNT + 1 if rise(NEW)
show COUNT "Times it rang"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Seen, over**
  `F2=1 HORN?1 ACK=1 ACK=0 HORN?0 LAMP?1 FAULT3?1 F2=0 LAMP?0`
- **Gone before it was seen**
  `F1=1 F1=0 wait=1 HORN?1 FAULT2?0 ACK=1 ACK=0 HORN?0`

[All plans](README.md)
