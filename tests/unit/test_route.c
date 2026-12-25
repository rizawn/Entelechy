/* Copper on a board: every net joined, no two nets on one place, bounded time. */
#include "check.h"
#include "genesis/route.h"

#include <stdlib.h>
#include <string.h>
#include <time.h>

static rte_run runs[RTE_MAX_RUNS];
static rte_pad pads[RTE_MAX_PADS];
static int32_t owner[2][RTE_H][RTE_W], up[2 * RTE_W * RTE_H];

static int32_t top(int32_t i)
{
    while (up[i] != i) {
        i = up[i] = up[up[i]];
    }
    return i;
}
static int32_t cell(int32_t l, int32_t x, int32_t y) { return (l * RTE_H + y) * RTE_W + x; }
static void join(int32_t a, int32_t b) { up[top(a)] = top(b); }

/* Goes over the finished board without trusting the router: returns nets that are not whole. */
static int32_t audit(const rte_run *q, int32_t n, int32_t pad_count, int32_t nets, int32_t *shorts)
{
    *shorts = 0;
    for (int32_t i = 0; i < 2 * RTE_W * RTE_H; ++i) {
        up[i] = i;
    }
    memset(owner, 0xff, sizeof owner);
    for (int32_t i = 0; i < pad_count; ++i) {
        owner[0][pads[i].y][pads[i].x] = owner[1][pads[i].y][pads[i].x] = pads[i].net < 0 ? 9999 : pads[i].net;
        join(cell(0, pads[i].x, pads[i].y), cell(1, pads[i].x, pads[i].y));
    }
    for (int32_t i = 0; i < n; ++i) {
        if (q[i].layer < 0) {
            for (int l = 0; l < 2; ++l) {
                int32_t *o = &owner[l][q[i].y1][q[i].x1];
                *shorts += *o != -1 && *o != q[i].net;
                *o = q[i].net;
            }
            join(cell(0, q[i].x1, q[i].y1), cell(1, q[i].x1, q[i].y1));
            continue;
        }
        const int32_t dx = (q[i].x2 > q[i].x1) - (q[i].x2 < q[i].x1), dy = (q[i].y2 > q[i].y1) - (q[i].y2 < q[i].y1);
        for (int32_t x = q[i].x1, y = q[i].y1;; x += dx, y += dy) {
            int32_t *o = &owner[q[i].layer][y][x];
            *shorts += *o != -1 && *o != q[i].net;
            *o = q[i].net;
            join(cell(q[i].layer, x, y), cell(q[i].layer, q[i].x1, q[i].y1));
            if (x == q[i].x2 && y == q[i].y2) {
                break;
            }
        }
    }
    int32_t broken = 0;
    for (int32_t net = 0; net < nets; ++net) {
        int32_t first = -1;
        for (int32_t i = 0; i < pad_count; ++i) {
            if (pads[i].net == net) {
                const int32_t c = top(cell(0, pads[i].x, pads[i].y));
                broken += first >= 0 && c != first;
                first = first < 0 ? c : first;
            }
        }
    }
    return broken;
}

int main(void)
{
    rte_result r;
    int32_t shorts;
    /* two wires that have to cross: one layer cannot, two can */
    pads[0] = (rte_pad){0, 5, 0};
    pads[1] = (rte_pad){10, 5, 0};
    pads[2] = (rte_pad){5, 0, 1};
    pads[3] = (rte_pad){5, 10, 1};
    CHECK(rte_route(11, 11, 1, pads, 4, 2, NULL, 0, 20, runs, &r) == 0);
    CHECK(r.missing == 1);
    CHECK(rte_route(11, 11, 2, pads, 4, 2, NULL, 0, 20, runs, &r) == 0);
    CHECK(r.missing == 0 && audit(runs, r.runs, 4, 2, &shorts) == 0 && shorts == 0);
    /* copper that is there stays and is used */
    const rte_run given[2] = {{0, 0, 5, 7, 5, 0}, {-1, 7, 5, 0, 0, 0}};
    CHECK(rte_route(11, 11, 2, pads, 4, 2, given, 2, 20, runs, &r) == 0);
    CHECK(r.missing == 0);
    memmove(runs + 2, runs, sizeof(rte_run) * (size_t)r.runs);
    memcpy(runs, given, sizeof given);
    CHECK(audit(runs, r.runs + 2, 4, 2, &shorts) == 0 && shorts == 0);
    /* refused */
    CHECK(rte_route(500, 11, 2, pads, 4, 2, NULL, 0, 20, runs, &r) == 1);
    CHECK(rte_route(11, 11, 2, pads, 4, 1, NULL, 0, 20, runs, &r) == 1);
    CHECK(rte_route(11, 11, 3, pads, 4, 2, NULL, 0, 20, runs, &r) == 1);
    const rte_run bad = {0, 0, 0, 5, 5, 0};
    CHECK(rte_route(11, 11, 2, pads, 4, 2, &bad, 1, 20, runs, &r) == 1);
    const rte_run over = {0, 5, 0, 5, 9, 0};
    CHECK(rte_route(11, 11, 2, pads, 4, 2, &over, 1, 20, runs, &r) == 1);
    /* boards of chips, wired at random */
    srand(4);
    int whole = 0;
    double most = 0.0;
    for (int round = 0; round < 60; ++round) {
        int32_t n = 0;
        for (int32_t cy = 0; cy < 2; ++cy) {
            for (int32_t cx = 0; cx < 3; ++cx) {
                for (int32_t k = 0; k < 16; ++k) {
                    pads[n++] = (rte_pad){4 + cx * 22 + 2 * (k % 8), 6 + cy * 20 + (k < 8 ? 6 : 0), -1};
                }
            }
        }
        const int32_t nets = 30;
        for (int32_t i = 0; i < 2 * nets; ++i) {
            int32_t p;
            do {
                p = rand() % n;
            } while (pads[p].net >= 0);
            pads[p].net = i % nets;
        }
        const clock_t t = clock();
        CHECK(rte_route(72, 42, 2, pads, n, nets, NULL, 0, 30, runs, &r) == 0);
        const double ms = 1000.0 * (double)(clock() - t) / CLOCKS_PER_SEC;
        most = ms > most ? ms : most;
        const int32_t broken = audit(runs, r.runs, n, nets, &shorts);
        CHECK(shorts == 0);
        CHECK(broken == r.missing);
        whole += r.missing == 0;
    }
    printf("boards of 6 chips and 30 nets: %d of 60 whole, slowest %.0f ms\n", whole, most);
    CHECK(whole >= 57);
    return DONE("test_route");
}
