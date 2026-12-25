# Lamp row

Eight red lamps with their resistors built in, for eight bits at a look.

| | |
|---|---|
| Identifier | `led_array` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 31, The laboratory |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 8 [Light-emitting diode](../components/led.md), 8 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 1 [Lamp row](../components/led_array.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 8 [Light-emitting diode](../components/led.md), 8 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Lamp row](../components/led_array.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 8 [Light-emitting diode](../components/led.md), 8 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Lamp row](../components/led_array.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | leds |
| Pins | 1 1, 2 2, 3 3, 4 4, 5 GND, 6 8, 7 7, 8 6, 9 5, 10 NC |
| Behaviour | Diodes with resistors built in, all against GND. |

### What ends it

- Nothing on a board of this era.

### Example circuits in the library of the bench

- Running light: A shift register that is fed what is not yet there. Eight lamps fill and empty.

## Main uses

- Goes into: [Logic analyzer](../electronics/logic_analyzer.md), [Board tester](../manufacturing/board_tester.md), [Camera](../tools/camera_tool.md), [Large display](../materials/large_display.md)

## Related

[Light-emitting diode](../components/led.md), [Carbon resistor](../components/carbon_resistor.md), [Lead frame](../materials/lead_frame.md), [Moulding resin](../materials/moulding_resin.md), [Logic analyzer](../electronics/logic_analyzer.md), [Board tester](../manufacturing/board_tester.md), [Camera](../tools/camera_tool.md), [Large display](../materials/large_display.md)

[All electronic components](README.md)
