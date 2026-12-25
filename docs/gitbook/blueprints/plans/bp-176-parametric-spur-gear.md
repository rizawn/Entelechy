# BP-176 Parametric spur gear

A gear for your number of teeth, size of tooth, bore and material, with the wheel it runs with.

| | |
|---|---|
| Identifier | `BP-176` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [Gear cutter set](../../items/tools/gear_cutter.md), [CNC mill](../../items/manufacturing/cnc_mill.md) |

## What it is good for

- Any ratio between two shafts
- The gears of a gearbox

## Limits

Two gears mesh only when their module is the same, and their shafts lie half the sum of their pitch circles apart. A polymer gear runs quietly and bears a fifth of a steel one. Fewer than twelve teeth cannot be cut.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Teeth | 18 | 12 to 60 |
| Teeth of the wheel | 36 | 12 to 120 |
| Module, mm | 2 | 1 to 6 |
| Bore, mm | 15 | 6 to 60 |
| Material | Steel | Steel, Bronze, Polymer |

The bore leaves no ring below the teeth.

The bore leaves no ring in the wheel.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
gear PINION steel teeth=18 module=2 width=20 bore=15
gear WHEEL steel teeth=36 module=2 width=20 bore=15
shaft IN steel diameter=15 length=100
join PINION WHEEL
join PINION IN
turn PINION WHEEL

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It can be made and fits**
  `OK?1 PINION.PIECES?>0 PINION.KG?>0`
- **The wheel turns the other way, by the teeth**
  `PINION.RPM=360 WHEEL.RPM?-180`
- **Its shafts are half the sum apart**
  `PINION.CENTRE?54~0.5`
- **Another module does not mesh**
  `WHEEL.MODULE=3 OK?0`
- **Another bore does not go on the shaft**
  `PINION.BORE=16 OK?0`
- **Too few teeth**
  `PINION.TEETH=9 PINION.OK?0`
- **Power goes on, a little is lost**
  `PINION.RPM=1000 PINION.NM=1 EFF?>95 EFF?<99`

[All plans](README.md)
