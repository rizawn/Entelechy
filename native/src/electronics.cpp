// electronics.cpp - see electronics.h.
#include "electronics.h"

#include <cmath>
#include <cstring>
#include <initializer_list>

extern "C" {
#include "genesis/board.h"
#include "genesis/computer.h"
#include "genesis/route.h"
}

namespace {

constexpr int64_t MAX_SAMPLES = 2048;
constexpr int64_t HEAD = 18, QUEUES = 4 * (E8_QUEUE + 1) + E8_QUEUE, FIXED = HEAD + 2 * E8_PORTS + QUEUES;
constexpr int64_t MAX_STATE = 1 + ANA_MAX_PARTS + ANA_MAX_NODES + DIG_MAX_GATES + BRD_MAX_PINS + BRD_MAX_CLOCKS + BRD_MAX_CHIPS;
constexpr int64_t MAX_BOARD = 6 + MAX_STATE + 5 * ANA_MAX_PARTS + BRD_MAX_CHIPS + MAX_SAMPLES * BRD_MAX_PROBES;
constexpr int64_t MAX_COPPER = 3 + 6 * RTE_MAX_RUNS;
constexpr int64_t MAX_OUT = MAX_BOARD > MAX_COPPER ? MAX_BOARD : MAX_COPPER;

double g_out[MAX_OUT];

// Reads numbers one after the other and remembers whether one of them was not what it should be.
struct Row {
    const double *at, *end;
    bool ok = true;

    double real()
    {
        const double x = at < end ? *at++ : NAN;
        ok = ok && std::isfinite(x);
        return ok ? x : 0.0;
    }

    int32_t whole(double low, double high)
    {
        const double x = real();
        ok = ok && x >= low && x <= high && x == std::floor(x);
        return ok ? static_cast<int32_t>(x) : 0;
    }

    int32_t index() { return whole(-1.0, 1.0e6); }
    uint8_t byte() { return static_cast<uint8_t>(whole(0.0, 255.0)); }
};

dig_gate g_gates[DIG_MAX_GATES];
int32_t g_gate_pins[DIG_MAX_PINS];

void read_gates(Row &r, dig_circuit &c)
{
    for (int32_t i = 0; i < c.gate_count; ++i) {
        const int32_t kind = r.index(), first = r.index(), count = r.index(), net = r.index();
        g_gates[i] = {kind, first, count, net, r.index()};
    }
    for (int32_t i = 0; i < c.pin_count; ++i) {
        g_gate_pins[i] = r.index();
    }
    c.gates = g_gates;
    c.pins = g_gate_pins;
}

void read_queue(Row &r, e8_queue &q)
{
    q.count = r.whole(0, E8_QUEUE);
    for (uint8_t &x : q.at) {
        x = r.byte();
    }
}

double *write_queue(double *w, const e8_queue &q)
{
    *w++ = q.count;
    for (const uint8_t x : q.at) {
        *w++ = x;
    }
    return w;
}

} // namespace

int64_t board_call(const double *a, int64_t n, const double *b, int64_t m, const double **out)
{
    static ana_part parts[ANA_MAX_PARTS];
    static brd_chip chips[BRD_MAX_CHIPS];
    static brd_pin pins[BRD_MAX_PINS];
    static brd_clock clocks[BRD_MAX_CLOCKS];
    static ana_state part[ANA_MAX_PARTS];
    static double volts[ANA_MAX_NODES], phase[BRD_MAX_CLOCKS], debt[BRD_MAX_CHIPS], took[BRD_MAX_CHIPS];
    static uint8_t gate[DIG_MAX_GATES], level[BRD_MAX_PINS];
    static brd_part flow[ANA_MAX_PARTS];
    static double trace[MAX_SAMPLES * BRD_MAX_PROBES];

    Row r{a, a + n};
    brd_circuit c{};
    c.nodes = r.whole(1, ANA_MAX_NODES);
    c.part_count = r.whole(0, ANA_MAX_PARTS);
    c.chip_count = r.whole(0, BRD_MAX_CHIPS);
    c.pin_count = r.whole(0, BRD_MAX_PINS);
    c.clock_count = r.whole(0, BRD_MAX_CLOCKS);
    c.logic.gate_count = r.whole(0, DIG_MAX_GATES);
    c.logic.pin_count = r.whole(0, DIG_MAX_PINS);
    c.logic.nets = r.whole(0, DIG_MAX_NETS);
    if (!r.ok || n != 8 + 11LL * c.part_count + 12LL * c.chip_count + 5LL * c.pin_count + 3LL * c.clock_count +
                          5LL * c.logic.gate_count + c.logic.pin_count) {
        return 0;
    }
    for (int32_t i = 0; i < c.part_count; ++i) {
        parts[i].kind = r.index();
        for (int32_t &x : parts[i].n) {
            x = r.index();
        }
        for (double &x : parts[i].p) {
            x = r.real();
        }
    }
    for (int32_t i = 0; i < c.chip_count; ++i) {
        brd_chip &h = chips[i];
        for (int32_t *x : {&h.vcc, &h.gnd, &h.in, &h.ins, &h.out, &h.outs, &h.gate, &h.gates}) {
            *x = r.index();
        }
        for (double *x : {&h.least, &h.ohm, &h.idle, &h.joule}) {
            *x = r.real();
        }
    }
    for (int32_t i = 0; i < c.pin_count; ++i) {
        brd_pin &p = pins[i];
        p.node = r.index();
        p.net = r.index();
        p.low = r.real();
        p.high = r.real();
        p.hold = r.index();
    }
    for (int32_t i = 0; i < c.clock_count; ++i) {
        clocks[i].chip = r.index();
        clocks[i].net = r.index();
        clocks[i].hz = r.real();
    }
    read_gates(r, c.logic);
    c.parts = parts;
    c.chips = chips;
    c.pins = pins;
    c.clocks = clocks;

    Row s{b, b + m};
    const double seconds = s.real();
    const int32_t budget = s.whole(1, 1.0e6), samples = s.whole(0, MAX_SAMPLES), probes = s.whole(0, BRD_MAX_PROBES);
    int32_t probe[BRD_MAX_PROBES] = {};
    for (int32_t i = 0; i < probes; ++i) {
        probe[i] = s.whole(0, c.nodes - 1);
    }
    const int64_t length = 1LL + c.part_count + c.nodes + c.logic.gate_count + c.pin_count + c.clock_count + c.chip_count;
    const int64_t given = s.end - s.at;
    if (!r.ok || !s.ok || !(seconds > 0.0 && seconds <= 10.0) || (given != 0 && given != length)) {
        return 0;
    }
    brd_state st{part, volts, gate, level, phase, debt, 0.0};
    if (given == 0) {
        brd_new(&c, &st);
    } else {
        st.step = s.real();
        for (int32_t i = 0; i < c.part_count; ++i) {
            part[i].x = s.real();
        }
        for (int32_t i = 0; i < c.nodes; ++i) {
            volts[i] = s.real();
        }
        for (int32_t i = 0; i < c.logic.gate_count; ++i) {
            gate[i] = static_cast<uint8_t>(s.whole(0, 63));
        }
        for (int32_t i = 0; i < c.pin_count; ++i) {
            level[i] = static_cast<uint8_t>(s.whole(0, 3));
        }
        for (int32_t i = 0; i < c.clock_count; ++i) {
            phase[i] = s.real();
            s.ok = s.ok && phase[i] >= 0.0 && phase[i] <= 1.0;
        }
        for (int32_t i = 0; i < c.chip_count; ++i) {
            debt[i] = s.real();
        }
        if (!s.ok || st.step < 0.0) {
            return 0;
        }
    }
    const bool look = samples > 0 && probes > 0;
    if (look) {
        std::memset(trace, 0, sizeof trace);
    }
    brd_result res{};
    const brd_status status = brd_run(&c, &st, seconds, budget, flow, took, look ? probe : nullptr, look ? probes : 0,
                                      look ? trace : nullptr, look ? samples : 0, &res);
    if (status == BRD_ERR_SIZE || status == BRD_ERR_VALUE) {
        return 0;
    }
    double *w = g_out;
    for (const double x : {static_cast<double>(status), res.done, static_cast<double>(res.solves), static_cast<double>(res.steps),
                           static_cast<double>(res.switched), static_cast<double>(length), st.step}) {
        *w++ = x;
    }
    for (int32_t i = 0; i < c.part_count; ++i) {
        *w++ = part[i].x;
    }
    for (int32_t i = 0; i < c.nodes; ++i) {
        *w++ = volts[i];
    }
    for (int32_t i = 0; i < c.logic.gate_count; ++i) {
        *w++ = gate[i];
    }
    for (int32_t i = 0; i < c.pin_count; ++i) {
        *w++ = level[i];
    }
    for (int32_t i = 0; i < c.clock_count; ++i) {
        *w++ = phase[i];
    }
    for (int32_t i = 0; i < c.chip_count; ++i) {
        *w++ = debt[i];
    }
    for (int32_t i = 0; i < c.part_count; ++i) {
        *w++ = flow[i].volts;
        *w++ = flow[i].amps;
        *w++ = flow[i].peak;
        *w++ = flow[i].joules;
        *w++ = flow[i].rms;
    }
    for (int32_t i = 0; i < c.chip_count; ++i) {
        *w++ = took[i];
    }
    if (look) {
        for (int32_t i = 0; i < samples * probes; ++i) {
            *w++ = trace[i];
        }
    }
    *out = g_out;
    return w - g_out;
}

int64_t logic_call(const double *a, int64_t n, const double *b, int64_t m, const double **out)
{
    static uint8_t outside[DIG_MAX_NETS], net[DIG_MAX_NETS], state[DIG_MAX_GATES];
    Row r{a, a + n};
    dig_circuit c{};
    c.nets = r.whole(1, DIG_MAX_NETS);
    c.gate_count = r.whole(0, DIG_MAX_GATES);
    c.pin_count = r.whole(0, DIG_MAX_PINS);
    if (!r.ok || n != 3 + 5LL * c.gate_count + c.pin_count) {
        return 0;
    }
    read_gates(r, c);
    Row s{b, b + m};
    const int32_t ns = s.whole(1, 1.0e9), budget = s.whole(1, 1.0e7);
    for (int32_t i = 0; i < c.nets; ++i) {
        outside[i] = static_cast<uint8_t>(s.whole(0, 3));
    }
    const int64_t given = s.end - s.at;
    if (!r.ok || !s.ok || (given != 0 && given != c.gate_count)) {
        return 0;
    }
    for (int32_t i = 0; i < c.gate_count; ++i) {
        state[i] = given == 0 ? DIG_NEW : static_cast<uint8_t>(s.whole(0, 63));
    }
    dig_result res{};
    const dig_status status = s.ok ? dig_run(&c, state, outside, ns, budget, net, &res) : DIG_ERR_VALUE;
    if (status == DIG_ERR_SIZE || status == DIG_ERR_VALUE) {
        return 0;
    }
    double *w = g_out;
    *w++ = status;
    *w++ = res.events;
    *w++ = res.conflicts;
    *w++ = static_cast<double>(res.ns);
    for (int32_t i = 0; i < c.nets; ++i) {
        *w++ = net[i];
    }
    for (int32_t i = 0; i < c.gate_count; ++i) {
        *w++ = state[i];
    }
    *out = g_out;
    return w - g_out;
}

int64_t computer_call(const double *a, int64_t n, const double *b, int64_t m, const double **out)
{
    static e8 e;
    Row r{a, a + n};
    e = e8{};
    e.rom_size = r.whole(0, E8_ROM);
    e.ram_size = r.whole(0, E8_RAM);
    if (!r.ok || n != FIXED + e.rom_size + e.ram_size || m != 5) {
        return 0;
    }
    for (uint8_t *x : {&e.a, &e.b, &e.x, &e.flags, &e.ir}) {
        *x = r.byte();
    }
    for (uint16_t *x : {&e.pc, &e.sp, &e.mar}) {
        *x = static_cast<uint16_t>(r.whole(0, 4096));
    }
    e.ie = static_cast<uint8_t>(r.whole(0, 1));
    e.waits = static_cast<uint8_t>(r.whole(0, 1));
    e.stop = r.whole(0, E8_STACK);
    e.owed = r.real();
    e.tick = r.real();
    e.since = r.whole(0, 1.0e6);
    e.cycles = r.real();
    e.count = r.real();
    for (uint8_t &x : e.in) {
        x = r.byte();
    }
    for (uint8_t &x : e.out) {
        x = r.byte();
    }
    for (e8_queue *q : {&e.keys, &e.screen, &e.hears, &e.says}) {
        read_queue(r, *q);
    }
    for (uint8_t &x : e.to) {
        x = r.byte();
    }
    for (int32_t i = 0; i < e.rom_size; ++i) {
        e.rom[i] = r.byte();
    }
    for (int32_t i = 0; i < e.ram_size; ++i) {
        e.ram[i] = r.byte();
    }
    Row s{b, b + m};
    const int32_t what = s.whole(0, 2);
    const double hz = s.real(), seconds = s.real(), most = s.real();
    e.line = static_cast<uint8_t>(s.whole(0, 1));
    if (!r.ok || !s.ok || !(hz >= 0.0 && hz <= 1.0e8) || !(seconds >= 0.0 && seconds <= 10.0) || !(most >= 0.0 && most <= 1.0e8)) {
        return 0;
    }
    double used = 0.0;
    if (what == 0) {
        used = e8_run(&e, hz, seconds, most);
    } else if (what == 1) {
        e8_reset(&e);
    } else {
        used = e8_step(&e);
    }
    double *w = g_out;
    for (const double x : {used, static_cast<double>(e.rom_size), static_cast<double>(e.ram_size), static_cast<double>(e.a),
                           static_cast<double>(e.b), static_cast<double>(e.x), static_cast<double>(e.flags), static_cast<double>(e.ir),
                           static_cast<double>(e.pc), static_cast<double>(e.sp), static_cast<double>(e.mar), static_cast<double>(e.ie),
                           static_cast<double>(e.waits), static_cast<double>(e.stop), e.owed, e.tick, static_cast<double>(e.since),
                           e.cycles, e.count}) {
        *w++ = x;
    }
    for (const uint8_t x : e.in) {
        *w++ = x;
    }
    for (const uint8_t x : e.out) {
        *w++ = x;
    }
    for (const e8_queue *q : {&e.keys, &e.screen, &e.hears, &e.says}) {
        w = write_queue(w, *q);
    }
    for (const uint8_t x : e.to) {
        *w++ = x;
    }
    for (int32_t i = 0; i < e.rom_size; ++i) {
        *w++ = e.rom[i];
    }
    for (int32_t i = 0; i < e.ram_size; ++i) {
        *w++ = e.ram[i];
    }
    *out = g_out;
    return w - g_out;
}

int64_t route_call(const double *a, int64_t n, const double *b, int64_t m, const double **out)
{
    static rte_pad pads[RTE_MAX_PADS];
    static rte_run given[RTE_MAX_RUNS / 2], runs[RTE_MAX_RUNS];
    Row r{a, a + n};
    const int32_t w = r.whole(0, RTE_W), h = r.whole(0, RTE_H), layers = r.whole(1, 2), nets = r.whole(0, RTE_MAX_NETS), count = r.whole(0, RTE_MAX_PADS),
                  fixed = r.whole(0, RTE_MAX_RUNS / 2);
    if (!r.ok || n != 6 + 3 * int64_t{count} + 6 * int64_t{fixed} || m != 1) {
        return 0;
    }
    for (int32_t i = 0; i < count; ++i) {
        pads[i] = {r.whole(0, RTE_W), r.whole(0, RTE_H), r.whole(-1, RTE_MAX_NETS)};
    }
    for (int32_t i = 0; i < fixed; ++i) {
        given[i] = {r.whole(-1, 1), r.whole(0, RTE_W), r.whole(0, RTE_H), r.whole(0, RTE_W), r.whole(0, RTE_H), r.whole(0, RTE_MAX_NETS)};
    }
    Row s{b, b + m};
    const int32_t tries = s.whole(1, 200);
    rte_result q;
    if (!r.ok || !s.ok || rte_route(w, h, layers, pads, count, nets, given, fixed, tries, runs, &q) != 0) {
        return 0;
    }
    double *o = g_out;
    *o++ = q.missing;
    *o++ = q.tries;
    *o++ = q.runs;
    for (int32_t i = 0; i < q.runs; ++i) {
        for (const int32_t x : {runs[i].layer, runs[i].x1, runs[i].y1, runs[i].x2, runs[i].y2, runs[i].net}) {
            *o++ = x;
        }
    }
    *out = g_out;
    return o - g_out;
}
