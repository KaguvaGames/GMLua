// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMLuaInternal_native.h"
#include "GMLuaInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMLua_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__lua_version()
{
    static std::string __result;
    __result = lua_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__lua_state_exists(double state)
{
    auto&& __result = lua_state_exists(static_cast<std::int32_t>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_state_count()
{
    auto&& __result = lua_state_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_shutdown()
{
    lua_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE____lua_state_create(double libs, double max_instructions, double max_memory, double max_time_ms, double console)
{
    auto&& __result = __lua_state_create(static_cast<std::int32_t>(libs), static_cast<double>(max_instructions), static_cast<double>(max_memory), static_cast<double>(max_time_ms), static_cast<bool>(console));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____lua_take_console(double state)
{
    static std::string __result;
    __result = __lua_take_console(static_cast<std::int32_t>(state));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____lua_state_destroy(double state)
{
    auto&& __result = __lua_state_destroy(static_cast<std::int32_t>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_set_instruction_limit(double state, double instructions)
{
    auto&& __result = lua_set_instruction_limit(static_cast<std::int32_t>(state), static_cast<double>(instructions));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_set_memory_limit(double state, double bytes)
{
    auto&& __result = lua_set_memory_limit(static_cast<std::int32_t>(state), static_cast<double>(bytes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_set_time_limit(double state, double milliseconds)
{
    auto&& __result = lua_set_time_limit(static_cast<std::int32_t>(state), static_cast<double>(milliseconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_get_memory_used(double state)
{
    auto&& __result = lua_get_memory_used(static_cast<std::int32_t>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_get_instruction_count(double state)
{
    auto&& __result = lua_get_instruction_count(static_cast<std::int32_t>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_collect_garbage(double state)
{
    auto&& __result = lua_collect_garbage(static_cast<std::int32_t>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_get_error(double state)
{
    auto&& __result = lua_get_error(static_cast<std::int32_t>(state));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__lua_get_error_message(double state)
{
    static std::string __result;
    __result = lua_get_error_message(static_cast<std::int32_t>(state));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__lua_get_traceback(double state)
{
    static std::string __result;
    __result = lua_get_traceback(static_cast<std::int32_t>(state));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__lua_get_output(double state, double clear)
{
    static std::string __result;
    __result = lua_get_output(static_cast<std::int32_t>(state), static_cast<bool>(clear));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__lua_set_global(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: state, type: Int32
    std::int32_t state = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: value, type: Any
    gm::wire::GMValue value = gm::wire::codec::readValue<gm::wire::GMValue>(__br);

    auto&& __result = lua_set_global(state, name, value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_global_exists(double state, char* name)
{
    auto&& __result = lua_global_exists(static_cast<std::int32_t>(state), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_add_module(double state, char* name, char* source)
{
    auto&& __result = lua_add_module(static_cast<std::int32_t>(state), name, source);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_coroutine_create(double state, char* name)
{
    auto&& __result = lua_coroutine_create(static_cast<std::int32_t>(state), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_coroutine_status(double state, double coroutine)
{
    auto&& __result = lua_coroutine_status(static_cast<std::int32_t>(state), static_cast<std::int32_t>(coroutine));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__lua_coroutine_destroy(double state, double coroutine)
{
    auto&& __result = lua_coroutine_destroy(static_cast<std::int32_t>(state), static_cast<std::int32_t>(coroutine));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____lua_register(double state, char* name)
{
    auto&& __result = __lua_register(static_cast<std::int32_t>(state), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____lua_begin_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: state, type: Int32
    std::int32_t state = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: code, type: String
    std::string_view code = gm::wire::codec::readValue<std::string_view>(__br);

    // field: chunk_name, type: String
    std::string_view chunk_name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: args, type: Any
    gm::wire::GMValue args = gm::wire::codec::readValue<gm::wire::GMValue>(__br);

    auto&& __result = __lua_begin_string(state, code, chunk_name, args);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____lua_begin_call(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: state, type: Int32
    std::int32_t state = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: args, type: Any
    gm::wire::GMValue args = gm::wire::codec::readValue<gm::wire::GMValue>(__br);

    auto&& __result = __lua_begin_call(state, name, args);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____lua_begin_resume(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: state, type: Int32
    std::int32_t state = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: coroutine, type: Int32
    std::int32_t coroutine = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: args, type: Any
    gm::wire::GMValue args = gm::wire::codec::readValue<gm::wire::GMValue>(__br);

    auto&& __result = __lua_begin_resume(state, coroutine, args);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____lua_begin_get_global(double state, char* name)
{
    auto&& __result = __lua_begin_get_global(static_cast<std::int32_t>(state), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____lua_continue(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: state, type: Int32
    std::int32_t state = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: value, type: Any
    gm::wire::GMValue value = gm::wire::codec::readValue<gm::wire::GMValue>(__br);

    // field: failed, type: Bool
    bool failed = gm::wire::codec::readValue<bool>(__br);

    // field: error_message, type: String
    std::string_view error_message = gm::wire::codec::readValue<std::string_view>(__br);

    auto&& __result = __lua_continue(state, value, failed, error_message);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____lua_payload(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: state, type: Int32
    std::int32_t state = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = __lua_payload(state, out, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____lua_fail(double state, double code, char* message)
{
    auto&& __result = __lua_fail(static_cast<std::int32_t>(state), static_cast<std::int32_t>(code), message);
    return static_cast<double>(__result);
}

