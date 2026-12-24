# Rectifier diode

1.5 A and 400 V. Four of them turn alternating into direct current.

| | |
|---|---|
| Identifier | `rectifier_diode` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Junction die](../materials/junction_die.md), 4 [Component leads](../materials/component_lead.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [Rectifier diode](../components/rectifier_diode.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Junction die](../materials/junction_die.md), 4 [Component leads](../materials/component_lead.md), 1 [Moulding resin](../materials/moulding_resin.md) → 6 [Rectifier diode](../components/rectifier_diode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | diode |
| Pins | 1 A, 2 K |
| Behaviour | Current from A to K above its threshold, almost none back. The curve is exponential, as in a real one. |
| Current, at most | 1.5 A |
| Voltage, at most | 400 V |
| Way round | matters |

### What ends it

- More than 1.5 A
- More than 400 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Bridge rectifier with a regulator: Four diodes fold the alternating current of ~1 and ~2 over, a big capacitor fills the gaps, the regulator holds 9 V at screw 1.

## Main uses

- Goes into: [Electronics workbench](../electronics/electronics_workbench.md), [Electronics housing](../electronics/electronics_housing.md)

## Related

[Junction die](../materials/junction_die.md), [Component leads](../materials/component_lead.md), [Moulding resin](../materials/moulding_resin.md), [Electronics workbench](../electronics/electronics_workbench.md), [Electronics housing](../electronics/electronics_housing.md)

[All electronic components](README.md)
