# Assembly language of the E8

`scripts/electronics/assembler.gd` turns text into bytes. Nothing in it runs anything.

```
; a comment
LIMIT = 200             ; a name for a number
start:  LDA #LIMIT      ; a number
        ADD count       ; what stands at an address
        ADD table,X     ; an address and the index
        ADD B           ; a register
        OUT 3           ; a port, 0 to 15
        JNZ start
table:  .byte 1, 2, "text", 0
count = 0x800           ; the first place in data memory
```

| Written | Means |
|---|---|
| `200`, `0xC8`, `0b11001000`, `'A'` | the same kind of number in four ways |
| `<name`, `>name` | low and high byte of an address |
| `name:` | this place in the program |
| `name = 5` | a number, given once |
| `.org 0x100` | go on at this address |
| `.byte`, `.word` | bytes; addresses, low byte first |
| `.space 16` | leave room |

- Capital and small letters are the same in instructions, not in names. A name must not be a register: `a`, `b`, `x`.
- After `CMP`, `JC` jumps when A is less, `JNC` when it is equal or more, `JZ` when equal.
- A program has room for 1024 bytes in a microcontroller and for what is fitted in a computer. Text up to 32 768 characters.
- Every line that is not understood is reported with its number and the reason. A program with a mistake is not loaded.

Programs to begin with are on the page of every machine that can be programmed: blink, tell the readings, keep a tank full, stop at a limit, watch a boiler, hold a speed, timed run, count pieces, four limits; for a computer write a line, add two numbers, count to a limit, echo keys, show measurements. `test_every_program_in_the_book_is_right` assembles all of them.

Instructions: [INSTRUCTION_SET_REFERENCE](INSTRUCTION_SET_REFERENCE.md).
