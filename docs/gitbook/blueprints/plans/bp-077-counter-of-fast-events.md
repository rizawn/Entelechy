# BP-077 Counter of fast events

Counts pieces that come faster than the program goes round.

| | |
|---|---|
| Identifier | `BP-077` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Counter module](../../items/electronics/plc_counter.md), [Proximity sensor](../../items/electronics/proximity_sensor.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Boards out of an assembler
- Pieces on a fast belt

## Limits

The counter module counts by itself, up to five a second, and hands over the sum; a big program may take several tenths for a round and still loses none. The sum of the module begins again at 0 after 65535, the program does not mind.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Reached at | 100 | 1 to 9999 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in PULSES 1.1 count
in RESET 2.1
out REACHED 3.1
keep num TOTAL
keep num LAST
keep bit KNOWN
num NEW
NEW = PULSES - LAST
NEW = NEW + 65536 if NEW < 0
NEW = 0 if !KNOWN | !valid(PULSES)
LAST = PULSES if valid(PULSES)
KNOWN set if valid(PULSES)
TOTAL = TOTAL + NEW
TOTAL = 0 if RESET
REACHED = TOTAL >= 100
show TOTAL "Pieces"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Many in one round**
  `PULSES=10 PULSES=14 TOTAL?4 PULSES=20 TOTAL?10`
- **Round the end**
  `PULSES=65530 PULSES=65534 TOTAL?4 PULSES=3 TOTAL?9`
- **Goal, reset, module without current**
  `PULSES=5 PULSES=105 REACHED?1 RESET=1 TOTAL?0 RESET=0 PULSES=~ wait=1 TOTAL?0 PULSES=107 TOTAL?2`
- **Keeps over a power cut**
  `PULSES=5 PULSES=9 TOTAL?4 off=3 TOTAL?4`

[All plans](README.md)
