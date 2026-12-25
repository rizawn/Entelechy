# Machine interface

Stands against a machine or belt. ENABLE and STOP decide whether it may work; RUN, FAULT, INPUT, SPACE and DONE tell how it does. A key on it: automatic, by hand or off.

| | |
|---|---|
| Identifier | `machine_interface` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Electronics |
| Required research | Stage 41, Industrial control |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Edge connector](../materials/edge_connector.md), 4 [NPN transistor](../components/npn_transistor.md), 2 [Photodiode](../components/photodiode.md), 5 [Light-emitting diode](../components/led.md) → 1 [Machine interface](../electronics/machine_interface.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Edge connector](../materials/edge_connector.md), 4 [NPN transistor](../components/npn_transistor.md), 2 [Photodiode](../components/photodiode.md), 5 [Light-emitting diode](../components/led.md) → 1 [Machine interface](../electronics/machine_interface.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Edge connector](../materials/edge_connector.md), 4 [NPN transistor](../components/npn_transistor.md), 2 [Photodiode](../components/photodiode.md), 5 [Light-emitting diode](../components/led.md) → 1 [Machine interface](../electronics/machine_interface.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, -, ENABLE, STOP, RUN, FAULT, INPUT, SPACE, DONE |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.3 W |
| Resistance | 330.0 ohm |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Smart drill](../mining/smart_drill.md)

## Related

[Sealed casing](../materials/sealed_casing.md), [Edge connector](../materials/edge_connector.md), [NPN transistor](../components/npn_transistor.md), [Photodiode](../components/photodiode.md), [Light-emitting diode](../components/led.md), [Smart drill](../mining/smart_drill.md)

[All electronics and computers](README.md)
