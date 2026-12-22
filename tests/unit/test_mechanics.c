/* Unit tests for core/ mechanics (milestone 0.1.5). Pure C17, no framework.
 * Exit code: 0 all passed, 1 at least one check failed. */
#include <math.h>
#include <stdio.h>
#include <string.h>

#include "genesis/mechanics.h"

static unsigned g_checks = 0;
static unsigned g_failed = 0;

#define CHECK(cond)                                                                   \
    do {                                                                              \
        ++g_checks;                                                                   \
        if (!(cond)) {                                                                \
            ++g_failed;                                                               \
            printf("FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond);                    \
        }                                                                             \
    } while (0)

#define CHECK_NEAR(a, b, eps) CHECK(fabs((a) - (b)) <= (eps))

static const double kTwoPi = 6.283185307179586;

static mech_sample sample_ok(int64_t shafts, int64_t gears, double load, bool driven)
{
    mech_sample s;
    const mech_status st = mech_sample_chain(shafts, gears, load, driven, &s);
    CHECK(st == MECH_OK);
    return s;
}

static void test_sample_ratio_and_direction(void)
{
    mech_sample s = sample_ok(1, 0, 10.0, true);
    CHECK_NEAR(s.rpm, 60.0, 1e-12);
    CHECK_NEAR(s.torque_nm, 10.0, 1e-12);
    CHECK(!s.stalled);

    s = sample_ok(2, 2, 10.0, true); /* one pair: half speed, reversed */
    CHECK_NEAR(s.rpm, -30.0, 1e-12);
    s = sample_ok(3, 4, 10.0, true); /* two pairs: quarter speed, same direction */
    CHECK_NEAR(s.rpm, 15.0, 1e-12);
    s = sample_ok(4, 6, 1.0, true);
    CHECK_NEAR(s.rpm, -7.5, 1e-12);
    s = sample_ok(33, 64, 0.0, true); /* 32 pairs: 60 / 2^32, sign positive */
    CHECK_NEAR(s.rpm, 60.0 / 4294967296.0, 1e-18);
}

static void test_sample_power(void)
{
    const mech_sample s = sample_ok(2, 2, 10.0, true);
    CHECK_NEAR(s.power_w, 30.0 * kTwoPi / 60.0 * 10.0, 1e-9); /* |rpm|*2pi/60*T */
    CHECK(s.power_w > 0.0);

    /* Energy sanity: output power never exceeds input power (friction + mesh loss). */
    const double ratio = 2.0, eff = MECH_MESH_EFFICIENCY;
    const double t_in = 10.0 / (ratio * eff) + 2.0 * MECH_SHAFT_FRICTION_NM;
    const double p_in = t_in * MECH_INPUT_RPM * kTwoPi / 60.0;
    CHECK(s.power_w < p_in);

    const mech_sample zero_load = sample_ok(1, 0, 0.0, true);
    CHECK_NEAR(zero_load.power_w, 0.0, 0.0);
}

static void test_sample_undriven_and_stall(void)
{
    mech_sample s = sample_ok(2, 2, 10.0, false);
    CHECK(s.rpm == 0.0 && s.torque_nm == 0.0 && s.power_w == 0.0 && !s.stalled);

    s = sample_ok(1, 0, 39.0, true); /* 39 + 0.05 friction < 40 */
    CHECK(!s.stalled && s.rpm == 60.0);
    s = sample_ok(1, 0, 40.0, true); /* 40.05 > 40 */
    CHECK(s.stalled && s.rpm == 0.0 && s.power_w == 0.0);
    CHECK_NEAR(s.torque_nm, 40.0 - 0.05, 1e-12); /* holding torque */

    /* A gear pair multiplies torque: load 70 stalls direct, passes through one pair. */
    s = sample_ok(1, 0, 70.0, true);
    CHECK(s.stalled);
    s = sample_ok(2, 2, 70.0, true); /* 70/(2*0.95)=36.84 + 0.1 < 40 */
    CHECK(!s.stalled && s.rpm == -30.0);
    /* Mesh loss pushes a marginal load over the edge. */
    s = sample_ok(2, 2, 76.0, true); /* 76/1.9 = 40.0 + 0.1 > 40 */
    CHECK(s.stalled);
}

static void test_sample_invalid(void)
{
    mech_sample s;
    CHECK(mech_sample_chain(0, 0, 1.0, true, &s) == MECH_ERR_SHAFTS);
    CHECK(s.rpm == 0.0 && s.power_w == 0.0);
    CHECK(mech_sample_chain(-1, 0, 1.0, true, &s) == MECH_ERR_SHAFTS);
    CHECK(mech_sample_chain(MECH_MAX_SHAFTS + 1, 0, 1.0, true, &s) == MECH_ERR_SHAFTS);
    CHECK(mech_sample_chain(2, 1, 1.0, true, &s) == MECH_ERR_GEARS);   /* odd */
    CHECK(mech_sample_chain(2, -2, 1.0, true, &s) == MECH_ERR_GEARS);
    CHECK(mech_sample_chain(2, MECH_MAX_GEARS + 2, 1.0, true, &s) == MECH_ERR_GEARS);
    CHECK(mech_sample_chain(1, 0, -0.001, true, &s) == MECH_ERR_LOAD);
    CHECK(mech_sample_chain(1, 0, NAN, true, &s) == MECH_ERR_LOAD);
    CHECK(mech_sample_chain(1, 0, INFINITY, true, &s) == MECH_ERR_LOAD);
    CHECK(mech_sample_chain(1, 0, MECH_MAX_LOAD_NM * 2.0, true, &s) == MECH_ERR_LOAD);
    CHECK(mech_sample_chain(1, 2, 1.0, true, &s) == MECH_ERR_TOPOLOGY); /* pair needs 2 shafts */
    CHECK(mech_sample_chain(2, 4, 1.0, true, &s) == MECH_ERR_TOPOLOGY);
    CHECK(mech_sample_chain(1, 0, 1.0, true, NULL) == MECH_ERR_NULL);
    /* Validation applies to undriven chains too. */
    CHECK(mech_sample_chain(0, 0, 1.0, false, &s) == MECH_ERR_SHAFTS);
}

static void test_sample_deterministic(void)
{
    mech_sample a, b;
    for (int i = 0; i < 1000; ++i) {
        const double load = (double)i * 0.037;
        CHECK(mech_sample_chain(5, 8, load, true, &a) == MECH_OK);
        CHECK(mech_sample_chain(5, 8, load, true, &b) == MECH_OK);
        /* Compare member bit patterns; the struct has padding, so no whole-struct memcmp. */
        CHECK(memcmp(&a.rpm, &b.rpm, sizeof a.rpm) == 0);
        CHECK(memcmp(&a.torque_nm, &b.torque_nm, sizeof a.torque_nm) == 0);
        CHECK(memcmp(&a.power_w, &b.power_w, sizeof a.power_w) == 0);
        CHECK(a.stalled == b.stalled);
    }
}

static mech_status validate(const int32_t *k, int64_t n, mech_network_info *info)
{
    return mech_validate_network(k, n, info);
}

static void test_network(void)
{
    enum { C = MECH_NODE_CRANK, S = MECH_NODE_SHAFT, G = MECH_NODE_GEAR, X = MECH_NODE_CRUSHER };
    mech_network_info info;

    const int32_t ok1[] = {C, S, X};
    CHECK(validate(ok1, 3, &info) == MECH_OK && info.shafts == 1 && info.gears == 0);
    const int32_t ok2[] = {C, S, G, G, S, X};
    CHECK(validate(ok2, 6, &info) == MECH_OK && info.shafts == 2 && info.gears == 2);
    const int32_t ok3[] = {C, S, G, G, S, G, G, S, S, X};
    CHECK(validate(ok3, 10, &info) == MECH_OK && info.shafts == 4 && info.gears == 4);

    /* Counts from validation feed straight into sampling. */
    mech_sample s;
    CHECK(mech_sample_chain(info.shafts, info.gears, 5.0, true, &s) == MECH_OK);
    CHECK_NEAR(s.rpm, 15.0, 1e-12);

    const int32_t no_crank[] = {S, S, X};
    CHECK(validate(no_crank, 3, &info) == MECH_ERR_NO_CRANK && info.error_index == 0);
    const int32_t no_crusher[] = {C, S, S};
    CHECK(validate(no_crusher, 3, &info) == MECH_ERR_NO_CRUSHER && info.error_index == 2);
    const int32_t two_cranks[] = {C, S, C, X};
    CHECK(validate(two_cranks, 4, &info) == MECH_ERR_MULTIPLE_ENDS && info.error_index == 2);
    const int32_t two_crushers[] = {C, X, S, X};
    CHECK(validate(two_crushers, 4, &info) == MECH_ERR_MULTIPLE_ENDS && info.error_index == 1);
    const int32_t lone_gear[] = {C, S, G, S, X};
    CHECK(validate(lone_gear, 5, &info) == MECH_ERR_GEAR_PAIRING && info.error_index == 2);
    const int32_t triple_gear[] = {C, S, G, G, G, S, X};
    CHECK(validate(triple_gear, 7, &info) == MECH_ERR_GEAR_PAIRING);
    const int32_t gear_after_crank[] = {C, G, G, S, X};
    CHECK(validate(gear_after_crank, 5, &info) == MECH_ERR_GEAR_AT_END);
    const int32_t gear_before_crusher[] = {C, S, G, G, X};
    CHECK(validate(gear_before_crusher, 5, &info) == MECH_ERR_GEAR_AT_END);
    const int32_t no_shaft[] = {C, X, X};
    CHECK(validate(no_shaft, 3, &info) != MECH_OK);
    const int32_t no_shaft2[] = {C, X};
    CHECK(validate(no_shaft2, 2, &info) == MECH_ERR_NODE_COUNT);
    const int32_t bad_kind[] = {C, 9, X};
    CHECK(validate(bad_kind, 3, &info) == MECH_ERR_NODE_KIND && info.error_index == 1);
    const int32_t neg_kind[] = {C, -1, X};
    CHECK(validate(neg_kind, 3, &info) == MECH_ERR_NODE_KIND);
    CHECK(validate(NULL, 3, &info) == MECH_ERR_NULL);
    CHECK(validate(ok1, 3, NULL) == MECH_ERR_NULL);
    CHECK(validate(ok1, 0, &info) == MECH_ERR_NODE_COUNT);
    CHECK(validate(ok1, -5, &info) == MECH_ERR_NODE_COUNT);
    CHECK(validate(ok1, MECH_MAX_NETWORK_NODES + 1, &info) == MECH_ERR_NODE_COUNT);
    CHECK(info.shafts == 0 && info.gears == 0); /* zeroed on failure */
}

static void test_crusher_progress(void)
{
    mech_crusher c = {0, 0, 0, 0};
    CHECK(mech_crusher_step(&c, 60.0, 240) == MECH_OK); /* 4 revolutions = 1 ore */
    CHECK(c.completed == 1 && c.progress == 0 && c.tick == 240 && c.stalled_ticks == 0);

    CHECK(mech_crusher_step(&c, 60.0, 120) == MECH_OK); /* half an ore */
    CHECK(c.progress == MECH_CRUSH_FULL / 2 && c.completed == 1);

    CHECK(mech_crusher_step(&c, -60.0, 120) == MECH_OK); /* reverse direction counts */
    CHECK(c.completed == 2 && c.progress == 0);

    /* Carry across completion and multiple pieces in one step. */
    mech_crusher d = {0, 0, 0, 0};
    CHECK(mech_crusher_step(&d, 60.0, 216000) == MECH_OK);
    CHECK(d.completed == 900 && d.progress == 0 && d.tick == 216000);

    CHECK(mech_crusher_step(&d, 7.5, 1) == MECH_OK);
    CHECK(d.progress == 7500LL * MECH_CRUSH_PER_TICK_PER_MRPM);
}

static void test_crusher_stall(void)
{
    mech_crusher c = {10, 5, 3, 0};
    CHECK(mech_crusher_step(&c, 4.999, 30) == MECH_OK); /* below 5 rpm */
    CHECK(c.progress == 5 && c.completed == 3 && c.tick == 40 && c.stalled_ticks == 30);
    CHECK(mech_crusher_step(&c, 0.0, 10) == MECH_OK);
    CHECK(c.stalled_ticks == 40 && c.progress == 5);
    CHECK(mech_crusher_step(&c, 5.0, 1) == MECH_OK); /* exactly the minimum runs */
    CHECK(c.stalled_ticks == 0 && c.progress == 5 + 5000LL * MECH_CRUSH_PER_TICK_PER_MRPM);
    const mech_crusher before = c;
    CHECK(mech_crusher_step(&c, 100.0, 0) == MECH_OK); /* zero ticks: no-op */
    CHECK(memcmp(&c, &before, sizeof c) == 0);
}

static void test_crusher_determinism(void)
{
    mech_crusher once = {0, 0, 0, 0};
    mech_crusher many = {0, 0, 0, 0};
    CHECK(mech_crusher_step(&once, 37.3, 5000) == MECH_OK);
    for (int i = 0; i < 5000; ++i) {
        CHECK(mech_crusher_step(&many, 37.3, 1) == MECH_OK);
    }
    CHECK(memcmp(&once, &many, sizeof once) == 0);

    mech_crusher a = {0, 0, 0, 0}, b = {0, 0, 0, 0};
    for (int i = 0; i < 100; ++i) {
        const double rpm = (double)(i % 7) * 11.1 - 20.0;
        CHECK(mech_crusher_step(&a, rpm, 13) == MECH_OK);
        CHECK(mech_crusher_step(&b, rpm, 13) == MECH_OK);
    }
    CHECK(memcmp(&a, &b, sizeof a) == 0);
}

static void test_crusher_invalid(void)
{
    mech_crusher c = {1, 2, 3, 0};
    const mech_crusher before = c;
    CHECK(mech_crusher_step(NULL, 60.0, 1) == MECH_ERR_NULL);
    CHECK(mech_crusher_step(&c, NAN, 1) == MECH_ERR_RPM);
    CHECK(mech_crusher_step(&c, INFINITY, 1) == MECH_ERR_RPM);
    CHECK(mech_crusher_step(&c, -INFINITY, 1) == MECH_ERR_RPM);
    CHECK(mech_crusher_step(&c, MECH_MAX_RPM * 2.0, 1) == MECH_ERR_RPM);
    CHECK(mech_crusher_step(&c, 60.0, -1) == MECH_ERR_TICKS);
    CHECK(mech_crusher_step(&c, 60.0, MECH_MAX_TICKS_PER_STEP + 1) == MECH_ERR_TICKS);
    CHECK(memcmp(&c, &before, sizeof c) == 0); /* untouched on error */

    const mech_crusher bad_neg = {-1, 0, 0, 0};
    const mech_crusher bad_prog = {0, MECH_CRUSH_FULL, 0, 0};
    const mech_crusher bad_prog_neg = {0, -1, 0, 0};
    const mech_crusher bad_done = {0, 0, -1, 0};
    const mech_crusher bad_stall = {5, 0, 0, 6};
    CHECK(mech_crusher_check(&bad_neg) == MECH_ERR_STATE);
    CHECK(mech_crusher_check(&bad_prog) == MECH_ERR_STATE);
    CHECK(mech_crusher_check(&bad_prog_neg) == MECH_ERR_STATE);
    CHECK(mech_crusher_check(&bad_done) == MECH_ERR_STATE);
    CHECK(mech_crusher_check(&bad_stall) == MECH_ERR_STATE);
    CHECK(mech_crusher_check(NULL) == MECH_ERR_NULL);
    mech_crusher copy = bad_prog;
    CHECK(mech_crusher_step(&copy, 60.0, 1) == MECH_ERR_STATE);
    CHECK(memcmp(&copy, &bad_prog, sizeof copy) == 0);
}

static void test_pipeline(void)
{
    /* crank -> shaft -> gear pair -> shaft -> crusher, light load. */
    const int32_t kinds[] = {MECH_NODE_CRANK, MECH_NODE_SHAFT, MECH_NODE_GEAR,
                             MECH_NODE_GEAR, MECH_NODE_SHAFT, MECH_NODE_CRUSHER};
    mech_network_info info;
    mech_sample s;
    mech_crusher c = {0, 0, 0, 0};
    CHECK(mech_validate_network(kinds, 6, &info) == MECH_OK);
    CHECK(mech_sample_chain(info.shafts, info.gears, 20.0, true, &s) == MECH_OK);
    CHECK(mech_crusher_step(&c, s.rpm, 480) == MECH_OK); /* |-30| rpm, 8 s = 4 revs = 1 ore */
    CHECK(c.completed == 1 && c.progress == 0);
    /* Overloaded chain stalls the crusher. */
    CHECK(mech_sample_chain(info.shafts, info.gears, 500.0, true, &s) == MECH_OK);
    CHECK(s.stalled);
    CHECK(mech_crusher_step(&c, s.rpm, 60) == MECH_OK);
    CHECK(c.stalled_ticks == 60 && c.completed == 1);
}

int main(void)
{
    test_sample_ratio_and_direction();
    test_sample_power();
    test_sample_undriven_and_stall();
    test_sample_invalid();
    test_sample_deterministic();
    test_network();
    test_crusher_progress();
    test_crusher_stall();
    test_crusher_determinism();
    test_crusher_invalid();
    test_pipeline();
    printf("SUMMARY: %u checks, %u failed\n", g_checks, g_failed);
    return g_failed == 0 ? 0 : 1;
}
