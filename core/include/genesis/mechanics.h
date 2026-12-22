/*
 * genesis/mechanics.h - fixed-tick processing machine (crusher, sawmill). See
 * genesis/network.h for the rotating network that drives it.
 *
 * Pure C17. No Godot headers, no global mutable state, no allocation. The same inputs always
 * give the same outputs on the same build.
 *
 * UNITS
 *   rpm        revolutions per minute, signed; the direction does not matter here.
 *   tick       one fixed simulation step, 1 / MECH_TICK_HZ second.
 *   progress   integer units, MECH_CRUSH_FULL units = one piece processed.
 */
#ifndef GENESIS_MECHANICS_H
#define GENESIS_MECHANICS_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define MECH_TICK_HZ 60
#define MECH_CRUSH_FULL 72000000LL       /* progress units per piece            */
#define MECH_CRUSH_PER_TICK_PER_MRPM 5LL /* units added per tick per milli-rpm  */
#define MECH_CRUSH_MIN_MRPM 5000LL       /* below 5 rpm the machine is stalled  */
#define MECH_MAX_RPM 1000000.0
#define MECH_MAX_TICKS_PER_STEP 216000LL /* 1 hour at 60 Hz                     */

typedef enum mech_status {
    MECH_OK = 0,
    MECH_ERR_NULL = -1,
    MECH_ERR_STATE = -6, /* processing state is corrupt */
    MECH_ERR_RPM = -7,
    MECH_ERR_TICKS = -8
} mech_status;

/* ---- Crusher (fixed tick) -------------------------------------------------- */
typedef struct mech_crusher {
    int64_t tick;          /* ticks simulated so far                    */
    int64_t progress;      /* 0 .. MECH_CRUSH_FULL-1 of the current ore */
    int64_t completed;     /* ore pieces finished                       */
    int64_t stalled_ticks; /* consecutive ticks below the minimum speed */
} mech_crusher;

/* Validate a caller-supplied state. */
mech_status mech_crusher_check(const mech_crusher *state);

/*
 * Advance `ticks` fixed ticks at constant signed `rpm`. Direction is ignored
 * (|rpm| drives progress). Pure integer arithmetic after the rpm is quantised
 * to milli-rpm, so stepping N times by 1 tick equals one step of N ticks.
 * On error the state is left untouched.
 */
mech_status mech_crusher_step(mech_crusher *state, double rpm, int64_t ticks);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_MECHANICS_H */
