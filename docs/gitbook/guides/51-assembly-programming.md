# Assembly programming

One line, one instruction. `;` begins a comment.

```
LIMIT = 21            ; a name for a number
        LDA #0        ; # a number
loop:   STA n         ; no #: what stands at this address
        INC
        CMP #LIMIT
        JNZ loop      ; not equal: again
        HLT
n = 0x800             ; the first place in data memory
```

| Group | Instructions |
|---|---|
| Load, store | LDA LDB LDX STA STB STX, TAB TBA TAX TXA |
| Count | ADD ADC SUB SBC INC DEC INX DEX CMP CPX |
| Bits | AND OR XOR NOT SHL SHR ROL ROR |
| Go on elsewhere | JMP JZ JNZ JC JNC JN JNN, JSR RET |
| Stack | PSH PUL PSX PLX |
| Outside | IN OUT |
| Rest | NOP HLT WAI EI DI RTI |

- After `CMP`: `JZ` equal, `JC` less, `JNC` equal or more.
- `LDA text,X` reads from a list.
- `.byte 1, 2, "text", 0` puts bytes into the program, `.word`, `.space` and `.org` as usual.
- Names of one letter that are registers (`a`, `b`, `x`) are not allowed.

**Ports of a computer:** 15 screen and keys, 14 timer, 12 and 13 data cable.

**Write to the screen:** `LDA #'H'` and `OUT 15`. 10 begins a new line, 12 clears.

The assembler says the line of every mistake and loads nothing until there is none. Programs to begin with are behind "Take a program ...".
