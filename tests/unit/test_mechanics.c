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

int main(void)
{
    test_crusher_progress();
    test_crusher_stall();
    test_crusher_determinism();
    test_crusher_invalid();
    printf("SUMMARY: %u checks, %u failed\n", g_checks, g_failed);
    return g_failed == 0 ? 0 : 1;
}
