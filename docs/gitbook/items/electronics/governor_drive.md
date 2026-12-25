# Governor drive

Stands against a steam engine or turbine and sets its governor. SPEED takes 1 to 9 V: none to all of the speed the engine is made for. STEAM is high while the engine has some to work with. Without a clear signal it closes the steam.

| | |
|---|---|
| Identifier | `governor_drive` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Electronics |
| Required research | Stage 43, Arithmetic and order |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Governor](../materials/governor.md), 1 [Solenoid](../electrical/solenoid.md), 2 [NPN transistor](../components/npn_transistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Edge connector](../materials/edge_connector.md) → 1 [Governor drive](../electronics/governor_drive.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Governor](../materials/governor.md), 1 [Solenoid](../electrical/solenoid.md), 2 [NPN transistor](../components/npn_transistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Edge connector](../materials/edge_connector.md) → 1 [Governor drive](../electronics/governor_drive.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Governor](../materials/governor.md), 1 [Solenoid](../electrical/solenoid.md), 2 [NPN transistor](../components/npn_transistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Edge connector](../materials/edge_connector.md) → 1 [Governor drive](../electronics/governor_drive.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, SPEED, STEAM |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 2.0 W |
| Resistance | 50.0 ohm |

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

[Sealed casing](../materials/sealed_casing.md), [Governor](../materials/governor.md), [Solenoid](../electrical/solenoid.md), [NPN transistor](../components/npn_transistor.md), [Operational amplifier](../components/operational_amplifier.md), [Edge connector](../materials/edge_connector.md)

[All electronics and computers](README.md)
