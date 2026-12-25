# Zener diode

Backwards it opens at the volts printed on it and holds them. 1.3 W, and it needs a resistor before it.

| | |
|---|---|
| Identifier | `zener_diode` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Junction die](../materials/junction_die.md), 1 [Donor material](../materials/donor_material.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 4 [Zener diode](../components/zener_diode.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Junction die](../materials/junction_die.md), 1 [Donor material](../materials/donor_material.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 6 [Zener diode](../components/zener_diode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | zener |
| Pins | 1 A, 2 K |
| Behaviour | Current from A to K above its threshold, almost none back. The curve is exponential, as in a real one. |
| Can be chosen | 3.3 V, 5.1 V, 6.2 V, 9.1 V, 12.0 V |
| Stands for good | 1.3 W |
| Way round | matters |

### What ends it

- More heat than 1.3 W for a few seconds
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- A Zener diode holds 5 V: The resistor drops what is too much, the diode takes what the load leaves. Good for a few milliamperes.

## Main uses

- Used by hand, as described above.

## Related

[Junction die](../materials/junction_die.md), [Donor material](../materials/donor_material.md), [Component leads](../materials/component_lead.md), [Clear glass](../materials/electronic_glass.md)

[All electronic components](README.md)
