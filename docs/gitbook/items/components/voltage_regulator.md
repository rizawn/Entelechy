# Voltage regulator

Holds 5, 9 or 12 V at OUT up to 1.5 A, as long as IN is 2 V higher. What is too much it turns into heat.

| | |
|---|---|
| Identifier | `voltage_regulator` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 4 [Transistor die](../materials/transistor_die.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Voltage regulator](../components/voltage_regulator.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 4 [Transistor die](../materials/transistor_die.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md) → 4 [Voltage regulator](../components/voltage_regulator.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 4 [Transistor die](../materials/transistor_die.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md) → 4 [Voltage regulator](../components/voltage_regulator.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | regulator |
| Pins | 1 IN, 2 GND, 3 OUT |
| Behaviour | Holds its output against GND. What is too much becomes heat: amperes times the volts between IN and OUT. |
| Can be chosen | 5.0 V, 9.0 V, 12.0 V |
| Stands for good | 15 W |
| Current, at most | 1.5 A |
| Voltage, at most | 35 V |

### What ends it

- More heat than 15 W for a few seconds
- More than 1.5 A
- More than 35 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Bridge rectifier with a regulator: Four diodes fold the alternating current of ~1 and ~2 over, a big capacitor fills the gaps, the regulator holds 9 V at screw 1.

## Main uses

- Goes into: [Computer supply](../electronics/computer_supply.md), [Electronics housing](../electronics/electronics_housing.md), [Cooled voltage regulator](../materials/cooled_regulator.md)

## Related

[Transistor die](../materials/transistor_die.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Bonding wire](../materials/bonding_wire.md), [Cooling plate](../materials/heat_plate.md), [Computer supply](../electronics/computer_supply.md), [Electronics housing](../electronics/electronics_housing.md), [Cooled voltage regulator](../materials/cooled_regulator.md)

[All electronic components](README.md)
