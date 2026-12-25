# Film capacitor

0.1 to 2.2 microfarad, 250 V, either way round. For timing that has to be right.

| | |
|---|---|
| Identifier | `film_capacitor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Insulating paper](../materials/insulating_paper.md), 1 [Tin foil](../materials/tin_foil.md), 4 [Component leads](../materials/component_lead.md) → 4 [Film capacitor](../components/film_capacitor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 1 [Insulating paper](../materials/insulating_paper.md), 1 [Tin foil](../materials/tin_foil.md), 4 [Component leads](../materials/component_lead.md) → 8 [Film capacitor](../components/film_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Electronics workbench: 1 [Insulating film](../materials/insulating_film.md), 1 [Tin foil](../materials/tin_foil.md), 6 [Component leads](../materials/component_lead.md) → 6 [Film capacitor](../components/film_capacitor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 1 [Insulating film](../materials/insulating_film.md), 1 [Tin foil](../materials/tin_foil.md), 6 [Component leads](../materials/component_lead.md) → 9 [Film capacitor](../components/film_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Insulating paper](../materials/insulating_paper.md), 1 [Tin foil](../materials/tin_foil.md), 4 [Component leads](../materials/component_lead.md) → 8 [Film capacitor](../components/film_capacitor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)
- Assembly station: 1 [Insulating film](../materials/insulating_film.md), 1 [Tin foil](../materials/tin_foil.md), 6 [Component leads](../materials/component_lead.md) → 9 [Film capacitor](../components/film_capacitor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | capacitor |
| Pins | 1 1, 2 2 |
| Behaviour | Keeps charge: its volts change only as fast as a current fills or empties it. A steady voltage finds no way through. |
| Can be chosen | 100 nF, 220 nF, 470 nF, 1 µF, 2.2 µF |
| Voltage, at most | 250 V |

### What ends it

- More than 250 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Bridge rectifier with a regulator: Four diodes fold the alternating current of ~1 and ~2 over, a big capacitor fills the gaps, the regulator holds 9 V at screw 1.
- One transistor amplifies: The divider sets the base to 1.6 V, the emitter follows and sets the current. What the generator adds comes out at the collector four and a half times as big and upside down.

## Main uses

- Goes into: [Adjustable clock](../chips/clock_module.md), [Function generator](../electronics/function_generator.md), [Proximity sensor](../electronics/proximity_sensor.md)

## Related

[Insulating paper](../materials/insulating_paper.md), [Tin foil](../materials/tin_foil.md), [Component leads](../materials/component_lead.md), [Insulating film](../materials/insulating_film.md), [Adjustable clock](../chips/clock_module.md), [Function generator](../electronics/function_generator.md), [Proximity sensor](../electronics/proximity_sensor.md)

[All electronic components](README.md)
