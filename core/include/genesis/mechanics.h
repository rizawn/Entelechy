/*
 * genesis/mechanics.h - Entelechy fixed-step mechanics core (milestone 0.1.5).
 *
 * Pure C17. No Godot headers, no global mutable state, no allocation.
 * Every function is a pure function of its arguments (the crusher mutates
 * only the state struct that the caller owns). The same inputs always give
 * the same outputs on the same build.
 *
 * UNITS
 *   rpm        revolutions per minute. Signed: + = same rotation direction as
 *              the crank, - = opposite.
 *   torque     newton metres (N*m).
 *   power      watts (W) = |rpm| * 2*pi / 60 * torque.
 *   load       N*m of resisting torque demanded at the LAST shaft of the chain.
 *   tick       one fixed simulation step, 1 / MECH_TICK_HZ second.
 *   progress   integer units, MECH_CRUSH_FULL units = one ore piece crushed.
 *
 * MODEL (ADR 002)
 *   - A driven crank turns at MECH_INPUT_RPM.
 *   - A gear pair (two meshed gears) halves speed, doubles torque and reverses
 *     direction. `gears` counts single gears, so pairs = gears / 2; an odd
 *     count is invalid.
 *   - Each mesh loses (1 - MECH_MESH_EFFICIENCY) of the power it carries.
 *   - Each shaft adds MECH_SHAFT_FRICTION_NM of friction, referred to the crank.
 *   - The crank can deliver at most MECH_CRANK_MAX_TORQUE_NM. If the reflected
 *     resistance exceeds it, the chain is stalled: speed 0, power 0.
 */
#ifndef GENESIS_MECHANICS_H
#define GENESIS_MECHANICS_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* ---- Constants ------------------------------------------------------------ */
#define MECH_TICK_HZ 60
#define MECH_INPUT_RPM 60.0
#define MECH_CRANK_MAX_TORQUE_NM 40.0
#define MECH_SHAFT_FRICTION_NM 0.05
#define MECH_MESH_EFFICIENCY 0.95
#define MECH_MAX_SHAFTS 64
#define MECH_MAX_GEARS 64
#define MECH_MAX_LOAD_NM 1000000.0
#define MECH_MAX_NETWORK_NODES 256

#define MECH_CRUSH_FULL 72000000LL      /* progress units per ore piece        */
#define MECH_CRUSH_PER_TICK_PER_MRPM 5LL /* units added per tick per milli-rpm  */
#define MECH_CRUSH_MIN_MRPM 5000LL      /* below 5 rpm the crusher is stalled  */
#define MECH_MAX_RPM 1000000.0
#define MECH_MAX_TICKS_PER_STEP 216000LL /* 1 hour at 60 Hz                     */

/* ---- Status codes --------------------------------------------------------- */
typedef enum mech_status {
    MECH_OK = 0,
    MECH_ERR_NULL = -1,
    MECH_ERR_SHAFTS = -2,
    MECH_ERR_GEARS = -3,
    MECH_ERR_LOAD = -4,
    MECH_ERR_TOPOLOGY = -5, /* counts are not physically consistent */
    MECH_ERR_STATE = -6,    /* crusher state is corrupt              */
    MECH_ERR_RPM = -7,
    MECH_ERR_TICKS = -8,
    MECH_ERR_NODE_KIND = -10,
    MECH_ERR_NODE_COUNT = -11,
    MECH_ERR_NO_CRANK = -12,
    MECH_ERR_NO_CRUSHER = -13,
    MECH_ERR_MULTIPLE_ENDS = -14,
    MECH_ERR_GEAR_PAIRING = -15,
    MECH_ERR_GEAR_AT_END = -16,
    MECH_ERR_NO_SHAFT = -17
} mech_status;

/* ---- Chain sampling ------------------------------------------------------- */
typedef struct mech_sample {
    double rpm;       /* signed output speed at the last shaft          */
    double torque_nm; /* torque delivered at the last shaft             */
    double power_w;   /* mechanical power delivered at the last shaft   */
    bool stalled;     /* driven, but the crank cannot overcome the load */
} mech_sample;

/*
 * Sample a validated chain. `driven` = the crank is being turned.
 * Undriven chains are valid and return all zeros (stalled = false).
 * On any error `*out` is zeroed and a negative status is returned.
 */
mech_status mech_sample_chain(int64_t shafts, int64_t gears, double load_nm,
                              bool driven, mech_sample *out);

/* ---- Network validation --------------------------------------------------- */
typedef enum mech_node_kind {
    MECH_NODE_CRANK = 0,
    MECH_NODE_SHAFT = 1,
    MECH_NODE_GEAR = 2,
    MECH_NODE_CRUSHER = 3
} mech_node_kind;

typedef struct mech_network_info {
    int32_t shafts;
    int32_t gears;
    int32_t error_index; /* index of the offending node, -1 when none */
} mech_network_info;

/*
 * Validate an ordered chain crank -> ... -> crusher.
 * Rules: exactly one crank (first) and one crusher (last); at least one
 * shaft; gears appear only as adjacent pairs with a shaft on both sides.
 * On success returns MECH_OK and fills shaft / gear counts for
 * mech_sample_chain. `info` is always written (counts 0 on failure).
 */
mech_status mech_validate_network(const int32_t *kinds, int64_t count,
                                  mech_network_info *info);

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
