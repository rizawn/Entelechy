/* Unit tests for genesis/circuit.h: known circuits by hand, and the books of random ones.
 * Exit code: 0 all passed, 1 at least one check failed. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

#include "genesis/circuit.h"
#include "genesis/emachine.h"

static unsigned g_checks = 0, g_failed = 0;
#define CHECK(cond)                                                    \
    do {                                                               \
        ++g_checks;                                                    \
        if (!(cond)) {                                                 \
            ++g_failed;                                                \
            printf("FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond);     \
        }                                                              \
    } while (0)
#define NEAR(a, b, eps) CHECK(fabs((a) - (b)) <= (eps))

static circ_node n[CIRC_MAX_NODES];
static circ_branch w[CIRC_MAX_BRANCHES];
static circ_trafo t[CIRC_MAX_TRAFOS];

static circ_branch part(int32_t a, int32_t b, double r, double x, double e)
{
    circ_branch p = {a, b, r, x, e, 0.0, -1.0, -1.0, 0.0, 0.0, 0};
    return p;
}

static double amps(const circ_branch *p) { return sqrt(p->i_re * p->i_re + p->i_im * p->i_im); }

/* 1 when the watts of every source equal the watts of every resistance, to a microwatt and a
   millionth. A branch held at its limit gives what its terminals see. */
static int balanced(int32_t branches, int32_t trafos)
{
    double given = 0.0, used = 0.0;
    for (int32_t i = 0; i < branches; ++i) {
        const double heat = w[i].r * (w[i].i_re * w[i].i_re + w[i].i_im * w[i].i_im);
        if (w[i].limited) {
            given -= (n[w[i].a].re - n[w[i].b].re) * w[i].i_re + (n[w[i].a].im - n[w[i].b].im) * w[i].i_im;
        } else {
            given -= w[i].e_re * w[i].i_re + w[i].e_im * w[i].i_im;
            used += heat;
        }
    }
    for (int32_t i = 0; i < trafos; ++i) {
        used += t[i].r * (t[i].i_re * t[i].i_re + t[i].i_im * t[i].i_im);
    }
    return fabs(given - used) <= 1e-5 + 1e-6 * used;
}

static void test_series_and_parallel(void)
{
    /* 24 V, 1 ohm inside; 5 ohm and 6 ohm in line: 2 A, 10 V and 12 V */
    w[0] = part(1, 0, 1.0, 0.0, 24.0);
    w[1] = part(1, 2, 5.0, 0.0, 0.0);
    w[2] = part(2, 0, 6.0, 0.0, 0.0);
    CHECK(circ_solve(n, 3, w, 3, t, 0) == CIRC_OK);
    NEAR(w[1].i_re, 2.0, 1e-9);
    NEAR(n[2].re - n[0].re, 12.0, 1e-9);
    NEAR(w[0].i_re, -2.0, 1e-9);
    /* 6 and 3 ohm side by side are 2 ohm: 8 A, shared 1 to 2 */
    w[1] = part(1, 0, 6.0, 0.0, 0.0);
    w[2] = part(1, 0, 3.0, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 3, t, 0) == CIRC_OK);
    NEAR(w[1].i_re, 8.0 / 3.0, 1e-9);
    NEAR(w[2].i_re, 16.0 / 3.0, 1e-9);
    CHECK(balanced(3, 0));
}

static void test_open_and_islands(void)
{
    /* an open return: a lamp on one pole only carries nothing. Terminal 5 stands alone. */
    w[0] = part(1, 0, 0.5, 0.0, 48.0);
    w[1] = part(1, 2, 0.1, 0.0, 0.0);
    w[2] = part(2, 3, 100.0, 0.0, 0.0);
    CHECK(circ_solve(n, 6, w, 3, t, 0) == CIRC_OK);
    NEAR(amps(&w[2]), 0.0, 1e-6);
    CHECK(n[3].island == 0 && n[4].island == 4 && n[5].re == 0.0);
}

static void test_short_and_limits(void)
{
    w[0] = part(1, 0, 0.5, 0.0, 48.0);
    w[1] = part(1, 0, CIRC_MIN_OHM, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK);
    NEAR(amps(&w[1]), 96.0, 0.01); /* only its own resistance holds it back */
    w[0].most = 10.0;
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK);
    NEAR(w[1].i_re, 10.0, 1e-6);
    CHECK(w[0].limited == 1);
    w[1] = part(1, 0, 23.5, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK && w[0].limited == 0);
    NEAR(w[1].i_re, 2.0, 1e-9);
    /* a battery that may give nothing: the lamp stays dark; it may still be charged */
    w[0].most = 0.0;
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK);
    NEAR(amps(&w[1]), 0.0, 1e-9);
    w[1] = part(1, 0, 0.5, 0.0, 58.0);
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK && !w[0].limited);
    NEAR(w[0].i_re, 10.0, 1e-9);
    w[0].most_in = 4.0;
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK && w[0].limited == -1);
    NEAR(w[0].i_re, 4.0, 1e-9);
    CHECK(balanced(2, 0));
}

static void test_two_sources(void)
{
    /* unequal batteries side by side: the stronger one charges the weaker, nothing is conjured */
    w[0] = part(1, 0, 0.5, 0.0, 25.0);
    w[1] = part(1, 0, 0.5, 0.0, 23.0);
    w[2] = part(1, 0, 24.0, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 3, t, 0) == CIRC_OK);
    CHECK(w[0].i_re < 0.0 && w[1].i_re > 0.0);
    NEAR(w[0].i_re + w[1].i_re + w[2].i_re, 0.0, 1e-9);
    CHECK(balanced(3, 0));
}

static void test_alternating(void)
{
    /* 230 V on 30 ohm and 40 ohm reactance: 4.6 A, power factor 0.6 */
    w[0] = part(1, 0, 1e-4, 0.0, 230.0);
    w[1] = part(1, 0, 30.0, 40.0, 0.0);
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK);
    NEAR(amps(&w[1]), 4.6, 1e-3);
    const double p = n[1].re * w[1].i_re + n[1].im * w[1].i_im;
    NEAR(p / (230.0 * amps(&w[1])), 0.6, 1e-3);
    /* a capacitor of the right size carries the reactive share: the source gives 2.76 A */
    w[2] = part(1, 0, CIRC_MIN_OHM, -62.5, 0.0);
    CHECK(circ_solve(n, 2, w, 3, t, 0) == CIRC_OK);
    NEAR(amps(&w[0]), 2.76, 2e-3);
    CHECK(balanced(3, 0));
    /* sources out of phase push current through each other */
    w[1] = part(1, 0, 1.0, 0.0, 0.0);
    w[1].e_im = 230.0;
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK);
    NEAR(amps(&w[1]), 230.0 * sqrt(2.0), 0.1);
}

static void test_transformer(void)
{
    /* 230 V up ten times, a line of 10 ohm, down ten times, 23 ohm: the line carries a tenth */
    w[0] = part(1, 0, 0.01, 0.0, 230.0);
    w[1] = part(2, 4, 10.0, 0.0, 0.0);
    w[2] = part(5, 3, 23.0, 0.0, 0.0);
    w[3] = part(6, 3, CIRC_MIN_OHM, 0.0, 0.0);
    t[0] = (circ_trafo){1, 0, 2, 7, 10.0, 1.0, 5.0, 0.0, 0.0};
    t[1] = (circ_trafo){4, 7, 5, 3, 0.1, 0.02, 0.05, 0.0, 0.0};
    CHECK(circ_solve(n, 8, w, 4, t, 2) == CIRC_OK);
    CHECK(amps(&w[2]) > 9.0 && amps(&w[2]) < 10.0);
    NEAR(amps(&w[1]) * 10.0, amps(&w[2]), 1e-3);
    CHECK(balanced(4, 2));
    CHECK(n[1].island == 0 && n[2].island == 2 && n[5].island == 3 && n[7].island == 2);
    /* no load: no current, and no watts out of nothing */
    CHECK(circ_solve(n, 8, w, 2, t, 2) == CIRC_OK);
    NEAR(amps(&w[1]), 0.0, 1e-6);
    /* a short behind it is held back by its own windings */
    w[1] = part(2, 7, CIRC_MIN_OHM, 0.0, 0.0);
    CHECK(circ_solve(n, 8, w, 2, t, 1) == CIRC_OK);
    CHECK(amps(&w[1]) < 2300.0 / 5.0);
}

/* An alternator of three phases at its limit: the three are held together, on uneven loads as well. */
static void test_three_phases_at_the_limit(void)
{
    static const double load[3][3] = {{10.0, 10.0, 10.0}, {5.0, 20.0, 80.0}, {1e6, 8.0, 1e6}};
    for (int c = 0; c < 3; ++c) {
        for (int step = 0; step < 6; ++step) {
            const double most = step * 2.0;
            for (int k = 0; k < 3; ++k) {
                const double angle = -2.0943951023931953 * k;
                w[k] = part(k, 3, 0.5, 5.0, 230.0 * cos(angle));
                w[k].e_im = 230.0 * sin(angle);
                w[k].most = w[k].most_in = most;
                w[3 + k] = part(k, (k + 1) % 3, load[c][k], 0.0, 0.0);
            }
            CHECK(circ_solve(n, 4, w, 6, t, 0) == CIRC_OK);
            double re = 0.0, im = 0.0;
            for (int k = 0; k < 3; ++k) {
                CHECK(amps(&w[k]) <= most * 1.000001 + 1e-6 && fabs(n[k].re) < 1000.0 && fabs(n[k].im) < 1000.0);
                re += w[k].i_re;
                im += w[k].i_im;
            }
            NEAR(re, 0.0, 1e-9);
            NEAR(im, 0.0, 1e-9);
            CHECK(balanced(6, 0));
        }
    }
    /* a purely magnetic load between two wires: one phase gives, the other takes some of it back */
    w[3] = part(0, 1, 0.1, 100.0, 0.0);
    w[4] = w[5] = part(1, 1, 1.0, 0.0, 0.0);
    CHECK(circ_solve(n, 4, w, 6, t, 0) == CIRC_OK);
    CHECK(amps(&w[3]) > 3.0 && !w[0].limited);
}

static void test_refusals(void)
{
    w[0] = part(0, 1, 1.0, 0.0, 24.0);
    w[1] = part(0, 0, 1.0, 0.0, 0.0); /* open contact */
    t[0] = (circ_trafo){0, 0, 1, 1, 2.0, 1.0, 1.0, 5.0, 5.0};
    CHECK(circ_solve(n, 2, w, 2, t, 1) == CIRC_OK);
    CHECK(w[1].i_re == 0.0 && fabs(w[0].i_re) < 1e-9 && t[0].i_re == 0.0 && n[1].island == 0);
    t[0].d = 0; /* half switched off */
    CHECK(circ_solve(n, 2, w, 2, t, 1) == CIRC_ERR_VALUE);
    w[0] = part(0, 1, 0.0, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 1, t, 0) == CIRC_ERR_VALUE);
    w[0] = part(0, 1, NAN, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 1, t, 0) == CIRC_ERR_VALUE);
    w[0] = part(0, 2, 1.0, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 1, t, 0) == CIRC_ERR_VALUE);
    CHECK(circ_solve(n, CIRC_MAX_NODES + 1, w, 0, t, 0) == CIRC_ERR_SIZE);
    CHECK(circ_solve(n, 0, w, 0, t, 0) == CIRC_OK);
}

/* Speed at which a motor on a stiff supply carries a torque; also checks its two sides agree. */
static double settle(emach *m, double load, double inertia)
{
    m->omega = 0.0;
    for (int i = 0; i < 60000; ++i) {
        CHECK(emach_step(m) == 1);
        m->omega = (m->omega + (m->t0 - load) / inertia / 600.0) / (1.0 + m->k / inertia / 600.0);
        m->omega = fmax(m->omega, 0.0);
    }
    emach_step(m);
    const double torque = m->t0 - m->k * m->omega;
    w[0] = part(1, 0, CIRC_MIN_OHM, 0.0, m->v);
    w[1] = part(1, 0, m->r, m->x, m->e);
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK);
    const double in = n[1].re * w[1].i_re, heat = m->kind == EMACH_DC_MOTOR ? m->r * w[1].i_re * w[1].i_re
        : in * fmax(1.0 - m->omega / (m->omega0 * m->hz / EMACH_HZ), 1e-4); /* a rotor heats by its slip */
    CHECK(fabs(in - heat - torque * m->omega) < 0.002 * m->watts);
    return m->omega;
}

static void test_motors(void)
{
    emach dc = {EMACH_DC_MOTOR, 48.0, 400.0, 15.0, 0.8, 48.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0};
    NEAR(settle(&dc, 400.0 / 15.0, 1.0), 15.0, 0.01);
    NEAR(settle(&dc, 0.0, 1.0), 15.0 / 0.8, 0.01);
    CHECK(settle(&dc, 1000.0, 1.0) == 0.0 && dc.t0 < 6.0 * 400.0 / 15.0); /* stalled, and no more than that */
    dc.v = -48.0;
    dc.omega = 0.0;
    CHECK(emach_step(&dc) && dc.t0 < 0.0);
    emach ac = {EMACH_INDUCTION, 230.0, 1500.0, 31.4, 0.85, 230.0, 50.0, 0.0, 0, 0, 0, 0, 0, 0, 0};
    const double full = settle(&ac, 1500.0 / 31.4, 1.0), idle = settle(&ac, 1.0, 1.0);
    CHECK(full > 0.92 * 31.4 && full < 0.97 * 31.4 && idle > 0.995 * 31.4 && idle < 31.4);
    CHECK(settle(&ac, 3.0 * 1500.0 / 31.4, 1.0) == 0.0); /* beyond the breakdown torque */
    ac.hz = 25.0;
    CHECK(settle(&ac, 1.0, 1.0) < 15.7);
    ac.v = 100.0; /* a sagging line: the torque goes with the square */
    ac.hz = 50.0;
    CHECK(settle(&ac, 1500.0 / 31.4, 1.0) == 0.0);
}

static void test_generators(void)
{
    emach m = {EMACH_DYNAMO, 48.0, 1200.0, 12.0, 0.85, 0.0, 0.0, 12.0, 0, 0, 0, 0, 0, 0, 0};
    CHECK(emach_step(&m));
    w[0] = part(1, 0, m.r, 0.0, m.e);
    w[1] = part(1, 0, 48.0 * 48.0 / 1200.0, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK);
    NEAR(n[1].re, 48.0, 1e-9);
    m.omega = 0.0;
    CHECK(emach_step(&m) && m.e == 0.0);
    emach g = {EMACH_ALTERNATOR, 230.0, 3000.0, 31.4, 0.9, 0.0, 0.0, 31.4, 0, 0, 0, 0, 0, 0, 0};
    CHECK(emach_step(&g));
    NEAR(g.made_hz, 50.0, 1e-9);
    w[0] = part(1, 0, g.r, g.x, g.e);
    w[1] = part(1, 0, 230.0 * 230.0 / 3000.0, 0.0, 0.0);
    CHECK(circ_solve(n, 2, w, 2, t, 0) == CIRC_OK);
    NEAR(sqrt(n[1].re * n[1].re + n[1].im * n[1].im), 230.0, 0.01);
    g.omega = 15.7;
    CHECK(emach_step(&g));
    NEAR(g.made_hz, 25.0, 1e-9);
    g.eff = 2.0;
    CHECK(emach_step(&g) == 0);
}

static uint32_t g_seed = 7;
static uint32_t dice(uint32_t most)
{
    g_seed = g_seed * 1664525u + 1013904223u;
    return (g_seed >> 8) % most;
}

/* Kirchhoff's two laws and the energy books hold in 400 random networks. */
static void test_random(void)
{
    static double sum[256][2];
    for (int round = 0; round < 400; ++round) {
        const int32_t nodes = 2 + (int32_t)dice(80), count = 1 + (int32_t)dice(160);
        int32_t m = 0;
        for (int32_t i = 0; i < count; ++i) {
            const int32_t a = (int32_t)dice((uint32_t)nodes), b = (int32_t)dice((uint32_t)nodes);
            if (a != b) {
                w[m] = part(a, b, 0.01 + dice(1000) * 0.1, dice(3) ? 0.0 : dice(200) * 0.1, dice(4) ? 0.0 : 10.0 + dice(200));
                w[m++].most = dice(3) ? -1.0 : dice(50) * 0.1;
            }
        }
        const circ_status s = circ_solve(n, nodes, w, m, t, 0);
        CHECK(s == CIRC_OK || s == CIRC_UNSETTLED);
        memset(sum, 0, sizeof sum);
        double top = 1e-6;
        for (int32_t i = 0; i < m; ++i) {
            sum[w[i].a][0] += w[i].i_re;
            sum[w[i].a][1] += w[i].i_im;
            sum[w[i].b][0] -= w[i].i_re;
            sum[w[i].b][1] -= w[i].i_im;
            top = fmax(top, amps(&w[i]));
            CHECK(w[i].most < 0.0 || !(w[i].i_re * w[i].e_re + w[i].i_im * w[i].e_im < 0.0) || amps(&w[i]) <= w[i].most + 1e-6);
        }
        double worst = 0.0;
        for (int32_t i = 0; i < nodes; ++i) {
            worst = fmax(worst, fmax(fabs(sum[i][0]), fabs(sum[i][1])));
        }
        CHECK(worst < 1e-5 * top + 1e-6);
        CHECK(balanced(m, 0));
    }
}

/* A town: feeders of two conductors with a lamp between them at every step. */
static void test_large(void)
{
    for (int32_t lamps = 10; lamps <= 1000; lamps *= 10) {
        int32_t m = 0;
        w[m++] = part(1, 0, 0.01, 0.0, 230.0);
        for (int32_t i = 1; i <= lamps; ++i) {
            const int32_t from = i % 50 == 1 ? 0 : i - 1; /* a new feeder every 50 */
            w[m++] = part(2 * from, 2 * i, 0.002, 0.0, 0.0);
            w[m++] = part(2 * from + 1, 2 * i + 1, 0.002, 0.0, 0.0);
            w[m++] = part(2 * i + 1, 2 * i, 1000.0, 0.0, 0.0);
        }
        const clock_t start = clock();
        for (int k = 0; k < 20; ++k) {
            CHECK(circ_solve(n, 2 * lamps + 2, w, m, t, 0) == CIRC_OK);
        }
        printf("%d lamps, %d nodes, %d branches: %.3f ms\n", lamps, 2 * lamps + 2, m, (double)(clock() - start) * 50.0 / CLOCKS_PER_SEC);
        CHECK(balanced(m, 0) && n[2 * lamps + 1].re - n[2 * lamps].re > 200.0);
    }
}

int main(void)
{
    test_series_and_parallel();
    test_open_and_islands();
    test_short_and_limits();
    test_two_sources();
    test_alternating();
    test_transformer();
    test_three_phases_at_the_limit();
    test_refusals();
    test_motors();
    test_generators();
    test_random();
    test_large();
    printf("SUMMARY: %u checks, %u failed\n", g_checks, g_failed);
    return g_failed ? 1 : 0;
}
