/* analog.c - see genesis/analog.h for units and the model. Pure C17. */
#include "genesis/analog.h"

#include <math.h>
#include <string.h>

#define VT 0.02585   /* thermal volts at 27 C */
#define LEAK 1e-12   /* siemens from every node to its reference, so that a loose node has an answer */
#define ROUNDS 48
#define BLUR 1e-2    /* volts: a node that is less certain than this has no answer yet */
/* Farad between base and emitter. Two transistors that turn each other over leave their old answer all at once;
   with a charge at the base there is always a next one near by when the step is short enough. More than a real
   small transistor has, so that this takes some steps of a tenth of a microsecond and not of a nanosecond. */
#define BASE 2e-9
#define ZENER_KNEE 5e-3 /* A at the zener volts */

static const ana_part *g_p;
static int32_t g_parts, g_nodes, g_count;
static int32_t g_up[ANA_MAX_NODES], g_row[ANA_MAX_NODES], g_node[ANA_MAX_NODES];
/* The matrix lies close together: rows a power of two apart would push each other out of the cache. */
static double g_a[ANA_MAX_NODES * ANA_MAX_NODES], g_b[ANA_MAX_NODES];
#define A(i, j) g_a[(size_t)(i) * (size_t)g_count + (size_t)(j)]
/* Where the matrix can ever hold something, worked out once: for every row k the columns behind k, g_from[k] to
   g_from[k + 1] of g_to. The same list serves for the column k, whose rows it names. */
#define WORDS (ANA_MAX_NODES / 64)
static uint64_t g_mask[ANA_MAX_NODES][WORDS];
static int32_t g_from[ANA_MAX_NODES + 1];
static int16_t g_to[ANA_MAX_NODES * ANA_MAX_NODES / 2];
static int g_dirty; /* something may stand outside of those places */
static double g_try[ANA_MAX_NODES], g_blur[ANA_MAX_NODES];
/* Which rail an amplifier leans on (-1, 0, 1), and how a source, regulator or its like is held. */
static int8_t g_zone[ANA_MAX_PARTS];
static int g_first;     /* the first round of a search */
static double g_crutch; /* siemens added to every node while a way to an answer is looked for */

static const int8_t PINS[ANA_KINDS] = {2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 5, 3, 4};

int ana_pins(int32_t kind) { return kind >= 0 && kind < ANA_KINDS ? PINS[kind] : 0; }

static int bad(double x, double lo, double hi) { return !(x >= lo && x <= hi); }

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
    g_up[a > b ? a : b] = a > b ? b : a;
}

int32_t ana_island(int32_t node) { return node >= 0 && node < g_nodes ? root_of(node) : -1; }

static int fine(const ana_part *p)
{
    const double *q = p->p;
    switch (p->kind) {
    case ANA_RESISTOR: return !bad(q[0], 1e-4, 1e13);
    case ANA_CAPACITOR: return !bad(q[0], 1e-12, 100.0) && !bad(q[1], 0.0, 1e6);
    case ANA_COIL: return !bad(q[0], 1e-9, 1e4) && !bad(q[1], 1e-4, 1e6);
    case ANA_SOURCE: return !bad(q[0], -1e5, 1e5) && !bad(q[1], 1e-4, 1e9) && !bad(q[2], 0.0, 1e6) && !bad(q[3], 0.0, 1e5) && !bad(q[4], -1e4, 1e4);
    case ANA_CURRENT: return !bad(q[0], -1e4, 1e4);
    case ANA_DIODE: return !bad(q[0], 1e-30, 1e-3) && !bad(q[1], 0.5, 10.0) && !bad(q[2], 1e-4, 1e6) && !bad(q[3], 0.0, 1e4) && !bad(q[4], 0.0, 1e3);
    case ANA_NPN:
    case ANA_PNP: return !bad(q[0], 1e-30, 1e-3) && !bad(q[1], 1.0, 1e5) && !bad(q[2], 0.01, 1e5) && !bad(q[3], 1e-4, 1e6);
    case ANA_NMOS:
    case ANA_PMOS: return !bad(q[0], 0.0, 50.0) && !bad(q[1], 1e-9, 1e4) && !bad(q[2], 0.0, 1.0) && !bad(q[3], 1e-14, 1e-3);
    case ANA_AMPLIFIER: return !bad(q[0], 1.0, 1e6) && !bad(q[1], 1e-2, 1e6) && !bad(q[2], 1e-9, 10.0);
    case ANA_REGULATOR: return !bad(q[0], 0.0, 1e4) && !bad(q[1], 0.0, 100.0) && !bad(q[2], 1e-4, 1e6) && !bad(q[3], 1e-6, 1e4) && !bad(q[4], 0.0, 1.0);
    case ANA_TRAFO: return !bad(q[0], 1e-3, 1e3) && !bad(q[1], 1e-4, 1e9);
    default: return 0;
    }
}

/* Every part ties its pins to each other; whoever is taken out ties those that are left behind it. */
static void lay_out(const ana_part *p, int32_t parts)
{
    const int32_t n = g_count, words = (n + 63) / 64;
    for (int32_t i = 0; i < n; ++i) {
        memset(g_mask[i], 0, sizeof(uint64_t) * (size_t)words);
    }
    for (int32_t i = 0; i < parts; ++i) {
        const int pins = ana_pins(p[i].kind);
        for (int k = 0; k < pins; ++k) {
            const int32_t r = g_row[p[i].n[k]];
            for (int m = 0; r >= 0 && m < pins; ++m) {
                const int32_t c = g_row[p[i].n[m]];
                if (c > r) {
                    g_mask[r][c / 64] |= 1ULL << (c % 64);
                } else if (c >= 0 && c < r) {
                    g_mask[c][r / 64] |= 1ULL << (r % 64);
                }
            }
        }
    }
    int32_t at = 0;
    for (int32_t k = 0; k < n; ++k) {
        g_from[k] = at;
        for (int32_t j = k + 1; j < n; ++j) {
            if (g_mask[k][j / 64] == 0) {
                j |= 63;
            } else if (g_mask[k][j / 64] >> (j % 64) & 1) {
                g_to[at++] = (int16_t)j;
            }
        }
        for (int32_t m = g_from[k]; m < at; ++m) {
            const int32_t j = g_to[m];
            for (int32_t q = j / 64; q < words; ++q) {
                g_mask[j][q] |= g_mask[k][q]; /* bits up to j itself are never looked at */
            }
        }
    }
    g_from[n] = at;
    g_dirty = 1;
}

ana_status ana_open(const ana_part *p, int32_t parts, int32_t nodes)
{
    static int32_t deg[ANA_MAX_NODES];
    g_parts = g_nodes = g_count = 0;
    if (parts < 0 || parts > ANA_MAX_PARTS || nodes < 0 || nodes > ANA_MAX_NODES) {
        return ANA_ERR_SIZE;
    }
    for (int32_t i = 0; i < nodes; ++i) {
        g_up[i] = i;
        deg[i] = 0;
    }
    for (int32_t i = 0; i < parts; ++i) {
        const int pins = ana_pins(p[i].kind);
        if (!pins) {
            return ANA_ERR_VALUE;
        }
        for (int k = 0; k < pins; ++k) {
            if (p[i].n[k] < 0 || p[i].n[k] >= nodes) {
                return ANA_ERR_VALUE;
            }
        }
        if (!fine(&p[i])) {
            return ANA_ERR_VALUE;
        }
        for (int k = 0; k < pins; ++k) {
            deg[p[i].n[k]] += pins - 1;
            if (k > 0 && !(p[i].kind == ANA_TRAFO && k == 2)) {
                join(p[i].n[k - 1], p[i].n[k]);
            }
        }
        g_zone[i] = 0;
    }
    /* few neighbours first: little fills in */
    for (int32_t i = 0; i < nodes; ++i) {
        if (root_of(i) == i) {
            g_row[i] = -1;
            continue;
        }
        int32_t at = g_count++;
        while (at > 0 && deg[g_node[at - 1]] > deg[i]) {
            g_node[at] = g_node[at - 1];
            --at;
        }
        g_node[at] = i;
    }
    for (int32_t k = 0; k < g_count; ++k) {
        g_row[g_node[k]] = k;
    }
    lay_out(p, parts);
    g_p = p;
    g_parts = parts;
    g_nodes = nodes;
    return ANA_OK;
}

/* Current into pin row grows by y for every volt of node col. */
static void put(int32_t row, int32_t col, double y)
{
    const int32_t r = g_row[row], c = g_row[col];
    if (r >= 0 && c >= 0) {
        A(r, c) += y;
    }
}

static void push(int32_t row, double amps)
{
    if (g_row[row] >= 0) {
        g_b[g_row[row]] += amps;
    }
}

/* A current i0 + y * (v - v0) from a to b, as seen at the present volts u = v0. */
static void between(int32_t a, int32_t b, double y, double i, double u)
{
    const double rest = i - y * u;
    put(a, a, y);
    put(b, b, y);
    put(a, b, -y);
    put(b, a, -y);
    push(a, -rest);
    push(b, rest);
}

/* An exponential that goes on as a straight line once it is steeper than 1 / ohm. */
static double junction(double u, double is, double vt, double ohm, double *slope)
{
    const double knee = vt * log(vt / (is * ohm));
    if (knee > 0.0 && u > knee) {
        *slope = 1.0 / ohm;
        return is * (exp(knee / vt) - 1.0) + (u - knee) / ohm;
    }
    if (u < -40.0 * vt) {
        *slope = 0.0;
        return -is;
    }
    const double e = exp(u / vt);
    *slope = is * e / vt;
    return is * (e - 1.0);
}

static double diode(const double *q, double u, double *slope)
{
    double i = junction(u, q[0], VT * q[1], q[2], slope) - q[4];
    if (q[3] > 0.0) {
        /* the same curve turned round, laid so that ZENER_KNEE flows at the zener volts */
        const double vt = 0.04, is = ZENER_KNEE * 1e-9;
        double s = 0.0;
        i -= junction(vt * log(1e9) - q[3] - u, is, vt, q[2], &s);
        *slope += s;
    }
    *slope += 1e-9; /* no diode shuts better than a gigaohm */
    return i + 1e-9 * u;
}

typedef struct tri {
    double i0, i1;             /* into the first and second pin */
    double d00, d01, d10, d11; /* change of i0, i1 with the first and second volt against the third pin */
} tri;

/* Base and collector current, volts against the emitter. */
static tri bipolar(const double *q, double ube, double uce)
{
    double gf, gr;
    const double f = junction(ube, q[0], VT, q[3], &gf), r = junction(ube - uce, q[0], VT, q[3], &gr);
    tri t;
    t.i0 = f / q[1] + r / q[2] + 1e-12 * ube;
    t.i1 = f - r - r / q[2] + 1e-12 * uce;
    t.d00 = gf / q[1] + gr / q[2] + 1e-12;
    t.d01 = -gr / q[2];
    t.d10 = gf - gr - gr / q[2];
    t.d11 = gr + gr / q[2] + 1e-12;
    return t;
}

/* Drain current, volts against the source, with the diode between source and drain that every one has. */
static tri field(const double *q, double ugs, double uds)
{
    const int turned = uds < 0.0;
    const double ds = fabs(uds), over = (turned ? ugs - uds : ugs) - q[0], more = 1.0 + q[2] * ds;
    double i = 0.0, gm = 0.0, gd = 0.0, gb;
    if (over > 0.0) {
        if (ds < over) {
            i = q[1] * (over - 0.5 * ds) * ds * more;
            gm = q[1] * ds * more;
            gd = q[1] * ((over - ds) * more + (over - 0.5 * ds) * ds * q[2]);
        } else {
            i = 0.5 * q[1] * over * over * more;
            gm = q[1] * over * more;
            gd = 0.5 * q[1] * over * over * q[2];
        }
    }
    tri t = {0};
    t.i1 = turned ? -i : i;
    t.d10 = turned ? -gm : gm;
    t.d11 = turned ? gm + gd : gd;
    t.i1 -= junction(-uds, 1e-12, VT, 0.05, &gb);
    t.d11 += gb + 1e-12;
    t.i1 += 1e-12 * uds;
    return t;
}

/* Puts a part with three pins in; s turns every sign for PNP and P-channel. */
static void three(const ana_part *p, double s, const double *v, tri (*law)(const double *, double, double))
{
    const int32_t a = p->n[0], b = p->n[1], c = p->n[2];
    const double u0 = v[a] - v[c], u1 = v[b] - v[c];
    const tri t = law(p->p, s * u0, s * u1);
    const double r0 = s * t.i0 - t.d00 * u0 - t.d01 * u1, r1 = s * t.i1 - t.d10 * u0 - t.d11 * u1;
    put(a, a, t.d00);
    put(a, b, t.d01);
    put(a, c, -t.d00 - t.d01);
    put(b, a, t.d10);
    put(b, b, t.d11);
    put(b, c, -t.d10 - t.d11);
    put(c, a, -t.d00 - t.d10);
    put(c, b, -t.d01 - t.d11);
    put(c, c, t.d00 + t.d01 + t.d10 + t.d11);
    push(a, -r0);
    push(b, -r1);
    push(c, r0 + r1);
}

/* Inner volts of an amplifier against the middle of its supply: what it aims at, held back by its pole. */
static double inner(const ana_part *p, const ana_state *s, const double *v, double dt, double *gain)
{
    const double k = dt / p->p[2];
    *gain = p->p[0] * k / (1.0 + k);
    return s->x / (1.0 + k) + *gain * (v[p->n[0]] - v[p->n[1]]);
}

static double rail(const ana_part *p, const double *v) { return fmax(0.5 * (v[p->n[3]] - v[p->n[4]]), 0.0); }

static void amplifier(int32_t k, const ana_state *s, const double *v, double dt)
{
    const ana_part *p = &g_p[k];
    const int32_t o = p->n[2], hi = p->n[3], lo = p->n[4];
    const double y = 1.0 / p->p[1], top = rail(p, v);
    double gain;
    const double e = inner(p, s, v, dt, &gain);
    /* from one rail to the other only through the middle, else Newton's method hops for ever */
    int zone = e > top ? 1 : e < -top ? -1 : 0;
    zone = zone * g_zone[k] < 0 ? 0 : zone;
    g_zone[k] = (int8_t)zone;
    /* out = middle + e behind y; the current comes from vcc or goes to vee */
    const double now = 0.5 * (v[hi] + v[lo]) + (zone ? zone * top : e) - v[o];
    const int32_t from = now >= 0.0 ? hi : lo;
    const double rest = zone ? 0.0 : y * (e - gain * (v[p->n[0]] - v[p->n[1]]));
    const double yh = y * (0.5 + 0.5 * zone), yl = y * (0.5 - 0.5 * zone);
    put(o, o, y);
    put(o, hi, -yh);
    put(o, lo, -yl);
    push(o, rest);
    put(from, o, -y);
    put(from, hi, yh);
    put(from, lo, yl);
    push(from, -rest);
    if (!zone) {
        put(o, p->n[0], -y * gain);
        put(o, p->n[1], y * gain);
        put(from, p->n[0], y * gain);
        put(from, p->n[1], -y * gain);
    }
    between(hi, lo, 1e-5, 1e-5 * (v[hi] - v[lo]), v[hi] - v[lo]); /* its own needs */
    between(p->n[0], p->n[1], 1e-7, 1e-7 * (v[p->n[0]] - v[p->n[1]]), v[p->n[0]] - v[p->n[1]]);
}

/* 0: holds its volts, 1: too little comes in, 2: at its most, 3: nothing leaves. Amperes out in *i. */
static int regulator(const ana_part *p, const double *v, double *i, int8_t *zone)
{
    const double in = v[p->n[0]] - v[p->n[1]] - p->p[1], out = v[p->n[2]] - v[p->n[1]];
    const int low = in < p->p[0];
    *i = ((low ? in : p->p[0]) - out) / p->p[2];
    if (zone) { /* from nothing to the most only through the middle, as with the amplifier */
        const int next = *i <= 0.0 ? -1 : *i >= p->p[3] ? 1 : 0;
        const int through = next * *zone < 0;
        *zone = (int8_t)(through ? 0 : next);
        if (through) {
            return low;
        }
    }
    if (*i <= 0.0) {
        *i = 0.0;
        return 3;
    }
    if (*i >= p->p[3]) {
        *i = p->p[3];
        return 2;
    }
    return low;
}

/* Volts of a source at the end of a step; a square wave is taken in the middle, no step crosses its edges. */
static double emf(const double *q, const ana_state *s, double dt)
{
    if (q[3] == 0.0) {
        return q[0];
    }
    const double x = s->x + dt * fabs(q[4]) * (q[4] < 0.0 ? 0.5 : 1.0);
    return q[0] + q[3] * (q[4] < 0.0 ? (x - floor(x) < 0.5 ? 1.0 : -1.0) : sin(6.283185307179586 * x));
}

static void assemble(const ana_state *s, const double *v, double dt)
{
    if (g_dirty) {
        memset(g_a, 0, sizeof(double) * (size_t)g_count * (size_t)g_count);
        g_dirty = 0;
    }
    for (int32_t i = 0; i < g_count; ++i) {
        for (int32_t m = g_from[i]; m < g_from[i + 1]; ++m) {
            A(i, g_to[m]) = 0.0;
            A(g_to[m], i) = 0.0;
        }
        A(i, i) = LEAK + g_crutch;
        g_b[i] = 0.0;
    }
    for (int32_t k = 0; k < g_parts; ++k) {
        const ana_part *p = &g_p[k];
        const int32_t a = p->n[0], b = p->n[1];
        const double *q = p->p, u = v[a] - v[b];
        double y, i;
        switch (p->kind) {
        case ANA_RESISTOR: between(a, b, 1.0 / q[0], u / q[0], u); break;
        case ANA_CAPACITOR:
            y = 1.0 / (q[1] + dt / q[0]);
            between(a, b, y, y * (u - s[k].x), u);
            break;
        case ANA_COIL:
            y = 1.0 / (q[1] + q[0] / dt);
            between(a, b, y, y * (u + q[0] / dt * s[k].x), u);
            break;
        case ANA_SOURCE:
            y = 1.0 / q[1];
            i = (u - emf(q, &s[k], dt)) * y;
            /* the first guess knows nothing of the load: it is made without the limit */
            if (q[2] > 0.0 && i < -q[2] && !g_first) {
                /* A trace of slope, so that a big supply into a small load is not sent past all bounds. */
                between(a, b, 1e-9 + 1e-8 * q[2], -q[2], u);
            } else {
                between(a, b, y, i, u);
            }
            break;
        case ANA_CURRENT:
            push(a, -q[0]);
            push(b, q[0]);
            break;
        case ANA_DIODE:
            i = diode(q, u, &y);
            between(a, b, y, i, u);
            break;
        case ANA_NPN:
        case ANA_PNP:
        case ANA_NMOS:
        case ANA_PMOS: {
            const double g = v[a] - v[p->n[2]];
            const int field_effect = p->kind >= ANA_NMOS;
            three(p, p->kind == ANA_NMOS || p->kind == ANA_NPN ? 1.0 : -1.0, v, field_effect ? field : bipolar);
            y = (field_effect ? q[3] : BASE) / dt;
            between(a, p->n[2], y, y * (g - s[k].x), g);
            break;
        }
        case ANA_AMPLIFIER: amplifier(k, &s[k], v, dt); break;
        case ANA_REGULATOR: {
            const int32_t o = p->n[2];
            const int how = regulator(p, v, &i, &g_zone[k]);
            y = how < 2 ? 1.0 / q[2] : 1e-9 + 1e-8 * q[3];
            const int32_t from = how == 1 ? a : b; /* what its volts follow */
            const double rest = i - y * (v[from] - v[o]);
            put(a, from, y);
            put(a, o, -y);
            put(o, from, -y);
            put(o, o, y);
            push(a, -rest);
            push(o, rest);
            i = u > 0.5 ? q[4] : q[4] * fmax(u, 0.0) / 0.5;
            y = u > 0.5 ? 1e-9 : q[4] / 0.5 + 1e-9;
            between(a, b, y, i, u);
            break;
        }
        case ANA_TRAFO: {
            /* y * (ratio * uab - ucd) leaves at c */
            const double w[4] = {q[0], -q[0], -1.0, 1.0};
            for (int m = 0; m < 4; ++m) {
                for (int j = 0; j < 4; ++j) {
                    put(p->n[m], p->n[j], w[m] * w[j] / q[1]);
                }
            }
            break;
        }
        default: break;
        }
    }
}

/* From row k on, every place: for the rare matrix whose rows have to change places. */
static int eliminate_all(int32_t from)
{
    static int32_t held[ANA_MAX_NODES];
    const int32_t n = g_count;
    g_dirty = 1;
    for (int32_t k = from; k < n; ++k) {
        int32_t best = k, many = 0;
        double most = fabs(A(k, k));
        for (int32_t i = k + 1; i < n; ++i) {
            const double x = fabs(A(i, k));
            if (x > most && (best != k || x > 1e4 * fabs(A(k, k)))) {
                most = x;
                best = i;
            }
        }
        if (!(most > 1e-18)) {
            return 0;
        }
        if (best != k) {
            for (int32_t j = k; j < n; ++j) {
                const double x = A(k, j);
                A(k, j) = A(best, j);
                A(best, j) = x;
            }
            const double x = g_b[k];
            g_b[k] = g_b[best];
            g_b[best] = x;
        }
        const double inv = 1.0 / A(k, k);
        for (int32_t j = k + 1; j < n; ++j) {
            held[many] = j;
            many += A(k, j) != 0.0;
        }
        for (int32_t i = k + 1; i < n; ++i) {
            if (A(i, k) == 0.0) {
                continue;
            }
            const double f = A(i, k) * inv;
            for (int32_t m = 0; m < many; ++m) {
                A(i, held[m]) -= f * A(k, held[m]);
            }
            g_b[i] -= f * g_b[k];
        }
    }
    return 1;
}

/* Elimination on the spot. A node touches a handful of others: only the places that can hold something are
   visited. Rows change places only when they have to. */
static int eliminate(void)
{
    const int32_t n = g_count;
    double top = 1.0;
    for (int32_t k = 0; k < n; ++k) {
        g_blur[k] = fabs(A(k, k));
        top = fmax(top, fabs(g_try[g_node[k]]));
    }
    for (int32_t k = 0; k < n; ++k) {
        const int16_t *to = &g_to[g_from[k]];
        const int32_t many = g_from[k + 1] - g_from[k];
        const double own = fabs(A(k, k));
        double most = own;
        for (int32_t m = 0; m < many; ++m) {
            most = fmax(most, fabs(A(to[m], k)));
        }
        if (most > 1e4 * own) {
            if (!eliminate_all(k)) {
                return 0;
            }
            break;
        }
        if (!(own > 1e-18)) {
            return 0;
        }
        const double inv = 1.0 / A(k, k);
        for (int32_t m = 0; m < many; ++m) {
            const int32_t i = to[m];
            if (A(i, k) == 0.0) {
                continue;
            }
            const double f = A(i, k) * inv;
            for (int32_t q = 0; q < many; ++q) {
                A(i, to[q]) -= f * A(k, to[q]);
            }
            g_b[i] -= f * g_b[k];
        }
    }
    for (int32_t k = n - 1; k >= 0; --k) {
        const double inv = 1.0 / A(k, k);
        double x = g_b[k];
        /* Something that hangs on almost nothing has volts nobody can tell exactly: that is how far off
           the last figure of its conductances puts them. */
        g_blur[k] *= top * 1e-15 * fabs(inv);
        const int32_t many = g_dirty ? n - k - 1 : g_from[k + 1] - g_from[k];
        for (int32_t m = 0; m < many; ++m) {
            const int32_t j = g_dirty ? k + 1 + m : g_to[g_from[k] + m];
            x -= A(k, j) * g_b[j];
            g_blur[k] = fmax(g_blur[k], fabs(A(k, j) * inv) * g_blur[j]);
        }
        g_b[k] = x * inv;
        if (!(fabs(g_b[k]) < 1e9)) {
            return 0;
        }
    }
    return 1;
}

/* When the direct way runs astray every node is tied to its reference, first firmly and then ever more
   loosely, each answer being where the next search begins. The last one has no tie left. */
ana_status ana_solve(const ana_state *s, double *v, double dt)
{
    static double near[ANA_MAX_NODES];
    ana_status a = ana_try(s, v, dt, ROUNDS);
    if (a != ANA_UNSETTLED) {
        return a;
    }
    memcpy(near, v, sizeof(double) * (size_t)g_nodes);
    for (g_crutch = 1.0; g_crutch > 1e-11; g_crutch *= 0.1) {
        if (ana_try(s, near, dt, ROUNDS) != ANA_OK && g_crutch < 1e-3) {
            break;
        }
    }
    g_crutch = 0.0;
    a = ana_try(s, near, dt, ROUNDS);
    if (a == ANA_OK) {
        memcpy(v, near, sizeof(double) * (size_t)g_nodes);
    }
    return a;
}

ana_status ana_try(const ana_state *s, double *v, double dt, int32_t rounds)
{
    if (!(dt > 0.0 && dt <= 10.0)) {
        return ANA_ERR_VALUE;
    }
    for (int32_t i = 0; i < g_nodes; ++i) {
        g_try[i] = g_row[i] < 0 ? 0.0 : v[i];
    }
    int linear = 1;
    for (int32_t k = 0; k < g_parts; ++k) {
        linear &= g_p[k].kind <= ANA_COIL || g_p[k].kind == ANA_CURRENT || g_p[k].kind == ANA_TRAFO;
        g_zone[k] = 0;
    }
    for (int round = 0; round < rounds; ++round) {
        g_first = round == 0 && !linear;
        assemble(s, g_try, dt);
        if (!eliminate()) {
            break;
        }
        double far = 0.0;
        const double part = round < 24 ? 1.0 : 0.5; /* shorter strides when it hops about */
        const double most = linear ? INFINITY : ldexp(1e3, round); /* and none past all bounds at the beginning */
        for (int32_t k = 0; k < g_count; ++k) {
            const int32_t i = g_node[k];
            const double d = g_b[k] - g_try[i];
            far = fmax(far, fabs(d) / (1e-6 + 1e-6 * fabs(g_b[k]) + fmin(g_blur[k], BLUR)));
            g_try[i] += part * fmax(-most, fmin(d, most));
        }
        if ((far <= 1.0 && !g_first) || (linear && round == 0)) {
            memcpy(v, g_try, sizeof(double) * (size_t)g_nodes);
            return ANA_OK;
        }
    }
    return ANA_UNSETTLED;
}

static double after(const ana_part *p, const ana_state *s, const double *v, double dt)
{
    const double *q = p->p, u = v[p->n[0]] - v[p->n[1]];
    double gain;
    switch (p->kind) {
    case ANA_CAPACITOR: return s->x + (u - s->x) / (q[1] + dt / q[0]) * dt / q[0];
    case ANA_COIL: return (u + q[0] / dt * s->x) / (q[1] + q[0] / dt);
    case ANA_SOURCE: {
        const double x = s->x + dt * fabs(q[4]);
        return x - floor(x + 1e-9);
    }
    case ANA_NPN:
    case ANA_PNP:
    case ANA_NMOS:
    case ANA_PMOS: return v[p->n[0]] - v[p->n[2]];
    case ANA_AMPLIFIER: {
        const double e = inner(p, s, v, dt, &gain), top = rail(p, v);
        return e > top ? top : e < -top ? -top : e;
    }
    default: return 0.0;
    }
}

double ana_change(const ana_state *s, const double *v, double dt)
{
    double most = 0.0;
    for (int32_t k = 0; k < g_parts; ++k) {
        const ana_part *p = &g_p[k];
        if (p->kind == ANA_CAPACITOR || p->kind == ANA_COIL || p->kind == ANA_AMPLIFIER) {
            const double scale = p->kind == ANA_COIL ? fmin(p->p[1], 1.0) : 1.0;
            most = fmax(most, fabs(after(p, &s[k], v, dt) - s[k].x) * scale);
        }
    }
    return most;
}

void ana_commit(ana_state *s, const double *v, double dt, ana_flow *f)
{
    for (int32_t k = 0; k < g_parts; ++k) {
        const ana_part *p = &g_p[k];
        const double *q = p->p, u = v[p->n[0]] - v[p->n[1]], x = after(p, &s[k], v, dt);
        ana_flow o = {{0.0, 0.0, 0.0, 0.0, 0.0}, 0.0};
        double y;
        switch (p->kind) {
        case ANA_RESISTOR: o.i[0] = u / q[0]; break;
        case ANA_CAPACITOR: o.i[0] = (u - s[k].x) / (q[1] + dt / q[0]); break;
        case ANA_COIL: o.i[0] = x; break;
        case ANA_SOURCE:
            o.i[0] = (u - emf(q, &s[k], dt)) / q[1];
            o.i[0] = q[2] > 0.0 && o.i[0] < -q[2] ? -q[2] : o.i[0];
            break;
        case ANA_CURRENT: o.i[0] = q[0]; break;
        case ANA_DIODE: o.i[0] = diode(q, u, &y); break;
        case ANA_NPN:
        case ANA_PNP:
        case ANA_NMOS:
        case ANA_PMOS: {
            const int field_effect = p->kind >= ANA_NMOS;
            const double sign = p->kind == ANA_NPN || p->kind == ANA_NMOS ? 1.0 : -1.0;
            const double e = v[p->n[2]];
            const tri t = (field_effect ? field : bipolar)(q, sign * (v[p->n[0]] - e), sign * (v[p->n[1]] - e));
            o.i[0] = sign * t.i0 + (field_effect ? q[3] : BASE) / dt * (v[p->n[0]] - e - s[k].x);
            o.i[1] = sign * t.i1;
            o.i[2] = -o.i[0] - o.i[1];
            break;
        }
        case ANA_AMPLIFIER: {
            const double hi = v[p->n[3]], lo = v[p->n[4]];
            const double out = (0.5 * (hi + lo) + x - v[p->n[2]]) / q[1];
            o.i[0] = 1e-7 * u;
            o.i[1] = -o.i[0];
            o.i[2] = -out;
            o.i[3] = (out >= 0.0 ? out : 0.0) + 1e-5 * (hi - lo);
            o.i[4] = (out < 0.0 ? out : 0.0) - 1e-5 * (hi - lo);
            break;
        }
        case ANA_REGULATOR: {
            double i;
            const double own = u > 0.5 ? q[4] : q[4] * fmax(u, 0.0) / 0.5;
            regulator(p, v, &i, NULL);
            o.i[0] = i + own;
            o.i[1] = -own;
            o.i[2] = -i;
            break;
        }
        case ANA_TRAFO:
            o.i[2] = -(q[0] * u - (v[p->n[2]] - v[p->n[3]])) / q[1];
            o.i[3] = -o.i[2];
            o.i[0] = -q[0] * o.i[2];
            o.i[1] = -o.i[0];
            break;
        default: break;
        }
        if (PINS[p->kind] == 2) {
            o.i[1] = -o.i[0];
        }
        for (int m = 0; m < PINS[p->kind]; ++m) {
            o.w += v[p->n[m]] * o.i[m];
        }
        s[k].x = x;
        if (f) {
            f[k] = o;
        }
    }
}
