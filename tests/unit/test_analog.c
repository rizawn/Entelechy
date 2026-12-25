/* Unit tests for genesis/analog.h: circuits with a known answer, and the books of random ones. */
#include <string.h>

#include "check.h"
#include "genesis/analog.h"

static ana_part p[ANA_MAX_PARTS];
static ana_state s[ANA_MAX_PARTS];
static ana_flow f[ANA_MAX_PARTS];
static double v[ANA_MAX_NODES];
static int32_t count, nodes;

static void fresh(int32_t n)
{
    count = 0;
    nodes = n;
    memset(s, 0, sizeof s);
    memset(v, 0, sizeof v);
}

static int32_t add(int32_t kind, int32_t a, int32_t b, int32_t c, double x, double y, double z, double w)
{
    p[count] = (ana_part){kind, {a, b, c, 0, 0}, {x, y, z, w, 0.0}};
    return count++;
}

static int32_t supply(int32_t plus, int32_t minus, double volts) { return add(ANA_SOURCE, plus, minus, 0, volts, 0.01, 0.0, 0.0); }
static int32_t res(int32_t a, int32_t b, double ohm) { return add(ANA_RESISTOR, a, b, 0, ohm, 0, 0, 0); }
static int32_t dio(int32_t a, int32_t b) { return add(ANA_DIODE, a, b, 0, 1e-12, 1.0, 0.05, 0.0); }
static int32_t npn(int32_t b, int32_t c, int32_t e) { return add(ANA_NPN, b, c, e, 1e-14, 100.0, 2.0, 0.5); }

/* Steps for so long, in equal steps. 1 when every one had an answer. */
static int go(double seconds, int steps)
{
    if (ana_open(p, count, nodes) != ANA_OK) {
        return 0;
    }
    for (int i = 0; i < steps; ++i) {
        if (ana_solve(s, v, seconds / steps) != ANA_OK) {
            return 0;
        }
        ana_commit(s, v, seconds / steps, f);
    }
    return 1;
}

static double u(int32_t a, int32_t b) { return v[a] - v[b]; }

/* Every node: what flows in flows out. */
static int kirchhoff(double eps)
{
    static double sum[ANA_MAX_NODES];
    memset(sum, 0, sizeof sum);
    for (int32_t i = 0; i < count; ++i) {
        for (int k = 0; k < ana_pins(p[i].kind); ++k) {
            sum[p[i].n[k]] += f[i].i[k];
        }
    }
    for (int32_t i = 0; i < nodes; ++i) {
        if (!(fabs(sum[i]) < eps)) {
            printf("node %d: %g A left over\n", i, sum[i]);
            return 0;
        }
    }
    return 1;
}

static void test_plain(void)
{
    fresh(3);
    supply(1, 0, 9.0);
    const int32_t a = res(1, 2, 1000.0);
    res(2, 0, 2000.0);
    CHECK(go(0.1, 1));
    NEAR(u(2, 0), 6.0, 1e-4);
    NEAR(f[a].i[0], 0.003, 1e-7);
    CHECK(kirchhoff(1e-9));
    /* a supply that gives 1 A at most */
    fresh(2);
    p[supply(1, 0, 5.0)].p[2] = 1.0;
    res(1, 0, 2.0);
    CHECK(go(0.1, 1));
    NEAR(u(1, 0), 2.0, 1e-5);
}

static void test_time(void)
{
    /* 10 V, 1 kohm, 100 uF: one time constant is 0.1 s */
    fresh(3);
    supply(1, 0, 10.0);
    res(1, 2, 1000.0);
    add(ANA_CAPACITOR, 2, 0, 0, 1e-4, 0.0, 0, 0);
    CHECK(go(0.1, 400));
    NEAR(u(2, 0), 10.0 * (1.0 - exp(-1.0)), 0.01);
    CHECK(go(0.4, 1600));
    NEAR(u(2, 0), 10.0 * (1.0 - exp(-5.0)), 0.01);
    /* and empty again through the same resistance */
    p[0].p[0] = 0.0;
    CHECK(go(0.1, 400));
    NEAR(u(2, 0), 10.0 * (1.0 - exp(-5.0)) * exp(-1.0), 0.01);
    /* 12 V, 6 ohm, 0.6 H: 2 A after a while, 63 % after 0.1 s */
    fresh(3);
    supply(1, 0, 12.0);
    res(1, 2, 5.5);
    const int32_t coil = add(ANA_COIL, 2, 0, 0, 0.6, 0.49, 0, 0);
    CHECK(go(0.1, 400));
    NEAR(f[coil].i[0], 2.0 * (1.0 - exp(-1.0)), 0.005);
    CHECK(go(2.0, 100));
    NEAR(f[coil].i[0], 2.0, 1e-4);
    /* coil and capacitor swing: 1 H and 1 mF have a period of 2 pi sqrt(LC) = 0.1987 s */
    fresh(2);
    add(ANA_COIL, 1, 0, 0, 1.0, 0.001, 0, 0);
    const int32_t c = add(ANA_CAPACITOR, 1, 0, 0, 1e-3, 0.0, 0, 0);
    s[c].x = 5.0;
    CHECK(go(0.198692 / 4.0, 2000));
    NEAR(u(1, 0), 0.0, 0.02);
    CHECK(go(0.198692 / 4.0, 2000));
    NEAR(u(1, 0), -5.0, 0.03);
}

static void test_diodes(void)
{
    fresh(3);
    supply(1, 0, 5.0);
    const int32_t r = res(1, 2, 1000.0), d = dio(2, 0);
    CHECK(go(0.1, 1));
    /* by the formula: I = 1e-12 (exp(V/0.02585) - 1) and (5 - V) / 1000 meet at 0.02585 ln(4.426e9) = 0.5741 V */
    NEAR(u(2, 0), 0.5741, 0.0005);
    NEAR(f[d].i[0], f[r].i[0], 1e-9);
    CHECK(f[d].w > 0.002); /* not lossless */
    p[0].p[0] = -5.0;
    CHECK(go(0.1, 1));
    NEAR(f[d].i[0], 0.0, 1e-8);
    NEAR(u(2, 0), -5.0, 1e-3);
    /* straight across a supply: held by its own resistance, no overflow */
    fresh(2);
    supply(1, 0, 24.0);
    dio(1, 0);
    CHECK(go(0.1, 1) && f[1].i[0] > 100.0 && f[1].i[0] < 1000.0);
    /* zener of 5.1 V behind 220 ohm: holds its volts from 9 to 15 V */
    fresh(3);
    supply(1, 0, 9.0);
    res(1, 2, 220.0);
    const int32_t z = add(ANA_DIODE, 0, 2, 0, 1e-12, 1.0, 0.5, 5.1);
    CHECK(go(0.1, 1));
    const double low = u(2, 0);
    p[0].p[0] = 15.0;
    CHECK(go(0.1, 1));
    NEAR(low, 5.1, 0.1);
    NEAR(u(2, 0), low, 0.1);
    CHECK(f[z].w > 0.2);
    /* a photodiode in the light pushes its current the other way */
    fresh(2);
    p[dio(1, 0)].p[4] = 1e-3;
    res(1, 0, 100.0);
    CHECK(go(0.1, 1));
    NEAR(u(1, 0), 0.1, 0.002);
}

/* Peak-to-peak and mean behind a rectifier, over the last of five periods of 50 Hz. */
static void ripple(int32_t source, int32_t plus, int32_t minus, double peak, double *mean, double *wave)
{
    double top = -1e9, low = 1e9, sum = 0.0;
    const int per = 400;
    CHECK(ana_open(p, count, nodes) == ANA_OK);
    for (int i = 1; i <= 5 * per; ++i) {
        p[source].p[0] = peak * sin(2.0 * 3.14159265358979 * i / per);
        if (ana_solve(s, v, 0.02 / per) != ANA_OK) {
            CHECK(!"no answer");
            return;
        }
        ana_commit(s, v, 0.02 / per, f);
        if (i > 4 * per) {
            const double x = u(plus, minus);
            top = fmax(top, x);
            low = fmin(low, x);
            sum += x / per;
        }
    }
    *mean = sum;
    *wave = top - low;
}

static void test_rectifiers(void)
{
    double mean, wave;
    fresh(3);
    supply(1, 0, 0.0);
    dio(1, 2);
    res(2, 0, 100.0);
    ripple(0, 2, 0, 17.0, &mean, &wave);
    NEAR(mean, 17.0 / 3.14159 - 0.65 / 2.0, 0.1); /* half wave: peak / pi, less one diode half of the time */
    fresh(4); /* bridge: 1, 0 from the transformer; 2 plus, 3 minus */
    supply(1, 0, 0.0);
    dio(1, 2);
    dio(0, 2);
    dio(3, 1);
    dio(3, 0);
    res(2, 3, 100.0);
    ripple(0, 2, 3, 17.0, &mean, &wave);
    NEAR(mean, 2.0 * 17.0 / 3.14159 - 1.3, 0.1); /* less two diodes all the time */
    NEAR(wave, 15.6, 0.3);
    add(ANA_CAPACITOR, 2, 3, 0, 4.7e-3, 0.0, 0, 0);
    memset(s, 0, sizeof s);
    memset(v, 0, sizeof v);
    ripple(0, 2, 3, 17.0, &mean, &wave);
    CHECK(mean > 14.8 && mean < 15.6);
    CHECK(wave > 0.05 && wave < 0.3155); /* less than I / (2 f C) = 0.155 A / 0.47 */
    CHECK(kirchhoff(1e-6));
}

static void test_transistors(void)
{
    /* as a switch: 5 V, lamp of 50 ohm, 1 kohm at the base */
    fresh(5);
    supply(1, 0, 5.0);
    const int32_t in = supply(2, 0, 5.0);
    res(2, 3, 1000.0);
    const int32_t load = res(1, 4, 50.0), t = npn(3, 4, 0);
    CHECK(go(0.1, 1));
    CHECK(u(4, 0) < 0.25 && u(4, 0) > 0.02); /* saturated, and not for nothing */
    NEAR(f[load].i[0], 0.096, 0.004);
    CHECK(f[t].w > 0.0);
    p[in].p[0] = 0.0;
    CHECK(go(0.1, 1));
    NEAR(f[load].i[0], 0.0, 1e-8);
    /* in between it multiplies: collector current is a hundred times that of the base */
    fresh(4);
    supply(1, 0, 10.0);
    res(1, 2, 1e6);
    const int32_t q = npn(2, 3, 0);
    res(1, 3, 1000.0);
    CHECK(go(0.1, 1));
    NEAR(f[q].i[1] / f[q].i[0], 100.0, 0.5);
    NEAR(u(3, 0), 10.0 - 1000.0 * 100.0 * (10.0 - u(2, 0)) / 1e6, 0.01);
    /* PNP on the upper side */
    fresh(4);
    supply(1, 0, 5.0);
    res(2, 0, 1000.0);
    add(ANA_PNP, 2, 3, 1, 1e-14, 100.0, 2.0, 0.5);
    res(3, 0, 50.0);
    CHECK(go(0.1, 1));
    NEAR(u(3, 0), 4.9, 0.12);
    /* common emitter with 100 ohm in the emitter: gain close to -(1000 / (100 + 0.02585 / Ie)) */
    double out[2];
    for (int i = 0; i < 2; ++i) {
        fresh(5);
        supply(1, 0, 10.0);
        supply(2, 0, i ? 1.105 : 1.095);
        npn(2, 3, 4);
        res(1, 3, 1000.0);
        res(4, 0, 100.0);
        CHECK(go(0.1, 1));
        out[i] = u(3, 0);
    }
    NEAR((out[1] - out[0]) / 0.01, -9.3, 0.4);
}

static void test_field_effect(void)
{
    fresh(4);
    supply(1, 0, 12.0);
    const int32_t in = supply(2, 0, 10.0);
    const int32_t t = add(ANA_NMOS, 2, 3, 0, 2.0, 5.0, 0.01, 1e-9);
    res(1, 3, 12.0);
    CHECK(go(0.1, 2));
    NEAR(u(3, 0), 1.0 / (5.0 * 8.0), 0.003); /* its resistance is 1 / (K (Vgs - Vt)) = 25 milliohm at 1 A */
    NEAR(f[t].i[0], 0.0, 1e-9);              /* the gate takes nothing */
    p[in].p[0] = 1.5;
    CHECK(go(0.1, 2));
    NEAR(u(3, 0), 12.0, 1e-4);
    /* a gate that is let go keeps its charge */
    p[in].p[0] = 10.0;
    CHECK(go(0.1, 2));
    p[in].p[1] = 1e9;
    p[in].p[0] = 0.0;
    CHECK(go(0.01, 2));
    CHECK(u(3, 0) < 0.1);
    /* from source to drain it always conducts */
    fresh(3);
    supply(0, 1, 5.0);
    res(1, 2, 100.0);
    add(ANA_NMOS, 0, 2, 0, 2.0, 5.0, 0.0, 1e-9);
    CHECK(go(0.1, 2));
    CHECK(u(0, 2) > 0.5 && u(0, 2) < 0.9);
    /* P-channel as a switch on the upper side */
    fresh(4);
    supply(1, 0, 12.0);
    res(2, 0, 100.0);
    add(ANA_PMOS, 2, 3, 1, 2.0, 5.0, 0.0, 1e-9);
    res(3, 0, 12.0);
    CHECK(go(0.1, 2));
    NEAR(u(3, 0), 12.0, 0.05);
}

/* A NAND of four MOSFETs as a board makes it: the node between the two lower ones hangs on nothing else, and
   from a cold start Newton used to run away for some loads. */
static void test_gate_of_mosfets(void)
{
    static const double LOAD[] = {1e9, 1e6, 1e5, 47e3, 1e4, 4.7e3, 2.2e3, 1e3, 470.0, 100.0};
    for (int n = 0; n < 10 * 4 * 3; ++n) {
        const int a = n & 1, b = n >> 1 & 1;
        const double volts = n / 40 == 0 ? 10.0 : n / 40 == 1 ? 5.0 : 15.0;
        fresh(7); /* 0 minus, 1 plus, 2 A, 3 B, 4 Y, 5 middle */
        add(ANA_SOURCE, 1, 0, 0, volts, 0.05, 3.0, 0.0);
        add(ANA_SOURCE, 2, 0, 0, a ? volts : 0.0, 100.0, 0.0, 0.0);
        add(ANA_SOURCE, 3, 0, 0, b ? volts : 0.0, 100.0, 0.0, 0.0);
        add(ANA_PMOS, 2, 4, 1, 1.8, 0.08, 0.01, 6e-11);
        add(ANA_PMOS, 3, 4, 1, 1.8, 0.08, 0.01, 6e-11);
        add(ANA_NMOS, 2, 4, 5, 1.8, 0.12, 0.01, 5e-11);
        add(ANA_NMOS, 3, 5, 0, 1.8, 0.12, 0.01, 5e-11);
        dio(4, 1);
        dio(5, 4);
        dio(0, 5);
        res(2, 0, 1e6);
        res(3, 0, 1e6);
        res(4, 0, LOAD[n / 4 % 10]);
        CHECK(go(0.1, 1));
        CHECK(a && b ? u(4, 0) < 0.4 : u(4, 0) > volts * (LOAD[n / 4 % 10] < 400.0 ? 0.6 : 0.8));
    }
}

static void test_amplifier_and_regulator(void)
{
    /* 0.1 V in, 1 kohm and 9 kohm: ten times as much out */
    fresh(6);
    supply(1, 0, 12.0);
    const int32_t in = supply(2, 0, 0.1);
    p[count] = (ana_part){ANA_AMPLIFIER, {2, 3, 4, 1, 0}, {1e5, 50.0, 0.01, 0.0, 0.0}};
    const int32_t a = count++;
    res(4, 3, 9000.0);
    res(3, 0, 1000.0);
    const int32_t load = res(4, 0, 600.0);
    CHECK(go(0.1, 100));
    NEAR(u(4, 0), 1.0, 0.01);
    NEAR(f[a].i[3], f[load].i[0] + 1e-4 + 1.2e-4, 1e-5); /* the current comes out of its supply */
    p[in].p[0] = 5.0;
    CHECK(go(0.1, 100));
    CHECK(u(4, 0) < 12.0 && u(4, 0) > 10.0); /* not above the supply */
    CHECK(kirchhoff(1e-6));
    /* regulator for 5 V: holds from 7 to 20 V, sags below, gives 1 A at most, and pays for it */
    fresh(3);
    const int32_t from = supply(1, 0, 9.0);
    p[count] = (ana_part){ANA_REGULATOR, {1, 0, 2, 0, 0}, {5.0, 1.5, 0.05, 1.0, 0.005}};
    const int32_t g = count++;
    const int32_t use = res(2, 0, 10.0);
    CHECK(go(0.1, 1));
    NEAR(u(2, 0), 5.0, 0.03);
    NEAR(f[g].w, 0.5 * 4.0 + 9.0 * 0.005, 0.05);
    p[from].p[0] = 20.0;
    CHECK(go(0.1, 1));
    NEAR(u(2, 0), 5.0, 0.03);
    p[from].p[0] = 5.0;
    CHECK(go(0.1, 1));
    NEAR(u(2, 0), 3.5, 0.05);
    p[from].p[0] = 9.0;
    p[use].p[0] = 1.0;
    CHECK(go(0.1, 1));
    NEAR(u(2, 0), 1.0, 0.01);
    CHECK(kirchhoff(1e-6));
}

/* However much a supply could give, a small load takes what it needs and a short circuit takes the most. */
static void test_limited_supply(void)
{
    static const double MOST[] = {0.02, 0.5, 1.0, 3.0, 30.0, 1e4};
    for (int i = 0; i < 6; ++i) {
        fresh(3);
        add(ANA_SOURCE, 1, 0, 0, 10.0, 0.05, MOST[i], 0.0);
        res(1, 2, 470.0);
        dio(2, 0);
        CHECK(go(0.1, 4) && kirchhoff(1e-9));
        NEAR(u(1, 0), 10.0, 0.01);
        CHECK(-f[0].i[0] > 0.015 && -f[0].i[0] < 0.0205);
        fresh(2);
        add(ANA_SOURCE, 1, 0, 0, 10.0, 0.05, MOST[i], 0.0);
        res(1, 0, 0.01);
        CHECK(go(0.1, 2));
        NEAR(-f[0].i[0], fmin(MOST[i], 10.0 / 0.06), 1e-3 * fmin(MOST[i], 10.0 / 0.06) + 1e-6);
    }
    fresh(4); /* a regulator for 3 A feeds a milliampere */
    supply(1, 0, 15.0);
    p[count++] = (ana_part){ANA_REGULATOR, {1, 0, 2, 0, 0}, {5.0, 1.5, 0.05, 3.0, 0.004}};
    res(2, 3, 4700.0);
    dio(3, 0);
    CHECK(go(0.1, 4));
    NEAR(u(2, 0), 5.0, 0.01);
}

static void test_transformer(void)
{
    double mean, wave;
    fresh(4); /* 230 to 12 V: two islands */
    supply(1, 0, 0.0);
    p[count++] = (ana_part){ANA_TRAFO, {1, 0, 3, 2, 0}, {12.0 / 230.0, 0.5, 0, 0, 0}};
    add(ANA_COIL, 1, 0, 0, 10.0, 5.0, 0, 0);
    res(3, 2, 11.5);
    ripple(0, 3, 2, 325.0, &mean, &wave);
    NEAR(wave, 2.0 * 325.0 * 12.0 / 230.0 * 11.5 / 12.0, 0.1);
    CHECK(ana_island(3) == 2 && ana_island(1) == 0);
}

static void test_refusals(void)
{
    fresh(2);
    res(0, 1, 0.0);
    CHECK(ana_open(p, count, nodes) == ANA_ERR_VALUE);
    fresh(2);
    res(0, 7, 1.0);
    CHECK(ana_open(p, count, nodes) == ANA_ERR_VALUE);
    CHECK(ana_open(p, ANA_MAX_PARTS + 1, 2) == ANA_ERR_SIZE);
    fresh(2);
    add(99, 0, 1, 0, 1, 1, 1, 1);
    CHECK(ana_open(p, count, nodes) == ANA_ERR_VALUE);
    fresh(2);
    res(0, 1, (double)NAN);
    CHECK(ana_open(p, count, nodes) == ANA_ERR_VALUE);
    /* a pin that hangs in the air */
    fresh(3);
    supply(1, 0, 5.0);
    res(1, 2, 100.0);
    CHECK(go(0.1, 1));
    NEAR(u(2, 0), 5.0, 1e-3);
}

/* Random circuits: every step has an answer, no node keeps current, and no energy comes from nowhere. */
static void test_random(void)
{
    uint32_t seed = 12345;
#define RND(n) ((int32_t)((seed = seed * 1664525u + 1013904223u) >> 16) % (n))
    int no_answer = 0, books = 0, runs = 0;
    for (int trial = 0; trial < 300; ++trial) {
        const int32_t n = 4 + RND(12);
        fresh(n);
        supply(1, 0, 3.0 + RND(20));
        for (int32_t i = 2; i < n; ++i) {
            res(i, RND(i), 10.0 * (1 + RND(500)));
        }
        for (int k = 0; k < n; ++k) {
            const int32_t a = RND(n), b = RND(n), c = RND(n);
            if (a == b || b == c || a == c) {
                continue;
            }
            switch (RND(7)) {
            case 0: dio(a, b); break;
            case 1: npn(a, b, c); break;
            case 2: add(ANA_PNP, a, b, c, 1e-14, 100.0, 2.0, 0.5); break;
            case 3: add(ANA_NMOS, a, b, c, 2.0, 0.1, 0.01, 1e-9); break;
            case 4: add(ANA_PMOS, a, b, c, 2.0, 0.1, 0.01, 1e-9); break;
            case 5: add(ANA_CAPACITOR, a, b, 0, 1e-6 * (1 + RND(100)), 0.0, 0, 0); break;
            default: add(ANA_COIL, a, b, 0, 0.001 * (1 + RND(100)), 1.0, 0, 0); break;
            }
        }
        double sum = 0.0;
        ++runs;
        CHECK(ana_open(p, count, nodes) == ANA_OK);
        for (int k = 0; k < 60; ++k) {
            double dt = 2e-4;
            while (ana_solve(s, v, dt) != ANA_OK && dt > 1e-9) {
                dt *= 0.1;
            }
            if (dt <= 1e-9) {
                ++no_answer;
                break;
            }
            ana_commit(s, v, dt, f);
            if (!kirchhoff(1e-4)) {
                ++books;
                break;
            }
            for (int32_t i = 1; i < count; ++i) {
                sum += f[i].w * dt; /* all but the supply: used up or stored */
            }
        }
        CHECK(sum > -1e-9);
    }
    printf("random circuits: %d, without an answer %d, books open %d\n", runs, no_answer, books);
    CHECK(no_answer == 0 && books == 0);
}

/* As big as it gets: only the filled places of the matrix are visited, and the answer must not notice. */
static void test_large(void)
{
    const int32_t n = ANA_MAX_NODES;
    fresh(n);
    supply(1, 0, 51.0);
    for (int32_t i = 1; i < n; ++i) { /* a chain of 510 equal resistors: a tenth of a volt at each */
        res(i, i + 1 < n ? i + 1 : 0, 100.0);
    }
    CHECK(go(1e-3, 1));
    int off = 0;
    for (int32_t i = 1; i < n; ++i) {
        off += fabs(u(i, 0) - 51.0 * (double)(n - i) / (double)(n - 1)) > 1e-3;
    }
    CHECK(off == 0 && kirchhoff(1e-6));
    /* cross-links all over it, diodes and transistors among them */
    uint32_t r = 7;
    for (int k = 0; k < 600; ++k) {
        r = r * 1664525u + 1013904223u;
        const int32_t a = (int32_t)(r >> 8) % n, b = (int32_t)(r >> 17) % n;
        if (a == b) {
            continue;
        }
        if (k % 5 == 0) {
            dio(a, b);
        } else if (k % 7 == 0) {
            npn(a, b, 0);
        } else {
            res(a, b, 470.0);
        }
    }
    CHECK(ana_open(p, count, nodes) == ANA_OK);
    /* what is given up early must not leave a trace */
    static double was[ANA_MAX_NODES];
    memcpy(was, v, sizeof v);
    CHECK(ana_try(s, v, 1e-5, 1) == ANA_UNSETTLED && memcmp(was, v, sizeof v) == 0);
    int reached = 0;
    for (int k = 0; k < 20; ++k) { /* a step that finds no answer is shortened, as a board does it */
        double dt = 1e-5;
        while (ana_solve(s, v, dt) != ANA_OK && dt > 1e-10) {
            dt *= 0.1;
        }
        if (dt > 1e-10) {
            ana_commit(s, v, dt, f);
            reached += kirchhoff(1e-3);
        }
    }
    printf("large circuit: %d parts, %d of 20 steps\n", (int)count, reached);
    CHECK(reached == 20);
}

int main(void)
{
    test_plain();
    test_time();
    test_diodes();
    test_rectifiers();
    test_transistors();
    test_field_effect();
    test_gate_of_mosfets();
    test_amplifier_and_regulator();
    test_limited_supply();
    test_transformer();
    test_refusals();
    test_random();
    test_large();
    return DONE("test_analog");
}
