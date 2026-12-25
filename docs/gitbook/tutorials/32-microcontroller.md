# Programming a microcontroller

1. Breadboard, microcontroller, 470 ohm and a lamp at P0. VCC to plus, GND to minus.
2. Click the chip and take the program "Blink".
3. Switch on. P0 blinks once a second, P6 grows bright and dark.
4. Change `LDX #25` to `LDX #5`, load, look.
5. A potentiometer between plus and minus, its W to A0:

```
        LDA #0b01000000   ; P6 is an output
        OUT 1
loop:   IN 2              ; volts at A0
        OUT 6             ; how bright P6 is
        JMP loop
```

6. Make a circuit board of it when you like it. The program goes with the design.
