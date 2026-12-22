// mechanical_bridge.cpp - GDExtension bridge for the C17 mechanics core (milestone 0.1.5).
//
// Registers one abstract, static-only class `MechanicalBridge` through the raw
// GDExtension C interface (godot-cpp is not available locally). All maths lives
// in genesis/mechanics.h; this file only converts Variants and forwards.
//
// API (all static; see core/include/genesis/mechanics.h for units and model):
//
//   MechanicalBridge.sample(shafts: int, gears: int, load: float, driven: bool)
//       -> PackedFloat64Array [signed rpm, torque N*m, power W]; EMPTY on invalid input.
//   MechanicalBridge.is_stalled(shafts, gears, load, driven) -> bool
//       true only for a valid, driven chain the crank cannot turn. False on invalid input.
//   MechanicalBridge.validate_network(kinds: PackedInt32Array)
//       -> PackedInt32Array [status, shafts, gears, error_index]  (always 4 elements)
//       kinds: 0 crank, 1 shaft, 2 gear, 3 crusher. status 0 = OK, else a negative mech_status.
//   MechanicalBridge.crusher_initial_state() -> PackedInt64Array [tick, progress, completed, stalled_ticks]
//   MechanicalBridge.crusher_step(state: PackedInt64Array, rpm: float, ticks: int)
//       -> PackedInt64Array (new state); EMPTY on invalid state / rpm / ticks. Input is never modified.
//   MechanicalBridge.tick_hz() -> int          fixed simulation rate (60)
//   MechanicalBridge.crush_full() -> int       progress units per ore piece
#include <cstddef>
#include <cstdint>

#include "gdextension_interface.h"

extern "C" {
#include "genesis/mechanics.h"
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
    GDExtensionInterfacePackedInt32ArrayOperatorIndexConst i32_index_const = nullptr;
    GDExtensionInterfacePackedInt32ArrayOperatorIndex i32_index = nullptr;
    GDExtensionInterfacePackedInt64ArrayOperatorIndexConst i64_index_const = nullptr;
    GDExtensionInterfacePackedInt64ArrayOperatorIndex i64_index = nullptr;
    GDExtensionVariantFromTypeConstructorFunc int_to_variant = nullptr;
    GDExtensionVariantFromTypeConstructorFunc bool_to_variant = nullptr;
    GDExtensionTypeFromVariantConstructorFunc variant_to_int = nullptr;
    GDExtensionTypeFromVariantConstructorFunc variant_to_float = nullptr;
    GDExtensionTypeFromVariantConstructorFunc variant_to_bool = nullptr;
};

Api g_api;
PackedOps g_f64;
PackedOps g_i32;
PackedOps g_i64;
GDExtensionClassLibraryPtr g_library = nullptr;

Opaque8 g_class_name, g_parent_name, g_empty_name, g_empty_string;
Opaque8 g_n_shafts, g_n_gears, g_n_load, g_n_driven, g_n_kinds, g_n_state, g_n_rpm, g_n_ticks;
Opaque8 g_m_sample, g_m_stalled, g_m_validate, g_m_initial, g_m_step, g_m_hz, g_m_full;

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

void fill_sample(void *out, int64_t shafts, int64_t gears, double load, bool driven)
{
    mech_sample s;
    if (mech_sample_chain(shafts, gears, load, driven, &s) != MECH_OK) {
        g_f64.ctor(out, nullptr); // empty array = invalid input
        return;
    }
    if (!packed_make(g_f64, out, 3)) {
        return;
    }
    *g_api.f64_index(out, 0) = s.rpm;
    *g_api.f64_index(out, 1) = s.torque_nm;
    *g_api.f64_index(out, 2) = s.power_w;
}

bool core_stalled(int64_t shafts, int64_t gears, double load, bool driven)
{
    mech_sample s;
    return mech_sample_chain(shafts, gears, load, driven, &s) == MECH_OK && s.stalled;
}

void fill_validate(void *out, const void *kinds_arr)
{
    int32_t kinds[MECH_MAX_NETWORK_NODES];
    const int64_t size = packed_size(g_i32, kinds_arr);
    mech_network_info info{0, 0, -1};
    mech_status status;
    if (size > MECH_MAX_NETWORK_NODES) {
        status = MECH_ERR_NODE_COUNT;
    } else {
        for (int64_t i = 0; i < size; ++i) {
            kinds[i] = *g_api.i32_index_const(kinds_arr, i);
        }
        status = mech_validate_network(kinds, size, &info);
    }
    if (!packed_make(g_i32, out, 4)) {
        return;
    }
    *g_api.i32_index(out, 0) = static_cast<int32_t>(status);
    *g_api.i32_index(out, 1) = info.shafts;
    *g_api.i32_index(out, 2) = info.gears;
    *g_api.i32_index(out, 3) = info.error_index;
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

bool v_bool(GDExtensionConstVariantPtr v)
{
    uint8_t out = 0;
    g_api.variant_to_bool(&out, const_cast<void *>(v));
    return out != 0;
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
constexpr GDExtensionVariantType T_BOOL = GDEXTENSION_VARIANT_TYPE_BOOL;

// ---- Dynamic (Variant) trampolines -------------------------------------------

void call_sample(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
                 GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType t[4] = {T_INT, T_INT, T_FLOAT, T_BOOL};
    if (!check_args(a, n, t, 4, err)) {
        return;
    }
    return_packed(g_f64, ret, [&](void *out) {
        fill_sample(out, v_int(a[0]), v_int(a[1]), v_float(a[2]), v_bool(a[3]));
    });
}

void call_is_stalled(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
                     GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType t[4] = {T_INT, T_INT, T_FLOAT, T_BOOL};
    if (!check_args(a, n, t, 4, err)) {
        return;
    }
    const uint8_t r = core_stalled(v_int(a[0]), v_int(a[1]), v_float(a[2]), v_bool(a[3])) ? 1 : 0;
    g_api.bool_to_variant(ret, const_cast<uint8_t *>(&r));
}

void call_validate(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *a,
                   GDExtensionInt n, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType t[1] = {GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY};
    if (!check_args(a, n, t, 1, err)) {
        return;
    }
    PackedArg kinds(g_i32, a[0]);
    return_packed(g_i32, ret, [&](void *out) { fill_validate(out, &kinds.storage); });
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

void ptr_sample(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *a,
                GDExtensionTypePtr ret)
{
    fill_sample(ret, arg_as<int64_t>(a, 0), arg_as<int64_t>(a, 1), arg_as<double>(a, 2),
                arg_as<uint8_t>(a, 3) != 0);
}

void ptr_is_stalled(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *a,
                    GDExtensionTypePtr ret)
{
    *static_cast<uint8_t *>(ret) = core_stalled(arg_as<int64_t>(a, 0), arg_as<int64_t>(a, 1),
                                                arg_as<double>(a, 2), arg_as<uint8_t>(a, 3) != 0)
                                       ? 1
                                       : 0;
}

void ptr_validate(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *a,
                  GDExtensionTypePtr ret)
{
    fill_validate(ret, a[0]);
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

    GDExtensionPropertyInfo chain[4] = {make_info(T_INT, &g_n_shafts), make_info(T_INT, &g_n_gears),
                                        make_info(T_FLOAT, &g_n_load), make_info(T_BOOL, &g_n_driven)};
    GDExtensionClassMethodArgumentMetadata chain_meta[4] = {M_I64, M_I64, M_F64, M_NONE};
    GDExtensionPropertyInfo kinds[1] = {
        make_info(GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY, &g_n_kinds)};
    GDExtensionClassMethodArgumentMetadata kinds_meta[1] = {M_NONE};
    GDExtensionPropertyInfo step[3] = {
        make_info(GDEXTENSION_VARIANT_TYPE_PACKED_INT64_ARRAY, &g_n_state),
        make_info(T_FLOAT, &g_n_rpm), make_info(T_INT, &g_n_ticks)};
    GDExtensionClassMethodArgumentMetadata step_meta[3] = {M_NONE, M_F64, M_I64};

    reg(&g_m_sample, call_sample, ptr_sample, GDEXTENSION_VARIANT_TYPE_PACKED_FLOAT64_ARRAY,
        M_NONE, chain, chain_meta, 4);
    reg(&g_m_stalled, call_is_stalled, ptr_is_stalled, T_BOOL, M_NONE, chain, chain_meta, 4);
    reg(&g_m_validate, call_validate, ptr_validate, GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY,
        M_NONE, kinds, kinds_meta, 1);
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
    g_api.i32_index = proc<GDExtensionInterfacePackedInt32ArrayOperatorIndex>(get_proc, "packed_int32_array_operator_index");
    g_api.i32_index_const = proc<GDExtensionInterfacePackedInt32ArrayOperatorIndexConst>(get_proc, "packed_int32_array_operator_index_const");
    g_api.i64_index = proc<GDExtensionInterfacePackedInt64ArrayOperatorIndex>(get_proc, "packed_int64_array_operator_index");
    g_api.i64_index_const = proc<GDExtensionInterfacePackedInt64ArrayOperatorIndexConst>(get_proc, "packed_int64_array_operator_index_const");
    auto get_from = proc<GDExtensionInterfaceGetVariantFromTypeConstructor>(get_proc, "get_variant_from_type_constructor");
    auto get_to = proc<GDExtensionInterfaceGetVariantToTypeConstructor>(get_proc, "get_variant_to_type_constructor");

    if (!g_api.string_name_new || !g_api.string_new || !g_api.register_class ||
        !g_api.register_method || !g_api.unregister_class || !g_api.variant_get_type ||
        !g_api.get_destructor || !g_api.get_constructor || !g_api.get_builtin_method ||
        !g_api.f64_index || !g_api.i32_index || !g_api.i32_index_const || !g_api.i64_index ||
        !g_api.i64_index_const || !get_from || !get_to) {
        return 0;
    }

    g_api.int_to_variant = get_from(GDEXTENSION_VARIANT_TYPE_INT);
    g_api.bool_to_variant = get_from(GDEXTENSION_VARIANT_TYPE_BOOL);
    g_api.variant_to_int = get_to(GDEXTENSION_VARIANT_TYPE_INT);
    g_api.variant_to_float = get_to(GDEXTENSION_VARIANT_TYPE_FLOAT);
    g_api.variant_to_bool = get_to(GDEXTENSION_VARIANT_TYPE_BOOL);
    if (!g_api.int_to_variant || !g_api.bool_to_variant || !g_api.variant_to_int ||
        !g_api.variant_to_float || !g_api.variant_to_bool) {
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
        {&g_n_shafts, "shafts"}, {&g_n_gears, "gears"}, {&g_n_load, "load"},
        {&g_n_driven, "driven"}, {&g_n_kinds, "kinds"}, {&g_n_state, "state"},
        {&g_n_rpm, "rpm"}, {&g_n_ticks, "ticks"},
        {&g_m_sample, "sample"}, {&g_m_stalled, "is_stalled"}, {&g_m_validate, "validate_network"},
        {&g_m_initial, "crusher_initial_state"}, {&g_m_step, "crusher_step"},
        {&g_m_hz, "tick_hz"}, {&g_m_full, "crush_full"},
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
