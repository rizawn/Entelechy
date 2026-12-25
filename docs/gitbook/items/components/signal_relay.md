# Signal relay 12 V

12 V, 40 milliamperes: one transistor can work it. Leads 11 to 14, at rest to 12, 2 A. Put a diode across its coil.

| | |
|---|---|
| Identifier | `signal_relay` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Electromagnet](../materials/electromagnet.md), 1 [Contact set](../materials/contact_tip.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 1 [Signal relay 12 V](../components/signal_relay.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 1 [Electromagnet](../materials/electromagnet.md), 1 [Contact set](../materials/contact_tip.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Signal relay 12 V](../components/signal_relay.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Electromagnet](../materials/electromagnet.md), 1 [Contact set](../materials/contact_tip.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Signal relay 12 V](../components/signal_relay.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | relay |
| Pins | 1 A1, 2 11, 3 12, 4 14, 5 NC, 6 A2 |
| Behaviour | A coil that moves a contact. The contact knows nothing of the coil's circuit. |
| Current, at most | 2 A |
| Voltage, at most | 14 V |

### What ends it

- More than 2 A
- More than 14 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- A chip works a relay: The coil takes more than a chip can give and kicks back when it is switched off: a transistor carries it, a diode catches the kick.

## Main uses

- Used by hand, as described above.

## Related

[Electromagnet](../materials/electromagnet.md), [Contact set](../materials/contact_tip.md), [Lead frame](../materials/lead_frame.md), [Moulding resin](../materials/moulding_resin.md)

[All electronic components](README.md)
