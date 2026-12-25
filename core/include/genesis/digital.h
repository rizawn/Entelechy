/*
 * genesis/digital.h - Entelechy logic: gates and memories, event by event (C17).
 *
 * Four values: low, high, unknown, and high impedance (nobody drives the net). Two that drive
 * against each other give unknown and are counted as a conflict. A gate answers after its delay,
 * which is at least one nanosecond, so no loop can run without time passing. The number of events
 * in one call is bounded; what swings for ever ends with DIG_RESTLESS instead of a frozen game.
 *
 * A packaged circuit is a list of these gates, not a rule of its own: a counter counts because its
 * flip-flops do. dig_circuit is only read and can be shared, what a circuit remembers is one byte per gate.
 * Not re-entrant: the work space is static. No allocation, no I/O.
 */
#ifndef GENESIS_DIGITAL_H
#define GENESIS_DIGITAL_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define DIG_MAX_NETS 8192
#define DIG_MAX_GATES 8192
#define DIG_MAX_PINS 32768
#define DIG_MAX_INPUTS 8

enum { DIG_L = 0, DIG_H = 1, DIG_X = 2, DIG_Z = 3 };

typedef enum dig_status {
    DIG_OK = 0,
    DIG_ERR_SIZE = 1,
    DIG_ERR_VALUE = 2,
    DIG_RESTLESS = 3 /* the budget of events ran out before the time did */
} dig_status;

/* One output each. Clocks count when they rise. Resets work at once, when high. */
typedef enum dig_kind {
    DIG_BUF = 0,
    DIG_NOT = 1,
    DIG_AND = 2, /* 2 to 8 inputs, as the next five */
    DIG_OR = 3,
    DIG_NAND = 4,
    DIG_NOR = 5,
    DIG_XOR = 6, /* odd number of highs */
    DIG_XNOR = 7,
    DIG_TRI = 8,    /* data enable: drives only when enabled */
    DIG_MUX = 9,    /* a b select: a when select is low */
    DIG_SR = 10,    /* set reset: both high is unknown */
    DIG_LATCH = 11, /* data enable: open while enable is high */
    DIG_DFF = 12,   /* data clock [reset] */
    DIG_JK = 13,    /* j k clock [reset] */
    DIG_TFF = 14,   /* toggle clock [reset] */
    DIG_ONE = 15,   /* no input, always high */
    DIG_ZERO = 16,
    DIG_KINDS = 17
} dig_kind;

typedef struct dig_gate {
    int32_t kind;
    int32_t first, count; /* its inputs in dig_circuit.pins */
    int32_t out;
    int32_t delay; /* ns, 1 to 1000000 */
} dig_gate;

typedef struct dig_circuit {
    const dig_gate *gates;
    const int32_t *pins; /* nets */
    int32_t gate_count, pin_count, nets;
} dig_circuit;

typedef struct dig_result {
    int32_t events;    /* outputs that changed */
    int32_t conflicts; /* nets driven high and low at the end */
    int64_t ns;        /* time used until it came to rest, or all of it */
} dig_result;

/* Bits 0-1 what it drives, 2-3 what it remembers, 4-5 the last clear level of its clock. */
#define DIG_NEW ((uint8_t)(DIG_X | DIG_X << 2 | DIG_X << 4)) /* just switched on */

dig_status dig_check(const dig_circuit *c);

/* Runs for at most ns nanoseconds or `budget` events. outside: what comes in from outside on each net,
 * DIG_Z where nothing does. state: one byte per gate, kept from call to call. nets: out, may be NULL.
 * Every gate looks at its inputs once at the start, so a state can be stored between any two calls. */
dig_status dig_run(const dig_circuit *c, uint8_t *state, const uint8_t *outside, int64_t ns, int32_t budget,
                   uint8_t *nets, dig_result *r);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_DIGITAL_H */
