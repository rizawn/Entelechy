/*
 * genesis/analog.h - Entelechy electronics: small circuits in time (C17).
 *
 * circuit.h works power networks out as a steady state. This one is for boards: direct volts that
 * change, capacitors and coils that remember, diodes and transistors that bend. Nodal analysis with
 * an unsymmetrical matrix, backward Euler in time, Newton's method for what is not linear.
 *
 * GAME ABSTRACTIONS: ideal exponential junctions at 27 C that turn into a plain resistance at high
 * current, transistors after Ebers and Moll, field-effect transistors by the square law. No junction
 * capacitance, no noise, no change with temperature. Good for understanding, not for data sheets.
 *
 * Backward Euler loses a little energy in every step and never makes any.
 * A description (ana_part) can be shared; what a circuit remembers is in ana_state, one for each part.
 * Not re-entrant: the work space is static. No allocation, no I/O.
 */
#ifndef GENESIS_ANALOG_H
#define GENESIS_ANALOG_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define ANA_MAX_NODES 512
#define ANA_MAX_PARTS 2048
#define ANA_PINS 5

typedef enum ana_status {
    ANA_OK = 0,
    ANA_ERR_SIZE = 1,
    ANA_ERR_VALUE = 2,
    ANA_UNSETTLED = 3 /* no solution was found for this step */
} ana_status;

/* Pins and values. Volts of a two-pin part are those of pin 0 against pin 1. */
typedef enum ana_kind {
    ANA_RESISTOR = 0,   /* a b      | ohm */
    ANA_CAPACITOR = 1,  /* a b      | farad, ohm in series */
    ANA_COIL = 2,       /* a b      | henry, ohm in series */
    ANA_SOURCE = 3,     /* + -      | volts, ohm inside, most ampere out (0 = no limit), peak volts of a wave on top, its Hz
                         *            (below 0: square). Takes nothing in when limited */
    ANA_CURRENT = 4,    /* a b      | ampere pushed from a to b through the part */
    ANA_DIODE = 5,      /* anode cathode | saturation A, ideality, ohm, zener volts (0 = none), light A */
    ANA_NPN = 6,        /* b c e    | saturation A, forward gain, reverse gain, ohm. Its base holds a little charge */
    ANA_PNP = 7,
    ANA_NMOS = 8,       /* g d s    | threshold V, A/V2, 1/V, gate farad */
    ANA_PMOS = 9,
    ANA_AMPLIFIER = 10, /* + - out vcc vee | gain, ohm at the output, seconds of its slowest pole */
    ANA_REGULATOR = 11, /* in ground out   | volts, volts it needs above that, ohm, most ampere, own ampere */
    ANA_TRAFO = 12,     /* a b c d  | volts cd per volt ab, ohm seen from cd. Ideal: give it a coil across ab */
    ANA_KINDS = 13
} ana_kind;

typedef struct ana_part {
    int32_t kind;
    int32_t n[ANA_PINS];
    double p[ANA_PINS];
} ana_part;

typedef struct ana_state {
    double x; /* volts of a capacitor or gate, ampere of a coil, inner volts of an amplifier, phase of a source */
} ana_state;

typedef struct ana_flow {
    double i[ANA_PINS]; /* A into each pin */
    double w;           /* watts going in; what a coil or capacitor stores is counted here too */
} ana_flow;

int ana_pins(int32_t kind);

/* Checks a circuit and sorts its nodes. The next calls work on it until ana_open is called again; `p`
 * must stay where it is. Values may change in between, kinds and pins may not. */
ana_status ana_open(const ana_part *p, int32_t parts, int32_t nodes);

/* One step of dt seconds from state s. v: in, a first guess (the volts before); out, volts of every node
 * against the lowest node of its island. Neither s nor v changes when the answer is not ANA_OK. */
ana_status ana_solve(const ana_state *s, double *v, double dt);

/* The same, but gives up after so many rounds. An answer that exists is nearly always there after five; who can
 * take a shorter step instead gains by not waiting for the rest. */
ana_status ana_try(const ana_state *s, double *v, double dt, int32_t rounds);

/* How far the step would carry what remembers: the biggest change of volts (coils: of their volts of
 * resistance or a volt per ampere, whichever is less). */
double ana_change(const ana_state *s, const double *v, double dt);

/* Takes the step over into s and tells what flowed. f may be NULL. */
void ana_commit(ana_state *s, const double *v, double dt, ana_flow *f);

/* Lowest node joined with this one by parts. */
int32_t ana_island(int32_t node);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_ANALOG_H */
