# BP-079 Fault that stays

A fault holds a machine until it is gone and somebody has reset it, also over a power cut.

| | |
|---|---|
| Identifier | `BP-079` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Input module](../../items/electronics/plc_inputs.md), [Relay output module](../../items/electronics/plc_relays.md), [Memory module](../../items/materials/plc_memory.md) |

## What it is good for

- Overload relays of a hall
- Doors and covers

## Limits

Six faults. Reset does nothing while one of them is still there. Without a memory module it forgets when the current goes, and starts held to be on the safe side.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in FAULT0 1.1
in FAULT1 1.2
in FAULT2 1.3
in FAULT3 1.4
in FAULT4 1.5
in FAULT5 1.6
in RESET 1.7
in READY 1.8
out INHIBIT 2.1
out BLINK 2.2
keep bit HELD
keep num CAUSE
bit ANY
ANY = FAULT0 | FAULT1 | FAULT2 | FAULT3 | FAULT4 | FAULT5
CAUSE = 1 if FAULT0 & CAUSE == 0
CAUSE = 2 if FAULT1 & CAUSE == 0
CAUSE = 3 if FAULT2 & CAUSE == 0
CAUSE = 4 if FAULT3 & CAUSE == 0
CAUSE = 5 if FAULT4 & CAUSE == 0
CAUSE = 6 if FAULT5 & CAUSE == 0
HELD set if ANY | FIRST
HELD reset if rise(RESET) & !ANY
CAUSE = 0 if !HELD
INHIBIT = HELD | !READY
BLINK = HELD & (ANY | SECOND)
show CAUSE "First fault"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Reset only when it is gone**
  `READY=1 INHIBIT?1 RESET^ INHIBIT?0 FAULT2=1 INHIBIT?1 CAUSE?3 RESET^ INHIBIT?1 FAULT2=0 INHIBIT?1 RESET^ INHIBIT?0`
- **The first counts**
  `READY=1 RESET^ FAULT4=1 FAULT1=1 CAUSE?5`
- **Held RESET is no reset**
  `READY=1 RESET=1 FAULT0=1 FAULT0=0 INHIBIT?1 RESET=0 RESET=1 INHIBIT?0`
- **Over a power cut**
  `READY=1 RESET^ FAULT1=1 FAULT1=0 off=5 INHIBIT?1 CAUSE?2`

[All plans](README.md)
