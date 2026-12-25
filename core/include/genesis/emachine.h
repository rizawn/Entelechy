/*
 * genesis/emachine.h - Entelechy motors and generators between a circuit and a shaft (C17).
 *
 * One machine at its present speed, voltage and frequency becomes a branch for genesis/circuit.h
 * and a torque line for genesis/network.h, both from the same constants, so that volts times
 * amperes less the heat of the windings is torque times speed.
 *
 *   direct current:  e = k w, torque = k i, i = (V - e) / r. Turns either way with the polarity.
 *   induction:       a branch r2 / s + jx beside a magnetising reactance; s is the slip against
 *                    the field, which turns at rated speed when the frequency is the rated one.
 *   alternator:      e and the frequency grow with speed; a synchronous reactance is behind it.
 *
 * All constants follow from the rating plate. Bearings and iron are the shaft network's affair.
 */
#ifndef GENESIS_EMACHINE_H
#define GENESIS_EMACHINE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define EMACH_HZ 50.0
#define EMACH_BREAKDOWN 2.5 /* most torque of an induction motor, in rated ones */
#define EMACH_SLIP 0.25     /* slip at which it has it; lets a motor start under its rated load */
#define EMACH_MAGNET 0.4    /* volt-amperes that magnetise it, in rated watts */
#define EMACH_XS 0.25       /* synchronous reactance of an alternator, per unit */

typedef enum emach_kind {
    EMACH_DC_MOTOR = 0,
    EMACH_INDUCTION = 1,
    EMACH_DYNAMO = 2,
    EMACH_ALTERNATOR = 3
} emach_kind;

typedef struct emach {
    int32_t kind;
    double volts, watts, omega0, eff; /* rating plate; watts at the shaft of a motor, at the wire of a generator */
    double v, hz, omega;              /* now: volts at the posts (signed for direct current), Hz, rad/s */
    double r, x, e;                   /* out: the branch. e of a dynamo or alternator is signed with the speed */
    double xm;                        /* out: magnetising reactance beside it, 0 for none */
    double t0, k;                     /* out: torque t0 - k w near the present speed */
    double made_hz;                   /* out: frequency of an alternator */
} emach;

/* Returns 0 when the plate or the state makes no sense. */
int emach_step(emach *m);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_EMACHINE_H */
