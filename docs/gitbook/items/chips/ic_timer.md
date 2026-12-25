# Timer chip

Sets OUT when TR falls below a third of the supply, resets it when TH rises above two thirds; DIS empties the capacitor. A delay, a pulse or a clock, as you wire it.

| | |
|---|---|
| Identifier | `ic_timer` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 10 [NPN transistor](../components/npn_transistor.md), 5 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Timer chip](../chips/ic_timer.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Timer chip](../chips/ic_timer.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 GND, 2 TR, 3 OUT, 4 RS, 5 NC, 6 TH, 7 DIS, 8 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
low=NOT(tr)  off=NOT(RS)  s=AND(low,RS)  over=AND(th,tr)  r=OR(over,off)  q=SR(s,r)  OUT=BUF(q)
z=ZERO()  n=NOT(q)  DIS=TRI(z,n)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Clock from a timer chip: The capacitor fills over both resistors and empties over one. The chip turns round at one and at two thirds of the supply: 1.4 / ((Ra + 2 Rb) C) times a second.

## Main uses

- Goes into: [Adjustable clock](../chips/clock_module.md), [Frequency counter](../electronics/frequency_counter.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Adjustable clock](../chips/clock_module.md), [Frequency counter](../electronics/frequency_counter.md)

[All integrated circuits](README.md)
