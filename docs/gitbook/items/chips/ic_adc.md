# Converter chip, analog to digital

Fifteen comparators: IN as a share of the supply in sixteenths, at once. 0 at nothing, 15 from 94 % on.

| | |
|---|---|
| Identifier | `ic_adc` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 40 [NPN transistor](../components/npn_transistor.md), 20 [Carbon resistor](../components/carbon_resistor.md), 2 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Converter chip, analog to digital](../chips/ic_adc.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 2 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Converter chip, analog to digital](../chips/ic_adc.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 IN, 2 NC, 3 NC, 4 GND, 5 D0, 6 D1, 7 D2, 8 D3, 9 NC, 10 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

Inside: 22 gates.

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Warmth in sixteen steps: A thermistor and a resistor share the supply, a converter makes a number of it, a figure shows it. The number falls when it gets warm.

## Main uses

- Goes into: [Converter board](../materials/converter_board.md), [Camera](../tools/camera_tool.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Converter board](../materials/converter_board.md), [Camera](../tools/camera_tool.md)

[All integrated circuits](README.md)
