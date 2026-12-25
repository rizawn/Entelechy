/* route.c - see genesis/route.h. Pure C17. */
#include "genesis/route.h"

#include <string.h>

#define CELLS (RTE_W * RTE_H * 2)
#define FREE (-2)
#define WALL (-1) /* a pad without a net */
#define VIA 10
#define GRAIN 2   /* cost of a step across the grain of a layer, 1 along it */
#define BUCKETS 16
#define FAR 0x3fffffff

static int32_t g_own[CELLS], g_base[CELLS], g_cost[CELLS], g_from[CELLS], g_head[BUCKETS];
static uint8_t g_done[CELLS], g_goal[CELLS], g_pad[RTE_W * RTE_H];
static rte_run g_best[RTE_MAX_RUNS], g_runs[RTE_MAX_RUNS];
static int32_t g_w, g_h, g_layers, g_count;

static int32_t at(int32_t l, int32_t x, int32_t y) { return (l * RTE_H + y) * RTE_W + x; }

/* Buckets hold cells; one that got cheaper is simply put in again, the stale entry is skipped. */
static int32_t g_pool[CELLS * 6], g_link[CELLS * 6], g_used;

static void push(int32_t c, int32_t cost)
{
    if (g_used < CELLS * 6) {
        const int32_t b = cost % BUCKETS;
        g_pool[g_used] = c;
        g_link[g_used] = g_head[b];
        g_head[b] = g_used++;
    }
}

static void try_cell(int32_t c, int32_t cost, int32_t from, int32_t net)
{
    if ((g_own[c] == FREE || g_own[c] == net) && !g_done[c] && cost < g_cost[c]) {
        g_cost[c] = cost;
        g_from[c] = from;
        push(c, cost);
    }
}

/* From everything in reach of `start` to the nearest pad of the net that is not joined yet. */
static int32_t search(int32_t net, const int32_t *starts, int32_t count)
{
    for (int32_t i = 0; i < CELLS; ++i) {
        g_cost[i] = FAR;
    }
    memset(g_done, 0, sizeof g_done);
    for (int b = 0; b < BUCKETS; ++b) {
        g_head[b] = -1;
    }
    g_used = 0;
    for (int32_t i = 0; i < count; ++i) {
        g_cost[starts[i]] = 0;
        g_from[starts[i]] = -1;
        push(starts[i], 0);
    }
    for (int32_t cost = 0, idle = 0; idle < BUCKETS; ++cost) {
        const int32_t b = cost % BUCKETS;
        if (g_head[b] < 0) {
            ++idle;
            continue;
        }
        idle = 0;
        while (g_head[b] >= 0) {
            const int32_t c = g_pool[g_head[b]];
            g_head[b] = g_link[g_head[b]];
            if (g_done[c] || g_cost[c] != cost) {
                continue;
            }
            g_done[c] = 1;
            if (g_goal[c]) {
                return c;
            }
            const int32_t l = c / (RTE_W * RTE_H), y = c / RTE_W % RTE_H, x = c % RTE_W;
            const int32_t along = g_layers == 1 || l == 0 ? 1 : GRAIN, across = g_layers == 1 || l == 1 ? 1 : GRAIN;
            if (x > 0) {
                try_cell(c - 1, cost + along, c, net);
            }
            if (x < g_w - 1) {
                try_cell(c + 1, cost + along, c, net);
            }
            if (y > 0) {
                try_cell(c - RTE_W, cost + across, c, net);
            }
            if (y < g_h - 1) {
                try_cell(c + RTE_W, cost + across, c, net);
            }
            if (g_layers == 2) { /* a pad joins both sides for nothing */
                try_cell(at(1 - l, x, y), cost + (g_pad[y * RTE_W + x] ? 1 : VIA), c, net);
            }
        }
    }
    return -1;
}

static void lay(int32_t layer, int32_t x1, int32_t y1, int32_t x2, int32_t y2, int32_t net)
{
    if (g_count < RTE_MAX_RUNS) {
        g_runs[g_count++] = (rte_run){layer, x1, y1, x2, y2, net};
    }
}

/* Walks back from the goal, lays straight runs and vias, and makes the way part of the net. */
static void trace(int32_t c, int32_t net)
{
    const int32_t side = RTE_W * RTE_H;
    int32_t start = c;
    g_own[c] = net;
    while (g_from[c] >= 0) {
        const int32_t p = g_from[c];
        g_own[p] = net;
        const int32_t pp = g_from[p];
        if (p / side != c / side) {
            if (!g_pad[c % side]) {
                lay(-1, c % RTE_W, c / RTE_W % RTE_H, 0, 0, net);
            }
            start = p;
        } else if (pp < 0 || p - pp != c - p) { /* a corner, a via next, or the end */
            lay(c / side, start % RTE_W, start / RTE_W % RTE_H, p % RTE_W, p / RTE_W % RTE_H, net);
            start = p;
        }
        c = p;
    }
}

static int32_t flood(int32_t net, const rte_run *given, int32_t given_count, int32_t *list, int32_t from)
{
    /* what hangs together with `from` by copper: over runs, pads and vias */
    static uint8_t seen[CELLS], joined[RTE_MAX_RUNS];
    int32_t n = 0;
    memset(seen, 0, sizeof seen);
    memset(joined, 0, sizeof joined);
    list[n++] = from;
    seen[from] = 1;
    const int32_t side = RTE_W * RTE_H;
    for (int32_t i = 0; i < n; ++i) {
        const int32_t c = list[i];
        if (g_layers == 2 && g_pad[c % side] && !seen[(c + side) % (2 * side)]) {
            seen[(c + side) % (2 * side)] = 1;
            list[n++] = (c + side) % (2 * side);
        }
        for (int32_t k = 0; k < given_count + g_count; ++k) {
            const rte_run *q = k < given_count ? &given[k] : &g_runs[k - given_count];
            if (joined[k] || q->net != net) {
                continue;
            }
            const int32_t l = c / side, x = c % RTE_W, y = c / RTE_W % RTE_H;
            if (q->layer < 0) {
                if (q->x1 == x && q->y1 == y) {
                    joined[k] = 1;
                    const int32_t o = (c + side) % (2 * side);
                    if (!seen[o]) {
                        seen[o] = 1;
                        list[n++] = o;
                    }
                }
                continue;
            }
            const int32_t xa = q->x1 < q->x2 ? q->x1 : q->x2, xb = q->x1 + q->x2 - xa, ya = q->y1 < q->y2 ? q->y1 : q->y2, yb = q->y1 + q->y2 - ya;
            if (q->layer != l || x < xa || x > xb || y < ya || y > yb) {
                continue;
            }
            joined[k] = 1;
            for (int32_t yy = ya; yy <= yb; ++yy) {
                for (int32_t xx = xa; xx <= xb; ++xx) {
                    const int32_t o = at(l, xx, yy);
                    if (!seen[o]) {
                        seen[o] = 1;
                        list[n++] = o;
                    }
                }
            }
        }
    }
    return n;
}

int rte_route(int32_t w, int32_t h, int32_t layers, const rte_pad *pads, int32_t pad_count, int32_t nets,
              const rte_run *given, int32_t given_count, int32_t most_tries, rte_run *out, rte_result *r)
{
    static int32_t order[RTE_MAX_NETS], list[CELLS];
    if (w < 2 || w > RTE_W || h < 2 || h > RTE_H || layers < 1 || layers > 2 || pad_count < 0 || pad_count > RTE_MAX_PADS || nets < 0 ||
        nets > RTE_MAX_NETS || given_count < 0 || given_count > RTE_MAX_RUNS / 2 || most_tries < 1 || most_tries > 200) {
        return 1;
    }
    g_w = w;
    g_h = h;
    g_layers = layers;
    memset(g_pad, 0, sizeof g_pad);
    for (int32_t i = 0; i < CELLS; ++i) {
        g_base[i] = FREE;
    }
    for (int32_t i = 0; i < pad_count; ++i) {
        const rte_pad *p = &pads[i];
        if (p->x < 0 || p->x >= w || p->y < 0 || p->y >= h || p->net < -1 || p->net >= nets || g_pad[p->y * RTE_W + p->x]) {
            return 1;
        }
        g_pad[p->y * RTE_W + p->x] = 1;
        g_base[at(0, p->x, p->y)] = g_base[at(1, p->x, p->y)] = p->net < 0 ? WALL : p->net;
    }
    for (int32_t i = 0; i < given_count; ++i) {
        const rte_run *q = &given[i];
        const int via = q->layer < 0;
        if (q->layer < -1 || q->layer >= layers || (via && layers < 2) || q->net < 0 || q->net >= nets || q->x1 < 0 || q->x1 >= w || q->y1 < 0 || q->y1 >= h ||
            (!via && (q->x2 < 0 || q->x2 >= w || q->y2 < 0 || q->y2 >= h || (q->x1 != q->x2 && q->y1 != q->y2)))) {
            return 1;
        }
        const int32_t x2 = via ? q->x1 : q->x2, y2 = via ? q->y1 : q->y2;
        const int32_t dx = (x2 > q->x1) - (x2 < q->x1), dy = (y2 > q->y1) - (y2 < q->y1);
        for (int32_t x = q->x1, y = q->y1;; x += dx, y += dy) {
            for (int32_t l = via ? 0 : q->layer; l <= (via ? 1 : q->layer); ++l) {
                if (g_base[at(l, x, y)] != FREE && g_base[at(l, x, y)] != q->net) {
                    return 1; /* two nets on one place */
                }
                g_base[at(l, x, y)] = q->net;
            }
            if (x == x2 && y == y2) {
                break;
            }
        }
    }
    for (int32_t i = 0; i < nets; ++i) { /* nets with few and near pads first */
        order[i] = i;
    }
    static int32_t span[RTE_MAX_NETS];
    for (int32_t i = 0; i < nets; ++i) {
        int32_t x0 = RTE_W, x1 = 0, y0 = RTE_H, y1 = 0;
        for (int32_t k = 0; k < pad_count; ++k) {
            if (pads[k].net == i) {
                x0 = pads[k].x < x0 ? pads[k].x : x0;
                x1 = pads[k].x > x1 ? pads[k].x : x1;
                y0 = pads[k].y < y0 ? pads[k].y : y0;
                y1 = pads[k].y > y1 ? pads[k].y : y1;
            }
        }
        span[i] = x1 - x0 + y1 - y0;
    }
    for (int32_t i = 1; i < nets; ++i) {
        for (int32_t k = i; k > 0 && span[order[k]] < span[order[k - 1]]; --k) {
            const int32_t t = order[k];
            order[k] = order[k - 1];
            order[k - 1] = t;
        }
    }
    rte_result best = {0, 0x7fffffff, 0};
    for (int32_t round = 0; round < most_tries && best.missing > 0; ++round) {
        memcpy(g_own, g_base, sizeof g_own);
        g_count = 0;
        int32_t missing = 0, worst = -1;
        for (int32_t i = 0; i < nets; ++i) {
            const int32_t net = order[i];
            int32_t first = -1, lost = 0;
            for (int32_t k = 0; k < pad_count && first < 0; ++k) {
                first = pads[k].net == net ? at(0, pads[k].x, pads[k].y) : -1;
            }
            while (first >= 0) {
                const int32_t n = flood(net, given, given_count, list, first);
                int32_t open = 0;
                memset(g_goal, 0, sizeof g_goal);
                for (int32_t k = 0; k < pad_count; ++k) {
                    if (pads[k].net == net) {
                        g_goal[at(0, pads[k].x, pads[k].y)] = g_goal[at(1, pads[k].x, pads[k].y)] = 1;
                    }
                }
                for (int32_t k = 0; k < n; ++k) {
                    g_goal[list[k]] = 0;
                    if (layers == 1) {
                        g_goal[list[k] % (RTE_W * RTE_H)] = 0;
                    }
                }
                for (int32_t k = 0; k < pad_count; ++k) {
                    open += pads[k].net == net && g_goal[at(0, pads[k].x, pads[k].y)];
                }
                if (open == 0) {
                    break;
                }
                const int32_t end = search(net, list, n);
                if (end < 0) {
                    lost = open;
                    break;
                }
                trace(end, net);
            }
            if (lost && worst < 0) {
                worst = i;
            }
            missing += lost;
        }
        if (missing < best.missing) {
            best.missing = missing;
            best.runs = g_count;
            memcpy(g_best, g_runs, sizeof(rte_run) * (size_t)g_count);
        }
        best.tries = round + 1;
        if (worst < 0) {
            break;
        }
        const int32_t net = order[worst]; /* the first that was shut in goes first */
        memmove(&order[1], &order[0], sizeof(int32_t) * (size_t)worst);
        order[0] = net;
    }
    best.missing = nets > 0 ? best.missing : 0;
    memcpy(out, g_best, sizeof(rte_run) * (size_t)best.runs);
    *r = best;
    return 0;
}
