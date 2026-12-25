# Converter chip, digital to analog

Eight bits as a share of the supply in 256ths, over 10 kilohm. An amplifier behind it carries a load.

| | |
|---|---|
| Identifier | `ic_dac` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 12 [NPN transistor](../components/npn_transistor.md), 6 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Converter chip, digital to analog](../chips/ic_dac.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Converter chip, digital to analog](../chips/ic_dac.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 D0, 2 D1, 3 D2, 4 D3, 5 D4, 6 GND, 7 D5, 8 D6, 9 D7, 10 NC, 11 OUT, 12 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

Inside: 8 gates.

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Converter board](../materials/converter_board.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Converter board](../materials/converter_board.md)

[All integrated circuits](README.md)
