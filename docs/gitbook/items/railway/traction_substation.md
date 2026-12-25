# Traction substation

A motor, a flywheel and a generator on one shaft: up to 12 kW from two wires of a 400 V line, 600 V direct for trains. The flywheel carries a train over its start. The plus goes to the wire over the track, the minus to the rails.

| | |
|---|---|
| Identifier | `traction_substation` |
| Era | Era III, Electrical Revolution |
| Category | Railway |
| Required research | Stage 28, Power for a country |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Three-phase motor](../electrical/three_phase_motor.md), 1 [Heavy direct current motor](../electrical/heavy_dc_motor.md), 1 [Steel machine frame](../materials/steel_frame.md), 2 [Switch box](../materials/electrical_enclosure.md), 1 [Two-pole switch](../electrical/knife_switch.md) → 1 [Traction substation](../railway/traction_substation.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L1, L2, +, - |
| Current | alternating in, direct out |
| Rated voltage | 600.0 V |
| Takes in | 400.0 V |
| Rated power | 12000.0 W |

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

[Three-phase motor](../electrical/three_phase_motor.md), [Heavy direct current motor](../electrical/heavy_dc_motor.md), [Steel machine frame](../materials/steel_frame.md), [Switch box](../materials/electrical_enclosure.md), [Two-pole switch](../electrical/knife_switch.md)

[All railway](README.md)
