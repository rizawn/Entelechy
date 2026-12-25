/* fluid.c - see genesis/fluid.h for units and the model. Pure C17.
 *
 * Every piece of a step is implicit: the pressures at its end are looked for, at which what flows into a node is
 * what it holds more. Every part lets through more when the pressure across it grows, so Newton's method with a
 * shortened step finds them. */
#include "genesis/fluid.h"

#include <math.h>
#include <string.h>

#define TOL 1.0e-10     /* m3/s */
#define PROBE 50.0      /* Pa */
#define SUCK 2.0e-7     /* m3/s per Pa: a line that would run empty draws oil from the tank */

static int bad(double x, double lo, double hi) { return !(x >= lo && x <= hi); }
static double clamp(double x, double lo, double hi) { return x < lo ? lo : x > hi ? hi : x; }

static double stiff(const fl_circuit *c) { return c->air ? FL_ATM : FL_OIL_STIFF; }

/* Through an opening from a to b. */
static double through(const fl_circuit *c, double k, double pa, double pb)
{
    if (pa < pb) {
        return -through(c, k, pb, pa);
    }
    const double d = pa - pb;
    if (!c->air) {
        return k * d / sqrt(d + 1.0e3);
    }
    const double up = pa + FL_ATM, down = pb + FL_ATM;
    if (down < 0.5 * up) {
        return 0.5 * k * up;
    }
    return k * down * d / sqrt(down * d + 1.0e8);
}

static double stored(const fl_part *e, double p) /* m3 of oil in a bladder at this pressure */
{
    const double abs_ = p + FL_ATM;
    return abs_ <= e->p[1] ? 0.0 : e->p[0] * fmin(1.0 - e->p[1] / abs_, 0.95);
}

/* Speed of a rod at these pressures, never past an end. */
static double rod(const fl_circuit *c, const fl_part *e, double pa, double pb, double dt, double *drive)
{
    const double a1 = e->p[0], a2 = e->p[1], most = fmax(a1, a2);
    const double usual = c->air ? 6.0e5 : 1.6e7;
    const double rub = (c->air ? 1.5e4 : 2.0e5) * most;
    const double damp = c->air ? 0.15 * most * usual : 0.05 * most * usual; /* N per m/s */
    const double f = pa * a1 - pb * a2 - e->p[3] - e->p[4] * e->x;
    double end = e->p[2], ahead = rub;
    if (e->p[5] < end) {
        if (e->x < e->p[5] - 1.0e-9) {
            end = e->p[5];
        } else {
            if (e->p[6] >= 0.0) {
                ahead += e->x < e->p[5] + e->p[7] - 1.0e-9 ? e->p[6] : 0.0;
                end = fmin(end, e->p[5] + e->p[7]);
            } else {
                end = e->p[5];
            }
        }
    }
    *drive = f;
    double v = 0.0;
    if (f > ahead) {
        v = (f - ahead) / damp;
    } else if (f < -rub) {
        v = (f + rub) / damp;
    }
    return clamp(v, fmin(-e->x / dt, 0.0), fmax(end - e->x, 0.0) / dt);
}

static double turns(const fl_part *e, double pa, double pb, double *torque)
{
    const double t = (pa - pb) * e->p[0] * e->p[1];
    if (e->p[5] != 0.0) {
        *torque = t;
        return clamp(e->in, -e->p[4], e->p[4]);
    }
    *torque = clamp(t, -e->p[2], e->p[2]);
    const double over = fabs(t) - e->p[2];
    if (over <= 0.0) {
        return 0.0;
    }
    const double w = fmin(over / (e->p[3] + e->p[0] * 2.0e4), e->p[4]); /* a little of the pressure turns it */
    *torque = (t > 0.0 ? 1.0 : -1.0) * (e->p[2] + e->p[3] * w);
    return t > 0.0 ? w : -w;
}

/* What leaves node a and node b through this part, m3/s at rest. */
static void flows(const fl_circuit *c, const fl_part *e, double pa, double pb, double dt, double *fa, double *fb)
{
    const double K = stiff(c);
    double q = 0.0, other;
    switch (e->kind) {
    case FL_PUMP: {
        const double d = pb - pa, stall = e->p[1];
        if (e->in > 0.0 && (c->air || c->tank > c->dry || e->a != 0)) {
            q = e->p[0] * e->in * clamp((stall - d) / (0.1 * stall), 0.0, 1.0) * (1.0 - (c->air ? 0.3 : 0.05) * clamp(d / stall, 0.0, 1.0));
            if (d > 0.0) {
                const double lift = c->air ? FL_ATM * log((pb + FL_ATM) / (pa + FL_ATM)) : d;
                q = fmin(q, e->p[3] * e->p[2] / fmax(lift, 1.0));
            }
        }
        break;
    }
    case FL_LINE:
        q = through(c, e->p[0] * e->in, pa, pb);
        break;
    case FL_CHECK:
        q = fmax(through(c, e->p[0], pa, pb), 0.0);
        break;
    case FL_RELIEF:
        q = e->p[1] * fmax(pa - pb - e->p[0], 0.0);
        break;
    case FL_REDUCER:
        q = pa > pb ? through(c, e->p[1] * clamp((e->p[0] - pb) / e->p[2], 0.0, 1.0), pa, pb) : 0.0;
        break;
    case FL_FLOW:
        q = fmin(through(c, e->p[1], pa, pb), e->p[0] * e->in);
        break;
    case FL_STORE:
        *fa = (stored(e, pa) - e->x) / dt;
        *fb = 0.0;
        return;
    case FL_CYLINDER: {
        const double v = rod(c, e, pa, pb, dt, &other);
        *fa = e->p[0] * v * (1.0 + pa / K);
        *fb = -e->p[1] * v * (1.0 + pb / K);
        return;
    }
    case FL_MOTOR: {
        const double w = turns(e, pa, pb, &other);
        q = e->p[0] * w * (1.0 + (w > 0.0 ? pa : pb) / K);
        break;
    }
    default: /* FL_LEAK */
        *fa = fmax(through(c, e->p[0], pa, 0.0), 0.0);
        *fb = 0.0;
        return;
    }
    *fa = q;
    *fb = -q;
}

static double residual(const fl_circuit *c, const double *old, const double *vol, const double *p, double dt, double *r)
{
    const double K = stiff(c);
    double worst = 0.0;
    r[0] = 0.0;
    for (int32_t i = 1; i < c->nodes; ++i) {
        r[i] = vol[i] * (p[i] - old[i]) / (K * dt);
        if (!c->air && p[i] < 0.0) {
            r[i] += SUCK * p[i];
        }
    }
    for (int32_t k = 0; k < c->parts; ++k) {
        const fl_part *e = &c->part[k];
        double fa, fb;
        flows(c, e, p[e->a], p[e->b], dt, &fa, &fb);
        r[e->a] += fa;
        r[e->b] += fb;
    }
    for (int32_t i = 1; i < c->nodes; ++i) {
        worst = fmax(worst, fabs(r[i]));
    }
    return worst;
}

static void solve(double m[FL_MAX_NODES][FL_MAX_NODES], double *b, int32_t n) /* rows 1 .. n-1 */
{
    for (int32_t i = 1; i < n; ++i) {
        int32_t top = i;
        for (int32_t j = i + 1; j < n; ++j) {
            top = fabs(m[j][i]) > fabs(m[top][i]) ? j : top;
        }
        if (top != i) {
            for (int32_t k = i; k < n; ++k) {
                const double t = m[i][k];
                m[i][k] = m[top][k];
                m[top][k] = t;
            }
            const double t = b[i];
            b[i] = b[top];
            b[top] = t;
        }
        for (int32_t j = i + 1; j < n; ++j) {
            const double f = m[j][i] / m[i][i];
            if (f != 0.0) {
                for (int32_t k = i; k < n; ++k) {
                    m[j][k] -= f * m[i][k];
                }
                b[j] -= f * b[i];
            }
        }
    }
    for (int32_t i = n - 1; i >= 1; --i) {
        for (int32_t k = i + 1; k < n; ++k) {
            b[i] -= m[i][k] * b[k];
        }
        b[i] /= m[i][i];
    }
}

static int valid(const fl_circuit *c)
{
    if (c->nodes < 1 || c->nodes > FL_MAX_NODES || c->parts < 0 || c->parts > FL_MAX_PARTS || bad(c->tank, -1e9, 1e9) || bad(c->dry, 0.0, 1e6)) {
        return 0;
    }
    const double low = c->air ? -0.999 * FL_ATM : -1.0e6;
    for (int32_t i = 0; i < c->nodes; ++i) {
        if (bad(c->p[i], low, 1.0e9) || bad(c->vol[i], i == 0 ? 0.0 : 1.0e-6, 1.0e3)) {
            return 0;
        }
    }
    for (int32_t k = 0; k < c->parts; ++k) {
        const fl_part *e = &c->part[k];
        if (e->kind < FL_PUMP || e->kind > FL_LEAK || e->a < 0 || e->a >= c->nodes || e->b < 0 || e->b >= c->nodes || bad(e->in, -1e4, 1e4) || bad(e->x, -1e12, 1e12)) {
            return 0;
        }
        for (int32_t i = 0; i < 8; ++i) {
            if (bad(e->p[i], -1e12, 1e12)) {
                return 0;
            }
        }
        const double *p = e->p;
        switch (e->kind) {
        case FL_PUMP:
            if (bad(p[0], 0, 10) || bad(p[1], 1e3, 1e8) || bad(p[2], 0.05, 1) || bad(p[3], 0, 1e7) || bad(e->in, 0, 1)) return 0;
            break;
        case FL_LINE:
            if (bad(p[0], 0, 1) || bad(e->in, 0, 1)) return 0;
            break;
        case FL_REDUCER:
            if (bad(p[1], 0, 1) || bad(p[2], 1, 1e8)) return 0;
            break;
        case FL_FLOW:
            if (bad(p[0], 0, 10) || bad(p[1], 0, 1) || bad(e->in, 0, 1)) return 0;
            break;
        case FL_STORE:
            if (bad(p[0], 1e-6, 100) || bad(p[1], 1e3, 1e8) || bad(e->x, 0, p[0])) return 0;
            break;
        case FL_CYLINDER:
            if (bad(p[0], 1e-6, 10) || bad(p[1], 0, 10) || bad(p[2], 1e-3, 100) || bad(p[4], 0, 1e9) || bad(p[7], 0, 100) || bad(e->x, -1e-9, p[2] + 1e-9)) return 0;
            break;
        case FL_MOTOR:
            if (bad(p[0], 1e-9, 1) || bad(p[1], 0.05, 1) || bad(p[2], 0, 1e7) || bad(p[3], 0, 1e7) || bad(p[4], 0, 1e4)) return 0;
            break;
        default:
            if (bad(p[0], 0, 1e9)) return 0;
        }
    }
    return 1;
}

static double push(const fl_circuit *c, double q, double pa, double pb) /* W left in an opening */
{
    return c->air ? q * FL_ATM * log((pa + FL_ATM) / (pb + FL_ATM)) : q * (pa - pb);
}

static void piece(fl_circuit *c, double dt)
{
    static double m[FL_MAX_NODES][FL_MAX_NODES]; /* scratch; one thread steps the works */
    double old[FL_MAX_NODES], vol[FL_MAX_NODES], p[FL_MAX_NODES], r[FL_MAX_NODES], try_[FL_MAX_NODES], step[FL_MAX_NODES];
    const double K = stiff(c), low = c->air ? -0.99 * FL_ATM : -9.0e4;
    const int32_t n = c->nodes;
    memcpy(old, c->p, sizeof old);
    memcpy(vol, c->vol, sizeof vol);
    c->p[0] = old[0] = 0.0;
    for (int32_t k = 0; k < c->parts; ++k) {
        const fl_part *e = &c->part[k];
        if (e->kind == FL_CYLINDER) {
            vol[e->a] += e->p[0] * e->x;
            vol[e->b] += e->p[1] * (e->p[2] - e->x);
        }
    }
    memcpy(p, old, sizeof p);
    double worst = residual(c, old, vol, p, dt, r);
    for (int32_t round = 0; round < 60 && worst > TOL; ++round) {
        for (int32_t i = 1; i < n; ++i) {
            memset(m[i], 0, sizeof(double) * (size_t)n);
            m[i][i] = vol[i] / (K * dt) + (!c->air && p[i] < 0.0 ? SUCK : 0.0);
            step[i] = -r[i];
        }
        for (int32_t k = 0; k < c->parts; ++k) {
            const fl_part *e = &c->part[k];
            double fa, fb, ga, gb;
            const double pa = p[e->a], pb = p[e->b];
            flows(c, e, pa, pb, dt, &fa, &fb);
            if (e->a != 0) {
                flows(c, e, pa + PROBE, pb, dt, &ga, &gb);
                m[e->a][e->a] += (ga - fa) / PROBE;
                if (e->b != 0) {
                    m[e->b][e->a] += (gb - fb) / PROBE;
                }
            }
            if (e->b != 0 && e->b != e->a) {
                flows(c, e, pa, pb + PROBE, dt, &ga, &gb);
                m[e->b][e->b] += (gb - fb) / PROBE;
                if (e->a != 0) {
                    m[e->a][e->b] += (ga - fa) / PROBE;
                }
            }
        }
        solve(m, step, n);
        double share = 1.0, found = worst;
        for (int32_t half = 0; half < 12; ++half, share *= 0.5) {
            try_[0] = 0.0;
            for (int32_t i = 1; i < n; ++i) {
                try_[i] = fmax(p[i] + share * step[i], low);
            }
            found = residual(c, old, vol, try_, dt, r);
            if (found < worst) {
                break;
            }
        }
        const int better = found < worst;
        memcpy(p, try_, sizeof(double) * (size_t)n);
        if (!better && round > 40) {
            worst = found;
            break;
        }
        worst = found;
    }
    c->err = worst;

    /* what flowed is what counts: the pressures follow from what every node holds now */
    double gain[FL_MAX_NODES] = {0}, more[FL_MAX_NODES] = {0};
    for (int32_t i = 1; i < n; ++i) {
        if (!c->air && p[i] < 0.0) {
            gain[i] -= SUCK * p[i] * dt;
            gain[0] += SUCK * p[i] * dt;
        }
    }
    for (int32_t k = 0; k < c->parts; ++k) {
        fl_part *e = &c->part[k];
        const double pa = p[e->a], pb = p[e->b];
        double fa, fb, drive = 0.0;
        flows(c, e, pa, pb, dt, &fa, &fb);
        double work = 0.0, heat = 0.0, v = 0.0, force = 0.0;
        int32_t flags = 0;
        switch (e->kind) {
        case FL_CYLINDER: {
            v = rod(c, e, pa, pb, dt, &drive);
            const double x = clamp(e->x + v * dt, 0.0, e->p[2]);
            const int met = e->p[5] < e->p[2] && e->x >= e->p[5] - 1.0e-9;
            const int gives = met && e->p[6] >= 0.0 && e->x < e->p[5] + e->p[7] - 1.0e-9;
            const double resist = e->p[3] + e->p[4] * e->x + (gives && v > 0.0 ? e->p[6] : 0.0);
            force = fabs(v) > 1.0e-9 ? (v > 0.0 ? resist : drive) : drive;
            work = resist * (x - e->x);
            heat = (pa * e->p[0] - pb * e->p[1]) * (x - e->x) - work;
            more[e->a] += e->p[0] * (x - e->x);
            more[e->b] -= e->p[1] * (x - e->x);
            e->x = x;
            flags |= x <= 1.0e-9 ? FL_AT_REST : 0;
            flags |= x >= e->p[2] - 1.0e-9 ? FL_AT_END : 0;
            flags |= met || x >= e->p[5] - 1.0e-9 ? FL_TOUCHES : 0;
            flags |= met && v <= 1.0e-9 && drive > 0.0 ? FL_STUCK : 0;
            break;
        }
        case FL_STORE: {
            const double x = clamp(e->x + fa * dt, 0.0, e->p[0]);
            fa = (x - e->x) / dt;
            v = fa;
            e->x = x;
            force = pa;
            gain[e->a] -= fa * dt;
            break;
        }
        case FL_LEAK:
            c->lost += fa * dt;
            heat = push(c, fa, pa, 0.0) * dt;
            gain[e->a] -= fa * dt;
            break;
        default:
            gain[e->a] -= fa * dt;
            gain[e->b] -= fb * dt;
            if (e->kind == FL_PUMP) {
                const double got = push(c, fa, pb, pa) * dt;
                work = e->in > 0.0 ? -(got / e->p[2] + 0.03 * e->p[3] * e->in * dt) : 0.0;
                heat = -work - got;
                flags |= e->in > 0.0 && !c->air && e->a == 0 && c->tank <= c->dry ? FL_DRY : 0;
                flags |= e->in > 0.0 && fa < 0.02 * e->p[0] * e->in ? FL_STUCK : 0;
            } else if (e->kind == FL_MOTOR) {
                v = turns(e, pa, pb, &force);
                work = force * v * dt;
                heat = push(c, fa, pa, pb) * dt - work;
                e->x += v * dt;
                flags |= v == 0.0 && fabs(pa - pb) > 1.0e4 ? FL_STUCK : 0;
            } else {
                heat = push(c, fa, pa, pb) * dt;
            }
        }
        e->q += fa * dt;
        e->v = v;
        e->force = force;
        e->work += work;
        e->heat += heat;
        e->flags = flags;
    }
    for (int32_t i = 1; i < n; ++i) {
        const double held = vol[i] * (1.0 + old[i] / K) + gain[i];
        c->p[i] = fmax(K * (held / (vol[i] + more[i]) - 1.0), low);
    }
    c->tank += gain[0] - more[0];
}

int32_t fl_step(fl_circuit *c, double dt, int32_t pieces)
{
    if (!valid(c) || bad(dt, 1e-4, 1.0) || pieces < 1 || pieces > 100) {
        return 0;
    }
    double worst = 0.0;
    for (int32_t k = 0; k < c->parts; ++k) {
        c->part[k].q = c->part[k].work = c->part[k].heat = 0.0;
    }
    for (int32_t i = 0; i < pieces; ++i) {
        piece(c, dt / pieces);
        worst = fmax(worst, c->err);
    }
    c->err = worst;
    for (int32_t k = 0; k < c->parts; ++k) {
        c->part[k].q /= dt;
    }
    return 1;
}

double fl_content(const fl_circuit *c)
{
    const double K = stiff(c);
    double sum = 0.0, vol[FL_MAX_NODES];
    memcpy(vol, c->vol, sizeof vol);
    for (int32_t k = 0; k < c->parts; ++k) {
        const fl_part *e = &c->part[k];
        if (e->kind == FL_CYLINDER) {
            vol[e->a] += e->p[0] * e->x;
            vol[e->b] += e->p[1] * (e->p[2] - e->x);
        } else if (e->kind == FL_STORE) {
            sum += e->x;
        }
    }
    for (int32_t i = 0; i < c->nodes; ++i) {
        sum += vol[i] * (1.0 + c->p[i] / K);
    }
    return sum;
}
