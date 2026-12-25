# First assembly program

Type this at the computer, page "Program":

```
        LDA #0
loop:   STA n
        ADD #'0'      ; the sign of a figure
        OUT 15
        LDA n
        INC
        CMP #10
        JNZ loop
        HLT
n = 0x800
```

1. "Load it". A mistake is shown with its line.
2. Switch on: 0123456789.
3. **Slower:** `IN 14` reads hundredths of a second. The program "Count to a limit" shows how to wait.
4. **Backwards:** begin with 9, use `DEC` and stop when the N flag comes: `JNN loop`.
5. Take `HLT` out and see what happens: the machine runs into bytes that are no program and stops by itself, with the reason.
