/* Unit tests for genesis/plant.h: every litre and joule is accounted for.
 * Exit code: 0 all passed, 1 at least one check failed. */
#include <math.h>
#include <stdio.h>

#include "genesis/plant.h"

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

static void test_siphon(void)
{
    /* A full tank on a hill, a crest above it, an empty tank below. */
    plant_vessel v[2] = {{200, 150, 5.0, 1.0, 0, 0}, {200, 0, 0.0, 1.0, 0, 0}};
    plant_edge e = {0, 1, PLANT_HOSE, 0.2, 0.5, 6.5, 4.0, 0.0, 0, 0};
    for (int i = 0; i < 100; ++i) {
        plant_flow_step(v, 2, &e, 1);
    }
    CHECK(v[1].amount == 0.0 && e.fill == 0.0); /* not primed: nothing crosses the crest */
    v[0].amount -= 4.0;
    e.fill = 4.0; /* primed with water from the tank */
    double moved = 0.0;
    for (int i = 0; i < 1000; ++i) {
        plant_flow_step(v, 2, &e, 1);
        moved += e.moved;
    }
    NEAR(moved, 50.0, 1e-6); /* 0.5 L/s for 100 s */
    NEAR(v[0].amount + v[1].amount + e.fill, 150.0, 1e-9);
    e.rate = 0.0; /* valve shut */
    plant_flow_step(v, 2, &e, 1);
    CHECK(e.moved == 0.0 && e.fill == 4.0);
    e.rate = 0.2;
    double spilled = 0.0;
    for (int i = 0; i < 3000; ++i) {
        plant_flow_step(v, 2, &e, 1);
        spilled += e.extra;
    }
    CHECK(v[0].amount == 0.0 && e.fill == 0.0); /* ran dry: air broke the siphon */
    NEAR(v[1].amount + spilled, 150.0, 1e-9);
    v[0].amount = 100.0;
    plant_flow_step(v, 2, &e, 1);
    CHECK(e.moved == 0.0); /* and it does not start again by itself */
    /* Uphill, primed or not: the low tank never feeds the high one. */
    v[0].amount = 0.0;
    e.fill = 4.0;
    const double low = v[1].amount;
    for (int i = 0; i < 100; ++i) {
        plant_flow_step(v, 2, &e, 1);
    }
    CHECK(v[0].amount <= 1e-12 && v[1].amount >= low);
}

static void test_level_and_pump(void)
{
    plant_vessel v[3] = {{0, 0, -7.0, 0, 0, 0}, {100, 0, 1.0, 1.0, 0, 0}, {100, 60, 1.0, 1.0, 0, 0}};
    plant_edge e[2] = {{0, 1, PLANT_PUMP, 1.0, 12.0, 0, 0, 0, 0, 0},
                       {1, 2, PLANT_PIPE, 2000.0, 100.0, 0, 0, 0, 0, 0}};
    double drawn = 0.0;
    for (int i = 0; i < 50; ++i) {
        plant_flow_step(v, 3, e, 2);
        drawn += e[0].moved;
        CHECK(e[0].extra >= 8.0 && e[0].extra <= 9.0);
    }
    NEAR(drawn, 50.0, 1e-9);
    NEAR(v[1].amount + v[2].amount, 110.0, 1e-9);
    NEAR(v[1].amount, v[2].amount, 1.0); /* connected vessels stand level */
    for (int i = 0; i < 200; ++i) {
        plant_flow_step(v, 3, e, 2);
    }
    NEAR(v[1].amount + v[2].amount, 200.0, 1e-9); /* full tanks take no more */
    CHECK(e[0].moved == 0.0);
    v[1].base = 20.0; /* beyond the lift */
    v[1].amount = 0.0;
    e[1].rate = 0.0;
    plant_flow_step(v, 3, e, 2);
    CHECK(v[1].amount == 0.0);
}

static void test_shared_steam(void)
{
    /* One main, two takers and a leak: the parts make up the whole. */
    plant_vessel v[3] = {{80000, 80000, 0, 1, 100, 0}, {30000, 0, 0, 1, 0, 0}, {30000, 0, 0, 1, 0, 0}};
    plant_edge e[2] = {{0, 1, PLANT_PIPE, 1e4, 2400, 0, 0, 0, 0, 0}, {0, 2, PLANT_PIPE, 1e4, 2400, 0, 0, 0, 0, 0}};
    double lost = 0.0;
    for (int i = 0; i < 600; ++i) {
        plant_flow_step(v, 3, e, 2);
        lost += v[0].leaked;
        CHECK(fabs(e[0].moved) <= 240.0 + 1e-9);
    }
    NEAR(v[0].amount + v[1].amount + v[2].amount + lost, 80000.0, 1e-6);
    NEAR(v[1].amount, v[2].amount, 200.0);
    CHECK(v[1].amount > 15000.0);
    v[0].amount = NAN;
    CHECK(plant_flow_step(v, 3, e, 2) == PLANT_ERR_VALUE);
}

static void test_boiler(void)
{
    plant_boiler b = {10.0, 0.0, 0.0, 2e6, 0, 0, 0};
    double burnt = 0, lost = 0, boiled = 0, first = -1;
    for (int i = 0; i < 6000; ++i) {
        CHECK(plant_boiler_step(&b, 1, 1.0) == PLANT_OK);
        burnt += b.burnt;
        lost += b.lost;
        boiled += b.boiled;
        if (first < 0 && b.steam > 0) {
            first = i * PLANT_DT;
        }
    }
    NEAR(burnt, b.heat + b.steam + lost, 1e-3);
    NEAR(b.water + boiled, 10.0, 1e-9);
    CHECK(first > 30.0 && first < 90.0); /* a bucket of water boils within a minute or so */
    CHECK(b.steam <= PLANT_BOILER_STEAM_J && b.steam > 0.9 * PLANT_BOILER_STEAM_J);
    CHECK(b.burnt < 40.0 * PLANT_DT / PLANT_BOILER_EFF * 1.5); /* shut in: only its losses are made up */
    /* Under full draw it gives 2.4 kW less its losses, until the water is low; then it goes out. */
    double given = 0.0, w = b.water;
    const double stock = b.steam + b.heat - PLANT_HEAT_J_L * b.water; /* over the boil */
    b.fuel = 1e8;
    for (int i = 0; i < 1000; ++i) {
        const double q = fmin(b.steam, 400.0);
        b.steam -= q;
        given += q;
        plant_boiler_step(&b, 1, 1.0);
    }
    CHECK(given / 100.0 > 2300.0 && given < stock + 2.4e5 * PLANT_STEAM_J_L / (PLANT_STEAM_J_L - PLANT_HEAT_J_L));
    CHECK(b.water < w);
    for (int i = 0; i < 20000; ++i) {
        b.steam = 0.0;
        plant_boiler_step(&b, 1, 1.0);
    }
    CHECK(b.water <= PLANT_BOILER_DRY_L && b.burnt == 0.0);
    b.water = 21.0;
    CHECK(plant_boiler_step(&b, 1, 1.0) == PLANT_ERR_VALUE);
}

/* Six small ones in one: the same history, six times the amounts. */
static void test_scale(void)
{
    plant_boiler a = {15.0, 0.0, 0.0, 1e6, 0, 0, 0}, b = {90.0, 0.0, 0.0, 6e6, 0, 0, 0};
    plant_fire f = {500000.0, 0.0, 0, 0, 0}, g = {3000000.0, 0.0, 0, 0, 0};
    for (int i = 0; i < 3000; ++i) {
        CHECK(plant_boiler_step(&a, 1, 1.0) == PLANT_OK && plant_boiler_step(&b, 1, 6.0) == PLANT_OK);
        CHECK(plant_fire_step(&f, 1, 1.0) == PLANT_OK && plant_fire_step(&g, 1, 6.0) == PLANT_OK);
        a.steam *= 0.9;
        b.steam *= 0.9;
    }
    NEAR(b.steam, 6.0 * a.steam, 1e-3);
    NEAR(b.water, 6.0 * a.water, 1e-6);
    NEAR(g.heat, 6.0 * f.heat, 1e-3);
    CHECK(plant_boiler_step(&b, 1, 0.0) == PLANT_ERR_VALUE && plant_fire_step(&g, 1, NAN) == PLANT_ERR_VALUE);
}

static void test_fire(void)
{
    plant_fire f = {500000.0, 0.0, 0, 0, 0};
    double burnt = 0, work = 0, lost = 0;
    for (int i = 0; i < 5000; ++i) {
        plant_fire_step(&f, i < 4000, 1.0);
        burnt += f.burnt;
        work += f.work;
        lost += f.lost;
    }
    NEAR(burnt, f.heat + work + lost, 1e-4);
    CHECK(work > 300000.0 && work < 500000.0);
    plant_fire idle = {1000.0, 0.0, 0, 0, 0};
    plant_fire_step(&idle, 0, 1.0);
    CHECK(idle.fuel == 1000.0 && idle.work == 0.0);
}

static void test_current(void)
{
    /* Source - 0.5 ohm - pole with three branches of 48 V, 60 W lamps; one branch cut off. */
    const double g = 60.0 / (48.0 * 48.0);
    plant_terminal t[6] = {{0, 48, 320, 0, 0, 1, 0}, {0, 0, 0, 0, 0, 0, 0}, {g, 0, 0, 0, 0, 0, 0},
                           {g, 0, 0, 0, 0, 0, 0}, {g, 0, 0, 0, 0, 0, 0}, {g, 0, 0, 0, 0, 0, 0}};
    plant_wire w[4] = {{0, 1, 0.5, 0}, {1, 2, 0.2, 0}, {3, 1, 0.2, 0}, {1, 4, 0.2, 0}};
    CHECK(plant_dc_solve(t, 6, w, 4) == PLANT_OK);
    double loads = 0, loss = 0;
    for (int i = 0; i < 6; ++i) {
        loads += t[i].load * t[i].volts * t[i].volts;
    }
    for (int i = 0; i < 4; ++i) {
        loss += w[i].amps * w[i].amps * w[i].ohm;
    }
    NEAR(t[0].given, loads + loss, 1e-6);
    CHECK(loss > 1.0 && t[2].volts < 48.0 && t[2].volts > 44.0);
    CHECK(t[5].volts == 0.0 && w[2].amps < 0.0);
    /* More than it can give: everything sags, nothing is invented. */
    t[2].load = 0.3;
    for (int i = 1; i < 6; ++i) {
        t[i].volts = 0;
    }
    t[0].volts = 48;
    plant_dc_solve(t, 6, w, 4);
    loads = loss = 0;
    for (int i = 0; i < 6; ++i) {
        loads += t[i].load * t[i].volts * t[i].volts;
    }
    for (int i = 0; i < 4; ++i) {
        loss += w[i].amps * w[i].amps * w[i].ohm;
    }
    CHECK(t[0].wanted > 320.0 && t[0].volts < 48.0);
    NEAR(loads + loss, 320.0, 1e-6);
    /* A ring is fine; a second source on the island is refused. */
    plant_wire ring[5] = {w[0], w[1], w[2], w[3], {2, 3, 0.2, 0}};
    t[0].volts = 48;
    CHECK(plant_dc_solve(t, 6, ring, 5) == PLANT_OK && t[2].volts > 0.0);
    t[4].source = 1;
    t[4].volts = 48;
    plant_dc_solve(t, 6, w, 4);
    CHECK(t[1].status == PLANT_TWO_SOURCES && t[2].volts == 0.0 && t[5].status == PLANT_OK);
}

int main(void)
{
    test_siphon();
    test_level_and_pump();
    test_shared_steam();
    test_boiler();
    test_scale();
    test_fire();
    test_current();
    printf("SUMMARY: %u checks, %u failed\n", g_checks, g_failed);
    return g_failed ? 1 : 0;
}
