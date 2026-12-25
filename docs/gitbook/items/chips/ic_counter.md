# Counter chip

0 to 15, or from where LD puts it. CO is high at 15: lead it to EN of the next. With LD it is a program counter.

| | |
|---|---|
| Identifier | `ic_counter` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 32 [NPN transistor](../components/npn_transistor.md), 16 [Carbon resistor](../components/carbon_resistor.md), 2 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Counter chip](../chips/ic_counter.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Counter chip](../chips/ic_counter.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 C, 2 R, 3 EN, 4 LD, 5 D0, 6 D1, 7 D2, 8 GND, 9 D3, 10 CO, 11 Q3, 12 Q2, 13 Q1, 14 Q0, 15 NC, 16 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
t1=AND(EN,Q0)  t2=AND(EN,Q0,Q1)  t3=AND(EN,Q0,Q1,Q2)  CO=AND(EN,Q0,Q1,Q2,Q3)  x0=XOR(Q0,EN)
x1=XOR(Q1,t1)  x2=XOR(Q2,t2)  x3=XOR(Q3,t3)  m0=MUX(x0,D0,LD)  m1=MUX(x1,D1,LD)  m2=MUX(x2,D2,LD)
m3=MUX(x3,D3,LD)  Q0=DFF(m0,C,R)  Q1=DFF(m1,C,R)  Q2=DFF(m2,C,R)  Q3=DFF(m3,C,R)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Logic analyzer](../electronics/logic_analyzer.md), [Wafer tester](../manufacturing/chip_tester.md), [Counter module](../electronics/plc_counter.md), [Stepper drive](../materials/stepper_drive.md), [Large display](../materials/large_display.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Logic analyzer](../electronics/logic_analyzer.md), [Wafer tester](../manufacturing/chip_tester.md), [Counter module](../electronics/plc_counter.md), [Stepper drive](../materials/stepper_drive.md) and 1 more

[All integrated circuits](README.md)
