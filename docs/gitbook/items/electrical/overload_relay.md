# Motor overload relay

Warms like the motor behind it. Its small contact 95-96 belongs in the coil circuit of the contactor. [T] sets the amperes.

| | |
|---|---|
| Identifier | `overload_relay` |
| Era | Era III, Electrical Revolution |
| Category | Switchgear |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Contact set](../materials/contact_tip.md), 1 [Heating wire](../materials/heating_wire.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Motor overload relay](../electrical/overload_relay.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L1, L2, L3, T1, T2, T3, 95, 96, 97, 98 |
| Current | direct and alternating |
| Carries for good | 10.0 A |
| Can be set to | 2.5, 5.0, 10.0, 16.0 A |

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

[Contact set](../materials/contact_tip.md), [Heating wire](../materials/heating_wire.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
