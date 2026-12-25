/* plant.c - see genesis/plant.h for units and the model. Pure C17. */
#include "genesis/plant.h"

#include <math.h>
#include <stddef.h>

static int bad(double x, double lo, double hi) { return !(x >= lo && x <= hi); }

/* ---- Flow -------------------------------------------------------------------- */

static double level(const plant_vessel *v)
{
    return v->cap > 0.0 ? v->base + v->span * v->amount / v->cap : v->base;
}

static double room(const plant_vessel *v) { return v->cap > 0.0 ? v->cap - v->amount : 1e12; }
static double held(const plant_vessel *v) { return v->cap > 0.0 ? v->amount : 1e12; }

static void shift(plant_vessel *from, plant_vessel *to, double q)
{
    if (from->cap > 0.0) {
        from->amount = fmax(from->amount - q, 0.0);
    }
    if (to->cap > 0.0) {
        to->amount = fmin(to->amount + q, to->cap);
    }
}

plant_status plant_flow_step(plant_vessel *v, int32_t vessels, plant_edge *e, int32_t edges)
{
    if (vessels < 0 || vessels > PLANT_MAX_NODES || edges < 0 || edges > PLANT_MAX_EDGES) {
        return PLANT_ERR_SIZE;
    }
    for (int32_t i = 0; i < vessels; ++i) {
        if (bad(v[i].cap, 0.0, 1e9) || bad(v[i].amount, 0.0, v[i].cap * (1.0 + 1e-9)) ||
            bad(v[i].base, -1e6, 1e6) || bad(v[i].span, 0.0, 1e3) || bad(v[i].leak, 0.0, 1e6)) {
            return PLANT_ERR_VALUE;
        }
    }
    for (int32_t i = 0; i < edges; ++i) {
        if (e[i].a < 0 || e[i].a >= vessels || e[i].b < 0 || e[i].b >= vessels || e[i].a == e[i].b ||
            e[i].kind < PLANT_PIPE || e[i].kind > PLANT_PUMP || bad(e[i].rate, 0.0, 1e9) ||
            bad(e[i].max, 0.0, 1e9) || bad(e[i].crest, -1e6, 1e6) || bad(e[i].volume, 0.0, 1e6) ||
            bad(e[i].fill, 0.0, e[i].volume * (1.0 + 1e-9))) {
            return PLANT_ERR_VALUE;
        }
    }
    for (int32_t i = 0; i < vessels; ++i) {
        v[i].leaked = v[i].cap > 0.0 ? fmin(v[i].leak * v[i].amount / v[i].cap * PLANT_DT, v[i].amount) : 0.0;
        v[i].amount -= v[i].leaked;
    }
    for (int32_t i = 0; i < edges; ++i) {
        plant_edge *d = &e[i];
        d->moved = d->extra = 0.0;
        plant_vessel *a = &v[d->a], *b = &v[d->b];
        const double fall = level(a) - level(b);
        if (d->kind == PLANT_PUMP) {
            d->extra = fmax(-fall, 0.0);
            if (d->extra <= d->max) {
                d->moved = fmin(d->rate, fmin(held(a), room(b)));
                shift(a, b, d->moved);
            }
            continue;
        }
        plant_vessel *from = fall >= 0.0 ? a : b, *to = fall >= 0.0 ? b : a;
        if (d->kind == PLANT_HOSE) {
            if (held(from) <= 0.0 && d->crest > level(to)) { /* the end draws air: the hose runs empty */
                const double back = fmin(d->fill, room(to));
                shift(from, to, 0.0);
                if (to->cap > 0.0) {
                    to->amount += back;
                }
                d->extra = d->fill - back;
                d->fill = 0.0;
                continue;
            }
            if (d->rate > 0.0 && d->fill < d->volume && level(from) > d->crest) { /* fills by itself */
                const double q = fmin(d->volume - d->fill, fmin(d->max * PLANT_DT, held(from)));
                shift(from, to, 0.0);
                if (from->cap > 0.0) {
                    from->amount -= q;
                }
                d->fill += q;
            }
            if (d->fill < d->volume * (1.0 - 1e-9)) {
                continue;
            }
        }
        double q = fmin(d->rate * fabs(fall), d->max) * PLANT_DT;
        const double give = (from->cap > 0.0 ? from->span / from->cap : 0.0) +
                            (to->cap > 0.0 ? to->span / to->cap : 0.0);
        if (give > 0.0) { /* never past the point where both stand level */
            q = fmin(q, fabs(fall) / give);
        }
        q = fmin(q, fmin(held(from), room(to)));
        shift(from, to, q);
        d->moved = fall >= 0.0 ? q : -q;
    }
    return PLANT_OK;
}

/* ---- Boiler ------------------------------------------------------------------ */

plant_status plant_boiler_step(plant_boiler *b, int32_t damper_open, double scale)
{
    if (bad(scale, 0.1, 100.0)) {
        return PLANT_ERR_VALUE;
    }
    const double full = PLANT_BOILER_STEAM_J * scale;
    if (bad(b->water, 0.0, PLANT_BOILER_WATER_L * scale * (1.0 + 1e-9)) || bad(b->heat, 0.0, 1e9) ||
        bad(b->steam, 0.0, full * (1.0 + 1e-9)) || bad(b->fuel, 0.0, 1e12)) {
        return PLANT_ERR_VALUE;
    }
    b->burnt = b->lost = b->boiled = 0.0;
    const double space = full - b->steam;
    if (damper_open && b->water >= PLANT_BOILER_DRY_L * scale) {
        /* The damper closes by itself over the last tenth of the pressure. */
        const double draught = fmin(space / (0.1 * full), 1.0);
        b->burnt = fmin(PLANT_BOILER_BURN_W * scale * draught * PLANT_DT, b->fuel);
    }
    b->fuel -= b->burnt;
    b->heat += b->burnt * PLANT_BOILER_EFF;
    b->lost = b->burnt * (1.0 - PLANT_BOILER_EFF);
    const double boil = PLANT_HEAT_J_L * b->water;
    const double warm = boil > 0.0 ? fmin(b->heat / boil, 1.0) : (b->heat > 0.0 ? 1.0 : 0.0);
    const double off = fmin(PLANT_BOILER_LOSS_W * scale * warm * PLANT_DT, b->heat);
    b->heat -= off;
    b->lost += off;
    if (b->heat > boil && b->water > 0.0) {
        const double n = fmin(fmin((b->heat - boil) / (PLANT_STEAM_J_L - PLANT_HEAT_J_L), b->water),
                              space / PLANT_STEAM_J_L);
        b->boiled = n;
        b->water -= n;
        b->heat -= n * PLANT_STEAM_J_L;
        b->steam = fmin(b->steam + n * PLANT_STEAM_J_L, full);
        b->heat = fmax(b->heat, 0.0);
    }
    return PLANT_OK;
}

/* ---- Kiln, furnace ------------------------------------------------------------ */

plant_status plant_fire_step(plant_fire *f, int32_t wants, double scale)
{
    if (bad(scale, 0.1, 100.0)) {
        return PLANT_ERR_VALUE;
    }
    const double full = PLANT_FIRE_HEAT_J * scale;
    if (bad(f->fuel, 0.0, 1e12) || bad(f->heat, 0.0, full * (1.0 + 1e-9))) {
        return PLANT_ERR_VALUE;
    }
    f->burnt = wants ? fmin(fmin(PLANT_FIRE_BURN_W * scale * PLANT_DT, f->fuel), full - f->heat) : 0.0;
    f->fuel -= f->burnt;
    f->heat += f->burnt;
    f->lost = PLANT_FIRE_LOSS_W * scale * f->heat / full * PLANT_DT;
    f->heat -= f->lost;
    f->work = wants ? fmin(PLANT_FIRE_WORK_W * scale * PLANT_DT, fmax(f->heat - PLANT_FIRE_HOT * full, 0.0)) : 0.0;
    f->heat -= f->work;
    return PLANT_OK;
}
