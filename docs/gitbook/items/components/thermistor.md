# Thermistor

10 kilohm at 25 degrees, less when it is hotter: 3.6 kilohm at 50, 0.7 at 100.

| | |
|---|---|
| Identifier | `thermistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Crushed iron ore](../materials/crushed_iron_ore.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 2 [Thermistor](../components/thermistor.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 1 [Crushed iron ore](../materials/crushed_iron_ore.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 4 [Thermistor](../components/thermistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Crushed iron ore](../materials/crushed_iron_ore.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 4 [Thermistor](../components/thermistor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | thermistor |
| Pins | 1 1, 2 2 |
| Behaviour | Its resistance falls as the board gets warm. |
| Stands for good | 250 mW |

### What ends it

- More heat than 250 mW for a few seconds
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Warmth in sixteen steps: A thermistor and a resistor share the supply, a converter makes a number of it, a figure shows it. The number falls when it gets warm.

## Main uses

- Goes into: [Soldering oven](../thermal/reflow_oven.md), [Wafer furnace](../thermal/wafer_furnace.md), [Temperature sensor](../electronics/temperature_sensor.md), [Resin reactor](../thermal/resin_reactor.md), [Curing chamber](../thermal/curing_chamber.md), [Solder works](../thermal/solder_station.md), [Print head](../materials/print_head.md), [Heated plate](../materials/heated_plate.md)

## Related

[Crushed iron ore](../materials/crushed_iron_ore.md), [Component leads](../materials/component_lead.md), [Clear glass](../materials/electronic_glass.md), [Soldering oven](../thermal/reflow_oven.md), [Wafer furnace](../thermal/wafer_furnace.md), [Temperature sensor](../electronics/temperature_sensor.md), [Resin reactor](../thermal/resin_reactor.md), [Curing chamber](../thermal/curing_chamber.md), [Solder works](../thermal/solder_station.md), [Print head](../materials/print_head.md) and 1 more

[All electronic components](README.md)
