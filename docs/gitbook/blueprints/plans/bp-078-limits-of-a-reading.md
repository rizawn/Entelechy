# BP-078 Limits of a reading

Low, high, much too high, and no reading at all: four different things.

| | |
|---|---|
| Identifier | `BP-078` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Analog input module](../../items/electronics/plc_analog_in.md), [Operator screen](../../items/electronics/hmi_panel.md), [Signal tower](../../items/electronics/signal_tower.md) |

## What it is good for

- Pressure of a boiler
- Level of a tank

## Limits

An alarm goes when the value is back by the margin. Seen is not gone: ACK stops the horn, the lamp stays while it lasts. This warns; a safety valve protects.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Low, percent | 20 | 1 to 90 |
| High, percent | 80 | 5 to 95 |
| Much too high, percent | 92 | 6 to 99 |
| Margin, percent | 3 | 1 to 10 |

Low has to be below high.

High has to be below much too high.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in VALUE 1.1 analog
out LOW 2.1
out HIGH 2.2
out TRIP 2.3
out HORN 2.4
LOW set if valid(VALUE) & VALUE < 20%
LOW reset if VALUE > 23% | !valid(VALUE)
HIGH set if valid(VALUE) & VALUE > 80%
HIGH reset if VALUE < 77% | !valid(VALUE)
TRIP set if VALUE > 92% | !valid(VALUE)
TRIP reset if valid(VALUE) & VALUE < 80% & ACK
alarm A_LOW if LOW "Too low"
alarm A_HIGH if HIGH "Too high"
alarm A_TRIP if TRIP "Stopped: much too high or no reading"
HORN = A_LOW.new | A_HIGH.new | A_TRIP.new
show VALUE "Reading"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Up**
  `VALUE=50% ACK^ HORN?0 VALUE=81% HIGH?1 HORN?1 ACK=1 ACK=0 HORN?0 HIGH?1 VALUE=79% HIGH?1 VALUE=76% HIGH?0`
- **Down**
  `VALUE=50% VALUE=19% LOW?1 VALUE=21% LOW?1 VALUE=24% LOW?0`
- **Much too high stays**
  `VALUE=50% VALUE=93% TRIP?1 VALUE=50% TRIP?1 ACK=1 TRIP?0`
- **No reading**
  `VALUE=50% VALUE=~ TRIP?1 LOW?0 HIGH?0`

[All plans](README.md)
