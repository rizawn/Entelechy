# BP-072 Digital output rack

Eight outputs that are only on while all is well, and a way to try each by hand.

| | |
|---|---|
| Identifier | `BP-072` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Output module](../../items/electronics/plc_outputs.md), [Relay output module](../../items/electronics/plc_relays.md), [Operator panel](../../items/electronics/operator_panel.md) |

## What it is good for

- Trying the wires of a new cabinet
- One switch that puts a hall to rest

## Limits

An output gives 10 V through 100 ohm: enough for a signal, not for a motor. Load goes over a relay module, 10 A for a contact. If the controller stops or its current is gone, every output is off.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in ENABLE 1.1
in FAULT 1.2
out OUT0 2.1
out OUT1 2.2
out OUT2 2.3
out OUT3 2.4
out OUT4 2.5
out OUT5 2.6
out OUT6 2.7
out OUT7 2.8
out HEALTHY 3.1
num IMAGE
set BY_HAND 0..255 = 0 "Try these outputs"
switch TRY "Try by hand"
bit SAFE
SAFE = ENABLE & !FAULT
HEALTHY = SAFE
IMAGE = 0
IMAGE = BY_HAND if TRY
OUT0 = SAFE & IMAGE / 1 mod 2 == 1
OUT1 = SAFE & IMAGE / 2 mod 2 == 1
OUT2 = SAFE & IMAGE / 4 mod 2 == 1
OUT3 = SAFE & IMAGE / 8 mod 2 == 1
OUT4 = SAFE & IMAGE / 16 mod 2 == 1
OUT5 = SAFE & IMAGE / 32 mod 2 == 1
OUT6 = SAFE & IMAGE / 64 mod 2 == 1
OUT7 = SAFE & IMAGE / 128 mod 2 == 1
lamp SAFE "Released"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **By hand, one after the other**
  `ENABLE=1 TRY=1 BY_HAND=5 OUT0?1 OUT1?0 OUT2?1 BY_HAND=128 OUT7?1 OUT0?0`
- **A fault clears them**
  `ENABLE=1 TRY=1 BY_HAND=255 OUT3?1 FAULT=1 OUT3?0 HEALTHY?0 FAULT=0 OUT3?1 ENABLE=0 OUT3?0`
- **After a power cut**
  `ENABLE=1 TRY=1 BY_HAND=255 OUT3?1 ENABLE=0 off=2 OUT3?0`

[All plans](README.md)
