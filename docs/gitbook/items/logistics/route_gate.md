# Route gate

Holds one piece until it is told where to: ROUTE 1 left, 2 ahead, 3 right, 0 stay. READY 1 to 3 tell which way has room. [T] shows programs to begin with.

| | |
|---|---|
| Identifier | `route_gate` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Logistics |
| Required research | Stage 42, Industrial intelligence |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 3 [Steel sheet](../materials/steel_sheet.md), 2 [Solenoid](../electrical/solenoid.md), 3 [Photodiode](../components/photodiode.md), 1 [Sealed casing](../materials/sealed_casing.md) → 1 [Route gate](../logistics/route_gate.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 3 [Steel sheet](../materials/steel_sheet.md), 2 [Solenoid](../electrical/solenoid.md), 3 [Photodiode](../components/photodiode.md), 1 [Sealed casing](../materials/sealed_casing.md) → 1 [Route gate](../logistics/route_gate.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 3 [Steel sheet](../materials/steel_sheet.md), 2 [Solenoid](../electrical/solenoid.md), 3 [Photodiode](../components/photodiode.md), 1 [Sealed casing](../materials/sealed_casing.md) → 1 [Route gate](../logistics/route_gate.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | goods at the front |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, -, ROUTE0, ROUTE1, READY1, READY2, READY3 |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 1.0 W |
| Resistance | 100.0 ohm |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steel sheet](../materials/steel_sheet.md), [Solenoid](../electrical/solenoid.md), [Photodiode](../components/photodiode.md), [Sealed casing](../materials/sealed_casing.md)

[All logistics](README.md)
