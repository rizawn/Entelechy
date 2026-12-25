/* network.c - see genesis/network.h for units and the model. Pure C17. */
#include "genesis/network.h"

#include <math.h>
#include <stddef.h>

#define MECH_TWO_PI 6.283185307179586476925286766559
#define MAX_ITER 40

static bool finite_d(double x) { return x - x == 0.0; }
static double clamp_d(double x, double lo, double hi) { return x < lo ? lo : (x > hi ? hi : x); }

/* ---- Sources: torque = t0 - k * w ------------------------------------------ */

static void source_line(int32_t kind, double input, double line_k, double *t0, double *k)
{
    *t0 = 0.0;
    *k = 0.0;
    if (kind == MECH_SOURCE_LINE) {
        *t0 = input;
        *k = line_k;
    } else if (kind == MECH_SOURCE_RIVER) {
        const double v = fabs(input);
        *t0 = 2.0 * MECH_RIVER_CP * MECH_WATER_DENSITY * MECH_RIVER_AREA_M2 * v * v / MECH_RIVER_FREE;
        *k = 2.0 * MECH_RIVER_CP * MECH_WATER_DENSITY * MECH_RIVER_AREA_M2 * v / (MECH_RIVER_FREE * MECH_RIVER_FREE);
    } else if (kind == MECH_SOURCE_CRANK && input != 0.0) {
        *t0 = (input > 0.0 ? 1.0 : -1.0) * MECH_CRANK_TORQUE_NM;
        *k = MECH_CRANK_TORQUE_NM / MECH_CRANK_FREE_RAD_S;
    } else if (kind == MECH_SOURCE_WHEEL) {
        const double push = MECH_WHEEL_EFFICIENCY * MECH_WATER_DENSITY * MECH_WHEEL_AREA_M2 *
                            fabs(input) * MECH_WHEEL_RADIUS_M;
        *t0 = push * input;
        *k = push * MECH_WHEEL_RADIUS_M;
    } else if (kind >= MECH_SOURCE_STEAM_CRANK && kind <= MECH_SOURCE_INDUSTRIAL_MOTOR && input > 0.0) {
        static const double watt[6] = {200.0, 480.0, 45.0, 2400.0, 4500.0, 750.0};
        static const double rpm[6] = {150.0, 240.0, 150.0, 240.0, 600.0, 300.0}; /* free speed; best at half of it */
        const double w0 = rpm[kind - MECH_SOURCE_STEAM_CRANK] * MECH_TWO_PI / 60.0;
        *t0 = 4.0 * watt[kind - MECH_SOURCE_STEAM_CRANK] / w0 * fmin(input, 1.0);
        *k = *t0 / w0;
    }
}

void mech_source_curve(int32_t kind, double input, double *stall_nm, double *free_rad_s,
                       double *peak_w)
{
    double t0, k;
    source_line(kind, input, 0.0, &t0, &k);
    const double free = k > 0.0 ? fabs(t0) / k : 0.0;
    *stall_nm = fabs(t0);
    *free_rad_s = free;
    *peak_w = fabs(t0) * free * 0.25;
}

/* ---- Build ------------------------------------------------------------------ */

static mech_net_status check_defs(const mech_node_def *n, int32_t nc, const mech_edge_def *e,
                                  int32_t ec)
{
    for (int32_t i = 0; i < nc; ++i) {
        if (!finite_d(n[i].inertia) || n[i].inertia <= 0.0 || n[i].inertia > 1e9 ||
            !finite_d(n[i].friction) || n[i].friction < 0.0 ||
            n[i].friction > MECH_NET_MAX_LOAD || !finite_d(n[i].drag) || n[i].drag < 0.0 ||
            n[i].drag > MECH_NET_MAX_LOAD || !finite_d(n[i].omega) || fabs(n[i].omega) > 1e6 ||
            !finite_d(n[i].angle) || n[i].source < MECH_SOURCE_NONE ||
            n[i].source > MECH_SOURCE_RIVER) {
            return MECH_NET_ERR_NODE;
        }
    }
    for (int32_t i = 0; i < ec; ++i) {
        const double r = fabs(e[i].ratio);
        if (e[i].a < 0 || e[i].a >= nc || e[i].b < 0 || e[i].b >= nc || e[i].a == e[i].b ||
            e[i].kind < MECH_EDGE_RIGID || e[i].kind > MECH_EDGE_COUPLING || !finite_d(r) ||
            r < 0.01 || r > 100.0 || !finite_d(e[i].efficiency) || e[i].efficiency <= 0.0 ||
            e[i].efficiency > 1.0 || !finite_d(e[i].capacity) || e[i].capacity < 0.0 ||
            e[i].capacity > MECH_NET_MAX_LOAD) {
            return MECH_NET_ERR_EDGE;
        }
    }
    return MECH_NET_OK;
}

/* Union-find over net_of[] (used as the parent array while building). */
static int32_t find_root(int32_t *up, int32_t i)
{
    while (up[i] != i) {
        up[i] = up[up[i]];
        i = up[i];
    }
    return i;
}

/* Adjacency in compressed form, held in scratch arrays that are free during a build. */
typedef struct adjacency {
    int32_t start[MECH_NET_MAX_NODES + 1];
    int32_t item[2 * MECH_NET_MAX_EDGES];
} adjacency;

static void adjacency_make(adjacency *adj, const mech_net *net)
{
    for (int32_t i = 0; i <= net->node_count; ++i) {
        adj->start[i] = 0;
    }
    for (int32_t e = 0; e < net->edge_count; ++e) {
        ++adj->start[net->edge[e].a + 1];
        ++adj->start[net->edge[e].b + 1];
    }
    for (int32_t i = 0; i < net->node_count; ++i) {
        adj->start[i + 1] += adj->start[i];
    }
    for (int32_t e = net->edge_count - 1; e >= 0; --e) { /* backwards keeps edge order */
        adj->item[--adj->start[net->edge[e].a + 1]] = e;
        adj->item[--adj->start[net->edge[e].b + 1]] = e;
    }
    /* start[i + 1] now holds the first item of node i; shift down. */
    for (int32_t i = 0; i < net->node_count; ++i) {
        adj->start[i] = adj->start[i + 1];
    }
    adj->start[net->node_count] = 2 * net->edge_count;
}

mech_net_status mech_net_build(mech_net *net, const mech_node_def *nodes, int32_t node_count,
                               const mech_edge_def *edges, int32_t edge_count)
{
    if (net == NULL || (nodes == NULL && node_count > 0) || (edges == NULL && edge_count > 0)) {
        return MECH_NET_ERR_NULL;
    }
    if (node_count < 0 || node_count > MECH_NET_MAX_NODES || edge_count < 0 ||
        edge_count > MECH_NET_MAX_EDGES) {
        return MECH_NET_ERR_SIZE;
    }
    const mech_net_status st = check_defs(nodes, node_count, edges, edge_count);
    if (st != MECH_NET_OK) {
        return st;
    }
    net->node_count = node_count;
    net->edge_count = edge_count;
    net->net_count = net->section_count = net->coupling_count = 0;
    for (int32_t e = 0; e < edge_count; ++e) {
        net->edge[e] = edges[e];
    }
    int32_t *root_source = net->order; /* free until the walk below; -1 = none yet */
    for (int32_t i = 0; i < node_count; ++i) {
        net->node[i] = nodes[i];
        net->line_k[i] = 0.0;
        net->net_of[i] = i;
        net->status[i] = MECH_NET_OK;
        net->parent[i] = net->up_edge[i] = net->section[i] = -1;
        root_source[i] = -1;
    }
    /* Networks, loops and sources; status is kept on the union-find root. */
    for (int32_t e = 0; e < edge_count; ++e) {
        const int32_t a = find_root(net->net_of, edges[e].a);
        const int32_t b = find_root(net->net_of, edges[e].b);
        const int32_t lo = a < b ? a : b, hi = a < b ? b : a;
        if (a == b) {
            net->status[a] = MECH_NET_LOOP;
        } else {
            net->net_of[hi] = lo;
            if (net->status[hi] != MECH_NET_OK) {
                net->status[lo] = net->status[hi];
            }
        }
    }
    for (int32_t i = 0; i < node_count; ++i) {
        const int32_t r = find_root(net->net_of, i);
        if (nodes[i].source != MECH_SOURCE_NONE) {
            root_source[r] = root_source[r] < 0 ? i : root_source[r];
        }
    }
    /* Walk each sound network from its source (or lowest node). parent/up_edge double as
     * "visited"; the walk order is written over root_source once it has been consumed, so
     * the start nodes are saved in impulse[] first. */
    for (int32_t i = 0; i < node_count; ++i) {
        const int32_t r = find_root(net->net_of, i);
        net->impulse[i] = r == i ? (double)(root_source[i] >= 0 ? root_source[i] : i) : -1.0;
        net->status[i] = net->status[r];
    }
    for (int32_t i = 0; i < node_count; ++i) {
        net->net_of[i] = find_root(net->net_of, i); /* lowest node index = network id */
    }
    adjacency adj;
    adjacency_make(&adj, net);
    int32_t head = 0, tail = 0;
    for (int32_t i = 0; i < node_count; ++i) {
        if (net->impulse[i] < 0.0) {
            continue;
        }
        ++net->net_count;
        if (net->status[i] != MECH_NET_OK) {
            continue;
        }
        const int32_t first = (int32_t)net->impulse[i];
        bool extreme = false;
        net->order[tail++] = first;
        net->section[first] = net->section_count++;
        net->sec_ratio[first] = net->sec_eff[first] = 1.0;
        net->line[first] = first;
        net->sense[first] = 1;
        while (head < tail) {
            const int32_t n = net->order[head++];
            for (int32_t j = adj.start[n]; j < adj.start[n + 1]; ++j) {
                const int32_t e = adj.item[j];
                if (e == net->up_edge[n]) {
                    continue;
                }
                const mech_edge_def *d = &net->edge[e];
                const int32_t m = d->a == n ? d->b : d->a;
                net->parent[m] = n;
                net->up_edge[m] = e;
                net->up_ratio[m] = d->a == n ? d->ratio : 1.0 / d->ratio;
                const bool open = d->kind == MECH_EDGE_COUPLING && d->capacity <= 0.0;
                net->line[m] = open ? m : net->line[n];
                net->sense[m] = (int8_t)(open || (d->ratio > 0.0) == (net->sense[n] > 0) ? 1 : -1);
                if (d->kind == MECH_EDGE_RIGID) {
                    net->section[m] = net->section[n];
                    net->sec_ratio[m] = net->sec_ratio[n] * net->up_ratio[m];
                    net->sec_eff[m] = net->sec_eff[n] * d->efficiency;
                    const double r = fabs(net->sec_ratio[m]);
                    extreme = extreme || r > MECH_NET_MAX_RATIO || r < 1.0 / MECH_NET_MAX_RATIO ||
                              net->sec_eff[m] < 1e-6;
                } else {
                    net->section[m] = net->section_count++;
                    net->sec_ratio[m] = net->sec_eff[m] = 1.0;
                    net->coupling[net->coupling_count++] = m;
                }
                net->order[tail++] = m;
            }
        }
        if (extreme) {
            const int32_t id = net->net_of[first];
            for (int32_t j = 0; j < node_count; ++j) {
                if (net->net_of[j] == id) {
                    net->status[j] = MECH_NET_RATIO;
                }
            }
        }
    }
    /* Section inertia, and one speed per section with angular momentum conserved. */
    for (int32_t s = 0; s < net->section_count; ++s) {
        net->sec_inertia[s] = net->speed[s] = 0.0;
    }
    for (int32_t i = 0; i < node_count; ++i) {
        const int32_t s = net->section[i];
        net->impulse[i] = 0.0;
        if (s >= 0) {
            net->sec_inertia[s] += nodes[i].inertia * net->sec_ratio[i] * net->sec_ratio[i];
            net->speed[s] += nodes[i].inertia * net->sec_ratio[i] * nodes[i].omega;
        }
    }
    for (int32_t s = 0; s < net->section_count; ++s) {
        net->speed[s] /= net->sec_inertia[s];
        net->held[s] = 0.0;
    }
    for (int32_t i = 0; i < node_count; ++i) {
        mech_node_out *o = &net->out[i];
        *o = (mech_node_out){0};
        o->angle = nodes[i].angle;
        if (net->status[i] == MECH_NET_OK) {
            o->omega = net->speed[net->section[i]] * net->sec_ratio[i];
        } else if (net->section[i] >= 0) {
            net->speed[net->section[i]] = 0.0;
        }
    }
    return MECH_NET_OK;
}

/* ---- Step ------------------------------------------------------------------- */

/* Impulse on the driving side for an impulse j at the driven end: the loss always comes out
 * of whichever side is giving energy. */
static double reaction(double efficiency, double up_ratio, double j, double w_child)
{
    return j * up_ratio * (j * w_child >= 0.0 ? 1.0 / efficiency : efficiency);
}

static void solve_contacts(mech_net *net)
{
    /* Warm start from the last tick: a heavy wheel holding a stalled machine through a clutch
     * would need thousands of iterations from zero, but its answer barely changes per tick. */
    for (int32_t s = 0; s < net->section_count; ++s) {
        net->held[s] = clamp_d(net->held[s], -net->limit[s], net->limit[s]);
        net->speed[s] += net->held[s] / net->mass[s];
    }
    for (int32_t c = 0; c < net->coupling_count; ++c) {
        const int32_t b = net->coupling[c], a = net->parent[b];
        const mech_edge_def *d = &net->edge[net->up_edge[b]];
        const int32_t sa = net->section[a], sb = net->section[b];
        net->speed[sb] += net->impulse[c] / net->mass[sb];
        net->speed[sa] -= reaction(d->efficiency * net->sec_eff[a],
                                   net->up_ratio[b] * net->sec_ratio[a], net->impulse[c],
                                   net->speed[sb]) / net->mass[sa];
    }
    for (int32_t iter = 0; iter < MAX_ITER; ++iter) {
        double change = 0.0;
        for (int32_t c = 0; c < net->coupling_count; ++c) {
            const int32_t b = net->coupling[c], a = net->parent[b];
            const mech_edge_def *d = &net->edge[net->up_edge[b]];
            const int32_t sa = net->section[a], sb = net->section[b];
            const double cap = d->capacity * MECH_NET_DT;
            const double e = d->efficiency * net->sec_eff[a];
            if (cap <= 0.0) {
                continue;
            }
            const double r = net->up_ratio[b] * net->sec_ratio[a];
            const double gap = net->speed[sa] * r - net->speed[sb];
            const double k = 1.0 / net->mass[sb] +
                             r * r / (net->mass[sa] * e);
            const double old = net->impulse[c];
            const double now = clamp_d(old + gap / k, -cap, cap);
            const double w = net->speed[sb];
            net->speed[sb] += (now - old) / net->mass[sb];
            net->speed[sa] -= (reaction(e, r, now, w) - reaction(e, r, old, w)) /
                              net->mass[sa];
            net->impulse[c] = now;
            change = fmax(change, fabs(now - old) / net->mass[sb]);
        }
        for (int32_t s = 0; s < net->section_count; ++s) {
            const double old = net->held[s];
            const double now = clamp_d(old - net->speed[s] * net->mass[s], -net->limit[s],
                                       net->limit[s]);
            /* Not at the limit means it holds: rest is exactly zero, not a rounding residue. */
            net->speed[s] = fabs(now) < net->limit[s] ? 0.0 : net->speed[s] + (now - old) / net->mass[s];
            net->held[s] = now;
            change = fmax(change, fabs(now - old) / net->mass[s]);
        }
        if (change < 1e-12 || net->coupling_count == 0) {
            break;
        }
    }
}

/* Which way the sources of every line push, as seen from its root. */
static void find_pushes(mech_net *net, const double *source)
{
    for (int32_t i = 0; i < net->node_count; ++i) {
        net->push[i] = 0;
    }
    for (int32_t i = 0; i < net->node_count; ++i) {
        if (net->status[i] == MECH_NET_OK && net->node[i].source != MECH_SOURCE_NONE) {
            double t0, k;
            source_line(net->node[i].source, source[i], net->line_k[i], &t0, &k);
            if (t0 != 0.0) {
                net->push[net->line[i]] |= (t0 > 0.0) == (net->sense[i] > 0) ? 1 : 2;
            }
        }
    }
}

static void one_tick(mech_net *net, const double *source, const double *load)
{
    for (int32_t s = 0; s < net->section_count; ++s) {
        net->limit[s] = net->drive[s] = net->slope[s] = 0.0;
        net->before[s] = net->speed[s];
    }
    for (int32_t i = 0; i < net->node_count; ++i) {
        const int32_t s = net->section[i];
        if (net->status[i] != MECH_NET_OK) {
            continue;
        }
        const mech_node_def *n = &net->node[i];
        const double r = net->sec_ratio[i], e = net->sec_eff[i];
        net->limit[s] += (n->friction + load[i]) * fabs(r) / e * MECH_NET_DT;
        net->slope[s] += n->drag * r * r / e;
        if (n->source != MECH_SOURCE_NONE) {
            double t0, k;
            source_line(n->source, source[i], net->line_k[i], &t0, &k);
            const double w = net->speed[s] * r;
            if ((n->source != MECH_SOURCE_WHEEL && t0 * (t0 - k * w) <= 0.0) ||
                net->push[net->line[i]] == 3) {
                t0 = k = 0.0;
            }
            const double way = (t0 - k * w) * w >= 0.0 ? e : 1.0 / e; /* losses to the root */
            net->drive[s] += t0 * r * way;
            net->slope[s] += k * r * r * way;
            net->source_torque[i] = t0;
            net->inert[i] = k; /* finished after the solve */
        }
    }
    for (int32_t s = 0; s < net->section_count; ++s) {
        /* (I + k dt) w' = I w + T0 dt + impulses: the speed-dependent part acts as extra mass. */
        net->mass[s] = net->sec_inertia[s] + net->slope[s] * MECH_NET_DT;
        net->speed[s] = (net->sec_inertia[s] * net->speed[s] + net->drive[s] * MECH_NET_DT) /
                        net->mass[s];
    }
    solve_contacts(net);
    for (int32_t i = 0; i < net->node_count; ++i) {
        if (net->status[i] != MECH_NET_OK) {
            continue;
        }
        mech_node_out *o = &net->out[i];
        o->omega = net->speed[net->section[i]] * net->sec_ratio[i];
        o->angle = fmod(o->angle + o->omega * MECH_NET_DT, MECH_TWO_PI);
        if (o->angle < 0.0) {
            o->angle += MECH_TWO_PI;
        }
        if (net->node[i].source != MECH_SOURCE_NONE) {
            o->source_torque = net->source_torque[i] - net->inert[i] * o->omega;
        }
    }
}

/* Torque through every node, gathered from the leaves towards the source. */
static void gather(mech_net *net, const double *load)
{
    for (int32_t i = 0; i < net->node_count; ++i) {
        mech_node_out *o = &net->out[i];
        o->demand = 0.0;
        o->torque = 0.0;
        o->stalled = o->slipping = 0;
        if (net->status[i] != MECH_NET_OK) {
            continue;
        }
        const int32_t s = net->section[i];
        const double share = net->limit[s] > 0.0 ? -net->held[s] / net->limit[s] : 0.0;
        const double dry = net->node[i].friction + load[i];
        const double accel = (net->speed[s] - net->before[s]) * net->sec_ratio[i] / MECH_NET_DT;
        o->demand = dry;
        net->inert[i] = net->node[i].inertia * accel;
        net->resist[i] = dry * share * (net->sec_ratio[i] < 0.0 ? -1.0 : 1.0) +
                         net->node[i].drag * o->omega -
                         (net->parent[i] >= 0 && net->node[i].source != MECH_SOURCE_NONE
                              ? o->source_torque : 0.0);
    }
    for (int32_t c = 0; c < net->coupling_count; ++c) {
        const int32_t b = net->coupling[c];
        const mech_edge_def *d = &net->edge[net->up_edge[b]];
        const double gap = net->out[net->parent[b]].omega * net->up_ratio[b] - net->out[b].omega;
        net->out[b].slipping = d->capacity > 0.0 && fabs(gap) > 0.05;
    }
    int32_t walked = 0;
    for (int32_t i = 0; i < net->node_count; ++i) {
        walked += net->section[i] >= 0;
    }
    for (int32_t q = walked - 1; q >= 0; --q) {
        const int32_t i = net->order[q];
        const int32_t p = net->parent[i];
        mech_node_out *o = &net->out[i];
        o->torque = net->inert[i] + net->resist[i];
        if (p < 0 || net->status[i] != MECH_NET_OK) {
            continue;
        }
        const mech_edge_def *d = &net->edge[net->up_edge[i]];
        const double r = net->up_ratio[i];
        if (d->kind == MECH_EDGE_COUPLING) {
            if (d->capacity <= 0.0) {
                o->torque = 0.0;
                continue;
            }
            net->resist[p] += o->torque * r *
                              (o->torque * o->omega < 0.0 ? d->efficiency : 1.0 / d->efficiency);
        } else {
            net->inert[p] += net->inert[i] * r;
            net->resist[p] += net->resist[i] * r * (net->resist[i] * o->omega < 0.0
                                                        ? d->efficiency : 1.0 / d->efficiency);
        }
        net->out[p].demand += o->demand * fabs(r) / d->efficiency;
    }
    /* A line is stalled when something pushes it and its fastest source still stands. */
    for (int32_t q = 0; q < walked; ++q) {
        const int32_t i = net->order[q], l = net->line[i];
        if (net->status[i] == MECH_NET_OK && net->node[i].source != MECH_SOURCE_NONE &&
            net->push[l] != 0) {
            if (net->push[l] == 3) {
                net->out[l].stalled = 2;
            } else if (net->out[l].stalled != -1) {
                net->out[l].stalled =
                    fabs(net->out[i].omega) < MECH_STALL_RAD_S ? 1 : -1;
            }
        }
    }
    for (int32_t q = walked - 1; q >= 0; --q) { /* roots come first, so they are cleared last */
        const int32_t i = net->order[q], l = net->line[i];
        net->out[i].stalled = net->out[l].stalled > 0 ? net->out[l].stalled : 0;
        if (net->parent[i] >= 0 && net->node[i].source != MECH_SOURCE_NONE &&
            net->section[i] == net->section[l]) {
            net->out[i].demand = net->out[l].demand / fabs(net->sec_ratio[i] / net->sec_ratio[l]);
        }
    }
}

mech_net_status mech_net_step(mech_net *net, const double *source, const double *load,
                              int32_t ticks)
{
    if (net == NULL || (net->node_count > 0 && (source == NULL || load == NULL))) {
        return MECH_NET_ERR_NULL;
    }
    if (ticks < 0 || ticks > MECH_NET_MAX_TICKS) {
        return MECH_NET_ERR_INPUT;
    }
    for (int32_t i = 0; i < net->node_count; ++i) {
        const double most = net->node[i].source == MECH_SOURCE_LINE ? MECH_NET_MAX_LOAD : MECH_MAX_FLOW_M_S;
        if (!finite_d(source[i]) || fabs(source[i]) > most || !finite_d(load[i]) ||
            load[i] < 0.0 || load[i] > MECH_NET_MAX_LOAD || !finite_d(net->line_k[i]) || net->line_k[i] < 0.0 ||
            net->line_k[i] > 1e9) {
            return MECH_NET_ERR_INPUT;
        }
    }
    find_pushes(net, source);
    for (int32_t t = 0; t < ticks; ++t) {
        one_tick(net, source, load);
    }
    if (ticks > 0) {
        gather(net, load);
    }
    return MECH_NET_OK;
}

double mech_net_energy(const mech_net *net)
{
    double e = 0.0;
    for (int32_t i = 0; i < net->node_count; ++i) {
        e += 0.5 * net->node[i].inertia * net->out[i].omega * net->out[i].omega;
    }
    return e;
}
