/* digital.c - see genesis/digital.h. Pure C17. */
#include "genesis/digital.h"

#include <stddef.h>

/* Drivers of each net: how many hold it low, high, unknown. */
static int32_t g_low[DIG_MAX_NETS], g_high[DIG_MAX_NETS], g_odd[DIG_MAX_NETS];
static uint8_t g_net[DIG_MAX_NETS];
/* Gates that read a net. */
static int32_t g_from[DIG_MAX_NETS + 1], g_reader[DIG_MAX_PINS];
/* Events: at most one for each gate, in a heap by time and then by number. */
static int64_t g_when[DIG_MAX_GATES];
static int32_t g_heap[DIG_MAX_GATES], g_place[DIG_MAX_GATES], g_waiting;
static uint8_t g_next[DIG_MAX_GATES], g_marked[DIG_MAX_GATES];
static int32_t g_look[DIG_MAX_GATES], g_moved[DIG_MAX_GATES];

dig_status dig_check(const dig_circuit *c)
{
    static const int8_t least[DIG_KINDS] = {1, 1, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 3, 2, 0, 0};
    static const int8_t most[DIG_KINDS] = {1, 1, 8, 8, 8, 8, 8, 8, 2, 3, 2, 2, 3, 4, 3, 0, 0};
    if (c->gate_count < 0 || c->gate_count > DIG_MAX_GATES || c->pin_count < 0 || c->pin_count > DIG_MAX_PINS || c->nets < 0 || c->nets > DIG_MAX_NETS) {
        return DIG_ERR_SIZE;
    }
    for (int32_t i = 0; i < c->pin_count; ++i) {
        if (c->pins[i] < 0 || c->pins[i] >= c->nets) {
            return DIG_ERR_VALUE;
        }
    }
    for (int32_t i = 0; i < c->gate_count; ++i) {
        const dig_gate *g = &c->gates[i];
        if (g->kind < 0 || g->kind >= DIG_KINDS || g->count < least[g->kind] || g->count > most[g->kind] || g->first < 0 ||
            g->first > c->pin_count - g->count || g->out < 0 || g->out >= c->nets || g->delay < 1 || g->delay > 1000000) {
            return DIG_ERR_VALUE;
        }
    }
    return DIG_OK;
}

static int before(int32_t a, int32_t b) { return g_when[a] < g_when[b] || (g_when[a] == g_when[b] && a < b); }

static void set(int32_t at, int32_t gate)
{
    g_heap[at] = gate;
    g_place[gate] = at;
}

static void up(int32_t at)
{
    const int32_t g = g_heap[at];
    while (at > 0 && before(g, g_heap[(at - 1) / 2])) {
        set(at, g_heap[(at - 1) / 2]);
        at = (at - 1) / 2;
    }
    set(at, g);
}

static void down(int32_t at)
{
    const int32_t g = g_heap[at];
    for (;;) {
        int32_t k = 2 * at + 1;
        if (k >= g_waiting) {
            break;
        }
        k += k + 1 < g_waiting && before(g_heap[k + 1], g_heap[k]);
        if (!before(g_heap[k], g)) {
            break;
        }
        set(at, g_heap[k]);
        at = k;
    }
    set(at, g);
}

static void drop(int32_t gate)
{
    const int32_t at = g_place[gate], last = g_heap[--g_waiting];
    g_place[gate] = -1;
    if (at < g_waiting) {
        set(at, last);
        up(at);
        down(g_place[last]);
    }
}

static void count(int32_t net, int value, int32_t by)
{
    if (value != DIG_Z) {
        (value == DIG_L ? g_low : value == DIG_H ? g_high : g_odd)[net] += by;
    }
}

static uint8_t level(int32_t net)
{
    return (uint8_t)(g_odd[net] || (g_low[net] && g_high[net]) ? DIG_X : g_low[net] ? DIG_L : g_high[net] ? DIG_H : DIG_Z);
}

/* A reset that is not clear keeps only what it would not change. */
static int cleared(int q, int reset) { return reset == DIG_H ? DIG_L : reset == DIG_L || q == DIG_L ? q : DIG_X; }

/* What the gate wants to drive now; what it remembers changes here. */
static int answer(const dig_circuit *c, const dig_gate *g, uint8_t *state)
{
    int in[DIG_MAX_INPUTS] = {0};
    int lows = 0, highs = 0;
    for (int32_t i = 0; i < g->count; ++i) {
        in[i] = g_net[c->pins[g->first + i]];
        in[i] = in[i] == DIG_Z ? DIG_X : in[i]; /* a loose input is not low, it is anything */
        lows += in[i] == DIG_L;
        highs += in[i] == DIG_H;
    }
    const int clear = lows + highs == g->count;
    int q = *state >> 2 & 3, y = DIG_X;
    switch (g->kind) {
    case DIG_BUF: return in[0];
    case DIG_NOT: return in[0] == DIG_X ? DIG_X : !in[0];
    case DIG_AND:
    case DIG_NAND:
        y = lows ? DIG_L : clear ? DIG_H : DIG_X;
        return g->kind == DIG_AND || y == DIG_X ? y : !y;
    case DIG_OR:
    case DIG_NOR:
        y = highs ? DIG_H : clear ? DIG_L : DIG_X;
        return g->kind == DIG_OR || y == DIG_X ? y : !y;
    case DIG_XOR: return clear ? highs & 1 : DIG_X;
    case DIG_XNOR: return clear ? !(highs & 1) : DIG_X;
    case DIG_TRI: return in[1] == DIG_L ? DIG_Z : in[1] == DIG_H ? in[0] : DIG_X;
    case DIG_MUX: return in[2] != DIG_X ? in[in[2]] : in[0] == in[1] ? in[0] : DIG_X;
    case DIG_ONE: return DIG_H;
    case DIG_ZERO: return DIG_L;
    case DIG_SR:
        if (in[0] == DIG_L && in[1] == DIG_L) {
            break;
        }
        q = in[0] == DIG_H && in[1] == DIG_L ? DIG_H : in[0] == DIG_L && in[1] == DIG_H ? DIG_L
            : (in[0] == DIG_L && q == DIG_L) || (in[1] == DIG_L && q == DIG_H)          ? q
                                                                                        : DIG_X;
        break;
    case DIG_LATCH: q = in[1] == DIG_H ? in[0] : in[1] == DIG_L || q == in[0] ? q : DIG_X; break;
    default: { /* the ones with a clock */
        const int at = g->kind == DIG_JK ? 2 : 1, clock = in[at], last = *state >> 4 & 3;
        if (clock == DIG_H && last == DIG_L) {
            if (g->kind == DIG_DFF) {
                q = in[0];
            } else {
                const int j = in[0], k = g->kind == DIG_JK ? in[1] : in[0];
                q = j == DIG_X || k == DIG_X ? DIG_X : j && k ? (q == DIG_X ? DIG_X : !q) : j ? DIG_H : k ? DIG_L : q;
            }
        }
        if (g->count > at + 1) {
            q = cleared(q, in[at + 1]);
        }
        if (clock != DIG_X) {
            *state = (uint8_t)((*state & 15) | clock << 4);
        }
        break;
    }
    }
    *state = (uint8_t)((*state & ~12) | q << 2);
    return q;
}

static void look(const dig_circuit *c, int32_t i, uint8_t *state, int64_t now)
{
    const int y = answer(c, &c->gates[i], &state[i]), drives = state[i] & 3;
    if (g_place[i] >= 0) {
        if (g_next[i] == y) {
            return;
        }
        drop(i); /* a pulse shorter than the delay is swallowed */
    }
    if (y == drives) {
        return;
    }
    g_next[i] = (uint8_t)y;
    g_when[i] = now + c->gates[i].delay;
    set(g_waiting, i);
    ++g_waiting;
    up(g_waiting - 1);
}

dig_status dig_run(const dig_circuit *c, uint8_t *state, const uint8_t *outside, int64_t ns, int32_t budget,
                   uint8_t *nets, dig_result *r)
{
    const dig_status fine = dig_check(c);
    dig_result out = {0, 0, 0};
    if (fine != DIG_OK) {
        return fine;
    }
    for (int32_t i = 0; i <= c->nets; ++i) {
        g_from[i] = 0;
    }
    for (int32_t i = 0; i < c->nets; ++i) {
        g_low[i] = g_high[i] = g_odd[i] = 0;
        if (outside[i] > DIG_Z) {
            return DIG_ERR_VALUE;
        }
        count(i, outside[i], 1);
    }
    for (int32_t i = 0; i < c->gate_count; ++i) {
        const dig_gate *g = &c->gates[i];
        g_place[i] = -1;
        g_marked[i] = 0;
        count(g->out, state[i] & 3, 1);
        for (int32_t k = 0; k < g->count; ++k) {
            ++g_from[c->pins[g->first + k]];
        }
    }
    for (int32_t i = 0, sum = 0; i <= c->nets; ++i) { /* g_from[i]: end of net i's list, moved down while it fills */
        sum += i < c->nets ? g_from[i] : 0;
        g_from[i] = sum;
        if (i < c->nets) {
            g_net[i] = level(i);
        }
    }
    for (int32_t i = c->gate_count - 1; i >= 0; --i) {
        const dig_gate *g = &c->gates[i];
        for (int32_t k = 0; k < g->count; ++k) {
            g_reader[--g_from[c->pins[g->first + k]]] = i;
        }
    }
    g_waiting = 0;
    for (int32_t i = 0; i < c->gate_count; ++i) {
        look(c, i, state, 0);
    }
    dig_status status = DIG_OK;
    while (g_waiting > 0) {
        const int64_t now = g_when[g_heap[0]];
        int32_t moved = 0, looks = 0;
        if (now > ns) {
            out.ns = ns;
            break;
        }
        if (out.events >= budget) {
            status = DIG_RESTLESS;
            break;
        }
        out.ns = now;
        /* all that happens at one moment happens together; only then somebody looks */
        while (g_waiting > 0 && g_when[g_heap[0]] == now) {
            const int32_t i = g_heap[0];
            drop(i);
            count(c->gates[i].out, state[i] & 3, -1);
            state[i] = (uint8_t)((state[i] & ~3) | g_next[i]);
            count(c->gates[i].out, state[i] & 3, 1);
            g_moved[moved++] = c->gates[i].out;
            ++out.events;
        }
        for (int32_t m = 0; m < moved; ++m) {
            const int32_t net = g_moved[m];
            const uint8_t was = g_net[net];
            g_net[net] = level(net);
            if (g_net[net] == was) {
                continue;
            }
            for (int32_t k = g_from[net]; k < g_from[net + 1]; ++k) {
                if (!g_marked[g_reader[k]]) {
                    g_marked[g_reader[k]] = 1;
                    g_look[looks++] = g_reader[k];
                }
            }
        }
        for (int32_t k = 0; k < looks; ++k) {
            g_marked[g_look[k]] = 0;
            look(c, g_look[k], state, now);
        }
    }
    for (int32_t i = 0; i < c->nets; ++i) {
        out.conflicts += g_low[i] && g_high[i];
        if (nets) {
            nets[i] = g_net[i];
        }
    }
    if (r) {
        *r = out;
    }
    return status;
}
