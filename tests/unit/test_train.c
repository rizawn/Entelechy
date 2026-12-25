/* Unit tests of genesis/train.h. */
#include "genesis/train.h"

#include <math.h>
#include <stdio.h>

static int checks = 0, failed = 0;

static void check(int ok, const char *what)
{
    checks++;
    if (!ok) {
        failed++;
        printf("FAIL %s\n", what);
    }
}

static void test_books_close(void)
{
    train t = {.mass = 6000.0, .push = 4000.0, .fall = 500.0, .grade = -300.0, .hold = 300.0};
    double work = 0.0, heat = 0.0, way = 0.0;
    for (int i = 0; i < 3000; i++) {
        if (i == 2000) {
            t.push = t.fall = 0.0;
            t.hold = 5000.0;
        }
        check(train_step(&t, 0.1) == 1, "a step");
        work += t.work;
        heat += t.heat;
        way += t.moved;
        if (i == 1999) {
            check(fabs(t.v - 3400.0 / 500.0) < 0.01, "steady where the motors balance slope and rolling");
        }
    }
    check(t.v == 0.0, "the brakes hold it on a slope they are stronger than");
    check(fabs(work - 300.0 * way - heat) < 1e-6 * work, "work = height + heat");
}

static void test_friction_never_pushes(void)
{
    train t = {.mass = 1000.0, .push = 100.0, .hold = 200.0};
    train_step(&t, 0.1);
    check(t.v == 0.0 && t.moved == 0.0 && t.work == 0.0, "too weak to start");
    t = (train){.mass = 1000.0, .v = 0.01, .hold = 1e6};
    train_step(&t, 0.1);
    check(t.v == 0.0, "stops, does not turn round");
    t = (train){.mass = 1000.0, .v = -2.0, .push = 500.0, .hold = 50.0};
    train_step(&t, 0.1);
    check(t.v > -2.0 && t.v < 0.0 && t.work < 0.0, "motors against the way brake");
}

static void test_refuses_nonsense(void)
{
    train t = {.mass = 0.0};
    check(train_step(&t, 0.1) == 0, "no mass");
    t = (train){.mass = 1.0, .v = (double)NAN};
    check(train_step(&t, 0.1) == 0, "not a number");
    t = (train){.mass = 1.0, .hold = -1.0};
    check(train_step(&t, 0.1) == 0, "friction that pushes");
}

int main(void)
{
    test_books_close();
    test_friction_never_pushes();
    test_refuses_nonsense();
    printf("SUMMARY: %d checks, %d failed\n", checks, failed);
    return failed != 0;
}
