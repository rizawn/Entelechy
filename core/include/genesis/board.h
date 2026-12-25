/*
 * genesis/board.h - Entelechy circuit boards: analog.h and digital.h on one board (C17).
 *
 * A chip is a list of gates with pins on the board. It reads real volts at its inputs, as a share of
 * its own supply, and drives its outputs through a resistance from that same supply. So it works only
 * where it is fed, a loose input is neither high nor low, and an output that is loaded too much sags.
 *
 * Time moves in steps that fit what happens: long when nothing changes, short at an edge. The number of
 * solutions in one call is bounded; `done` tells how many seconds were reached.
 * Not re-entrant: the work space is static. No allocation, no I/O.
 */
#ifndef GENESIS_BOARD_H
#define GENESIS_BOARD_H

#include "genesis/analog.h"
#include "genesis/digital.h"

#ifdef __cplusplus
extern "C" {
#endif

#define BRD_MAX_CHIPS 128
#define BRD_MAX_PINS 1024
#define BRD_MAX_CLOCKS 32
#define BRD_MAX_PROBES 8

typedef enum brd_status {
    BRD_OK = 0,
    BRD_ERR_SIZE = 1,
    BRD_ERR_VALUE = 2,
    BRD_UNSETTLED = 3, /* no solution: impossible circuit */
    BRD_BEHIND = 4,    /* the budget ran out before the time */
    BRD_RESTLESS = 5   /* chips drive each other in a circle without rest */
} brd_status;

typedef struct brd_pin {
    int32_t node, net;
    double low, high; /* inputs: share of the supply up to which it is low, from which it is high */
    int32_t hold;     /* inputs: keeps its last level in between (Schmitt trigger) */
} brd_pin;

typedef struct brd_chip {
    int32_t vcc, gnd;
    int32_t in, ins, out, outs; /* ranges of brd_circuit.pins */
    int32_t gate, gates;        /* range of logic.gates */
    double least;               /* V, below it forgets everything */
    double ohm;                 /* of its outputs */
    double idle;                /* siemens between its supply pins */
    double joule;               /* for each output that changes */
} brd_chip;

/* Switches its net at a steady pace while its chip is fed. */
typedef struct brd_clock {
    int32_t chip, net;
    double hz;
} brd_clock;

typedef struct brd_circuit {
    const ana_part *parts;
    const brd_chip *chips;
    const brd_pin *pins;
    const brd_clock *clocks;
    dig_circuit logic;
    int32_t part_count, chip_count, pin_count, clock_count, nodes;
} brd_circuit;

/* What a board remembers. The caller owns the arrays; a new board starts with brd_new. */
typedef struct brd_state {
    ana_state *part;  /* part_count */
    double *volts;    /* nodes */
    uint8_t *gate;    /* logic.gate_count */
    uint8_t *level;   /* pin_count: inputs as read, outputs as driven */
    double *phase;    /* clock_count, 0 to 1; high in the second half */
    double *debt;     /* chip_count, joules of switching not yet drawn */
    double step;      /* s */
} brd_state;

typedef struct brd_part {
    double volts, amps; /* mean of pin 0 against pin 1, mean into pin 0 */
    double peak;        /* biggest ampere into any pin */
    double joules;      /* taken in */
    double rms;         /* V, pin 0 against pin 1 */
} brd_part;

typedef struct brd_result {
    double done;     /* s */
    int32_t solves;
    int32_t steps;
    int32_t switched; /* outputs of chips that changed */
} brd_result;

void brd_new(const brd_circuit *c, brd_state *s);

/* part: part_count entries, chip: chip_count joules taken by each chip; both may be NULL.
 * trace: samples * probe_count volts at even distances over `seconds`, probes are nodes; may be NULL. */
brd_status brd_run(const brd_circuit *c, brd_state *s, double seconds, int32_t budget, brd_part *part,
                   double *chip, const int32_t *probes, int32_t probe_count, double *trace, int32_t samples,
                   brd_result *r);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_BOARD_H */
