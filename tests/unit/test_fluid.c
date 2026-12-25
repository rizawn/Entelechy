/* Unit tests for genesis/fluid.h: every litre is somewhere and nothing pushes without being fed. */
#include <string.h>

#include "check.h"
#include "genesis/fluid.h"

#define BAR 1.0e5
#define LPM (1.0e-3 / 60.0) /* a litre a minute in m3/s */
#define NEVER 1.0e3

static fl_circuit c;

static void start(int air, int nodes, double pipe)
{
    memset(&c, 0, sizeof c);
    c.air = air;
    c.nodes = nodes;
    c.tank = air ? 0.0 : 0.05;
    c.dry = 0.002;
    for (int i = 1; i < nodes; ++i) {
        c.vol[i] = pipe;
    }
}

static fl_part *add(int kind, int a, int b, double p0, double p1, double p2, double p3)
{
    fl_part *e = &c.part[c.parts++];
    e->kind = kind;
    e->a = a;
    e->b = b;
    e->p[0] = p0;
    e->p[1] = p1;
    e->p[2] = p2;
    e->p[3] = p3;
    e->in = 1.0;
    return e;
}

static fl_part *cylinder(int a, int b, double a1, double a2, double stroke, double weight)
{
    fl_part *e = add(FL_CYLINDER, a, b, a1, a2, stroke, weight);
    e->p[5] = NEVER;
    return e;
}

static double run(double sec)
{
    double worst = 0.0;
    for (int i = 0; i < (int)(sec * 10.0 + 0.5); ++i) {
        CHECK(fl_step(&c, 0.1, 5));
        worst = fmax(worst, c.err);
    }
    return worst;
}

static double k_oil(double lpm, double bar) { return lpm * LPM / sqrt(bar * BAR); }

static void test_relief(void)
{
    start(0, 2, 2e-4);
    fl_part *pump = add(FL_PUMP, 0, 1, 20 * LPM, 200 * BAR, 0.85, 1e5);
    fl_part *relief = add(FL_RELIEF, 1, 0, 120 * BAR, 20 * LPM / (12 * BAR), 0, 0);
    const double err = run(3.0);
    CHECK(err < 1e-8);
    CHECK(c.p[1] > 120 * BAR && c.p[1] < 135 * BAR);
    NEAR(relief->q, pump->q, 1e-8);
    CHECK(pump->q > 18 * LPM && pump->q < 20 * LPM);
    CHECK(pump->work < 0.0 && relief->heat > 0.0 && -pump->work > relief->heat);
    NEAR(c.tank + fl_content(&c), 0.05 + 2e-4, 1e-9);
    c.part[1].p[0] = 1000 * BAR; /* blocked: the pump stands, nothing bursts past what it can push */
    run(3.0);
    CHECK(c.p[1] <= 200.1 * BAR && (pump->flags & FL_STUCK));
    c.tank = 0.001;
    c.part[1].p[0] = 10 * BAR;
    run(2.0);
    CHECK(pump->flags & FL_DRY);
}

static void test_cylinder(void)
{
    start(0, 3, 1e-4);
    fl_part *pump = add(FL_PUMP, 0, 1, 12 * LPM, 200 * BAR, 0.85, 1e5);
    add(FL_RELIEF, 1, 0, 150 * BAR, 12 * LPM / (15 * BAR), 0, 0);
    fl_part *go = add(FL_LINE, 1, 2, k_oil(40, 10), 0, 0, 0);
    const double a1 = 20e-4, a2 = 10e-4;
    fl_part *rod = cylinder(2, 0, a1, a2, 0.4, 10000.0);
    const double all = c.tank + fl_content(&c);
    run(1.0);
    NEAR(rod->v, pump->q / a1, 0.002);     /* speed is flow by area */
    CHECK(rod->v > 0.09 && rod->v < 0.1);
    NEAR(rod->force, 10000.0, 1.0);
    CHECK(c.p[2] * a1 > 10000.0 && c.p[2] * a1 < 13000.0);
    CHECK(rod->work > 0.0 && -pump->work > rod->work);
    run(5.0);
    CHECK((rod->flags & FL_AT_END) && rod->v == 0.0);
    NEAR(rod->x, 0.4, 1e-9);
    CHECK(c.p[1] > 150 * BAR);
    NEAR(c.tank + fl_content(&c), all, 1e-8);
    go->in = 0.0; /* shut: it holds what it carries */
    pump->in = 0.0;
    run(10.0);
    NEAR(rod->x, 0.4, 1e-3);
    rod->p[3] = 60000.0; /* more than it can lift */
    pump->in = go->in = 1.0;
    rod->x = 0.1;
    run(1.0);
    CHECK(rod->x <= 0.1 + 1e-9);
}

static void test_work_piece(void)
{
    start(0, 2, 1e-4);
    fl_part *pump = add(FL_PUMP, 0, 1, 12 * LPM, 200 * BAR, 0.85, 1e5);
    fl_part *relief = add(FL_RELIEF, 1, 0, 50 * BAR, 12 * LPM / (5 * BAR), 0, 0);
    fl_part *rod = cylinder(1, 0, 50e-4, 25e-4, 0.3, 0.0);
    rod->p[5] = 0.1;
    rod->p[6] = 40000.0; /* 50 bar on 50 cm2 are 25 kN */
    rod->p[7] = 0.02;
    run(10.0);
    NEAR(rod->x, 0.1, 1e-6);
    CHECK((rod->flags & FL_STUCK) && (rod->flags & FL_TOUCHES));
    relief->p[0] = 120 * BAR;
    run(10.0);
    NEAR(rod->x, 0.12, 1e-6); /* it gave way, now the die stops it */
    CHECK(rod->force > 40000.0);
    CHECK(pump->q > 0.0);
}

static void test_store_and_leak(void)
{
    start(0, 2, 1e-4);
    fl_part *pump = add(FL_PUMP, 0, 1, 12 * LPM, 200 * BAR, 0.85, 1e5);
    add(FL_RELIEF, 1, 0, 150 * BAR, 12 * LPM / (15 * BAR), 0, 0);
    fl_part *store = add(FL_STORE, 1, 0, 0.002, 61 * BAR, 0, 0);
    const double all = c.tank + fl_content(&c);
    run(20.0);
    CHECK(store->x > 0.001 && store->x < 0.0015); /* 61 bar into 150: six tenths of two litres */
    NEAR(c.tank + fl_content(&c), all, 1e-8);
    pump->in = 0.0;
    fl_part *rod = cylinder(1, 0, 20e-4, 10e-4, 0.4, 5000.0);
    run(5.0);
    CHECK(rod->x > 0.39); /* it lives on what was stored */
    add(FL_LEAK, 1, 0, k_oil(0.5, 100), 0, 0, 0);
    const double before = c.tank + fl_content(&c);
    run(30.0);
    CHECK(c.lost > 1e-4);
    NEAR(c.tank + fl_content(&c) + c.lost, before, 1e-8);
}

static void test_two_users(void)
{
    start(0, 4, 1e-4);
    fl_part *pump = add(FL_PUMP, 0, 1, 12 * LPM, 200 * BAR, 0.85, 1e5);
    add(FL_RELIEF, 1, 0, 160 * BAR, 12 * LPM / (15 * BAR), 0, 0);
    fl_part *f1 = add(FL_FLOW, 1, 2, 4 * LPM, k_oil(40, 10), 0, 0);
    add(FL_FLOW, 1, 3, 30 * LPM, k_oil(40, 10), 0, 0);
    fl_part *one = cylinder(2, 0, 20e-4, 10e-4, 1.0, 8000.0), *two = cylinder(3, 0, 20e-4, 10e-4, 1.0, 9000.0);
    run(2.0);
    NEAR(f1->q, 4 * LPM, 1e-7);
    NEAR(one->v * 20e-4 + two->v * 20e-4, pump->q, 4e-6);
    CHECK(two->v > 1.5 * one->v);
}

static void test_motor(void)
{
    start(0, 2, 1e-4);
    fl_part *pump = add(FL_PUMP, 0, 1, 20 * LPM, 200 * BAR, 0.85, 1e5);
    add(FL_RELIEF, 1, 0, 150 * BAR, 20 * LPM / (15 * BAR), 0, 0);
    const double d = 25e-6 / (2 * 3.14159265); /* 25 cm3 a turn */
    fl_part *m = add(FL_MOTOR, 1, 0, d, 0.9, 30.0, 0.01);
    m->p[4] = 400.0;
    run(2.0);
    NEAR(m->v, pump->q / d, 3.0);
    CHECK(m->work > 0.0 && m->work < -pump->work);
    m->p[2] = 60.0; /* 150 bar make 54 N*m */
    run(2.0);
    CHECK(m->v == 0.0 && (m->flags & FL_STUCK));
    CHECK(c.p[1] > 150 * BAR);
}

static double exergy(double vol, double p)
{
    const double r = (p + FL_ATM) / FL_ATM;
    return FL_ATM * vol * (r * log(r) - (r - 1.0));
}

static void test_air(void)
{
    start(1, 3, 1e-4);
    c.vol[1] = 0.01; /* a tank of ten litres */
    fl_part *pump = add(FL_PUMP, 0, 1, 120 * LPM, 8 * BAR, 0.6, 1500.0);
    const double kn = 400 * LPM / sqrt(6e5 * 1e5); /* 400 l/min at 6 bar */
    fl_part *in = add(FL_LINE, 1, 2, kn, 0, 0, 0), *out = add(FL_LINE, 2, 0, kn, 0, 0, 0);
    in->in = out->in = 0.0;
    double paid = 0.0;
    for (int i = 0; i < 3000; ++i) {
        fl_step(&c, 0.1, 3);
        paid -= pump->work;
    }
    CHECK(c.p[1] > 7.0 * BAR && c.p[1] <= 8.001 * BAR);
    CHECK(paid > exergy(0.01, c.p[1]) / 0.6);
    const double had = fl_content(&c);
    NEAR(had + c.tank, 0.01 + 1e-4, 1e-6); /* what is inside was drawn in */
    pump->in = 0.0;
    fl_part *rod = cylinder(2, 0, 20e-4, 15e-4, 0.2, 300.0);
    rod->p[4] = 500.0;
    in->in = 1.0;
    run(1.0);
    CHECK((rod->flags & FL_AT_END) != 0);
    CHECK(c.p[1] < 7.8 * BAR);
    NEAR(rod->force, c.p[2] * 20e-4 - 300.0 - 100.0, 1.0);
    in->in = 0.0;
    out->in = 1.0; /* let out: the weight and the spring bring it back */
    run(3.0);
    CHECK((rod->flags & FL_AT_REST) != 0 && c.p[2] < 0.1 * BAR);
    int strokes = 0;
    for (int i = 0; i < 400; ++i) { /* the tank empties when nobody fills it */
        in->in = i % 20 < 10 ? 1.0 : 0.0;
        out->in = 1.0 - in->in;
        fl_step(&c, 0.1, 3);
        strokes += (rod->flags & FL_AT_END) && in->in == 1.0 && i % 20 == 9;
    }
    CHECK(strokes >= 5 && c.p[1] < 3 * BAR);
    CHECK(c.p[1] > 0.0);
}

static void test_reducer(void)
{
    start(1, 3, 1e-3);
    c.p[1] = 7 * BAR;
    c.vol[1] = 1.0;
    const double kn = 400 * LPM / sqrt(6e5 * 1e5);
    add(FL_REDUCER, 1, 2, 4 * BAR, kn, 0.2 * BAR, 0);
    fl_part *use = add(FL_LINE, 2, 0, 0.1 * kn, 0, 0, 0);
    run(5.0);
    CHECK(c.p[2] > 3.8 * BAR && c.p[2] < 4.0 * BAR);
    use->p[0] = 5 * kn; /* more than it lets through */
    run(3.0);
    CHECK(c.p[2] < 2.0 * BAR);
}

static void test_refuses(void)
{
    start(0, 2, 1e-4);
    CHECK(!fl_step(&c, 0.0, 1) && !fl_step(&c, 0.1, 0));
    add(FL_LINE, 0, 5, 1e-6, 0, 0, 0);
    CHECK(!fl_step(&c, 0.1, 1));
    c.part[0].b = 1;
    c.part[0].p[0] = NAN;
    CHECK(!fl_step(&c, 0.1, 1));
    c.part[0].p[0] = 1e-6;
    CHECK(fl_step(&c, 0.1, 1));
    c.p[1] = NAN;
    CHECK(!fl_step(&c, 0.1, 1));
}

int main(void)
{
    test_relief();
    test_cylinder();
    test_work_piece();
    test_store_and_leak();
    test_two_users();
    test_motor();
    test_air();
    test_reducer();
    test_refuses();
    return DONE("fluid");
}
