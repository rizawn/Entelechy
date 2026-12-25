/*
 * genesis/fluid.h - Entelechy oil and compressed air (C17).
 *
 * One circuit of pipes at one height. A node is a stretch of pipe with one pressure, a part lets something
 * through between two nodes or turns it into movement. Both media follow one rule: a litre at pressure p holds
 * 1 + p / K litres of it at rest. For air K is the pressure of the atmosphere (constant temperature), for oil it is
 * how stiff oil and hoses are. So what goes in, stays in or comes out is counted once and the sums close.
 *
 * GAME ABSTRACTION, not engineering data: no temperature in the pressures, no waves in the pipes, no friction that
 * depends on the oil. Nothing here may be used to size real equipment.
 * Units: SI. Pressures are above the atmosphere, amounts and flows are litres at rest (in cubic metres).
 * No allocation, no global state.
 */
#ifndef GENESIS_FLUID_H
#define GENESIS_FLUID_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define FL_MAX_NODES 64
#define FL_MAX_PARTS 160
#define FL_ATM 101325.0
#define FL_OIL_STIFF 4.0e8

typedef enum fl_kind {
    FL_PUMP = 0,    /* a to b. p: m3/s, Pa at which it stands, efficiency, most W. in: share of speed.
                       With air it is a compressor */
    FL_LINE = 1,    /* both ways. p: k. in: opening. Oil: m3/s = k * sqrt(dp). Air: k * sqrt(P2 * dp), choked */
    FL_CHECK = 2,   /* only a to b. p: k */
    FL_RELIEF = 3,  /* a to b above a pressure. p: Pa, m3/s per Pa above it */
    FL_REDUCER = 4, /* a to b while b is below a pressure. p: Pa, k, Pa of droop */
    FL_FLOW = 5,    /* a to b no more than a flow, freely back. p: m3/s, k */
    FL_STORE = 6,   /* oil against gas in a bladder, at a. p: m3 of gas, Pa absolute when empty. x: m3 of oil */
    FL_CYLINDER = 7,/* a pushes out, b pulls in. p: m2 at a, m2 at b, m of stroke, N against going out, N per m of
                       spring, m where the work is met, N it resists with (negative: a wall), m it gives way.
                       x: m out */
    FL_MOTOR = 8,   /* a to b. p: m3 per rad, efficiency, N*m of load, N*m*s of load, most rad/s,
                       1 = turned by its shaft at `in` rad/s, then work is what it gives to the shaft */
    FL_LEAK = 9     /* a to the floor. p: k */
} fl_kind;

enum { FL_AT_REST = 1, FL_AT_END = 2, FL_TOUCHES = 4, FL_STUCK = 8, FL_DRY = 16 };

typedef struct fl_part {
    int32_t kind, a, b;
    double p[8];
    double in;    /* what it is told */
    double x;     /* state, kept from step to step */
    double q;     /* out: m3/s at rest through it, mean of the step; a cylinder: into a */
    double v;     /* out: m/s or rad/s */
    double force; /* out: N or N*m at the rod or shaft */
    double work;  /* out: J given away; what a pump took from its shaft is negative */
    double heat;  /* out: J lost in it */
    int32_t flags;
} fl_part;

typedef struct fl_circuit {
    int32_t air, nodes, parts;
    double p[FL_MAX_NODES];   /* Pa; node 0 is the tank or the open air and stays 0 */
    double vol[FL_MAX_NODES]; /* m3 of pipe, without the chambers of cylinders */
    double tank;              /* m3 of oil in the tank; air: what was let out less what was drawn in */
    double dry;               /* m3 below which a pump draws nothing */
    double lost;              /* m3, sum of what leaked away */
    double err;               /* out: largest m3/s that did not add up in the last solution */
    fl_part part[FL_MAX_PARTS];
} fl_circuit;

/* One step of dt seconds in `parts_of_it` equal pieces. 0 when the circuit is not valid; it is not changed then. */
int32_t fl_step(fl_circuit *c, double dt, int32_t pieces);

/* m3 at rest in pipes, chambers and bladders, without the tank. A chamber open to the tank counts as well. */
double fl_content(const fl_circuit *c);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_FLUID_H */
