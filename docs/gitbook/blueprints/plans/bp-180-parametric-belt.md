# BP-180 Parametric belt

A V-belt of your length: how far apart it holds the shafts, what it pulls and how much it slips.

| | |
|---|---|
| Identifier | `BP-180` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Polymer stock](../../items/materials/polymer_stock.md), [Belt](../../items/materials/belt.md) |

## What it is good for

- Finding the belt for two pulleys that stand there already

## Limits

It slips two in a hundred at what it is rated for, and more when more is asked. Half as much again as it is rated for and it goes through altogether. Two belts side by side pull twice as hard and need two grooves.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Length, mm | 1200 | 400 to 6000 |
| Driving, mm | 100 | 70 to 300 |
| Driven, mm | 200 | 70 to 600 |
| Belts | 1 | 1 to 6 |

Too short to go round both.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
pulley P steel diameter=100 bore=20 profile=13 grooves=1
pulley Q steel diameter=200 bore=20 profile=13 grooves=1
belt B polymer length=1200 profile=13 count=1
join P B
join B Q
turn P Q

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It holds the shafts apart**
  `OK?1 B.CENTRE?>150`
- **Without a load it does not slip**
  `P.RPM=1000 Q.RPM?500~1`
- **With its load it slips a little**
  `P.RPM=1000 P.NM=12 Q.RPM?>485 Q.RPM?<499`
- **Far too much: it goes through**
  `P.RPM=1000 P.NM=100 Q.RPM?0`
- **Too short**
  `B.LENGTH=300 OK?0`
- **More belts than grooves**
  `B.COUNT=2 OK?0`

[All plans](README.md)
