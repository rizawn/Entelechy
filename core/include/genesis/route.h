/*
 * genesis/route.h - Entelechy: copper on a circuit board (C17).
 *
 * A board is a grid of one or two layers. Pads go through both layers and belong to nets. Paths run
 * along the grid; a cell carries copper of one net only. Finds paths by cost (Dijkstra with buckets):
 * length, turns against the grain of a layer, and vias. A net that finds no way is moved to the front
 * and the board is begun again, a bounded number of times; the best try is returned.
 * Not re-entrant: the work space is static. No allocation, no I/O.
 */
#ifndef GENESIS_ROUTE_H
#define GENESIS_ROUTE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define RTE_W 160
#define RTE_H 120
#define RTE_MAX_PADS 2048
#define RTE_MAX_NETS 512
#define RTE_MAX_RUNS 16384

typedef struct rte_pad {
    int32_t x, y, net; /* net -1: nothing is tied to it, but copper keeps away */
} rte_pad;

typedef struct rte_run {
    int32_t layer, x1, y1, x2, y2, net; /* straight along x or y; layer -1: a via at x1 y1 */
} rte_run;

typedef struct rte_result {
    int32_t runs;    /* entries written, those that were given are not among them */
    int32_t missing; /* connections that found no way */
    int32_t tries;
} rte_result;

/* given: copper that is there already and stays. Returns 0, or 1 when a size or value is refused. */
int rte_route(int32_t w, int32_t h, int32_t layers, const rte_pad *pads, int32_t pad_count, int32_t nets,
              const rte_run *given, int32_t given_count, int32_t most_tries, rte_run *out, rte_result *r);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_ROUTE_H */
