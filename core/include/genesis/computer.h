/*
 * genesis/computer.h - Entelechy E8, the computer a player builds (C17).
 *
 * An invented machine, small enough to be understood whole. Eight bits of data, twelve of address.
 *
 *   A B X       eight-bit registers: accumulator, second operand, index
 *   PC SP       twelve bits; the stack grows down from the end of the memory that is fitted
 *   Z N C       zero, negative (bit 7), carry. After SUB, SBC and CMP, C means "there was a borrow", so below
 *   IR MAR      the last instruction and the last address, for looking at
 *
 *   000 to 7FF  program memory (ROM), as much as is fitted. Writing to it stops the machine
 *   800 to FFF  data memory (RAM), as much as is fitted, 00 after switching on
 *
 * An instruction is 1 to 3 bytes: what to do, then a number or a port, or an address with its low byte
 * first. It takes one clock for every byte fetched, one for every byte of memory touched, one to do it.
 *
 * A program can touch nothing but these two memories and sixteen ports. The clocks of one call are bounded.
 * One struct for each machine, no global state, no allocation, no I/O.
 */
#ifndef GENESIS_COMPUTER_H
#define GENESIS_COMPUTER_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define E8_ROM 2048
#define E8_RAM 2048
#define E8_PORTS 16
#define E8_QUEUE 64

enum { E8_Z = 1, E8_N = 2, E8_C = 4 };

/* Why it stands still. */
typedef enum e8_stop {
    E8_RUNS = 0,
    E8_HALTED = 1,     /* HLT */
    E8_NO_CODE = 2,    /* an instruction that does not exist */
    E8_NO_MEMORY = 3,  /* an address where nothing is fitted */
    E8_ROM_WRITE = 4,
    E8_STACK = 5       /* more put on the stack than fits, or more taken than was put */
} e8_stop;

/* Ports. The others are plain: IN reads what is outside, OUT holds its value for the outside. */
enum {
    E8_LINK = 12,      /* IN: next byte from the line, 0 when none; OUT: send a byte */
    E8_LINK_STATE = 13, /* IN: bytes waiting; OUT: whom to send to */
    E8_TIMER = 14,     /* IN: hundredths of a second since the start, turning over at 256; OUT: interrupt every n, 0 never */
    E8_CONSOLE = 15    /* IN: next key, 0 when none; OUT: write a character */
};

typedef struct e8_queue {
    uint8_t at[E8_QUEUE];
    int32_t count; /* what does not fit any more is lost */
} e8_queue;

typedef struct e8 {
    uint8_t rom[E8_ROM], ram[E8_RAM];
    int32_t rom_size, ram_size; /* fitted */
    uint8_t a, b, x, flags, ir;
    uint16_t pc, sp, mar;
    uint8_t ie, waits; /* interrupts allowed; WAI sleeps until one comes */
    uint8_t line;      /* the outside asks for an interrupt */
    int32_t stop;
    uint8_t in[E8_PORTS], out[E8_PORTS];
    e8_queue keys, screen, hears, says;
    uint8_t to[E8_QUEUE]; /* whom each byte in `says` is for */
    double owed;          /* clocks left over from the last call, below 0 when one instruction ran over */
    double tick;          /* clocks since the last hundredth of a second */
    int32_t since;        /* hundredths since the last timer interrupt */
    double cycles, count; /* clocks and instructions since the start */
} e8;

/* Pulls the reset line: registers, ports and RAM are cleared, ROM and what is fitted stay. */
void e8_reset(e8 *m);

/* Runs for so many seconds at so many clocks a second, at most `most` clocks. Returns the clocks used. */
double e8_run(e8 *m, double hz, double seconds, double most);

/* One instruction, or one interrupt being taken. Returns its clocks. */
int32_t e8_step(e8 *m);

/* Bytes of an instruction, 0 when it does not exist. */
int32_t e8_length(uint8_t code);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_COMPUTER_H */
