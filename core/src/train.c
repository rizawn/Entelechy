/* train.c - see genesis/train.h for units and the model. Pure C17. */
#include "genesis/train.h"

#include <math.h>

static int bad(double x, double lo, double hi) { return !(x >= lo && x <= hi); }

int train_step(train *t, double dt)
{
    if (bad(t->mass, 1.0, 1e9) || bad(t->v, -1e3, 1e3) || bad(t->push, -1e9, 1e9) || bad(t->fall, 0.0, 1e9) ||
        bad(t->grade, -1e9, 1e9) || bad(t->hold, 0.0, 1e9) || bad(dt, 1e-4, 1.0)) {
        return 0;
    }
    const double v0 = t->v;
    t->drive = (t->mass * v0 + (t->push + t->grade) * dt) / (t->mass + t->fall * dt);
    /* friction stops a train but never turns it round */
    const double drop = fmin(fabs(t->drive), t->hold * dt / t->mass);
    t->v = t->drive - copysign(drop, t->drive);
    t->moved = 0.5 * (v0 + t->v) * dt;
    t->work = (t->push - t->fall * t->drive) * t->moved;
    t->heat = copysign(drop, t->drive) * t->mass / dt * t->moved;
    return 1;
}
