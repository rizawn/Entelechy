# Ceramic capacitor

100 picofarad to 100 nanofarad, 50 V. For quick things: put one beside every chip.

| | |
|---|---|
| Identifier | `ceramic_capacitor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Tin foil](../materials/tin_foil.md), 8 [Component leads](../materials/component_lead.md) → 8 [Ceramic capacitor](../components/ceramic_capacitor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Tin foil](../materials/tin_foil.md), 8 [Component leads](../materials/component_lead.md) → 12 [Ceramic capacitor](../components/ceramic_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Tin foil](../materials/tin_foil.md), 8 [Component leads](../materials/component_lead.md) → 12 [Ceramic capacitor](../components/ceramic_capacitor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | capacitor |
| Pins | 1 1, 2 2 |
| Behaviour | Keeps charge: its volts change only as fast as a current fills or empties it. A steady voltage finds no way through. |
| Can be chosen | 100 pF, 1 nF, 10 nF, 100 nF |
| Voltage, at most | 50 V |

### What ends it

- More than 50 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Motherboard](../electronics/motherboard.md)

## Related

[Ceramic plate](../materials/ceramic_substrate.md), [Tin foil](../materials/tin_foil.md), [Component leads](../materials/component_lead.md), [Motherboard](../electronics/motherboard.md)

[All electronic components](README.md)
