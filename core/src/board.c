/* board.c - see genesis/board.h. Pure C17. */
#include "genesis/board.h"

#include <math.h>
#include <string.h>

#define SHUT 1e12       /* ohm of an output that is off */
#define UNSURE 5e4      /* ohm to both sides of an output that does not know */
#define LOOSE 2e7       /* ohm from an input to both sides: alone it rests in the middle */
#define STEP_MAX 0.05
#define STEP_MIN 1e-7
#define EDGE 2e-5       /* s, how finely the moment is found at which a chip notices something */
#define PATIENT 1e-7    /* a step longer than this is rather shortened than thought over for long */
#define HASTY 10
#define SETTLE 64       /* times that chips may answer each other within one step */
#define TOGETHER 12     /* so often all at once; after that one after the other, as no two gates are quite alike */
#define EVENTS 20000

static ana_part g_w[ANA_MAX_PARTS];
static double g_v[ANA_MAX_NODES], g_keep[ANA_MAX_NODES];
static ana_state g_s[ANA_MAX_PARTS];
static ana_flow g_f[ANA_MAX_PARTS];
static uint8_t g_out[DIG_MAX_NETS], g_net[DIG_MAX_NETS], g_fed[BRD_MAX_CHIPS], g_woke[BRD_MAX_CHIPS];
static int32_t g_first[BRD_MAX_CHIPS]; /* first inner part of each chip: supply, two for each input, two for each output */
static int32_t g_solves;

static int check(const brd_circuit *c)
{
    if (c->chip_count < 0 || c->chip_count > BRD_MAX_CHIPS || c->pin_count < 0 || c->pin_count > BRD_MAX_PINS || c->clock_count < 0 ||
        c->clock_count > BRD_MAX_CLOCKS || c->part_count < 0 || c->part_count > ANA_MAX_PARTS || c->nodes < 0 || c->nodes > ANA_MAX_NODES) {
        return BRD_ERR_SIZE;
    }
    if (dig_check(&c->logic) != DIG_OK) {
        return BRD_ERR_VALUE;
    }
    for (int32_t i = 0; i < c->pin_count; ++i) {
        const brd_pin *p = &c->pins[i];
        if (p->node < 0 || p->node >= c->nodes || p->net < 0 || p->net >= c->logic.nets || !(p->low >= 0.0 && p->low <= p->high && p->high <= 1.0)) {
            return BRD_ERR_VALUE;
        }
    }
    for (int32_t i = 0; i < c->chip_count; ++i) {
        const brd_chip *h = &c->chips[i];
        if (h->vcc < 0 || h->vcc >= c->nodes || h->gnd < 0 || h->gnd >= c->nodes || h->in < 0 || h->ins < 0 || h->in > c->pin_count - h->ins ||
            h->out < 0 || h->outs < 0 || h->out > c->pin_count - h->outs || h->gate < 0 || h->gates < 0 || h->gate > c->logic.gate_count - h->gates ||
            !(h->least > 0.0 && h->least < 1e3) || !(h->ohm >= 0.01 && h->ohm < 1e6) || !(h->idle >= 1e-12 && h->idle < 1.0) || !(h->joule >= 0.0 && h->joule < 1.0)) {
            return BRD_ERR_VALUE;
        }
    }
    for (int32_t i = 0; i < c->clock_count; ++i) {
        if (c->clocks[i].chip < 0 || c->clocks[i].chip >= c->chip_count || c->clocks[i].net < 0 || c->clocks[i].net >= c->logic.nets ||
            !(c->clocks[i].hz > 0.0 && c->clocks[i].hz <= 1e4)) {
            return BRD_ERR_VALUE;
        }
    }
    return BRD_OK;
}

void brd_new(const brd_circuit *c, brd_state *s)
{
    for (int32_t i = 0; i < c->part_count; ++i) {
        s->part[i].x = 0.0;
    }
    for (int32_t i = 0; i < c->nodes; ++i) {
        s->volts[i] = 0.0;
    }
    for (int32_t i = 0; i < c->logic.gate_count; ++i) {
        s->gate[i] = DIG_NEW;
    }
    for (int32_t i = 0; i < c->pin_count; ++i) {
        s->level[i] = DIG_X;
    }
    for (int32_t i = 0; i < c->chip_count; ++i) {
        for (int32_t k = 0; k < c->chips[i].outs; ++k) {
            s->level[c->chips[i].out + k] = DIG_Z;
        }
        s->debt[i] = 0.0;
    }
    for (int32_t i = 0; i < c->clock_count; ++i) {
        s->phase[i] = 0.0;
    }
    s->step = 1e-4;
}

static ana_part ohm(int32_t a, int32_t b, double r)
{
    ana_part p = {ANA_RESISTOR, {a, b, 0, 0, 0}, {r, 0.0, 0.0, 0.0, 0.0}};
    return p;
}

static void drive(ana_part *two, int level, double r)
{
    two[0].p[0] = level == DIG_H ? r : level == DIG_X ? UNSURE : SHUT;
    two[1].p[0] = level == DIG_L ? r : level == DIG_X ? UNSURE : SHUT;
}

static double supply(const brd_chip *h, const double *v) { return v[h->vcc] - v[h->gnd]; }

/* Levels at the inputs for these volts. Returns 1 when one is not as before. */
static int listen(const brd_circuit *c, const double *v, uint8_t *level, uint8_t *to)
{
    int moved = 0;
    for (int32_t i = 0; i < c->chip_count; ++i) {
        const brd_chip *h = &c->chips[i];
        const double all = supply(h, v);
        for (int32_t k = h->in; k < h->in + h->ins; ++k) {
            const double x = all > 0.1 ? (v[c->pins[k].node] - v[h->gnd]) / all : 0.5;
            uint8_t y = x <= c->pins[k].low ? DIG_L : x >= c->pins[k].high ? DIG_H : c->pins[k].hold ? level[k] : DIG_X;
            moved |= y != level[k];
            to[k] = y;
        }
    }
    return moved;
}

/* Solves a step and shortens it until nothing runs too far. */
static ana_status attempt(const brd_circuit *c, const brd_state *s, double *dt)
{
    double top = 1.0;
    for (int32_t i = 0; i < c->part_count; ++i) {
        top = c->parts[i].kind == ANA_SOURCE ? fmax(top, fabs(c->parts[i].p[0]) + c->parts[i].p[3]) : top;
    }
    for (;;) {
        memcpy(g_v, s->volts, sizeof(double) * (size_t)c->nodes);
        ++g_solves;
        const ana_status a = *dt > PATIENT ? ana_try(g_s, g_v, *dt, HASTY) : ana_solve(g_s, g_v, *dt);
        if (a == ANA_UNSETTLED && *dt > 1e-9) {
            *dt *= 0.1;
            continue;
        }
        if (a != ANA_OK) {
            return a;
        }
        const double far = ana_change(g_s, g_v, *dt) / (0.025 * top);
        if (far <= 1.0 || *dt <= STEP_MIN) {
            return ANA_OK;
        }
        *dt = fmax(*dt * fmax(0.1, 0.8 / far), STEP_MIN);
    }
}

/* Lets the gates answer the levels. Returns how many outputs changed. With `single` it is the first one only,
   and *more says whether another one wanted to: two gates that wait for each other come to rest that way. */
static int32_t think(const brd_circuit *c, brd_state *s, int *restless, int single, int *more)
{
    int32_t changed = 0;
    memset(g_out, DIG_Z, (size_t)c->logic.nets);
    for (int32_t i = 0; i < c->chip_count; ++i) {
        const brd_chip *h = &c->chips[i];
        for (int32_t k = h->in; k < h->in + h->ins; ++k) {
            g_out[c->pins[k].net] = s->level[k];
        }
        if (!g_fed[i]) {
            memset(&s->gate[h->gate], DIG_NEW, (size_t)h->gates);
        }
    }
    for (int32_t i = 0; i < c->clock_count; ++i) {
        g_out[c->clocks[i].net] = g_fed[c->clocks[i].chip] ? (uint8_t)(s->phase[i] >= 0.5) : DIG_X;
    }
    *restless |= dig_run(&c->logic, s->gate, g_out, 1000000, EVENTS, g_net, NULL) == DIG_RESTLESS;
    for (int32_t i = 0; i < c->chip_count; ++i) {
        const brd_chip *h = &c->chips[i];
        ana_part *w = &g_w[g_first[i] + 1 + 2 * h->ins];
        for (int32_t k = 0; k < h->outs; ++k) {
            const uint8_t y = g_fed[i] ? g_net[c->pins[h->out + k].net] : DIG_Z;
            if (y != s->level[h->out + k] && single && changed) {
                *more = 1;
            } else if (y != s->level[h->out + k]) {
                s->level[h->out + k] = y;
                s->debt[i] += g_fed[i] ? h->joule : 0.0;
                drive(&w[2 * k], y, h->ohm);
                ++changed;
            }
        }
    }
    return changed;
}

brd_status brd_run(const brd_circuit *c, brd_state *s, double seconds, int32_t budget, brd_part *part,
                   double *chip, const int32_t *probes, int32_t probe_count, double *trace, int32_t samples,
                   brd_result *r)
{
    static uint8_t heard[BRD_MAX_PINS];
    brd_result out = {0.0, 0, 0, 0};
    int32_t n = c->part_count, sample = 0;
    const int fault = check(c);
    if (fault != BRD_OK) {
        return (brd_status)fault;
    }
    if (!(seconds > 0.0 && seconds <= 100.0) || probe_count < 0 || probe_count > BRD_MAX_PROBES || samples < 0) {
        return BRD_ERR_VALUE;
    }
    for (int32_t i = 0; i < probe_count; ++i) {
        if (probes[i] < 0 || probes[i] >= c->nodes) {
            return BRD_ERR_VALUE;
        }
    }
    int slow = 0; /* does anything glide, so that the moment of an edge has to be looked for? */
    for (int32_t i = 0; i < c->part_count; ++i) {
        g_w[i] = c->parts[i];
        slow |= g_w[i].kind == ANA_CAPACITOR || g_w[i].kind == ANA_COIL || g_w[i].kind == ANA_AMPLIFIER;
        if (part) {
            part[i] = (brd_part){0.0, 0.0, 0.0, 0.0, 0.0};
        }
    }
    for (int32_t i = 0; i < c->chip_count; ++i) {
        const brd_chip *h = &c->chips[i];
        if (n > ANA_MAX_PARTS - 1 - 2 * (h->ins + h->outs)) {
            return BRD_ERR_SIZE;
        }
        g_first[i] = n;
        g_w[n++] = ohm(h->vcc, h->gnd, 1.0 / h->idle);
        for (int32_t k = 0; k < h->ins; ++k) {
            g_w[n++] = ohm(h->vcc, c->pins[h->in + k].node, LOOSE);
            g_w[n++] = ohm(c->pins[h->in + k].node, h->gnd, LOOSE);
        }
        for (int32_t k = 0; k < h->outs; ++k) {
            g_w[n] = ohm(h->vcc, c->pins[h->out + k].node, SHUT);
            g_w[n + 1] = ohm(c->pins[h->out + k].node, h->gnd, SHUT);
            drive(&g_w[n], s->level[h->out + k], h->ohm);
            n += 2;
        }
        g_fed[i] = (uint8_t)(supply(h, s->volts) >= h->least);
        if (chip) {
            chip[i] = 0.0;
        }
    }
    const ana_status open = ana_open(g_w, n, c->nodes);
    if (open != ANA_OK) {
        return open == ANA_ERR_SIZE ? BRD_ERR_SIZE : BRD_ERR_VALUE;
    }
    for (int32_t i = 0; i < n; ++i) {
        g_s[i].x = i < c->part_count ? s->part[i].x : 0.0;
    }
    g_solves = 0;
    double left = seconds;
    int restless = 0, first = 1;
    brd_status status = BRD_OK;
    s->step = s->step >= STEP_MIN && s->step <= STEP_MAX ? s->step : 1e-4;
    while (left > 1e-12) {
        if (g_solves >= budget) {
            status = BRD_BEHIND;
            break;
        }
        double dt = fmin(s->step, left);
        for (int32_t i = 0; i < c->clock_count; ++i) { /* not past the next edge */
            const double to = (s->phase[i] < 0.5 ? 0.5 : 1.0) - s->phase[i];
            dt = fmin(dt, fmax(to / c->clocks[i].hz, 1e-9));
        }
        for (int32_t i = 0; i < c->part_count; ++i) { /* fine enough for a wave, and not past the edge of a square one */
            const double *q = c->parts[i].p, hz = fabs(q[4]);
            if (c->parts[i].kind == ANA_SOURCE && q[3] > 0.0 && hz > 0.0) {
                const double x = g_s[i].x, to = (x < 0.5 - 1e-9 ? 0.5 : 1.0) - x;
                dt = fmin(dt, q[4] < 0.0 ? fmax(to / hz, 1e-9) : 1.0 / (40.0 * hz));
            }
        }
        for (int32_t i = 0; i < c->chip_count; ++i) { /* what switching costs, at most fifty times the idle need */
            const brd_chip *h = &c->chips[i];
            const double u = supply(h, s->volts);
            const double g = u > 0.5 ? fmin(s->debt[i] / (u * u * dt), 50.0 * h->idle) : 0.0;
            g_w[g_first[i]].p[0] = 1.0 / (h->idle + g);
            s->debt[i] = g > 0.0 ? fmax(s->debt[i] - g * u * u * dt, 0.0) : s->debt[i];
        }
        ana_status a = attempt(c, s, &dt);
        int moved = a == ANA_OK && listen(c, g_v, s->level, heard);
        while (a == ANA_OK && moved && slow && dt > EDGE) { /* closer to the moment it happened */
            memcpy(g_keep, g_v, sizeof(double) * (size_t)c->nodes);
            double shorter = dt * 0.2;
            a = attempt(c, s, &shorter);
            const int still = a == ANA_OK && listen(c, g_v, s->level, heard);
            dt = shorter;
            if (!still) { /* it lies behind this step: take it, and go on from there */
                moved = 0;
                break;
            }
        }
        int answers = 0;
        for (; a == ANA_OK && answers < SETTLE; ++answers) {
            int power = 0;
            for (int32_t i = 0; i < c->chip_count; ++i) {
                const uint8_t fed = (uint8_t)(supply(&c->chips[i], g_v) >= c->chips[i].least);
                power |= fed != g_fed[i];
                g_woke[i] = fed && !g_fed[i];
                g_fed[i] = fed;
            }
            if (!(moved || power || first)) {
                break;
            }
            first = 0;
            for (int32_t i = 0; i < c->chip_count; ++i) {
                const brd_chip *h = &c->chips[i];
                memcpy(&s->level[h->in], &heard[h->in], (size_t)h->ins);
                for (int32_t k = h->in; g_woke[i] && k < h->in + h->ins; ++k) { /* a wire is empty before there is current */
                    s->level[k] = s->level[k] == DIG_X ? DIG_L : s->level[k];
                }
            }
            int more = 0;
            const int32_t changed = think(c, s, &restless, answers >= TOGETHER, &more);
            out.switched += changed;
            if (!changed) {
                break;
            }
            a = attempt(c, s, &dt);
            moved = a == ANA_OK && (listen(c, g_v, s->level, heard) || more);
        }
        restless |= answers == SETTLE;
        if (a != ANA_OK) {
            status = BRD_UNSETTLED;
            break;
        }
        while (trace && sample < samples && (sample + 0.5) * seconds / samples <= out.done + dt) {
            const double x = fmax(((sample + 0.5) * seconds / samples - out.done) / dt, 0.0);
            for (int32_t k = 0; k < probe_count; ++k) {
                trace[sample * probe_count + k] = s->volts[probes[k]] + x * (g_v[probes[k]] - s->volts[probes[k]]);
            }
            ++sample;
        }
        const double far = ana_change(g_s, g_v, dt);
        ana_commit(g_s, g_v, dt, g_f);
        memcpy(s->volts, g_v, sizeof(double) * (size_t)c->nodes);
        for (int32_t i = 0; part && i < c->part_count; ++i) {
            const double u = g_v[g_w[i].n[0]] - g_v[g_w[i].n[1]];
            part[i].volts += u * dt;
            part[i].rms += u * u * dt;
            part[i].amps += g_f[i].i[0] * dt;
            part[i].joules += g_f[i].w * dt;
            for (int k = 0; k < ana_pins(g_w[i].kind); ++k) {
                part[i].peak = fmax(part[i].peak, fabs(g_f[i].i[k]));
            }
        }
        for (int32_t i = 0; chip && i < c->chip_count; ++i) {
            const int32_t end = i + 1 < c->chip_count ? g_first[i + 1] : n;
            for (int32_t k = g_first[i]; k < end; ++k) {
                chip[i] += g_f[k].w * dt;
            }
        }
        for (int32_t i = 0; i < c->clock_count; ++i) {
            const int was = s->phase[i] >= 0.5;
            s->phase[i] = g_fed[c->clocks[i].chip] ? s->phase[i] + dt * c->clocks[i].hz : 0.0;
            s->phase[i] = fabs(s->phase[i] - 0.5) < 1e-7 ? 0.5 : s->phase[i] >= 1.0 - 1e-7 ? 0.0 : s->phase[i];
            first |= was != (s->phase[i] >= 0.5);
        }
        out.done += dt;
        left -= dt;
        ++out.steps;
        s->step = fmin(STEP_MAX, answers > 1 ? fmax(dt, EDGE) : dt * (far > 0.01 ? 1.6 : 3.0));
    }
    while (trace && sample < samples) {
        for (int32_t k = 0; k < probe_count; ++k) {
            trace[sample * probe_count + k] = s->volts[probes[k]];
        }
        ++sample;
    }
    for (int32_t i = 0; i < c->part_count; ++i) {
        s->part[i].x = g_s[i].x;
        if (part && out.done > 0.0) {
            part[i].volts /= out.done;
            part[i].amps /= out.done;
            part[i].rms = sqrt(part[i].rms / out.done);
        }
    }
    out.solves = g_solves;
    if (r) {
        *r = out;
    }
    return status == BRD_OK && restless ? BRD_RESTLESS : status;
}
