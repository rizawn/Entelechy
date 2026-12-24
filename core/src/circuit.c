/* circuit.c - see genesis/circuit.h for units and the model. Pure C17. */
#include "genesis/circuit.h"

#include <math.h>

typedef struct cx {
    double re, im;
} cx;

static cx add(cx a, cx b) { return (cx){a.re + b.re, a.im + b.im}; }
static cx sub(cx a, cx b) { return (cx){a.re - b.re, a.im - b.im}; }
static cx mul(cx a, cx b) { return (cx){a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re}; }
static cx times(double k, cx a) { return (cx){k * a.re, k * a.im}; }
static double size2(cx a) { return a.re * a.re + a.im * a.im; }
static cx inverse(cx a) { return times(1.0 / size2(a), (cx){a.re, -a.im}); }
static int bad(double x, double lo, double hi) { return !(x >= lo && x <= hi); }

/* One entry of a row, kept in a list; every pair of nodes has one in each of the two rows. */
#define MAX_ENTRIES 131072
typedef struct entry {
    cx y;
    int32_t col, next;
} entry;

static entry g_e[MAX_ENTRIES];
static int32_t g_used;
static int32_t g_row[CIRC_MAX_NODES], g_order[CIRC_MAX_NODES], g_up[CIRC_MAX_NODES];
static int32_t g_deg[CIRC_MAX_NODES], g_head[CIRC_MAX_NODES], g_next[CIRC_MAX_NODES], g_prev[CIRC_MAX_NODES];
static int8_t g_gone[CIRC_MAX_NODES];
static cx g_diag[CIRC_MAX_NODES], g_rhs[CIRC_MAX_NODES];

static int32_t root_of(int32_t i)
{
    while (g_up[i] != i) {
        g_up[i] = g_up[g_up[i]];
        i = g_up[i];
    }
    return i;
}

static void join(int32_t a, int32_t b)
{
    a = root_of(a);
    b = root_of(b);
    g_up[a > b ? a : b] = a > b ? b : a; /* the lowest node leads, and is the one at 0 V */
}

static int add_half(int32_t row, int32_t col, cx y)
{
    int32_t k = g_row[row];
    while (k >= 0 && g_e[k].col != col) {
        k = g_e[k].next;
    }
    if (k >= 0) {
        g_e[k].y = add(g_e[k].y, y);
        return 0;
    }
    if (g_used == MAX_ENTRIES) {
        return -1;
    }
    g_e[g_used] = (entry){y, col, g_row[row]};
    g_row[row] = g_used++;
    return 1;
}

/* Adds y to the places (i, j) and (j, i). Returns 1 when they are new, -1 when there is no room. */
static int add_pair(int32_t i, int32_t j, cx y)
{
    const int fresh = add_half(i, j, y);
    return fresh < 0 || add_half(j, i, y) < 0 ? -1 : fresh;
}

/* A part that sees u . v and drives y * (u . v) through the same terminals. */
static int stamp(const int32_t *at, const double *u, int count, cx y)
{
    for (int i = 0; i < count; ++i) {
        if (root_of(at[i]) == at[i]) {
            continue;
        }
        g_diag[at[i]] = add(g_diag[at[i]], times(u[i] * u[i], y));
        for (int j = i + 1; j < count; ++j) {
            if (at[i] == at[j]) {
                g_diag[at[i]] = add(g_diag[at[i]], times(2.0 * u[i] * u[j], y));
            } else if (root_of(at[j]) != at[j] && add_pair(at[i], at[j], times(u[i] * u[j], y)) < 0) {
                return 0;
            }
        }
    }
    return 1;
}

static void unlist(int32_t i)
{
    if (g_prev[i] >= 0) {
        g_next[g_prev[i]] = g_next[i];
    } else {
        g_head[g_deg[i]] = g_next[i];
    }
    if (g_next[i] >= 0) {
        g_prev[g_next[i]] = g_prev[i];
    }
}

static void list(int32_t i)
{
    g_prev[i] = -1;
    g_next[i] = g_head[g_deg[i]];
    if (g_next[i] >= 0) {
        g_prev[g_next[i]] = i;
    }
    g_head[g_deg[i]] = i;
}

/* Eliminates one node after the other, the one with the fewest neighbours first. */
static circ_status factor(int32_t nodes, int32_t *count)
{
    *count = 0;
    int32_t left = 0, low = 0;
    for (int32_t i = 0; i < nodes; ++i) {
        g_head[i] = -1;
    }
    for (int32_t i = 0; i < nodes; ++i) {
        g_gone[i] = (int8_t)(root_of(i) == i);
        g_deg[i] = 0;
        for (int32_t k = g_row[i]; k >= 0; k = g_e[k].next) {
            ++g_deg[i];
        }
        if (!g_gone[i]) {
            list(i);
            ++left;
        }
    }
    for (; left > 0; --left) {
        while (g_head[low] < 0) {
            ++low;
        }
        const int32_t p = g_head[low];
        unlist(p);
        g_gone[p] = 1;
        g_order[(*count)++] = p;
        if (!(size2(g_diag[p]) > 1e-30)) {
            return CIRC_ERR_SINGULAR;
        }
        const cx inv = inverse(g_diag[p]);
        for (int32_t k = g_row[p]; k >= 0; k = g_e[k].next) {
            const int32_t i = g_e[k].col;
            if (g_gone[i]) {
                continue;
            }
            const cx f = mul(g_e[k].y, inv);
            g_diag[i] = sub(g_diag[i], mul(f, g_e[k].y));
            int32_t deg = g_deg[i] - 1;
            unlist(i);
            for (int32_t m = g_e[k].next; m >= 0; m = g_e[m].next) {
                const int32_t j = g_e[m].col;
                if (g_gone[j]) {
                    continue;
                }
                const int fresh = add_pair(i, j, times(-1.0, mul(f, g_e[m].y)));
                if (fresh < 0) {
                    return CIRC_ERR_SIZE;
                }
                if (fresh) { /* j comes later in this list and is moved then */
                    ++deg;
                    unlist(j);
                    ++g_deg[j];
                    list(j);
                }
            }
            g_deg[i] = deg;
            list(i);
            low = deg < low ? deg : low;
        }
    }
    return CIRC_OK;
}

static void substitute(circ_node *n, int32_t nodes, int32_t count)
{
    static int32_t place[CIRC_MAX_NODES];
    for (int32_t i = 0; i < nodes; ++i) {
        place[i] = -1; /* a node at 0 V takes no part */
        n[i].re = n[i].im = 0.0;
    }
    for (int32_t k = 0; k < count; ++k) {
        place[g_order[k]] = k;
    }
    for (int32_t k = 0; k < count; ++k) {
        const int32_t p = g_order[k];
        const cx f = mul(g_rhs[p], inverse(g_diag[p]));
        for (int32_t m = g_row[p]; m >= 0; m = g_e[m].next) {
            if (place[g_e[m].col] > k) {
                g_rhs[g_e[m].col] = sub(g_rhs[g_e[m].col], mul(g_e[m].y, f));
            }
        }
    }
    for (int32_t k = count - 1; k >= 0; --k) {
        const int32_t p = g_order[k];
        cx s = g_rhs[p];
        for (int32_t m = g_row[p]; m >= 0; m = g_e[m].next) {
            if (place[g_e[m].col] > k) {
                s = sub(s, mul(g_e[m].y, (cx){n[g_e[m].col].re, n[g_e[m].col].im}));
            }
        }
        s = mul(s, inverse(g_diag[p]));
        n[p].re = s.re;
        n[p].im = s.im;
    }
}

static circ_status check(const circ_branch *w, int32_t branches, const circ_trafo *t, int32_t trafos, int32_t nodes)
{
    for (int32_t i = 0; i < branches; ++i) {
        if (w[i].a < 0 || w[i].a >= nodes || w[i].b < 0 || w[i].b >= nodes ||
            bad(w[i].r, CIRC_MIN_OHM, 1e9) || bad(w[i].x, -1e9, 1e9) || bad(w[i].e_re, -1e6, 1e6) ||
            bad(w[i].e_im, -1e6, 1e6) || bad(w[i].most, -1e9, 1e9) || bad(w[i].most_in, -1e9, 1e9)) {
            return CIRC_ERR_VALUE;
        }
    }
    for (int32_t i = 0; i < trafos; ++i) {
        const int32_t at[4] = {t[i].a, t[i].b, t[i].c, t[i].d};
        for (int k = 0; k < 4; ++k) {
            if (at[k] < 0 || at[k] >= nodes) {
                return CIRC_ERR_VALUE;
            }
        }
        if ((at[0] == at[1]) != (at[2] == at[3]) || bad(t[i].ratio, 1e-3, 1e3) || bad(t[i].r, CIRC_MIN_OHM, 1e9) ||
            bad(t[i].x, 0.0, 1e9)) {
            return CIRC_ERR_VALUE;
        }
    }
    return CIRC_OK;
}

/* Matrix and right side for the present limits. */
static int assemble(int32_t nodes, const circ_branch *w, int32_t branches, const circ_trafo *t, int32_t trafos)
{
    static const double pair[2] = {1.0, -1.0};
    g_used = 0;
    for (int32_t i = 0; i < nodes; ++i) {
        g_row[i] = -1;
        g_diag[i] = (cx){1e-12, 0.0};
        g_rhs[i] = (cx){0.0, 0.0};
    }
    for (int32_t i = 0; i < branches; ++i) {
        if (w[i].a == w[i].b) {
            continue; /* an open contact */
        }
        const int32_t at[2] = {w[i].a, w[i].b};
        const cx y = inverse((cx){w[i].r, w[i].x});
        cx in = mul((cx){w[i].e_re, w[i].e_im}, y);
        if (w[i].limited) {
            in = (cx){-w[i].i_re, -w[i].i_im}; /* a fixed current instead of a fixed voltage */
        } else if (!stamp(at, pair, 2, y)) {
            return 0;
        }
        g_rhs[at[0]] = add(g_rhs[at[0]], in);
        g_rhs[at[1]] = sub(g_rhs[at[1]], in);
    }
    for (int32_t i = 0; i < trafos; ++i) {
        if (t[i].a == t[i].b) {
            continue;
        }
        const int32_t at[4] = {t[i].a, t[i].b, t[i].c, t[i].d};
        const double u[4] = {t[i].ratio, -t[i].ratio, -1.0, 1.0};
        if (!stamp(at, u, 4, inverse((cx){t[i].r, t[i].x}))) {
            return 0;
        }
    }
    return 1;
}

/* Phases of the source at w[i]: three branches in a row that end on one star point are one machine. */
static int phases(const circ_branch *w, int32_t branches, int32_t i)
{
    return i + 2 < branches && w[i].b == w[i + 1].b && w[i].b == w[i + 2].b && w[i].most >= 0.0 && w[i + 1].most >= 0.0 &&
                   w[i + 2].most >= 0.0
               ? 3
               : 1;
}

/* Holds or frees one source of so many phases after a solution. Returns 1 when something changed.
 * The phases are scaled together: held one by one, their currents would not add up to nothing at the star point. */
static int limit(circ_branch *w, int phase, const circ_node *n, int may_free)
{
    double along = 0.0, full = 0.0, with_e = 0.0, amps = 0.0;
    for (int k = 0; k < phase; ++k) {
        const cx v = {n[w[k].a].re - n[w[k].b].re, n[w[k].a].im - n[w[k].b].im}, e = {w[k].e_re, w[k].e_im}, z = {w[k].r, w[k].x};
        if (!w->limited) {
            const cx i = mul(sub(v, e), inverse(z));
            w[k].i_re = i.re;
            w[k].i_im = i.im;
            with_e += i.re * e.re + i.im * e.im;
            amps = fmax(amps, sqrt(size2(i)));
        } else {
            /* what it would have to be inside for this current; beyond its real e it is no limit any more */
            const cx inside = sub(v, mul((cx){w[k].i_re, w[k].i_im}, z));
            along += inside.re * e.re + inside.im * e.im;
            full += size2(e);
        }
    }
    if (w->limited) {
        if (!(may_free && full > 0.0 && (w->limited > 0 ? along > full * (1.0 + 1e-9) : along < full * (1.0 - 1e-9)))) {
            return 0;
        }
        for (int k = 0; k < phase; ++k) {
            w[k].limited = 0;
        }
        return 1;
    }
    const double most = with_e < 0.0 ? w->most : w->most_in;
    if (most < 0.0 || amps <= most * (1.0 + 1e-9) + 1e-9) {
        return 0;
    }
    for (int k = 0; k < phase; ++k) {
        w[k].i_re *= most / amps;
        w[k].i_im *= most / amps;
        w[k].limited = with_e < 0.0 ? 1 : -1;
    }
    return 1;
}

circ_status circ_solve(circ_node *n, int32_t nodes, circ_branch *w, int32_t branches, circ_trafo *t, int32_t trafos)
{
    if (nodes < 0 || nodes > CIRC_MAX_NODES || branches < 0 || branches > CIRC_MAX_BRANCHES || trafos < 0 ||
        trafos > CIRC_MAX_TRAFOS) {
        return CIRC_ERR_SIZE;
    }
    const circ_status fine = check(w, branches, t, trafos, nodes);
    if (fine != CIRC_OK) {
        return fine;
    }
    for (int32_t i = 0; i < nodes; ++i) {
        g_up[i] = i;
    }
    for (int32_t i = 0; i < branches; ++i) {
        join(w[i].a, w[i].b);
        w[i].limited = 0;
        w[i].i_re = w[i].i_im = 0.0;
    }
    for (int32_t i = 0; i < trafos; ++i) {
        join(t[i].a, t[i].b);
        join(t[i].c, t[i].d);
    }
    int changed = 1;
    for (int round = 0; round < 24 && changed; ++round) {
        int32_t count = 0;
        if (!assemble(nodes, w, branches, t, trafos)) {
            return CIRC_ERR_SIZE;
        }
        const circ_status s = factor(nodes, &count);
        if (s != CIRC_OK) {
            return s;
        }
        substitute(n, nodes, count);
        changed = 0;
        for (int32_t i = 0, k; i < branches; i += k) {
            k = phases(w, branches, i);
            changed |= w[i].a != w[i].b && limit(&w[i], k, n, round < 12);
        }
    }
    for (int32_t i = 0; i < nodes; ++i) {
        n[i].island = root_of(i);
        if (!(fabs(n[i].re) < 1e12 && fabs(n[i].im) < 1e12)) {
            return CIRC_ERR_SINGULAR;
        }
    }
    for (int32_t i = 0; i < trafos; ++i) {
        t[i].i_re = t[i].i_im = 0.0;
        if (t[i].a == t[i].b) {
            continue;
        }
        const cx p = {n[t[i].a].re - n[t[i].b].re, n[t[i].a].im - n[t[i].b].im};
        const cx s = {n[t[i].c].re - n[t[i].d].re, n[t[i].c].im - n[t[i].d].im};
        const cx out = mul(sub(times(t[i].ratio, p), s), inverse((cx){t[i].r, t[i].x}));
        t[i].i_re = out.re;
        t[i].i_im = out.im;
    }
    return changed ? CIRC_UNSETTLED : CIRC_OK;
}
