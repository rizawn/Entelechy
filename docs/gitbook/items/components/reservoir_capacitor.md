# Reservoir capacitor

4700 to 47,000 microfarad, 40 V. Smooths what comes out of a rectifier and carries a board over a short gap.

| | |
|---|---|
| Identifier | `reservoir_capacitor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 2 [Sealed electrolyte](../materials/sealed_electrolyte.md), 6 [Tin foil](../materials/tin_foil.md), 3 [Insulating paper](../materials/insulating_paper.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Reservoir capacitor](../components/reservoir_capacitor.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 2 [Sealed electrolyte](../materials/sealed_electrolyte.md), 6 [Tin foil](../materials/tin_foil.md), 3 [Insulating paper](../materials/insulating_paper.md), 1 [Terminal block](../materials/terminal_block.md) → 4 [Reservoir capacitor](../components/reservoir_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 2 [Sealed electrolyte](../materials/sealed_electrolyte.md), 6 [Tin foil](../materials/tin_foil.md), 3 [Insulating paper](../materials/insulating_paper.md), 1 [Terminal block](../materials/terminal_block.md) → 4 [Reservoir capacitor](../components/reservoir_capacitor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | polar |
| Pins | 1 +, 2 - |
| Behaviour | Keeps charge: its volts change only as fast as a current fills or empties it. A steady voltage finds no way through. |
| Can be chosen | 4.7 mF, 10 mF, 47 mF |
| Voltage, at most | 40 V |
| Way round | matters |

### What ends it

- More than 40 V
- Plus and minus exchanged
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Laboratory supply](../electronics/lab_supply.md), [Computer supply](../electronics/computer_supply.md), [Electronics housing](../electronics/electronics_housing.md), [Motor drive](../electronics/motor_drive.md)

## Related

[Sealed electrolyte](../materials/sealed_electrolyte.md), [Tin foil](../materials/tin_foil.md), [Insulating paper](../materials/insulating_paper.md), [Terminal block](../materials/terminal_block.md), [Laboratory supply](../electronics/lab_supply.md), [Computer supply](../electronics/computer_supply.md), [Electronics housing](../electronics/electronics_housing.md), [Motor drive](../electronics/motor_drive.md)

[All electronic components](README.md)
