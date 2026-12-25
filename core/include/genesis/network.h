/*
 * genesis/network.h - Entelechy rotating-machinery network (C17).
 *
 * A network is a graph of rotating bodies (nodes) joined by edges. SI units throughout:
 * rad/s, N*m, W, kg*m^2, J, seconds. The caller owns the memory (one mech_net), nothing is
 * allocated and there is no global state.
 *
 * MODEL
 * - Rigid edges (shaft couplings, gears) fix w_b = ratio * w_a. All nodes joined by rigid
 *   edges form one SECTION with one speed; inertia, friction and load are reflected to the
 *   section root (I * r^2, T * |r| / efficiency).
 * - Coupling edges (clutch, belt) join two sections by friction with a torque CAPACITY.
 *   Below it they hold w_b = ratio * w_a, above it they slip. Capacity 0 = open.
 * - Fixed step 1/60 s, semi-implicit: sources and drag are linear in speed and solved
 *   implicitly, dry friction and couplings are bounded impulses (projected Gauss-Seidel).
 *   Dry friction can stop a shaft but never reverse it, so there is no chatter at rest.
 * - Each connected network is a tree. A loop is rejected with a status on every node of that
 *   network, which then stands still; other networks are unaffected.
 * - Several sources may drive one tree: their torques add at the shared speed. Gear losses are
 *   counted along the tree from the first source, so the power of a second source is reduced on
 *   its way there and never increased. Sources that push against each other (their turning
 *   directions disagree through the gears) give nothing and report stalled = 2 (opposed).
 * - Load sharing at a branch: branches share one speed; each takes the torque its own loads
 *   demand, and the sum acts on the source. Nothing is allotted to a branch.
 *
 * SOURCES
 * - Hand crank: torque = MAX * (1 - w / FREE), in the turning direction, never negative (a
 *   hand lets go rather than brakes).
 * - Steam crank, steam engine, motor: the same straight line, scaled by the input 0..1 (steam or
 *   voltage at hand); a one-way clutch keeps them from braking. The caller takes the energy they
 *   gave (source torque times speed) out of the steam or electricity it had set aside.
 * - Line: an electric motor at its present voltage (genesis/emachine.h); the caller sets both ends.
 * - River turbine: at half its free speed Cp * rho * A * v^3 / 2, a straight line on both sides.
 * - Undershot waterwheel: F = eff * rho * A * v * (v - w R), torque = F * R. Zero for still
 *   water, greatest at standstill (finite), zero when the rim moves with the water, braking
 *   when it is driven faster than the water.
 */
#ifndef GENESIS_NETWORK_H
#define GENESIS_NETWORK_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define MECH_NET_MAX_NODES 4096
#define MECH_NET_MAX_EDGES 4096
#define MECH_NET_DT (1.0 / 60.0)
#define MECH_NET_MAX_TICKS 3600
#define MECH_NET_MAX_RATIO 10000.0 /* extreme of a node's speed against its section root */
#define MECH_NET_MAX_LOAD 1000000.0
#define MECH_STALL_RAD_S 0.02 /* a driven source slower than this is stalled */

#define MECH_CRANK_TORQUE_NM 40.0
#define MECH_CRANK_FREE_RAD_S 7.853981633974483 /* 75 rpm */
#define MECH_WATER_DENSITY 1000.0
#define MECH_WHEEL_RADIUS_M 1.6
#define MECH_WHEEL_AREA_M2 0.45 /* wetted paddle area */
#define MECH_WHEEL_EFFICIENCY 0.7
#define MECH_MAX_FLOW_M_S 10.0
#define MECH_RIVER_AREA_M2 2.0 /* swept by a river turbine */
#define MECH_RIVER_CP 0.4      /* best share of the stream's power it can take (Betz: 0.593) */
#define MECH_RIVER_FREE 8.4    /* rad/s without load, per m/s */

typedef enum mech_net_status {
    MECH_NET_OK = 0,
    MECH_NET_ERR_NULL = -1,
    MECH_NET_ERR_SIZE = -2,
    MECH_NET_ERR_NODE = -3,  /* invalid node parameter */
    MECH_NET_ERR_EDGE = -4,  /* invalid edge parameter or end */
    MECH_NET_ERR_INPUT = -5, /* invalid source input, load or tick count */
    MECH_NET_LOOP = -20,         /* per network: closed mechanical loop */
    MECH_NET_RATIO = -22         /* per network: overall ratio too extreme */
} mech_net_status;

typedef enum mech_source_kind {
    MECH_SOURCE_NONE = 0,
    MECH_SOURCE_CRANK = 1, /* input: -1, 0 or +1, the turning direction */
    MECH_SOURCE_WHEEL = 2, /* input: signed water speed across the axle, m/s */
    MECH_SOURCE_STEAM_CRANK = 3,  /* input 0..1; 200 W at best */
    MECH_SOURCE_STEAM_ENGINE = 4, /* input 0..1; 480 W at best */
    MECH_SOURCE_MOTOR = 5,        /* input 0..1; 45 W at best  */
    MECH_SOURCE_INDUSTRIAL_ENGINE = 6, /* input 0..1; 2400 W at 120 rpm */
    MECH_SOURCE_TURBINE = 7,           /* input 0..1; 4500 W at 300 rpm */
    MECH_SOURCE_INDUSTRIAL_MOTOR = 8,  /* input 0..1; 750 W at 150 rpm */
    MECH_SOURCE_LINE = 9, /* input: torque at standstill, N*m, signed; mech_net.line_k is its fall per rad/s */
    MECH_SOURCE_RIVER = 10 /* input: speed of the water, m/s; its blades turn one way in either stream */
} mech_source_kind;

typedef struct mech_node_def {
    double inertia;  /* kg*m^2, > 0 */
    double friction; /* dry bearing friction, N*m */
    double drag;     /* N*m per rad/s */
    int32_t source;  /* mech_source_kind */
    double omega;    /* initial speed; merged with conserved momentum */
    double angle;    /* initial angle */
} mech_node_def;

typedef enum mech_edge_kind { MECH_EDGE_RIGID = 0, MECH_EDGE_COUPLING = 1 } mech_edge_kind;

typedef struct mech_edge_def {
    int32_t a, b;
    int32_t kind;
    double ratio;      /* w_b = ratio * w_a, non-zero */
    double efficiency; /* 0 < e <= 1 */
    double capacity;   /* couplings: N*m at the driven end */
} mech_edge_def;

typedef struct mech_node_out {
    double omega;  /* rad/s, signed */
    double angle;  /* rad, wrapped to [0, 2 pi) */
    double torque; /* torque entering this node from the source side, signed along omega's axis */
    double demand; /* static torque needed here to keep everything downstream turning, >= 0 */
    double source_torque; /* torque the source is putting in (source nodes only) */
    int32_t stalled;      /* the node's line is driven but cannot turn; 2 = sources opposed */
    int32_t slipping;     /* the coupling feeding this node slips */
} mech_node_out;

typedef struct mech_net {
    int32_t node_count, edge_count, net_count, section_count, coupling_count;
    mech_node_def node[MECH_NET_MAX_NODES];
    mech_edge_def edge[MECH_NET_MAX_EDGES];
    int32_t net_of[MECH_NET_MAX_NODES];
    int32_t status[MECH_NET_MAX_NODES];
    /* tree, in breadth-first order from each network's source */
    int32_t order[MECH_NET_MAX_NODES];
    int32_t parent[MECH_NET_MAX_NODES];
    int32_t up_edge[MECH_NET_MAX_NODES];
    double up_ratio[MECH_NET_MAX_NODES]; /* w_node = up_ratio * w_parent */
    int32_t line[MECH_NET_MAX_NODES];    /* root node of the part no open clutch separates */
    int8_t sense[MECH_NET_MAX_NODES];    /* turning direction relative to that root, +1 or -1 */
    int8_t push[MECH_NET_MAX_NODES];     /* by line root: bit 0 forward, bit 1 backward source */
    /* rigid sections */
    int32_t section[MECH_NET_MAX_NODES];
    double sec_ratio[MECH_NET_MAX_NODES];
    double sec_eff[MECH_NET_MAX_NODES];
    double sec_inertia[MECH_NET_MAX_NODES]; /* by section */
    double speed[MECH_NET_MAX_NODES];       /* by section */
    int32_t coupling[MECH_NET_MAX_NODES];   /* child nodes fed by a coupling */
    double line_k[MECH_NET_MAX_NODES]; /* in, of MECH_SOURCE_LINE nodes; 0 after a build */
    /* step scratch */
    double limit[MECH_NET_MAX_NODES], impulse[MECH_NET_MAX_NODES], held[MECH_NET_MAX_NODES];
    double mass[MECH_NET_MAX_NODES], drive[MECH_NET_MAX_NODES], slope[MECH_NET_MAX_NODES], before[MECH_NET_MAX_NODES];
    double inert[MECH_NET_MAX_NODES], resist[MECH_NET_MAX_NODES];
    double source_torque[MECH_NET_MAX_NODES];
    mech_node_out out[MECH_NET_MAX_NODES];
} mech_net;

/* Copy the description, find networks and sections, project the initial speeds.
 * A topology fault is not an error of this call: it is reported in net->status[]. */
mech_net_status mech_net_build(mech_net *net, const mech_node_def *nodes, int32_t node_count,
                               const mech_edge_def *edges, int32_t edge_count);

/* Advance `ticks` fixed steps. `source` and `load` have one entry per node: the source input
 * and the extra dry load torque (machine work, brakes). Results are in net->out[].
 * On error the state is untouched. */
mech_net_status mech_net_step(mech_net *net, const double *source, const double *load,
                              int32_t ticks);

/* Kinetic energy of everything, J. */
double mech_net_energy(const mech_net *net);

/* What a source could do: torque at standstill, no-load speed, greatest power. */
void mech_source_curve(int32_t kind, double input, double *stall_nm, double *free_rad_s,
                       double *peak_w);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_NETWORK_H */
