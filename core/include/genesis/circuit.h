/*
 * genesis/circuit.h - Entelechy electric circuits (C17).
 *
 * Steady state of a network of terminals. Direct current is the case where every x and every
 * imaginary part is 0. Alternating current is solved as phasors: RMS volts and amperes at one
 * frequency for everything that is joined by wire or by a transformer. No transients.
 *
 * Every two-terminal part is one branch: an electromotive force e behind an impedance r + jx.
 *   resistor, lamp, wire, closed contact: e = 0      open contact: both ends at one node
 *   inductor: x > 0     capacitor: x < 0             generator, battery, motor: e != 0
 * Amperes are counted from a to b THROUGH the branch, so a source that supplies has a negative
 * share along e. By Tellegen's theorem the watts of all e equal the watts of all r.
 *
 * Nodal analysis, one node of each island at 0 V, sparse elimination in order of least degree.
 * Not re-entrant: the work space is static. No allocation, no I/O.
 */
#ifndef GENESIS_CIRCUIT_H
#define GENESIS_CIRCUIT_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define CIRC_MAX_NODES 12288
#define CIRC_MAX_BRANCHES 16384
#define CIRC_MAX_TRAFOS 512
#define CIRC_MIN_OHM 1e-5

typedef enum circ_status {
    CIRC_OK = 0,
    CIRC_ERR_SIZE = 1,
    CIRC_ERR_VALUE = 2,
    CIRC_ERR_SINGULAR = 3,
    CIRC_UNSETTLED = 4 /* solved, but the current limits did not come to rest */
} circ_status;

typedef struct circ_node {
    double re, im;  /* out, V against the lowest node of the island */
    int32_t island; /* out, lowest node joined by wire. A transformer separates islands. */
} circ_node;

typedef struct circ_branch {
    int32_t a, b;
    double r, x;           /* ohm, r >= CIRC_MIN_OHM */
    double e_re, e_im;     /* V, raises a above b */
    double most, most_in;  /* A it can supply, A it can take in; < 0 for no limit */
    double i_re, i_im;     /* out, A from a to b through the branch */
    int32_t limited;       /* out, 1 held at most, -1 held at most_in */
} circ_branch;

/* Switched off when a == b and c == d. Volts of c-d are ratio times those of a-b, less the drop over r + jx seen from c-d. */
typedef struct circ_trafo {
    int32_t a, b, c, d;
    double ratio, r, x;
    double i_re, i_im; /* out, A leaving at c; ratio times as much enters at a */
} circ_trafo;

circ_status circ_solve(circ_node *n, int32_t nodes, circ_branch *w, int32_t branches,
                       circ_trafo *t, int32_t trafos);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_CIRCUIT_H */
