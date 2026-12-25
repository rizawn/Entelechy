# Electrolytic capacitor

1 to 1000 microfarad, 25 V. Much in little room, but the plus has to be the plus: turned round it bursts.

| | |
|---|---|
| Identifier | `electrolytic_capacitor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Sealed electrolyte](../materials/sealed_electrolyte.md), 2 [Tin foil](../materials/tin_foil.md), 1 [Insulating paper](../materials/insulating_paper.md), 4 [Component leads](../materials/component_lead.md) → 4 [Electrolytic capacitor](../components/electrolytic_capacitor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 1 [Sealed electrolyte](../materials/sealed_electrolyte.md), 2 [Tin foil](../materials/tin_foil.md), 1 [Insulating paper](../materials/insulating_paper.md), 4 [Component leads](../materials/component_lead.md) → 8 [Electrolytic capacitor](../components/electrolytic_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Sealed electrolyte](../materials/sealed_electrolyte.md), 2 [Tin foil](../materials/tin_foil.md), 1 [Insulating paper](../materials/insulating_paper.md), 4 [Component leads](../materials/component_lead.md) → 8 [Electrolytic capacitor](../components/electrolytic_capacitor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | polar |
| Pins | 1 +, 2 - |
| Behaviour | Keeps charge: its volts change only as fast as a current fills or empties it. A steady voltage finds no way through. |
| Can be chosen | 1 µF, 10 µF, 47 µF, 100 µF, 470 µF, 1 mF |
| Voltage, at most | 25 V |
| Spread | a real one is up to 10 % off what is printed on it |
| Way round | matters |

### What ends it

- More than 25 V
- Plus and minus exchanged
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- A capacitor takes its time: 100 microfarad over 10 kilohm: one second to two thirds. Switch it on and watch screw 1 on the oscilloscope.
- Bridge rectifier with a regulator: Four diodes fold the alternating current of ~1 and ~2 over, a big capacitor fills the gaps, the regulator holds 9 V at screw 1.
- Two transistors blink: Each switches the other off through a capacitor and is switched off by it a little later. The oldest oscillator there is.
- Clock from a timer chip: The capacitor fills over both resistors and empties over one. The chip turns round at one and at two thirds of the supply: 1.4 / ((Ra + 2 Rb) C) times a second.

## Main uses

- Used by hand, as described above.

## Related

[Sealed electrolyte](../materials/sealed_electrolyte.md), [Tin foil](../materials/tin_foil.md), [Insulating paper](../materials/insulating_paper.md), [Component leads](../materials/component_lead.md)

[All electronic components](README.md)
