# BP-187 Parametric frame

A beam with places to bolt things on, and the load it carries over your span.

| | |
|---|---|
| Identifier | `BP-187` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Frame rail](../../items/materials/frame_rail.md), [Machine plate](../../items/materials/machine_plate.md), [Steel bolts](../../items/materials/steel_bolt.md) |

## What it is good for

- Frame of a machine
- Bridge over a belt

## Limits

Twice the span carries half as much; twice the profile eight times. What is bolted on has to have its holes where the mounts are.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Span, mm | 1000 | 200 to 3000 |
| Profile | 40 mm | 40 mm, 60 mm, 80 mm, 100 mm |
| Mounts | 6 | 2 to 12 |
| Load, N | 500 | 10 to 20000 |

The mounts would be too close to each other.

Too weak: a thicker profile.

Too weak: a thicker profile.

Too weak: a thicker profile.

Too weak.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
frame BEAM steel span=1000 profile=40 mounts=6 thread=8
bolt SCREW steel thread=8 length=25
join SCREW BEAM

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It carries your load**
  `OK?1 BEAM.N=500 BEAM.SAFE?>1`
- **Bent**
  `BEAM.N=2000000 BEAM.SAFE?<1`
- **Another thread**
  `SCREW.THREAD=10 OK?0`
- **Mounts on top of each other**
  `BEAM.SPAN=100 BEAM.MOUNTS=12 BEAM.OK?0`

[All plans](README.md)
