# Photoresistor

A megohm in the dark, 1 kilohm in daylight.

| | |
|---|---|
| Identifier | `photoresistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Lead plate](../materials/lead_plate.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 2 [Photoresistor](../components/photoresistor.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 1 [Lead plate](../materials/lead_plate.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 4 [Photoresistor](../components/photoresistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Lead plate](../materials/lead_plate.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 4 [Photoresistor](../components/photoresistor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | photoresistor |
| Pins | 1 1, 2 2 |
| Behaviour | Its resistance falls with the light at the place where the board stands. |
| Stands for good | 100 mW |

### What ends it

- More heat than 100 mW for a few seconds
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Light sensor](../electronics/light_sensor.md)

## Related

[Lead plate](../materials/lead_plate.md), [Component leads](../materials/component_lead.md), [Clear glass](../materials/electronic_glass.md), [Light sensor](../electronics/light_sensor.md)

[All electronic components](README.md)
