/* mechanics.c - see genesis/mechanics.h for units and the model. Pure C17. */
#include "genesis/mechanics.h"

#include <math.h>
#include <stddef.h>

#define MECH_TWO_PI 6.283185307179586476925286766559

/* Portable finite check: NaN and +-Inf both fail (x - x is NaN for them). */
static bool is_finite_d(double x)
{
    return x - x == 0.0;
}

static const mech_sample k_zero_sample = {0.0, 0.0, 0.0, false};

/* ---- Chain sampling ------------------------------------------------------- */

mech_status mech_sample_chain(int64_t shafts, int64_t gears, double load_nm,
                              bool driven, mech_sample *out)
{
    if (out == NULL) {
        return MECH_ERR_NULL;
    }
    *out = k_zero_sample;

    if (shafts < 1 || shafts > MECH_MAX_SHAFTS) {
        return MECH_ERR_SHAFTS;
    }
    if (gears < 0 || gears > MECH_MAX_GEARS || (gears % 2) != 0) {
        return MECH_ERR_GEARS;
    }
    if (!is_finite_d(load_nm) || load_nm < 0.0 || load_nm > MECH_MAX_LOAD_NM) {
        return MECH_ERR_LOAD;
    }
    const int pairs = (int)(gears / 2);
    if (shafts < (int64_t)pairs + 1) {
        return MECH_ERR_TOPOLOGY; /* every mesh needs a shaft on each side */
    }
    if (!driven) {
        return MECH_OK; /* valid chain, nothing turning */
    }

    /* Exact powers of two for speed; repeated multiply (no pow) for efficiency
     * so the result does not depend on the C library's pow(). */
    const double ratio = ldexp(1.0, pairs);
    double efficiency = 1.0;
    for (int i = 0; i < pairs; ++i) {
        efficiency *= MECH_MESH_EFFICIENCY;
    }
    const double friction = (double)shafts * MECH_SHAFT_FRICTION_NM;
    const double reflected = load_nm / (ratio * efficiency) + friction;

    if (reflected > MECH_CRANK_MAX_TORQUE_NM) {
        /* Stalled: the crank holds, the output does not move. */
        out->rpm = 0.0;
        out->torque_nm = (MECH_CRANK_MAX_TORQUE_NM - friction) * ratio * efficiency;
        out->power_w = 0.0;
        out->stalled = true;
        return MECH_OK;
    }

    const double sign = ((pairs % 2) == 0) ? 1.0 : -1.0;
    out->rpm = sign * MECH_INPUT_RPM / ratio;
    out->torque_nm = load_nm;
    out->power_w = fabs(out->rpm) * MECH_TWO_PI / 60.0 * load_nm;
    out->stalled = false;
    return MECH_OK;
}

/* ---- Network validation --------------------------------------------------- */

mech_status mech_validate_network(const int32_t *kinds, int64_t count,
                                  mech_network_info *info)
{
    if (info == NULL) {
        return MECH_ERR_NULL;
    }
    info->shafts = 0;
    info->gears = 0;
    info->error_index = -1;
    if (kinds == NULL) {
        return MECH_ERR_NULL;
    }
    if (count < 3 || count > MECH_MAX_NETWORK_NODES) {
        return MECH_ERR_NODE_COUNT;
    }

    int32_t shafts = 0;
    int32_t gears = 0;
    for (int64_t i = 0; i < count; ++i) {
        const int32_t k = kinds[i];
        if (k < MECH_NODE_CRANK || k > MECH_NODE_CRUSHER) {
            info->error_index = (int32_t)i;
            return MECH_ERR_NODE_KIND;
        }
        if (k == MECH_NODE_CRANK && i != 0) {
            info->error_index = (int32_t)i;
            return MECH_ERR_MULTIPLE_ENDS;
        }
        if (k == MECH_NODE_CRUSHER && i != count - 1) {
            info->error_index = (int32_t)i;
            return MECH_ERR_MULTIPLE_ENDS;
        }
        if (k == MECH_NODE_SHAFT) {
            ++shafts;
        } else if (k == MECH_NODE_GEAR) {
            ++gears;
        }
    }
    if (kinds[0] != MECH_NODE_CRANK) {
        info->error_index = 0;
        return MECH_ERR_NO_CRANK;
    }
    if (kinds[count - 1] != MECH_NODE_CRUSHER) {
        info->error_index = (int32_t)(count - 1);
        return MECH_ERR_NO_CRUSHER;
    }

    /* Gears: only as exact pairs, bracketed by shafts. */
    int64_t i = 1;
    while (i < count - 1) {
        if (kinds[i] != MECH_NODE_GEAR) {
            ++i;
            continue;
        }
        if (kinds[i - 1] != MECH_NODE_SHAFT) {
            info->error_index = (int32_t)i;
            return (kinds[i - 1] == MECH_NODE_CRANK) ? MECH_ERR_GEAR_AT_END
                                                     : MECH_ERR_GEAR_PAIRING;
        }
        if (kinds[i + 1] != MECH_NODE_GEAR) {
            info->error_index = (int32_t)i;
            return MECH_ERR_GEAR_PAIRING;
        }
        if (i + 2 >= count || kinds[i + 2] != MECH_NODE_SHAFT) {
            info->error_index = (int32_t)(i + 1);
            return (i + 2 < count && kinds[i + 2] == MECH_NODE_GEAR)
                       ? MECH_ERR_GEAR_PAIRING
                       : MECH_ERR_GEAR_AT_END;
        }
        i += 2;
    }
    if (shafts < 1) {
        info->error_index = -1;
        return MECH_ERR_NO_SHAFT;
    }
    if (shafts > MECH_MAX_SHAFTS) {
        return MECH_ERR_SHAFTS;
    }
    if (gears > MECH_MAX_GEARS) {
        return MECH_ERR_GEARS;
    }
    info->shafts = shafts;
    info->gears = gears;
    return MECH_OK;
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
