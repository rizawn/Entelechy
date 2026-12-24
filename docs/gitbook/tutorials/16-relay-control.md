# A motor circuit with contactor and button

Power: breaker → contactor → overload relay → motor, all with three-core cable.

Control, with control wire at 230 V from a lighting transformer:

```
230 V  L ── emergency stop 11-12 ── overload relay 95-96 ── contactor A1
230 V  N ───────────────────────────────────────────────── contactor A2
```

1. The motor starts as soon as the coil has current.
2. Hit the red button: the contactor lets go and the motor stops. Pull it out again: the motor starts.
3. Jam the shaft: the overload relay opens 95-96, and the contactor takes the motor off.

**Start and stop buttons:** lead the control current through an opening push button, then through a closing one, and wire the contactor's own contact 13-14 beside the closing one. A short push starts the motor, and it stays on because the contactor now feeds itself. After a power cut it stays off until somebody pushes again.
