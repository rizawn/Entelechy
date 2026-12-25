/* Unit tests for genesis/network.h: physics against closed-form expectations, topology
 * faults, numerical behaviour. With --bench it prints timings instead.
 * Exit code: 0 all passed, 1 at least one check failed. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

#include "genesis/network.h"

static unsigned g_checks = 0, g_failed = 0;
#define CHECK(cond)                                                    \
    do {                                                               \
        ++g_checks;                                                    \
        if (!(cond)) {                                                 \
            ++g_failed;                                                \
            printf("FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond);     \
        }                                                              \
    } while (0)
#define NEAR(a, b, eps)                                                               \
    do {                                                                              \
        const double va = (a), vb = (b);                                              \
        ++g_checks;                                                                   \
        if (!(fabs(va - vb) <= (eps))) {                                              \
            ++g_failed;                                                               \
            printf("FAIL %s:%d: %s = %.9g, expected %.9g\n", __FILE__, __LINE__, #a, va, vb); \
        }                                                                             \
    } while (0)

static mech_net net, net2;
static mech_node_def nd[MECH_NET_MAX_NODES];
static mech_edge_def ed[MECH_NET_MAX_EDGES];
static double src[MECH_NET_MAX_NODES], load[MECH_NET_MAX_NODES];
static int32_t nn, ne;

static void reset(void)
{
    nn = ne = 0;
    memset(src, 0, sizeof src);
    memset(load, 0, sizeof load);
}

static int32_t body(double inertia, double friction)
{
    nd[nn] = (mech_node_def){inertia, friction, 0.0, MECH_SOURCE_NONE, 0.0, 0.0};
    return nn++;
}

static int32_t source(int32_t kind, double inertia)
{
    const int32_t i = body(inertia, 0.0);
    nd[i].source = kind;
    return i;
}

static int32_t join(int32_t a, int32_t b, double ratio, double eff)
{
    ed[ne] = (mech_edge_def){a, b, MECH_EDGE_RIGID, ratio, eff, 0.0};
    return ne++;
}

static int32_t couple(int32_t a, int32_t b, double capacity)
{
    ed[ne] = (mech_edge_def){a, b, MECH_EDGE_COUPLING, 1.0, 1.0, capacity};
    return ne++;
}

static void build(void) { CHECK(mech_net_build(&net, nd, nn, ed, ne) == MECH_NET_OK); }

static void run(double seconds)
{
    const int ticks = (int)lround(seconds * 60.0);
    for (int i = 0; i < ticks; ++i) {
        if (mech_net_step(&net, src, load, 1) != MECH_NET_OK) {
            CHECK(!"step failed");
            return;
        }
    }
}

/* Rebuild with the current speeds, as the game does when the player edits a machine. */
static void rebuild(void)
{
    for (int32_t i = 0; i < nn; ++i) {
        nd[i].omega = net.out[i].omega;
        nd[i].angle = net.out[i].angle;
    }
    build();
}

static void test_acceleration_and_steady_state(void)
{
    reset();
    const int32_t c = source(MECH_SOURCE_CRANK, 1.0);
    const int32_t s = body(3.0, 0.0);
    join(c, s, 1.0, 1.0);
    build();
    CHECK(net.net_count == 1 && net.section_count == 1);
    run(1.0);
    CHECK(net.out[s].omega == 0.0); /* nothing turns by itself */
    src[c] = 1.0;
    run(1.0 / 60.0);
    NEAR(net.out[s].omega, 40.0 / 4.0 / 60.0, 0.005); /* first step: T/I dt */
    /* Exponential approach to the no-load speed, time constant I w0 / T0 = 0.785 s. */
    run(0.785 - 1.0 / 60.0);
    NEAR(net.out[s].omega / MECH_CRANK_FREE_RAD_S, 1.0 - exp(-1.0), 0.01);
    run(20.0);
    NEAR(net.out[s].omega, MECH_CRANK_FREE_RAD_S, 1e-6);
    load[s] = 10.0; /* a quarter of the torque takes a quarter of the speed */
    run(20.0);
    NEAR(net.out[s].omega, MECH_CRANK_FREE_RAD_S * 0.75, 1e-6);
    NEAR(net.out[s].torque, 10.0, 1e-6);
    NEAR(net.out[c].source_torque, 10.0, 1e-6);
    src[c] = -1.0; /* reversal passes through zero and settles mirrored */
    run(20.0);
    NEAR(net.out[s].omega, -MECH_CRANK_FREE_RAD_S * 0.75, 1e-6);
}

static void test_friction_deceleration(void)
{
    reset();
    const int32_t f = body(2.0, 4.0);
    nd[f].omega = 10.0;
    build();
    run(1.0);
    NEAR(net.out[f].omega, 10.0 - 4.0 / 2.0 * 1.0, 1e-9); /* constant torque: linear */
    run(4.1);
    CHECK(net.out[f].omega == 0.0); /* rests exactly, no creep and no sign flip */
    run(1.0);
    CHECK(net.out[f].omega == 0.0);
}

static void test_gears(void)
{
    /* crank - 2:1 reducing, reversing, 95 % - loaded shaft */
    reset();
    const int32_t c = source(MECH_SOURCE_CRANK, 0.5);
    const int32_t in = body(0.5, 0.0), out = body(0.5, 0.0);
    join(c, in, 1.0, 1.0);
    join(in, out, -0.5, 0.95);
    build();
    src[c] = 1.0;
    load[out] = 38.0;
    run(20.0);
    NEAR(net.out[out].omega, -0.5 * net.out[in].omega, 1e-12);
    NEAR(net.out[c].source_torque, 38.0 * 0.5 / 0.95, 1e-6); /* half the torque plus loss */
    NEAR(net.out[out].torque, -38.0, 1e-6);
    const double pin = net.out[c].source_torque * net.out[c].omega;
    const double pout = net.out[out].torque * net.out[out].omega;
    NEAR(pout / pin, 0.95, 1e-6);
    NEAR(net.out[c].demand, 20.0, 1e-9);
    /* 70 N*m stalls the bare crank but turns through the reduction. */
    load[out] = 70.0;
    run(20.0);
    CHECK(net.out[c].omega > 0.3 && !net.out[c].stalled);
    load[out] = 0.0;
    load[in] = 70.0;
    run(20.0);
    CHECK(net.out[c].omega == 0.0 && net.out[c].stalled && net.out[out].stalled);
    CHECK(net.out[c].demand > MECH_CRANK_TORQUE_NM);
    load[in] = 5.0; /* recovers */
    run(20.0);
    CHECK(net.out[c].omega > 1.0 && !net.out[out].stalled);
}

static void test_reflected_inertia(void)
{
    /* Behind a 1:4 speed-up a 2 kg*m^2 flywheel feels like 32 kg*m^2. */
    reset();
    const int32_t a = body(1.0, 0.0), b = body(2.0, 0.0);
    join(a, b, 4.0, 1.0);
    nd[a].omega = 1.0;
    nd[b].omega = 4.0;
    build();
    NEAR(mech_net_energy(&net), 0.5 * 33.0, 1e-12);
    load[a] = 3.3;
    run(1.0);
    NEAR(net.out[a].omega, 1.0 - 0.1, 1e-9);
}

static void test_flywheel_smooths(void)
{
    double dip[2];
    for (int k = 0; k < 2; ++k) {
        reset();
        const int32_t c = source(MECH_SOURCE_CRANK, 1.0);
        const int32_t w = body(k ? 40.0 : 0.1, 0.0);
        join(c, w, 1.0, 1.0);
        build();
        src[c] = 1.0;
        run(120.0);
        const double w0 = net.out[w].omega;
        load[w] = 30.0;
        run(0.5);
        dip[k] = w0 - net.out[w].omega;
        load[w] = 0.0;
        src[c] = 0.0;
        const double before = mech_net_energy(&net);
        run(10.0);
        NEAR(mech_net_energy(&net), before, before * 1e-9); /* coasts, makes no energy */
    }
    CHECK(dip[1] < dip[0] * 0.2);
}

static void test_branches_share_load(void)
{
    reset();
    const int32_t c = source(MECH_SOURCE_CRANK, 1.0);
    const int32_t j = body(0.2, 0.0), x = body(1.0, 0.0), y = body(1.0, 0.0);
    join(c, j, 1.0, 1.0);
    join(j, x, 1.0, 1.0);
    join(j, y, -1.0, 1.0);
    build();
    src[c] = 1.0;
    load[x] = 8.0;
    run(20.0);
    const double one = net.out[c].omega;
    load[y] = 12.0;
    run(20.0);
    CHECK(net.out[c].omega < one); /* the second load slows both */
    NEAR(net.out[c].source_torque, 20.0, 1e-6);
    NEAR(net.out[x].torque, 8.0, 1e-6);
    NEAR(net.out[y].torque, -12.0, 1e-6);
    NEAR(net.out[j].torque, 20.0, 1e-6);
    load[y] = 33.0; /* together more than the crank has: both stop */
    run(20.0);
    CHECK(net.out[x].omega == 0.0 && net.out[y].omega == 0.0 && net.out[x].stalled);
}

static void test_clutch(void)
{
    reset();
    const int32_t c = source(MECH_SOURCE_CRANK, 1.0);
    const int32_t a = body(0.5, 0.0), b = body(0.5, 0.0), m = body(4.0, 2.0);
    join(c, a, 1.0, 1.0);
    const int32_t k = couple(a, b, 0.0);
    join(b, m, 1.0, 1.0);
    build();
    CHECK(net.section_count == 2 && net.net_count == 1);
    src[c] = 1.0;
    run(10.0);
    CHECK(net.out[m].omega == 0.0 && net.out[c].omega > 7.8); /* open: nothing passes */
    CHECK(net.out[c].demand == 0.0);
    ed[k].capacity = 100.0;
    rebuild();
    CHECK(net.out[c].omega > 7.8); /* engaging does not jump the speeds */
    run(20.0);
    NEAR(net.out[m].omega, net.out[c].omega, 1e-6); /* locked */
    NEAR(net.out[m].omega, MECH_CRANK_FREE_RAD_S * 0.95, 1e-3);
    NEAR(net.out[b].torque, 2.0, 1e-3);
    CHECK(!net.out[b].slipping);
    ed[k].capacity = 0.0;
    rebuild();
    run(20.0);
    CHECK(net.out[m].omega == 0.0); /* released machine runs down */
    ed[k].capacity = 5.0; /* too weak for the load: slips and passes only its capacity */
    load[m] = 20.0;
    rebuild();
    run(20.0);
    CHECK(net.out[m].omega == 0.0 && net.out[c].omega > 6.0 && net.out[b].slipping);
    NEAR(net.out[c].source_torque, 5.0, 0.01);
}

static void test_heavy_source_holds_stall_through_clutch(void)
{
    reset();
    const int32_t w = source(MECH_SOURCE_WHEEL, 900.0);
    const int32_t m = body(0.5, 0.0);
    couple(w, m, 5000.0);
    build();
    src[w] = 1.0; /* 504 N*m at standstill */
    load[m] = 800.0;
    run(120.0);
    CHECK(fabs(net.out[w].omega) < 1e-3 && fabs(net.out[m].omega) < 1e-3 && net.out[w].stalled);
}

static void test_brake(void)
{
    reset();
    const int32_t f = body(10.0, 0.0);
    nd[f].omega = 6.0;
    build();
    load[f] = 30.0;
    run(1.0);
    NEAR(net.out[f].omega, 3.0, 1e-9);
    run(2.0);
    CHECK(net.out[f].omega == 0.0);
}

static void test_waterwheel(void)
{
    double t0, w0, peak;
    mech_source_curve(MECH_SOURCE_WHEEL, 2.0, &t0, &w0, &peak);
    NEAR(t0, 0.7 * 1000.0 * 0.45 * 4.0 * 1.6, 1e-9);
    NEAR(w0, 2.0 / 1.6, 1e-12);
    /* Never more than the efficiency share of the water's own power, 1/2 rho A v^3. */
    CHECK(peak < 0.7 * 0.5 * 1000.0 * 0.45 * 8.0);
    reset();
    const int32_t w = source(MECH_SOURCE_WHEEL, 300.0);
    build();
    src[w] = 2.0;
    run(60.0);
    NEAR(net.out[w].omega, 1.25, 1e-6); /* free wheel: rim at water speed */
    load[w] = t0 * 0.5;
    run(60.0);
    NEAR(net.out[w].omega, 0.625, 1e-6);
    NEAR(net.out[w].source_torque * net.out[w].omega, peak, 1e-3);
    load[w] = t0 * 1.01;
    run(60.0);
    CHECK(net.out[w].omega == 0.0 && net.out[w].stalled);
    CHECK(net.out[w].source_torque <= t0 + 1e-9); /* bounded at standstill */
    load[w] = 0.0;
    src[w] = 0.0; /* still water */
    run(60.0);
    CHECK(net.out[w].omega == 0.0 && net.out[w].source_torque == 0.0 && !net.out[w].stalled);
    src[w] = -2.0;
    run(60.0);
    NEAR(net.out[w].omega, -1.25, 1e-6);
}

static void test_topology(void)
{
    /* Two networks; joined they share both sources; a loop is refused; cutting restores all. */
    reset();
    const int32_t c1 = source(MECH_SOURCE_CRANK, 1.0), a = body(1.0, 0.0);
    const int32_t b = body(1.0, 0.0), c2 = source(MECH_SOURCE_CRANK, 1.0);
    const int32_t lone = body(1.0, 0.0);
    join(c1, a, 1.0, 1.0);
    join(b, c2, 1.0, 1.0);
    build();
    CHECK(net.net_count == 3 && net.net_of[c1] == net.net_of[a] && net.net_of[b] == net.net_of[c2]);
    CHECK(net.net_of[a] != net.net_of[b] && net.net_of[lone] == lone);
    src[c1] = 1.0;
    run(5.0);
    CHECK(net.out[a].omega > 5.0 && net.out[b].omega == 0.0); /* independent */
    join(a, b, 1.0, 1.0);
    rebuild();
    CHECK(net.net_count == 2 && net.status[a] == MECH_NET_OK && net.status[c2] == MECH_NET_OK);
    run(1.0);
    CHECK(net.out[a].omega > 0.0);
    --ne;
    nd[c2].source = MECH_SOURCE_NONE; /* the second crank taken away: a sound merge */
    join(a, b, 1.0, 1.0);
    rebuild();
    CHECK(net.status[a] == MECH_NET_OK);
    run(5.0);
    CHECK(net.out[c2].omega > 5.0);
    join(c2, c1, 1.0, 1.0);
    rebuild();
    CHECK(net.status[a] == MECH_NET_LOOP && net.status[lone] == MECH_NET_OK);
    ne = 0; /* everything pulled apart */
    rebuild();
    CHECK(net.net_count == 5 && net.status[a] == MECH_NET_OK);
    /* Gears on gears until the ratio is absurd. */
    reset();
    int32_t prev = source(MECH_SOURCE_CRANK, 1.0);
    for (int i = 0; i < 8; ++i) {
        const int32_t next = body(1.0, 0.0);
        join(prev, next, 4.0, 0.95);
        prev = next;
    }
    build();
    CHECK(net.status[prev] == MECH_NET_RATIO);
}

static void test_merge_conserves_momentum(void)
{
    reset();
    const int32_t a = body(3.0, 0.0), b = body(1.0, 0.0);
    nd[a].omega = 4.0;
    nd[b].omega = 0.0;
    build();
    const double before = mech_net_energy(&net);
    join(a, b, 1.0, 1.0);
    rebuild();
    NEAR(net.out[b].omega, 3.0, 1e-12);
    CHECK(mech_net_energy(&net) < before);
}

static void test_invalid(void)
{
    reset();
    const int32_t a = body(1.0, 0.0), b = body(1.0, 0.0);
    join(a, b, 1.0, 1.0);
    CHECK(mech_net_build(NULL, nd, nn, ed, ne) == MECH_NET_ERR_NULL);
    CHECK(mech_net_build(&net, NULL, nn, ed, ne) == MECH_NET_ERR_NULL);
    CHECK(mech_net_build(&net, nd, -1, ed, ne) == MECH_NET_ERR_SIZE);
    CHECK(mech_net_build(&net, nd, MECH_NET_MAX_NODES + 1, ed, ne) == MECH_NET_ERR_SIZE);
    const double bad[] = {0.0, -1.0, NAN, INFINITY};
    for (int i = 0; i < 4; ++i) {
        nd[a].inertia = bad[i];
        CHECK(mech_net_build(&net, nd, nn, ed, ne) == MECH_NET_ERR_NODE);
        nd[a].inertia = 1.0;
        ed[0].ratio = i == 1 ? 1e6 : bad[i];
        CHECK(mech_net_build(&net, nd, nn, ed, ne) == MECH_NET_ERR_EDGE);
        ed[0].ratio = 1.0;
        ed[0].efficiency = i == 1 ? 1.5 : bad[i];
        CHECK(mech_net_build(&net, nd, nn, ed, ne) == MECH_NET_ERR_EDGE);
        ed[0].efficiency = 1.0;
    }
    ed[0].b = 7;
    CHECK(mech_net_build(&net, nd, nn, ed, ne) == MECH_NET_ERR_EDGE);
    ed[0].b = a;
    CHECK(mech_net_build(&net, nd, nn, ed, ne) == MECH_NET_ERR_EDGE);
    ed[0].b = b;
    build();
    load[a] = NAN;
    CHECK(mech_net_step(&net, src, load, 1) == MECH_NET_ERR_INPUT);
    load[a] = -1.0;
    CHECK(mech_net_step(&net, src, load, 1) == MECH_NET_ERR_INPUT);
    load[a] = 0.0;
    src[a] = 1e9;
    CHECK(mech_net_step(&net, src, load, 1) == MECH_NET_ERR_INPUT);
    src[a] = 0.0;
    CHECK(mech_net_step(&net, src, load, -1) == MECH_NET_ERR_INPUT);
    CHECK(mech_net_step(&net, NULL, load, 1) == MECH_NET_ERR_NULL);
    CHECK(mech_net_step(&net, src, load, 0) == MECH_NET_OK);
    CHECK(mech_net_build(&net, NULL, 0, NULL, 0) == MECH_NET_OK);
    CHECK(mech_net_step(&net, NULL, NULL, 1) == MECH_NET_OK);
}

/* wheel - gearing up 1:4, 1:2 - clutch - junction - two machines, flywheel, brake */
static void workshop(int copies)
{
    reset();
    for (int i = 0; i < copies; ++i) {
        const int32_t w = source(MECH_SOURCE_WHEEL, 300.0);
        const int32_t g1 = body(0.5, 0.3), g2 = body(0.3, 0.2), g3 = body(0.3, 0.2);
        const int32_t k1 = body(0.3, 0.1), k2 = body(0.3, 0.1), j = body(0.2, 0.1);
        const int32_t fly = body(12.0, 0.2), x = body(2.0, 0.5), y = body(1.5, 0.5);
        join(w, g1, 1.0, 1.0);
        join(g1, g2, 4.0, 0.95);
        join(g2, g3, -2.0, 0.95);
        join(g3, k1, 1.0, 1.0);
        couple(k1, k2, 150.0);
        join(k2, j, 1.0, 1.0);
        join(j, fly, 1.0, 1.0);
        join(fly, x, 1.0, 1.0);
        join(j, y, 1.0, 1.0);
        src[w] = 1.8;
    }
}

static void test_long_run_is_bounded_and_deterministic(void)
{
    workshop(3);
    CHECK(mech_net_build(&net, nd, nn, ed, ne) == MECH_NET_OK);
    CHECK(mech_net_build(&net2, nd, nn, ed, ne) == MECH_NET_OK);
    const double fastest = 1.8 / MECH_WHEEL_RADIUS_M * 8.0;
    bool sane = true, same = true;
    double given = 0.0, top = 0.0;
    for (int t = 0; t < 60 * 60 * 20; ++t) { /* 20 minutes of loads coming and going */
        for (int i = 0; i < nn; i += 10) {
            load[i + 8] = (t / 97) % 3 ? 14.0 : 1.0;
            load[i + 9] = (t / 211) % 2 ? 10.0 : 0.5;
            load[i + 6] = (t / 1803) % 5 == 4 ? 400.0 : 0.0;
        }
        const double e0 = mech_net_energy(&net);
        mech_net_step(&net, src, load, 1);
        mech_net_step(&net2, src, load, 1);
        double p = 0.0;
        for (int i = 0; i < nn; i += 10) {
            p += net.out[i].source_torque * net.out[i].omega / 60.0;
        }
        given += p;
        top = fmax(top, fabs(net.out[8].omega));
        const double e1 = mech_net_energy(&net);
        sane = sane && e1 - e0 <= p + 1e-6 * (1.0 + e0); /* energy only comes from the river */
        for (int i = 0; i < nn; ++i) {
            const double w = net.out[i].omega;
            sane = sane && w - w == 0.0 && fabs(w) <= fastest * 1.0001;
            same = same && memcmp(&net.out[i].omega, &net2.out[i].omega, sizeof(double)) == 0;
        }
    }
    CHECK(sane);
    CHECK(same);
    CHECK(given > 0.0);
    CHECK(top > 1.0);
    /* Stepping n at once equals n single steps. */
    mech_net_build(&net, nd, nn, ed, ne);
    mech_net_build(&net2, nd, nn, ed, ne);
    mech_net_step(&net, src, load, 600);
    for (int t = 0; t < 600; ++t) {
        mech_net_step(&net2, src, load, 1);
    }
    CHECK(memcmp(&net.out[8].omega, &net2.out[8].omega, sizeof(double)) == 0);
}

static void test_released_network_only_loses_energy(void)
{
    workshop(1);
    build();
    run(60.0);
    src[0] = 0.0;
    bool falling = true;
    double e = mech_net_energy(&net);
    for (int t = 0; t < 60 * 120; ++t) {
        mech_net_step(&net, src, load, 1);
        const double now = mech_net_energy(&net);
        falling = falling && now <= e * (1.0 + 1e-12);
        e = now;
    }
    CHECK(falling);
    CHECK(e == 0.0);
}

/* Two cranks on one shaft against 40 N*m: each gives 20 N*m at half of its free speed. */
static void test_sources_add(void)
{
    reset();
    const int32_t c1 = source(MECH_SOURCE_CRANK, 1.0), m = body(1.0, 0.0);
    const int32_t c2 = source(MECH_SOURCE_CRANK, 1.0);
    join(c1, m, 1.0, 1.0);
    join(m, c2, 1.0, 1.0);
    src[c1] = src[c2] = 1.0;
    load[m] = 40.0;
    build();
    run(30.0);
    NEAR(net.out[m].omega, MECH_CRANK_FREE_RAD_S / 2.0, 1e-6);
    NEAR(net.out[c1].source_torque, 20.0, 1e-6);
    NEAR(net.out[c2].source_torque, 20.0, 1e-6);
    NEAR(net.out[c1].torque, 20.0, 1e-6); /* what the first one has to push */
    CHECK(net.out[m].stalled == 0);
    src[c2] = 0.0; /* one lets go: 40 N*m is exactly the standstill torque of the other */
    run(30.0);
    CHECK(fabs(net.out[m].omega) < MECH_STALL_RAD_S && net.out[c2].stalled == 1);
    src[c2] = -1.0; /* pushing the other way is refused, whatever the load */
    load[m] = 0.0;
    run(30.0);
    CHECK(net.out[m].stalled == 2 && net.out[c1].source_torque == 0.0);
    ed[1].ratio = -1.0; /* mirrored gears make the same input agree again */
    rebuild();
    run(30.0);
    CHECK(net.out[m].omega > 7.0 && net.out[m].stalled == 0);
}

/* A second source behind lossy gears: what reaches the load never exceeds what was put in. */
static void test_sources_conserve(void)
{
    reset();
    const int32_t s1 = source(MECH_SOURCE_STEAM_CRANK, 2.0), hub = body(1.0, 0.1);
    const int32_t s2 = source(MECH_SOURCE_STEAM_ENGINE, 4.0), g = body(1.0, 0.1), w = body(2.0, 0.1);
    join(s1, hub, 1.0, 1.0);
    join(s2, g, 0.5, 0.95);
    join(g, hub, 1.0, 1.0);
    join(hub, w, -2.0, 0.95);
    src[s1] = src[s2] = 1.0;
    build();
    bool sane = true;
    for (int t = 0; t < 60 * 60; ++t) {
        load[w] = (t / 173) % 3 * 20.0;
        const double e0 = mech_net_energy(&net);
        mech_net_step(&net, src, load, 1);
        const double in = (net.out[s1].source_torque * net.out[s1].omega +
                           net.out[s2].source_torque * net.out[s2].omega) / 60.0;
        const double used = load[w] * fabs(net.out[w].omega) / 60.0;
        sane = sane && mech_net_energy(&net) - e0 + used <= in + 1e-6 * (1.0 + e0);
        sane = sane && net.out[s1].source_torque >= 0.0 && net.out[s2].source_torque >= 0.0;
        sane = sane && net.out[s1].source_torque * net.out[s1].omega <= 200.0001;
        sane = sane && net.out[s2].source_torque * net.out[s2].omega <= 480.0001;
    }
    CHECK(sane);
    CHECK(net.out[w].omega < -1.0);
    double stall, free, peak;
    mech_source_curve(MECH_SOURCE_STEAM_CRANK, 1.0, &stall, &free, &peak);
    NEAR(peak, 200.0, 1e-9);
    mech_source_curve(MECH_SOURCE_STEAM_ENGINE, 0.5, &stall, &free, &peak);
    NEAR(peak, 240.0, 1e-9);
    mech_source_curve(MECH_SOURCE_INDUSTRIAL_ENGINE, 1.0, &stall, &free, &peak);
    CHECK(fabs(peak - 2400.0) < 1e-6);
    mech_source_curve(MECH_SOURCE_TURBINE, 1.0, &stall, &free, &peak);
    CHECK(fabs(peak - 4500.0) < 1e-6 && fabs(free * 60.0 / 6.283185307179586 - 600.0) < 1e-6);
    mech_source_curve(MECH_SOURCE_INDUSTRIAL_MOTOR, 1.0, &stall, &free, &peak);
    CHECK(fabs(peak - 750.0) < 1e-6);
    mech_source_curve(MECH_SOURCE_MOTOR, 0.0, &stall, &free, &peak);
    NEAR(peak, 0.0, 0.0);
}

static double ms(clock_t from) { return (double)(clock() - from) * 1000.0 / CLOCKS_PER_SEC; }

static void bench(void)
{
    const int copies[] = {1, 2, 10, 50, 100, 400};
    printf("mech_net is %.0f KiB, fixed\n", (double)sizeof(mech_net) / 1024.0);
    for (int c = 0; c < 6; ++c) {
        workshop(copies[c]);
        clock_t t = clock();
        for (int i = 0; i < 200; ++i) {
            mech_net_build(&net, nd, nn, ed, ne);
        }
        const double b = ms(t) / 200.0;
        t = clock();
        for (int i = 0; i < 6000; ++i) {
            mech_net_step(&net, src, load, 1);
        }
        printf("BENCH %4d nodes %3d networks: build %.4f ms, tick %.4f ms\n", nn, copies[c], b,
               ms(t) / 6000.0);
    }
}

/* An electric motor: a straight line that the caller sets, in either direction. */
static void test_line_source(void)
{
    reset();
    source(MECH_SOURCE_LINE, 1.0);
    CHECK(mech_net_build(&net, nd, nn, ed, ne) == MECH_NET_OK);
    for (int way = -1; way <= 1; way += 2) {
        src[0] = way * 60.0;
        net.line_k[0] = 2.0;
        load[0] = 20.0;
        CHECK(mech_net_step(&net, src, load, 3600) == MECH_NET_OK);
        NEAR(net.out[0].omega, way * 20.0, 1e-6); /* 60 - 2 w = 20 */
        NEAR(net.out[0].source_torque, way * 20.0, 1e-6);
    }
    load[0] = 61.0;
    CHECK(mech_net_step(&net, src, load, 600) == MECH_NET_OK);
    CHECK(net.out[0].omega == 0.0 && net.out[0].stalled == 1);
    net.line_k[0] = -1.0;
    CHECK(mech_net_step(&net, src, load, 1) == MECH_NET_ERR_INPUT);
    double stall, free, best[2];
    for (int i = 0; i < 2; ++i) {
        mech_source_curve(MECH_SOURCE_RIVER, i ? -2.0 : 1.0, &stall, &free, &best[i]);
        NEAR(free, i ? 16.8 : 8.4, 1e-9);
    }
    NEAR(best[0], 400.0, 1e-6); /* 0.4 of 1/2 * 1000 * 2 m2 * 1 m/s ^3 */
    NEAR(best[1], 3200.0, 1e-6);
}

int main(int argc, char **argv)
{
    if (argc > 1 && strcmp(argv[1], "--bench") == 0) {
        bench();
        return 0;
    }
    test_acceleration_and_steady_state();
    test_friction_deceleration();
    test_gears();
    test_reflected_inertia();
    test_flywheel_smooths();
    test_branches_share_load();
    test_clutch();
    test_heavy_source_holds_stall_through_clutch();
    test_brake();
    test_waterwheel();
    test_topology();
    test_merge_conserves_momentum();
    test_invalid();
    test_long_run_is_bounded_and_deterministic();
    test_released_network_only_loses_energy();
    test_sources_add();
    test_sources_conserve();
    test_line_source();
    printf("SUMMARY: %u checks, %u failed\n", g_checks, g_failed);
    return g_failed == 0 ? 0 : 1;
}
