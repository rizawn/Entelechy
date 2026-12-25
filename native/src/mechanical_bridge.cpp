// mechanical_bridge.cpp - GDExtension bridge for the C17 mechanics core.
//
// Registers one abstract, static-only class `MechanicalBridge` through the raw
// GDExtension C interface (godot-cpp is not available locally). All maths lives in core/;
// this file only converts Variants and forwards.
//
// API (all static; see genesis/network.h and genesis/mechanics.h for units and model):
//
//   net_build(slot: int, nodes: PackedFloat64Array, edges: PackedFloat64Array)
//       -> PackedInt32Array [status, networks, then per node: network id, node status]
//       slot 0..3 selects one of four independent simulations (the game uses 0).
//       nodes, 6 per node: inertia, friction, drag, source kind, speed, angle
//       edges, 6 per edge: a, b, kind, ratio, efficiency, capacity
//   net_step(slot: int, inputs: PackedFloat64Array, ticks: int) -> PackedFloat64Array
//       inputs, 2 per node: source input, load torque; or 3: also the fall of a line source
//       result, 7 per node: speed, angle, torque, demand, source torque, stalled, slipping;
//       EMPTY when the slot was never built or the inputs are invalid.
//   source_curve(kind: int, input: float) -> PackedFloat64Array [stall N*m, free rad/s, peak W]
//   crusher_initial_state() -> PackedInt64Array [tick, progress, completed, stalled_ticks]
//   crusher_step(state: PackedInt64Array, rpm: float, ticks: int)
//       -> PackedInt64Array (new state); EMPTY on invalid state / rpm / ticks. Input is never modified.
//   plant_step(kind: int, a: PackedFloat64Array, b: PackedFloat64Array) -> PackedFloat64Array
//       one step of 0.1 s (genesis/plant.h); EMPTY when the input is invalid.
//       kind 0 flow:   a = 5 per vessel: cap, amount, base, span, leak;
//                      b = 8 per edge: a, b, kind, rate, max, crest, volume, fill
//                      result 2 per vessel: amount, leaked; then 3 per edge: moved, fill, extra
//       kind 1 boiler: a = water, heat, steam, fuel; b = damper open
//                      result water, heat, steam, fuel, burnt, lost, boiled
//       kind 2 fire:   a = fuel, heat; b = has a charge; result fuel, heat, burnt, work, lost
//       kind 4 circuit (genesis/circuit.h): a = nodes, then 8 per branch: a, b, r, x, e re, e im,
//                      most A out, most A in; b = 7 per transformer: a, b, c, d, ratio, r, x
//                      result status; 3 per node: re, im, island; 3 per branch: A re, A im, limited;
//                      2 per transformer: A re, A im at c
//       kind 5 motors and generators (genesis/emachine.h): a = 8 each: kind, volts, watts, rad/s,
//                      efficiency, volts now, Hz now, rad/s now
//                      result 7 each: r, x, e, magnetising x, torque at rest, its fall, Hz made
//       kind 6 train (genesis/train.h): a = mass, m/s, push, fall, grade, hold; b = seconds
//                      result m/s, m/s before friction, m moved, J of the motors, J of friction
//       kind 11 oil or air (genesis/fluid.h): a = air, nodes, tank, dry, seconds, pieces; 2 per node: Pa, m3;
//                      b = 13 per part: kind, a, b, 8 values, in, x
//                      result err, tank, leaked, held; Pa per node; 7 per part: q, v, force, J given, J lost, flags, x
//       kind 7 circuit board, 8 logic, 9 computer, 10 copper on a board: see electronics.h
//   tick_hz() -> int          fixed simulation rate (60)
//   crush_full() -> int       progress units per piece
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <new>

#include "electronics.h"
#include "gdextension_interface.h"

extern "C" {
#include "genesis/circuit.h"
#include "genesis/emachine.h"
#include "genesis/fluid.h"
#include "genesis/mechanics.h"
#include "genesis/network.h"
#include "genesis/plant.h"
#include "genesis/train.h"
}

namespace {

struct Opaque8 {
    alignas(8) unsigned char bytes[8];
};
static_assert(sizeof(Opaque8) == 8, "StringName/String storage must be 8 bytes");

// Packed*Array is 16 bytes in the float_64 build (extension_api.json, Godot 4.7.2).
struct Packed16 {
    alignas(8) unsigned char bytes[16];
};
static_assert(sizeof(Packed16) == 16, "Packed array storage must be 16 bytes");

struct PackedOps {
    GDExtensionVariantType type = GDEXTENSION_VARIANT_TYPE_NIL;
    GDExtensionPtrConstructor ctor = nullptr;
    GDExtensionPtrDestructor dtor = nullptr;
    GDExtensionPtrBuiltInMethod resize = nullptr;
    GDExtensionPtrBuiltInMethod size = nullptr;
    GDExtensionVariantFromTypeConstructorFunc to_variant = nullptr;
    GDExtensionTypeFromVariantConstructorFunc from_variant = nullptr;
};

struct Api {
    GDExtensionInterfaceStringNameNewWithLatin1Chars string_name_new = nullptr;
    GDExtensionInterfaceStringNewWithLatin1Chars string_new = nullptr;
    GDExtensionInterfaceClassdbRegisterExtensionClass6 register_class = nullptr;
    GDExtensionInterfaceClassdbRegisterExtensionClassMethod register_method = nullptr;
    GDExtensionInterfaceClassdbUnregisterExtensionClass unregister_class = nullptr;
    GDExtensionInterfaceVariantGetType variant_get_type = nullptr;
    GDExtensionInterfaceVariantGetPtrDestructor get_destructor = nullptr;
    GDExtensionInterfaceVariantGetPtrConstructor get_constructor = nullptr;
    GDExtensionInterfaceVariantGetPtrBuiltinMethod get_builtin_method = nullptr;
    GDExtensionInterfacePackedFloat64ArrayOperatorIndex f64_index = nullptr;
    GDExtensionInterfacePackedFloat64ArrayOperatorIndexConst f64_index_const = nullptr;
    GDExtensionInterfacePackedInt32ArrayOperatorIndex i32_index = nullptr;
    GDExtensionInterfacePackedInt64ArrayOperatorIndexConst i64_index_const = nullptr;
    GDExtensionInterfacePackedInt64ArrayOperatorIndex i64_index = nullptr;
    GDExtensionVariantFromTypeConstructorFunc int_to_variant = nullptr;
    GDExtensionTypeFromVariantConstructorFunc variant_to_int = nullptr;
    GDExtensionTypeFromVariantConstructorFunc variant_to_float = nullptr;
};

Api g_api;
PackedOps g_f64;
PackedOps g_i32;
PackedOps g_i64;
GDExtensionClassLibraryPtr g_library = nullptr;

Opaque8 g_class_name, g_parent_name, g_empty_name, g_empty_string;
Opaque8 g_n_slot, g_n_nodes, g_n_edges, g_n_inputs, g_n_kind, g_n_input, g_n_state, g_n_rpm, g_n_ticks, g_n_a, g_n_b;
Opaque8 g_m_build, g_m_net_step, g_m_curve, g_m_initial, g_m_step, g_m_hz, g_m_full, g_m_plant;

// ---- Packed array helpers ---------------------------------------------------

int64_t packed_size(const PackedOps &ops, const void *arr)
{
    int64_t out = 0;
    ops.size(const_cast<void *>(arr), nullptr, &out, 0);
    return out;
}

// Constructs an empty array in `out`, then resizes it. Returns false (array stays
// valid and empty) when the resize fails.
bool packed_make(const PackedOps &ops, void *out, int64_t count)
{
    ops.ctor(out, nullptr);
    if (count <= 0) {
        return true;
    }
    int64_t n = count;
    const void *args[1] = {&n};
    int64_t err = -1;
    ops.resize(out, args, &err, 1);
    if (err != 0) {
        ops.dtor(out);
        ops.ctor(out, nullptr);
        return false;
    }
    return true;
}

// ---- Core adapters (shared by the call and ptrcall paths) --------------------

constexpr int64_t kNodeStride = 6, kEdgeStride = 6, kOutStride = 7;
constexpr int64_t kSlots = 4;

// One simulation with the buffers a call needs; allocated on first use, freed at shutdown.
struct Slot {
    mech_net net;
    mech_node_def nodes[MECH_NET_MAX_NODES];
    mech_edge_def edges[MECH_NET_MAX_EDGES];
    double source[MECH_NET_MAX_NODES], load[MECH_NET_MAX_NODES];
    bool built;
};
Slot *g_slots[kSlots] = {};

// A double that must be a small whole number (indices and enums travel as floats).
bool to_index(double v, int32_t *out)
{
    if (!(v >= 0.0 && v <= 1e6)) {
        return false;
    }
    *out = static_cast<int32_t>(v);
    return static_cast<double>(*out) == v;
}

mech_net_status build_slot(int64_t slot, const void *nodes, const void *edges)
{
    if (slot < 0 || slot >= kSlots) {
        return MECH_NET_ERR_SIZE;
    }
    const int64_t nv = packed_size(g_f64, nodes), ev = packed_size(g_f64, edges);
    const int64_t nc = nv / kNodeStride, ec = ev / kEdgeStride;
    if (nv % kNodeStride != 0 || ev % kEdgeStride != 0 || nc > MECH_NET_MAX_NODES ||
        ec > MECH_NET_MAX_EDGES) {
        return MECH_NET_ERR_SIZE;
    }
    if (g_slots[slot] == nullptr) {
        g_slots[slot] = new (std::nothrow) Slot{};
        if (g_slots[slot] == nullptr) {
            return MECH_NET_ERR_NULL;
        }
    }
    Slot &s = *g_slots[slot];
    const double *n = nc > 0 ? g_api.f64_index_const(nodes, 0) : nullptr;
    for (int64_t i = 0; i < nc; ++i, n += kNodeStride) {
        mech_node_def &d = s.nodes[i];
        d = {n[0], n[1], n[2], 0, n[4], n[5]};
        if (!to_index(n[3], &d.source)) {
            return MECH_NET_ERR_NODE;
        }
    }
    const double *e = ec > 0 ? g_api.f64_index_const(edges, 0) : nullptr;
    for (int64_t i = 0; i < ec; ++i, e += kEdgeStride) {
        mech_edge_def &d = s.edges[i];
        d = {0, 0, 0, e[3], e[4], e[5]};
        if (!to_index(e[0], &d.a) || !to_index(e[1], &d.b) || !to_index(e[2], &d.kind)) {
            return MECH_NET_ERR_EDGE;
        }
    }
    const mech_net_status st = mech_net_build(&s.net, s.nodes, static_cast<int32_t>(nc),
                                              s.edges, static_cast<int32_t>(ec));
    s.built = s.built || st == MECH_NET_OK;
    return st;
}

void fill_build(void *out, int64_t slot, const void *nodes, const void *edges)
{
    const mech_net_status st = build_slot(slot, nodes, edges);
    const mech_net *net = st == MECH_NET_OK ? &g_slots[slot]->net : nullptr;
    const int64_t count = net ? net->node_count : 0;
    if (!packed_make(g_i32, out, 2 + 2 * count)) {
        return;
    }
    int32_t *w = g_api.i32_index(out, 0);
    w[0] = static_cast<int32_t>(st);
    w[1] = net ? net->net_count : 0;
    for (int64_t i = 0; i < count; ++i) {
        w[2 + 2 * i] = net->net_of[i];
        w[3 + 2 * i] = net->status[i];
    }
}

void fill_net_step(void *out, int64_t slot, const void *inputs, int64_t ticks)
{
    Slot *s = slot >= 0 && slot < kSlots ? g_slots[slot] : nullptr;
    const int64_t count = s ? s->net.node_count : 0, size = packed_size(g_f64, inputs);
    if (s == nullptr || !s->built || (size != count * 2 && size != count * 3) ||
        ticks < 0 || ticks > MECH_NET_MAX_TICKS) {
        g_f64.ctor(out, nullptr);
        return;
    }
    const double *in = count > 0 ? g_api.f64_index_const(inputs, 0) : nullptr;
    const int64_t stride = count > 0 ? size / count : 2;
    for (int64_t i = 0; i < count; ++i) {
        s->source[i] = in[stride * i];
        s->load[i] = in[stride * i + 1];
        s->net.line_k[i] = stride == 3 ? in[3 * i + 2] : 0.0;
    }
    if (mech_net_step(&s->net, s->source, s->load, static_cast<int32_t>(ticks)) != MECH_NET_OK) {
        g_f64.ctor(out, nullptr);
        return;
    }
    if (!packed_make(g_f64, out, count * kOutStride) || count == 0) {
        return;
    }
    double *w = g_api.f64_index(out, 0);
    for (int64_t i = 0; i < count; ++i, w += kOutStride) {
        const mech_node_out &o = s->net.out[i];
        w[0] = o.omega;
        w[1] = o.angle;
        w[2] = o.torque;
        w[3] = o.demand;
        w[4] = o.source_torque;
        w[5] = o.stalled;
        w[6] = o.slipping;
    }
}

void fill_curve(void *out, int64_t kind, double input)
{
    double v[3] = {0.0, 0.0, 0.0};
    if (kind >= MECH_SOURCE_NONE && kind <= MECH_SOURCE_RIVER && input >= -MECH_MAX_FLOW_M_S &&
        input <= MECH_MAX_FLOW_M_S) {
        mech_source_curve(static_cast<int32_t>(kind), input, &v[0], &v[1], &v[2]);
    }
    if (!packed_make(g_f64, out, 3)) {
        return;
    }
    for (int i = 0; i < 3; ++i) {
        *g_api.f64_index(out, i) = v[i];
    }
}

bool plant_flow(const double *a, int64_t n, const double *b, int64_t m, void *out)
{
    static plant_vessel v[PLANT_MAX_NODES];
    static plant_edge e[PLANT_MAX_EDGES];
    if (n % 5 != 0 || m % 8 != 0 || (n /= 5) > PLANT_MAX_NODES || (m /= 8) > PLANT_MAX_EDGES) {
        return false;
    }
    for (int64_t i = 0; i < n; ++i, a += 5) {
        v[i] = {a[0], a[1], a[2], a[3], a[4], 0.0};
    }
    for (int64_t i = 0; i < m; ++i, b += 8) {
        e[i] = {0, 0, 0, b[3], b[4], b[5], b[6], b[7], 0.0, 0.0};
        if (!to_index(b[0], &e[i].a) || !to_index(b[1], &e[i].b) || !to_index(b[2], &e[i].kind)) {
            return false;
        }
    }
    if (plant_flow_step(v, static_cast<int32_t>(n), e, static_cast<int32_t>(m)) != PLANT_OK ||
        !packed_make(g_f64, out, 2 * n + 3 * m)) {
        return false;
    }
    double *w = n + m > 0 ? g_api.f64_index(out, 0) : nullptr;
    for (int64_t i = 0; i < n; ++i) {
        *w++ = v[i].amount;
        *w++ = v[i].leaked;
    }
    for (int64_t i = 0; i < m; ++i) {
        *w++ = e[i].moved;
        *w++ = e[i].fill;
        *w++ = e[i].extra;
    }
    return true;
}

bool circuit(const double *a, int64_t n, const double *b, int64_t m, void *out)
{
    static circ_node node[CIRC_MAX_NODES];
    static circ_branch w[CIRC_MAX_BRANCHES];
    static circ_trafo t[CIRC_MAX_TRAFOS];
    int32_t nodes = 0;
    if (n < 1 || (n - 1) % 8 != 0 || m % 7 != 0 || !to_index(a[0], &nodes) || nodes < 0 || nodes > CIRC_MAX_NODES ||
        (n = (n - 1) / 8) > CIRC_MAX_BRANCHES || (m /= 7) > CIRC_MAX_TRAFOS) {
        return false;
    }
    ++a;
    for (int64_t i = 0; i < n; ++i, a += 8) {
        w[i] = {0, 0, a[2], a[3], a[4], a[5], a[6], a[7], 0.0, 0.0, 0};
        if (!to_index(a[0], &w[i].a) || !to_index(a[1], &w[i].b)) {
            return false;
        }
    }
    for (int64_t i = 0; i < m; ++i, b += 7) {
        t[i] = {0, 0, 0, 0, b[4], b[5], b[6], 0.0, 0.0};
        if (!to_index(b[0], &t[i].a) || !to_index(b[1], &t[i].b) || !to_index(b[2], &t[i].c) || !to_index(b[3], &t[i].d)) {
            return false;
        }
    }
    const circ_status s = circ_solve(node, nodes, w, static_cast<int32_t>(n), t, static_cast<int32_t>(m));
    if ((s != CIRC_OK && s != CIRC_UNSETTLED) || !packed_make(g_f64, out, 1 + 3 * nodes + 3 * n + 2 * m)) {
        return false;
    }
    double *o = g_api.f64_index(out, 0);
    *o++ = s;
    for (int32_t i = 0; i < nodes; ++i) {
        *o++ = node[i].re;
        *o++ = node[i].im;
        *o++ = node[i].island;
    }
    for (int64_t i = 0; i < n; ++i) {
        *o++ = w[i].i_re;
        *o++ = w[i].i_im;
        *o++ = w[i].limited;
    }
    for (int64_t i = 0; i < m; ++i) {
        *o++ = t[i].i_re;
        *o++ = t[i].i_im;
    }
    return true;
}

bool emachines(const double *a, int64_t n, void *out)
{
    static emach e[MECH_NET_MAX_NODES];
    if (n % 8 != 0 || (n /= 8) > MECH_NET_MAX_NODES) {
        return false;
    }
    for (int64_t i = 0; i < n; ++i, a += 8) {
        e[i] = {0, a[1], a[2], a[3], a[4], a[5], a[6], a[7], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
        if (!to_index(a[0], &e[i].kind) || !emach_step(&e[i])) {
            return false;
        }
    }
    if (!packed_make(g_f64, out, 7 * n)) {
        return false;
    }
    for (int64_t i = 0; i < n; ++i) {
        const double all[7] = {e[i].r, e[i].x, e[i].e, e[i].xm, e[i].t0, e[i].k, e[i].made_hz};
        for (int64_t k = 0; k < 7; ++k) {
            *g_api.f64_index(out, 7 * i + k) = all[k];
        }
    }
    return true;
}

bool plant_vessels_of_fire(int64_t kind, const double *a, const double *b, double scale, void *out)
{
    double r[7];
    if (kind == 1) {
        plant_boiler s = {a[0], a[1], a[2], a[3], 0.0, 0.0, 0.0};
        if (plant_boiler_step(&s, b[0] != 0.0, scale) != PLANT_OK) {
            return false;
        }
        const double all[7] = {s.water, s.heat, s.steam, s.fuel, s.burnt, s.lost, s.boiled};
        for (int i = 0; i < 7; ++i) {
            r[i] = all[i];
        }
    } else {
        plant_fire s = {a[0], a[1], 0.0, 0.0, 0.0};
        if (plant_fire_step(&s, b[0] != 0.0, scale) != PLANT_OK) {
            return false;
        }
        const double all[5] = {s.fuel, s.heat, s.burnt, s.work, s.lost};
        for (int i = 0; i < 5; ++i) {
            r[i] = all[i];
        }
    }
    const int64_t count = kind == 1 ? 7 : 5;
    if (!packed_make(g_f64, out, count)) {
        return false;
    }
    for (int64_t i = 0; i < count; ++i) {
        *g_api.f64_index(out, i) = r[i];
    }
    return true;
}

bool train_moves(const double *a, double dt, void *out)
{
    train t = {a[0], a[1], a[2], a[3], a[4], a[5], 0.0, 0.0, 0.0, 0.0};
    if (!train_step(&t, dt) || !packed_make(g_f64, out, 5)) {
        return false;
    }
    const double all[5] = {t.v, t.drive, t.moved, t.work, t.heat};
    for (int64_t i = 0; i < 5; ++i) {
        *g_api.f64_index(out, i) = all[i];
    }
    return true;
}

bool fluid(const double *a, int64_t n, const double *b, int64_t m, void *out)
{
    static fl_circuit c;
    c = {};
    int32_t pieces = 0;
    if (n < 8 || m % 13 != 0 || m / 13 > FL_MAX_PARTS || !to_index(a[1], &c.nodes) || !to_index(a[5], &pieces) ||
        c.nodes < 1 || c.nodes > FL_MAX_NODES || n != 6 + 2 * c.nodes) {
        return false;
    }
    c.air = a[0] != 0.0;
    c.parts = static_cast<int32_t>(m / 13);
    c.tank = a[2];
    c.dry = a[3];
    for (int32_t i = 0; i < c.nodes; ++i) {
        c.p[i] = a[6 + 2 * i];
        c.vol[i] = a[7 + 2 * i];
    }
    for (int32_t k = 0; k < c.parts; ++k, b += 13) {
        fl_part &e = c.part[k];
        if (!to_index(b[0], &e.kind) || !to_index(b[1], &e.a) || !to_index(b[2], &e.b)) {
            return false;
        }
        std::memcpy(e.p, b + 3, sizeof e.p);
        e.in = b[11];
        e.x = b[12];
    }
    if (!fl_step(&c, a[4], pieces) || !packed_make(g_f64, out, 4 + c.nodes + 7 * c.parts)) {
        return false;
    }
    double *w = g_api.f64_index(out, 0);
    *w++ = c.err;
    *w++ = c.tank;
    *w++ = c.lost;
    *w++ = fl_content(&c);
    for (int32_t i = 0; i < c.nodes; ++i) {
        *w++ = c.p[i];
    }
    for (int32_t k = 0; k < c.parts; ++k) {
        const fl_part &e = c.part[k];
        const double all[7] = {e.q, e.v, e.force, e.work, e.heat, static_cast<double>(e.flags), e.x};
        std::memcpy(w, all, sizeof all);
        w += 7;
    }
    return true;
}

bool electronics(int64_t kind, const double *a, int64_t n, const double *b, int64_t m, void *out)
{
    const double *r = nullptr;
    const int64_t count = kind == 7 ? board_call(a, n, b, m, &r) : kind == 8 ? logic_call(a, n, b, m, &r)
                          : kind == 9 ? computer_call(a, n, b, m, &r) : route_call(a, n, b, m, &r);
    if (count <= 0 || !packed_make(g_f64, out, count)) {
        return false;
    }
    std::memcpy(g_api.f64_index(out, 0), r, static_cast<size_t>(count) * sizeof(double));
    return true;
}

void fill_plant(void *out, int64_t kind, const void *a_arr, const void *b_arr)
{
    const int64_t n = packed_size(g_f64, a_arr), m = packed_size(g_f64, b_arr);
    const double *a = n > 0 ? g_api.f64_index_const(a_arr, 0) : nullptr;
    const double *b = m > 0 ? g_api.f64_index_const(b_arr, 0) : nullptr;
    const double scale = m == 2 ? b[1] : 1.0; // size of a firebox, in small ones
    const bool ok = kind == 0   ? plant_flow(a, n, b, m, out)
                    : kind == 1 ? n == 4 && (m == 1 || m == 2) && plant_vessels_of_fire(kind, a, b, scale, out)
                    : kind == 2 ? n == 2 && (m == 1 || m == 2) && plant_vessels_of_fire(kind, a, b, scale, out)
                    : kind == 4 ? circuit(a, n, b, m, out)
                    : kind == 5 ? m == 0 && emachines(a, n, out)
                    : kind == 6 ? n == 6 && m == 1 && train_moves(a, b[0], out)
                    : kind == 11 ? fluid(a, n, b, m, out)
                                : kind >= 7 && kind <= 10 && electronics(kind, a, n, b, m, out);
    if (!ok) {
        g_f64.ctor(out, nullptr);
    }
}

void write_state(void *out, const mech_crusher &c)
{
    if (!packed_make(g_i64, out, 4)) {
        return;
    }
    *g_api.i64_index(out, 0) = c.tick;
    *g_api.i64_index(out, 1) = c.progress;
    *g_api.i64_index(out, 2) = c.completed;
    *g_api.i64_index(out, 3) = c.stalled_ticks;
}

void fill_initial(void *out)
{
    write_state(out, mech_crusher{0, 0, 0, 0});
}

void fill_step(void *out, const void *state_arr, double rpm, int64_t ticks)
{
    if (packed_size(g_i64, state_arr) != 4) {
        g_i64.ctor(out, nullptr);
        return;
    }
    mech_crusher c{*g_api.i64_index_const(state_arr, 0), *g_api.i64_index_const(state_arr, 1),
                   *g_api.i64_index_const(state_arr, 2), *g_api.i64_index_const(state_arr, 3)};
    if (mech_crusher_check(&c) != MECH_OK || mech_crusher_step(&c, rpm, ticks) != MECH_OK) {
        g_i64.ctor(out, nullptr);
        return;
    }
    write_state(out, c);
}

// ---- Variant helpers --------------------------------------------------------

bool check_args(const GDExtensionConstVariantPtr *args, GDExtensionInt count,
                const GDExtensionVariantType *types, int expected, GDExtensionCallError *err)
{
    if (count < expected) {
        err->error = GDEXTENSION_CALL_ERROR_TOO_FEW_ARGUMENTS;
        err->argument = expected;
        err->expected = expected;
        return false;
    }
    if (count > expected) {
        err->error = GDEXTENSION_CALL_ERROR_TOO_MANY_ARGUMENTS;
        err->argument = expected;
        err->expected = expected;
        return false;
    }
    for (int i = 0; i < expected; ++i) {
        const GDExtensionVariantType got = g_api.variant_get_type(args[i]);
        const bool int_for_float =
            types[i] == GDEXTENSION_VARIANT_TYPE_FLOAT && got == GDEXTENSION_VARIANT_TYPE_INT;
        if (got != types[i] && !int_for_float) {
            err->error = GDEXTENSION_CALL_ERROR_INVALID_ARGUMENT;
            err->argument = i;
            err->expected = static_cast<int32_t>(types[i]);
            return false;
        }
    }
    err->error = GDEXTENSION_CALL_OK;
    return true;
}

int64_t v_int(GDExtensionConstVariantPtr v)
{
    int64_t out = 0;
    g_api.variant_to_int(&out, const_cast<void *>(v));
    return out;
}

double v_float(GDExtensionConstVariantPtr v)
{
    double out = 0.0;
    g_api.variant_to_float(&out, const_cast<void *>(v));
    return out;
}

// Owns a packed array decoded from a Variant for the duration of one call.
struct PackedArg {
    const PackedOps &ops;
    Packed16 storage;
    PackedArg(const PackedOps &o, GDExtensionConstVariantPtr v) : ops(o), storage{}
    {
        ops.from_variant(&storage, const_cast<void *>(v));
    }
    ~PackedArg() { ops.dtor(&storage); }
    PackedArg(const PackedArg &) = delete;
    PackedArg &operator=(const PackedArg &) = delete;
};

// Builds a result in a temporary, moves it into the return Variant, destroys it.
template <class Fill>
void return_packed(const PackedOps &ops, GDExtensionVariantPtr ret, Fill fill)
{
    Packed16 tmp{};
    fill(&tmp);
    ops.to_variant(ret, &tmp);
    ops.dtor(&tmp);
}

constexpr GDExtensionVariantType T_INT = GDEXTENSION_VARIANT_TYPE_INT;
constexpr GDExtensionVariantType T_FLOAT = GDEXTENSION_VARIANT_TYPE_FLOAT;

// ---- Dynamic (Variant) trampolines -------------------------------------------

constexpr GDExtensionVariantType T_F64 = GDEXTENSION_VARIANT_TYPE_PACKED_FLOAT64_ARRAY;

void call_build(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
                GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType t[3] = {T_INT, T_F64, T_F64};
    if (!check_args(a, n, t, 3, err)) {
        return;
    }
    PackedArg nodes(g_f64, a[1]), edges(g_f64, a[2]);
    return_packed(g_i32, ret, [&](void *out) {
        fill_build(out, v_int(a[0]), &nodes.storage, &edges.storage);
    });
}

void call_net_step(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
                   GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType t[3] = {T_INT, T_F64, T_INT};
    if (!check_args(a, n, t, 3, err)) {
        return;
    }
    PackedArg inputs(g_f64, a[1]);
    return_packed(g_f64, ret, [&](void *out) {
        fill_net_step(out, v_int(a[0]), &inputs.storage, v_int(a[2]));
    });
}

void call_plant(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
                GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType t[3] = {T_INT, T_F64, T_F64};
    if (!check_args(a, n, t, 3, err)) {
        return;
    }
    PackedArg left(g_f64, a[1]), right(g_f64, a[2]);
    return_packed(g_f64, ret, [&](void *out) {
        fill_plant(out, v_int(a[0]), &left.storage, &right.storage);
    });
}

void call_curve(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
                GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType t[2] = {T_INT, T_FLOAT};
    if (!check_args(a, n, t, 2, err)) {
        return;
    }
    return_packed(g_f64, ret, [&](void *out) { fill_curve(out, v_int(a[0]), v_float(a[1])); });
}

void call_initial(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
                  GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    if (!check_args(a, n, nullptr, 0, err)) {
        return;
    }
    return_packed(g_i64, ret, [&](void *out) { fill_initial(out); });
}

void call_step(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
               GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType t[3] = {GDEXTENSION_VARIANT_TYPE_PACKED_INT64_ARRAY,
                                                T_FLOAT, T_INT};
    if (!check_args(a, n, t, 3, err)) {
        return;
    }
    PackedArg state(g_i64, a[0]);
    return_packed(g_i64, ret, [&](void *out) {
        fill_step(out, &state.storage, v_float(a[1]), v_int(a[2]));
    });
}

void call_hz(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
             GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    if (!check_args(a, n, nullptr, 0, err)) {
        return;
    }
    int64_t v = MECH_TICK_HZ;
    g_api.int_to_variant(ret, &v);
}

void call_full(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
               GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    if (!check_args(a, n, nullptr, 0, err)) {
        return;
    }
    int64_t v = MECH_CRUSH_FULL;
    g_api.int_to_variant(ret, &v);
}

// ---- Typed (ptrcall) trampolines ----------------------------------------------

template <class T>
T arg_as(const GDExtensionConstTypePtr *a, int i)
{
    return *static_cast<const T *>(a[i]);
}

void ptr_build(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *a,
               GDExtensionTypePtr ret)
{
    fill_build(ret, arg_as<int64_t>(a, 0), a[1], a[2]);
}

void ptr_net_step(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *a,
                  GDExtensionTypePtr ret)
{
    fill_net_step(ret, arg_as<int64_t>(a, 0), a[1], arg_as<int64_t>(a, 2));
}

void ptr_plant(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *a,
               GDExtensionTypePtr ret)
{
    fill_plant(ret, arg_as<int64_t>(a, 0), a[1], a[2]);
}

void ptr_curve(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *a,
               GDExtensionTypePtr ret)
{
    fill_curve(ret, arg_as<int64_t>(a, 0), arg_as<double>(a, 1));
}

void ptr_initial(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *,
                 GDExtensionTypePtr ret)
{
    fill_initial(ret);
}

void ptr_step(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *a,
              GDExtensionTypePtr ret)
{
    fill_step(ret, a[0], arg_as<double>(a, 1), arg_as<int64_t>(a, 2));
}

void ptr_hz(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *,
            GDExtensionTypePtr ret)
{
    *static_cast<int64_t *>(ret) = MECH_TICK_HZ;
}

void ptr_full(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *,
              GDExtensionTypePtr ret)
{
    *static_cast<int64_t *>(ret) = MECH_CRUSH_FULL;
}

void free_instance(void *, GDExtensionClassInstancePtr)
{
    // Abstract, static-only class: the engine never creates instances.
}

GDExtensionClassCallVirtual get_virtual(void *, GDExtensionConstStringNamePtr, uint32_t)
{
    return nullptr;
}

// ---- Registration -----------------------------------------------------------

GDExtensionPropertyInfo make_info(GDExtensionVariantType type, Opaque8 *name)
{
    GDExtensionPropertyInfo info{};
    info.type = type;
    info.name = name;
    info.class_name = &g_empty_name;
    info.hint = 0;
    info.hint_string = &g_empty_string;
    info.usage = 6; // PROPERTY_USAGE_DEFAULT
    return info;
}

constexpr GDExtensionClassMethodArgumentMetadata M_NONE = GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE;
constexpr GDExtensionClassMethodArgumentMetadata M_I64 = GDEXTENSION_METHOD_ARGUMENT_METADATA_INT_IS_INT64;
constexpr GDExtensionClassMethodArgumentMetadata M_F64 = GDEXTENSION_METHOD_ARGUMENT_METADATA_REAL_IS_DOUBLE;

void reg(Opaque8 *name, GDExtensionClassMethodCall call, GDExtensionClassMethodPtrCall ptr,
         GDExtensionVariantType ret_type, GDExtensionClassMethodArgumentMetadata ret_meta,
         GDExtensionPropertyInfo *args, GDExtensionClassMethodArgumentMetadata *meta,
         uint32_t count)
{
    GDExtensionPropertyInfo ret_info = make_info(ret_type, &g_empty_name);
    GDExtensionClassMethodInfo m{};
    m.name = name;
    m.call_func = call;
    m.ptrcall_func = ptr;
    m.method_flags = GDEXTENSION_METHOD_FLAG_NORMAL | GDEXTENSION_METHOD_FLAG_STATIC;
    m.has_return_value = 1;
    m.return_value_info = &ret_info;
    m.return_value_metadata = ret_meta;
    m.argument_count = count;
    m.arguments_info = args;
    m.arguments_metadata = meta;
    g_api.register_method(g_library, &g_class_name, &m);
}

void register_all()
{
    GDExtensionClassCreationInfo6 info{};
    info.is_abstract = 1;
    info.is_exposed = 1;
    info.free_instance_func = free_instance;
    info.get_virtual_func = get_virtual;
    g_api.register_class(g_library, &g_class_name, &g_parent_name, &info);

    GDExtensionPropertyInfo build[3] = {make_info(T_INT, &g_n_slot), make_info(T_F64, &g_n_nodes),
                                        make_info(T_F64, &g_n_edges)};
    GDExtensionClassMethodArgumentMetadata build_meta[3] = {M_I64, M_NONE, M_NONE};
    GDExtensionPropertyInfo run[3] = {make_info(T_INT, &g_n_slot), make_info(T_F64, &g_n_inputs),
                                      make_info(T_INT, &g_n_ticks)};
    GDExtensionClassMethodArgumentMetadata run_meta[3] = {M_I64, M_NONE, M_I64};
    GDExtensionPropertyInfo curve[2] = {make_info(T_INT, &g_n_kind), make_info(T_FLOAT, &g_n_input)};
    GDExtensionClassMethodArgumentMetadata curve_meta[2] = {M_I64, M_F64};
    GDExtensionPropertyInfo step[3] = {
        make_info(GDEXTENSION_VARIANT_TYPE_PACKED_INT64_ARRAY, &g_n_state),
        make_info(T_FLOAT, &g_n_rpm), make_info(T_INT, &g_n_ticks)};
    GDExtensionClassMethodArgumentMetadata step_meta[3] = {M_NONE, M_F64, M_I64};

    reg(&g_m_build, call_build, ptr_build, GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY, M_NONE,
        build, build_meta, 3);
    reg(&g_m_net_step, call_net_step, ptr_net_step, T_F64, M_NONE, run, run_meta, 3);
    GDExtensionPropertyInfo plant[3] = {make_info(T_INT, &g_n_kind), make_info(T_F64, &g_n_a),
                                        make_info(T_F64, &g_n_b)};
    reg(&g_m_plant, call_plant, ptr_plant, T_F64, M_NONE, plant, build_meta, 3);
    reg(&g_m_curve, call_curve, ptr_curve, T_F64, M_NONE, curve, curve_meta, 2);
    reg(&g_m_initial, call_initial, ptr_initial, GDEXTENSION_VARIANT_TYPE_PACKED_INT64_ARRAY,
        M_NONE, nullptr, nullptr, 0);
    reg(&g_m_step, call_step, ptr_step, GDEXTENSION_VARIANT_TYPE_PACKED_INT64_ARRAY, M_NONE, step,
        step_meta, 3);
    reg(&g_m_hz, call_hz, ptr_hz, T_INT, M_I64, nullptr, nullptr, 0);
    reg(&g_m_full, call_full, ptr_full, T_INT, M_I64, nullptr, nullptr, 0);
}

void on_initialize(void *, GDExtensionInitializationLevel level)
{
    if (level == GDEXTENSION_INITIALIZATION_SCENE) {
        register_all();
    }
}

void on_deinitialize(void *, GDExtensionInitializationLevel level)
{
    if (level == GDEXTENSION_INITIALIZATION_SCENE) {
        g_api.unregister_class(g_library, &g_class_name);
        for (Slot *&s : g_slots) {
            delete s;
            s = nullptr;
        }
        GDExtensionPtrDestructor destroy_string = g_api.get_destructor(GDEXTENSION_VARIANT_TYPE_STRING);
        if (destroy_string != nullptr) {
            destroy_string(&g_empty_string);
        }
    }
}

template <class F>
F proc(GDExtensionInterfaceGetProcAddress get_proc, const char *name)
{
    return reinterpret_cast<F>(get_proc(name));
}

bool setup_packed(PackedOps &ops, GDExtensionVariantType type, Opaque8 &size_name,
                  Opaque8 &resize_name,
                  GDExtensionInterfaceGetVariantFromTypeConstructor get_from,
                  GDExtensionInterfaceGetVariantToTypeConstructor get_to)
{
    ops.type = type;
    ops.ctor = g_api.get_constructor(type, 0);
    ops.dtor = g_api.get_destructor(type);
    ops.size = g_api.get_builtin_method(type, &size_name, 3173160232LL);
    ops.resize = g_api.get_builtin_method(type, &resize_name, 848867239LL);
    ops.to_variant = get_from(type);
    ops.from_variant = get_to(type);
    return ops.ctor && ops.dtor && ops.size && ops.resize && ops.to_variant && ops.from_variant;
}

} // namespace

extern "C" __declspec(dllexport) GDExtensionBool mechanical_bridge_init(
    GDExtensionInterfaceGetProcAddress get_proc, GDExtensionClassLibraryPtr library,
    GDExtensionInitialization *init)
{
    if (get_proc == nullptr || library == nullptr || init == nullptr) {
        return 0;
    }
    g_library = library;

    g_api.string_name_new = proc<GDExtensionInterfaceStringNameNewWithLatin1Chars>(get_proc, "string_name_new_with_latin1_chars");
    g_api.string_new = proc<GDExtensionInterfaceStringNewWithLatin1Chars>(get_proc, "string_new_with_latin1_chars");
    g_api.register_class = proc<GDExtensionInterfaceClassdbRegisterExtensionClass6>(get_proc, "classdb_register_extension_class6");
    g_api.register_method = proc<GDExtensionInterfaceClassdbRegisterExtensionClassMethod>(get_proc, "classdb_register_extension_class_method");
    g_api.unregister_class = proc<GDExtensionInterfaceClassdbUnregisterExtensionClass>(get_proc, "classdb_unregister_extension_class");
    g_api.variant_get_type = proc<GDExtensionInterfaceVariantGetType>(get_proc, "variant_get_type");
    g_api.get_destructor = proc<GDExtensionInterfaceVariantGetPtrDestructor>(get_proc, "variant_get_ptr_destructor");
    g_api.get_constructor = proc<GDExtensionInterfaceVariantGetPtrConstructor>(get_proc, "variant_get_ptr_constructor");
    g_api.get_builtin_method = proc<GDExtensionInterfaceVariantGetPtrBuiltinMethod>(get_proc, "variant_get_ptr_builtin_method");
    g_api.f64_index = proc<GDExtensionInterfacePackedFloat64ArrayOperatorIndex>(get_proc, "packed_float64_array_operator_index");
    g_api.f64_index_const = proc<GDExtensionInterfacePackedFloat64ArrayOperatorIndexConst>(get_proc, "packed_float64_array_operator_index_const");
    g_api.i32_index = proc<GDExtensionInterfacePackedInt32ArrayOperatorIndex>(get_proc, "packed_int32_array_operator_index");
    g_api.i64_index = proc<GDExtensionInterfacePackedInt64ArrayOperatorIndex>(get_proc, "packed_int64_array_operator_index");
    g_api.i64_index_const = proc<GDExtensionInterfacePackedInt64ArrayOperatorIndexConst>(get_proc, "packed_int64_array_operator_index_const");
    auto get_from = proc<GDExtensionInterfaceGetVariantFromTypeConstructor>(get_proc, "get_variant_from_type_constructor");
    auto get_to = proc<GDExtensionInterfaceGetVariantToTypeConstructor>(get_proc, "get_variant_to_type_constructor");

    if (!g_api.string_name_new || !g_api.string_new || !g_api.register_class ||
        !g_api.register_method || !g_api.unregister_class || !g_api.variant_get_type ||
        !g_api.get_destructor || !g_api.get_constructor || !g_api.get_builtin_method ||
        !g_api.f64_index || !g_api.i32_index || !g_api.f64_index_const || !g_api.i64_index ||
        !g_api.i64_index_const || !get_from || !get_to) {
        return 0;
    }

    g_api.int_to_variant = get_from(GDEXTENSION_VARIANT_TYPE_INT);
    g_api.variant_to_int = get_to(GDEXTENSION_VARIANT_TYPE_INT);
    g_api.variant_to_float = get_to(GDEXTENSION_VARIANT_TYPE_FLOAT);
    if (!g_api.int_to_variant || !g_api.variant_to_int ||
        !g_api.variant_to_float) {
        return 0;
    }

    Opaque8 size_name, resize_name;
    g_api.string_name_new(&size_name, "size", 1);
    g_api.string_name_new(&resize_name, "resize", 1);
    if (!setup_packed(g_f64, GDEXTENSION_VARIANT_TYPE_PACKED_FLOAT64_ARRAY, size_name, resize_name, get_from, get_to) ||
        !setup_packed(g_i32, GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY, size_name, resize_name, get_from, get_to) ||
        !setup_packed(g_i64, GDEXTENSION_VARIANT_TYPE_PACKED_INT64_ARRAY, size_name, resize_name, get_from, get_to)) {
        return 0;
    }

    struct Name { Opaque8 *slot; const char *text; };
    const Name names[] = {
        {&g_class_name, "MechanicalBridge"}, {&g_parent_name, "Object"}, {&g_empty_name, ""},
        {&g_n_slot, "slot"}, {&g_n_nodes, "nodes"}, {&g_n_edges, "edges"}, {&g_n_inputs, "inputs"},
        {&g_n_kind, "kind"}, {&g_n_input, "input"}, {&g_n_state, "state"},
        {&g_n_rpm, "rpm"}, {&g_n_ticks, "ticks"}, {&g_n_a, "a"}, {&g_n_b, "b"},
        {&g_m_build, "net_build"}, {&g_m_net_step, "net_step"}, {&g_m_curve, "source_curve"},
        {&g_m_initial, "crusher_initial_state"}, {&g_m_step, "crusher_step"},
        {&g_m_hz, "tick_hz"}, {&g_m_full, "crush_full"}, {&g_m_plant, "plant_step"},
    };
    for (const Name &n : names) {
        g_api.string_name_new(n.slot, n.text, 1);
    }
    g_api.string_new(&g_empty_string, "");

    init->minimum_initialization_level = GDEXTENSION_INITIALIZATION_SCENE;
    init->userdata = nullptr;
    init->initialize = on_initialize;
    init->deinitialize = on_deinitialize;
    return 1;
}
