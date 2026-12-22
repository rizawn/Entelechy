// val_bridge.cpp - minimal GDExtension bridge (VAL-F, Forge).
//
// Validation artefact, not production. It registers one abstract, static-only
// class `LogicBridge` through the raw GDExtension C interface (no godot-cpp:
// godot-cpp is not available locally). Every result is computed by the C17
// logic library (logic.h); this file only converts Variants and forwards.
//
//   LogicBridge.gate_count() -> int
//   LogicBridge.eval(gate: int, a: bool, b: bool) -> int   (0, 1, or -1 invalid gate)
//   LogicBridge.truth_mask(gate: int) -> int               (4-bit mask, -1 invalid gate)
//
// Gate ids follow logic.h declaration order:
//   0 AND, 1 OR, 2 NOT, 3 XOR, 4 NAND, 5 NOR, 6 XNOR.
// truth_mask bit i holds the output for inputs a = (i >> 1) & 1, b = i & 1.
// NOT ignores b.
#include <cstddef>
#include <cstdint>

#include "gdextension_interface.h"

extern "C" {
#include "logic.h"
}

namespace {

constexpr int64_t kGateCount = 7;

// Opaque engine value storage. StringName and String are one pointer wide in
// the double-precision-independent 64-bit layout (extension_api.json sizes).
struct Opaque8 {
    alignas(8) unsigned char bytes[8];
};
static_assert(sizeof(Opaque8) == 8, "opaque storage must be 8 bytes");

struct Api {
    GDExtensionInterfaceStringNameNewWithLatin1Chars string_name_new = nullptr;
    GDExtensionInterfaceStringNewWithLatin1Chars string_new = nullptr;
    GDExtensionInterfaceClassdbRegisterExtensionClass6 register_class = nullptr;
    GDExtensionInterfaceClassdbRegisterExtensionClassMethod register_method = nullptr;
    GDExtensionInterfaceClassdbUnregisterExtensionClass unregister_class = nullptr;
    GDExtensionInterfaceVariantGetType variant_get_type = nullptr;
    GDExtensionInterfaceVariantGetPtrDestructor get_destructor = nullptr;
    GDExtensionVariantFromTypeConstructorFunc int_to_variant = nullptr;
    GDExtensionTypeFromVariantConstructorFunc variant_to_int = nullptr;
    GDExtensionTypeFromVariantConstructorFunc variant_to_bool = nullptr;
};

Api g_api;
GDExtensionClassLibraryPtr g_library = nullptr;

Opaque8 g_class_name;
Opaque8 g_parent_name;
Opaque8 g_empty_name;
Opaque8 g_empty_string;
Opaque8 g_name_gate;
Opaque8 g_name_a;
Opaque8 g_name_b;
Opaque8 g_name_eval;
Opaque8 g_name_mask;
Opaque8 g_name_count;

// ---- C17 core access ------------------------------------------------------

int64_t core_eval(int64_t gate, bool a, bool b)
{
    switch (gate) {
    case 0: return logic_and(a, b) ? 1 : 0;
    case 1: return logic_or(a, b) ? 1 : 0;
    case 2: return logic_not(a) ? 1 : 0;
    case 3: return logic_xor(a, b) ? 1 : 0;
    case 4: return logic_nand(a, b) ? 1 : 0;
    case 5: return logic_nor(a, b) ? 1 : 0;
    case 6: return logic_xnor(a, b) ? 1 : 0;
    default: return -1;
    }
}

int64_t core_truth_mask(int64_t gate)
{
    if (gate < 0 || gate >= kGateCount) {
        return -1;
    }
    int64_t mask = 0;
    for (int64_t i = 0; i < 4; ++i) {
        const bool a = ((i >> 1) & 1) != 0;
        const bool b = (i & 1) != 0;
        mask |= core_eval(gate, a, b) << i;
    }
    return mask;
}

// ---- Variant helpers --------------------------------------------------------

bool arg_is(const GDExtensionConstVariantPtr *args, int index, GDExtensionVariantType type)
{
    return g_api.variant_get_type(args[index]) == type;
}

bool check_args(const GDExtensionConstVariantPtr *args, GDExtensionInt count,
                const GDExtensionVariantType *types, int expected, GDExtensionCallError *err)
{
    if (count < expected) {
        err->error = GDEXTENSION_CALL_ERROR_TOO_FEW_ARGUMENTS;
        err->argument = static_cast<int32_t>(expected);
        err->expected = expected;
        return false;
    }
    if (count > expected) {
        err->error = GDEXTENSION_CALL_ERROR_TOO_MANY_ARGUMENTS;
        err->argument = static_cast<int32_t>(expected);
        err->expected = expected;
        return false;
    }
    for (int i = 0; i < expected; ++i) {
        if (!arg_is(args, i, types[i])) {
            err->error = GDEXTENSION_CALL_ERROR_INVALID_ARGUMENT;
            err->argument = i;
            err->expected = static_cast<int32_t>(types[i]);
            return false;
        }
    }
    err->error = GDEXTENSION_CALL_OK;
    return true;
}

int64_t variant_int(GDExtensionConstVariantPtr v)
{
    int64_t out = 0;
    g_api.variant_to_int(&out, const_cast<void *>(v));
    return out;
}

bool variant_bool(GDExtensionConstVariantPtr v)
{
    uint8_t out = 0;
    g_api.variant_to_bool(&out, const_cast<void *>(v));
    return out != 0;
}

void return_int(GDExtensionVariantPtr ret, int64_t value)
{
    g_api.int_to_variant(ret, &value);
}

// ---- Method trampolines: dynamic (Variant) path -----------------------------

void call_gate_count(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *args,
                     GDExtensionInt count, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    if (!check_args(args, count, nullptr, 0, err)) {
        return;
    }
    return_int(ret, kGateCount);
}

void call_truth_mask(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *args,
                     GDExtensionInt count, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType types[1] = {GDEXTENSION_VARIANT_TYPE_INT};
    if (!check_args(args, count, types, 1, err)) {
        return;
    }
    return_int(ret, core_truth_mask(variant_int(args[0])));
}

void call_eval(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *args,
               GDExtensionInt count, GDExtensionVariantPtr ret, GDExtensionCallError *err)
{
    static const GDExtensionVariantType types[3] = {
        GDEXTENSION_VARIANT_TYPE_INT, GDEXTENSION_VARIANT_TYPE_BOOL, GDEXTENSION_VARIANT_TYPE_BOOL};
    if (!check_args(args, count, types, 3, err)) {
        return;
    }
    return_int(ret, core_eval(variant_int(args[0]), variant_bool(args[1]), variant_bool(args[2])));
}

// ---- Method trampolines: typed (ptrcall) path -------------------------------

void ptr_gate_count(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *,
                    GDExtensionTypePtr ret)
{
    *static_cast<int64_t *>(ret) = kGateCount;
}

void ptr_truth_mask(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *args,
                    GDExtensionTypePtr ret)
{
    const int64_t gate = *static_cast<const int64_t *>(args[0]);
    *static_cast<int64_t *>(ret) = core_truth_mask(gate);
}

void ptr_eval(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *args,
              GDExtensionTypePtr ret)
{
    const int64_t gate = *static_cast<const int64_t *>(args[0]);
    const bool a = *static_cast<const uint8_t *>(args[1]) != 0;
    const bool b = *static_cast<const uint8_t *>(args[2]) != 0;
    *static_cast<int64_t *>(ret) = core_eval(gate, a, b);
}

void free_instance(void *, GDExtensionClassInstancePtr)
{
    // Abstract, static-only class: the engine never creates instances.
}

GDExtensionClassCallVirtual get_virtual(void *, GDExtensionConstStringNamePtr, uint32_t)
{
    return nullptr; // no virtual methods
}

// ---- Registration -----------------------------------------------------------

GDExtensionPropertyInfo make_info(GDExtensionVariantType type, Opaque8 *name)
{
    GDExtensionPropertyInfo info{};
    info.type = type;
    info.name = name;
    info.class_name = &g_empty_name;
    info.hint = 0;                      // PROPERTY_HINT_NONE
    info.hint_string = &g_empty_string;
    info.usage = 6;                     // PROPERTY_USAGE_DEFAULT
    return info;
}

void register_method(Opaque8 *name, GDExtensionClassMethodCall call,
                     GDExtensionClassMethodPtrCall ptrcall, GDExtensionPropertyInfo *args,
                     GDExtensionClassMethodArgumentMetadata *arg_meta, uint32_t arg_count)
{
    GDExtensionPropertyInfo ret_info = make_info(GDEXTENSION_VARIANT_TYPE_INT, &g_empty_name);
    GDExtensionClassMethodInfo m{};
    m.name = name;
    m.method_userdata = nullptr;
    m.call_func = call;
    m.ptrcall_func = ptrcall;
    m.method_flags = GDEXTENSION_METHOD_FLAG_NORMAL | GDEXTENSION_METHOD_FLAG_STATIC;
    m.has_return_value = 1;
    m.return_value_info = &ret_info;
    m.return_value_metadata = GDEXTENSION_METHOD_ARGUMENT_METADATA_INT_IS_INT64;
    m.argument_count = arg_count;
    m.arguments_info = args;
    m.arguments_metadata = arg_meta;
    m.default_argument_count = 0;
    m.default_arguments = nullptr;
    g_api.register_method(g_library, &g_class_name, &m);
}

void register_all()
{
    GDExtensionClassCreationInfo6 info{};
    info.is_virtual = 0;
    info.is_abstract = 1;
    info.is_exposed = 1;
    info.is_runtime = 0;
    info.free_instance_func = free_instance;
    info.get_virtual_func = get_virtual;
    g_api.register_class(g_library, &g_class_name, &g_parent_name, &info);

    GDExtensionClassMethodArgumentMetadata meta_int[1] = {
        GDEXTENSION_METHOD_ARGUMENT_METADATA_INT_IS_INT64};
    GDExtensionClassMethodArgumentMetadata meta_eval[3] = {
        GDEXTENSION_METHOD_ARGUMENT_METADATA_INT_IS_INT64,
        GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE, GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE};

    GDExtensionPropertyInfo gate_arg[1] = {make_info(GDEXTENSION_VARIANT_TYPE_INT, &g_name_gate)};
    GDExtensionPropertyInfo eval_args[3] = {make_info(GDEXTENSION_VARIANT_TYPE_INT, &g_name_gate),
                                            make_info(GDEXTENSION_VARIANT_TYPE_BOOL, &g_name_a),
                                            make_info(GDEXTENSION_VARIANT_TYPE_BOOL, &g_name_b)};

    register_method(&g_name_count, call_gate_count, ptr_gate_count, nullptr, nullptr, 0);
    register_method(&g_name_mask, call_truth_mask, ptr_truth_mask, gate_arg, meta_int, 1);
    register_method(&g_name_eval, call_eval, ptr_eval, eval_args, meta_eval, 3);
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

} // namespace

extern "C" __declspec(dllexport) GDExtensionBool val_bridge_init(
    GDExtensionInterfaceGetProcAddress get_proc, GDExtensionClassLibraryPtr library,
    GDExtensionInitialization *init)
{
    if (get_proc == nullptr || library == nullptr || init == nullptr) {
        return 0;
    }
    g_library = library;

    g_api.string_name_new =
        reinterpret_cast<GDExtensionInterfaceStringNameNewWithLatin1Chars>(get_proc("string_name_new_with_latin1_chars"));
    g_api.string_new =
        reinterpret_cast<GDExtensionInterfaceStringNewWithLatin1Chars>(get_proc("string_new_with_latin1_chars"));
    g_api.register_class =
        reinterpret_cast<GDExtensionInterfaceClassdbRegisterExtensionClass6>(get_proc("classdb_register_extension_class6"));
    g_api.register_method =
        reinterpret_cast<GDExtensionInterfaceClassdbRegisterExtensionClassMethod>(get_proc("classdb_register_extension_class_method"));
    g_api.unregister_class =
        reinterpret_cast<GDExtensionInterfaceClassdbUnregisterExtensionClass>(get_proc("classdb_unregister_extension_class"));
    g_api.variant_get_type =
        reinterpret_cast<GDExtensionInterfaceVariantGetType>(get_proc("variant_get_type"));
    g_api.get_destructor =
        reinterpret_cast<GDExtensionInterfaceVariantGetPtrDestructor>(get_proc("variant_get_ptr_destructor"));

    auto get_from = reinterpret_cast<GDExtensionInterfaceGetVariantFromTypeConstructor>(
        get_proc("get_variant_from_type_constructor"));
    auto get_to = reinterpret_cast<GDExtensionInterfaceGetVariantToTypeConstructor>(
        get_proc("get_variant_to_type_constructor"));

    if (g_api.string_name_new == nullptr || g_api.string_new == nullptr ||
        g_api.register_class == nullptr || g_api.register_method == nullptr ||
        g_api.unregister_class == nullptr || g_api.variant_get_type == nullptr ||
        g_api.get_destructor == nullptr || get_from == nullptr || get_to == nullptr) {
        return 0;
    }

    g_api.int_to_variant = get_from(GDEXTENSION_VARIANT_TYPE_INT);
    g_api.variant_to_int = get_to(GDEXTENSION_VARIANT_TYPE_INT);
    g_api.variant_to_bool = get_to(GDEXTENSION_VARIANT_TYPE_BOOL);
    if (g_api.int_to_variant == nullptr || g_api.variant_to_int == nullptr ||
        g_api.variant_to_bool == nullptr) {
        return 0;
    }

    g_api.string_name_new(&g_class_name, "LogicBridge", 1);
    g_api.string_name_new(&g_parent_name, "Object", 1);
    g_api.string_name_new(&g_empty_name, "", 1);
    g_api.string_name_new(&g_name_gate, "gate", 1);
    g_api.string_name_new(&g_name_a, "a", 1);
    g_api.string_name_new(&g_name_b, "b", 1);
    g_api.string_name_new(&g_name_eval, "eval", 1);
    g_api.string_name_new(&g_name_mask, "truth_mask", 1);
    g_api.string_name_new(&g_name_count, "gate_count", 1);
    g_api.string_new(&g_empty_string, "");

    init->minimum_initialization_level = GDEXTENSION_INITIALIZATION_SCENE;
    init->userdata = nullptr;
    init->initialize = on_initialize;
    init->deinitialize = on_deinitialize;
    return 1;
}
