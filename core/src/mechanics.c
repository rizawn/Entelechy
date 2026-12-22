/* mechanics.c - see genesis/mechanics.h for units and the model. Pure C17. */
#include "genesis/mechanics.h"

#include <math.h>
#include <stddef.h>

/* Portable finite check: NaN and +-Inf both fail (x - x is NaN for them). */
static bool is_finite_d(double x)
{
    return x - x == 0.0;
}

/* ---- Crusher -------------------------------------------------------------- */

mech_status mech_crusher_check(const mech_crusher *state)
{
    if (state == NULL) {
        return MECH_ERR_NULL;
    }
    if (state->tick < 0 || state->progress < 0 || state->progress >= MECH_CRUSH_FULL ||
        state->completed < 0 || state->stalled_ticks < 0 ||
        state->stalled_ticks > state->tick || state->tick > INT64_MAX / 4 ||
        state->completed > INT64_MAX / 4) {
        return MECH_ERR_STATE;
    }
    return MECH_OK;
}

mech_status mech_crusher_step(mech_crusher *state, double rpm, int64_t ticks)
{
    const mech_status st = mech_crusher_check(state);
    if (st != MECH_OK) {
        return st;
    }
    if (!is_finite_d(rpm) || fabs(rpm) > MECH_MAX_RPM) {
        return MECH_ERR_RPM;
    }
    if (ticks < 0 || ticks > MECH_MAX_TICKS_PER_STEP) {
        return MECH_ERR_TICKS;
    }
    if (ticks == 0) {
        return MECH_OK;
    }

    const int64_t mrpm = (int64_t)llround(fabs(rpm) * 1000.0);
    if (mrpm < MECH_CRUSH_MIN_MRPM) {
        state->tick += ticks;
        state->stalled_ticks += ticks;
        return MECH_OK;
    }
    /* |mrpm| <= 1e9, ticks <= 216000: increment <= 1.1e15, no overflow. */
    const int64_t total = state->progress + mrpm * MECH_CRUSH_PER_TICK_PER_MRPM * ticks;
    state->completed += total / MECH_CRUSH_FULL;
    state->progress = total % MECH_CRUSH_FULL;
    state->tick += ticks;
    state->stalled_ticks = 0;
    return MECH_OK;
}
