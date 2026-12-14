// Lua extension: the functions declared in spec.gmidl (code_gen/native/LuaInternal_native.h).
// The work is done by the engine (lua_engine.cpp); this file only adapts the generated signatures to it.
#include "GMLua_native.h"
#include "lua_engine.h"

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

namespace {

luaext::WireValue Wire(const GMValue& v)
{
    luaext::WireValue w;
    w.kind = static_cast<std::uint8_t>(v.kind());
    w.data = v.data();
    return w;
}

// No C++ exception may reach GameMaker
template<class R, class F>
R Guard(R fallback, F&& f)
{
    try {
        return f();
    } catch (...) {
        return fallback;
    }
}

constexpr std::int32_t kInternal = luaext::kRuntime;

}  // namespace

std::string lua_version() { return Guard<std::string>("", [] { return luaext::Version(); }); }

bool lua_state_exists(std::int32_t state) { return luaext::StateExists(state); }

std::int32_t lua_state_count() { return luaext::StateCount(); }

void lua_shutdown()
{
    try {
        luaext::Shutdown();
    } catch (...) {
    }
}

std::int32_t __lua_state_create(std::int32_t libs, double max_instructions, double max_memory, double max_time_ms, bool console)
{
    return Guard(kInternal, [&] { return luaext::StateCreate(libs, max_instructions, max_memory, max_time_ms, console); });
}

std::string __lua_take_console(std::int32_t state) { return Guard<std::string>("", [&] { return luaext::TakeConsole(state); }); }

std::int32_t __lua_state_destroy(std::int32_t state)
{
    return Guard(kInternal, [&] { return luaext::StateDestroy(state); });
}

std::int32_t lua_set_instruction_limit(std::int32_t state, double instructions) { return luaext::SetInstructionLimit(state, instructions); }

std::int32_t lua_set_memory_limit(std::int32_t state, double bytes) { return luaext::SetMemoryLimit(state, bytes); }

std::int32_t lua_set_time_limit(std::int32_t state, double milliseconds) { return luaext::SetTimeLimit(state, milliseconds); }

double lua_get_memory_used(std::int32_t state) { return luaext::MemoryUsed(state); }

double lua_get_instruction_count(std::int32_t state) { return luaext::InstructionCount(state); }

std::int32_t lua_collect_garbage(std::int32_t state) { return Guard(kInternal, [&] { return luaext::CollectGarbage(state); }); }

std::int32_t lua_get_error(std::int32_t state) { return luaext::LastError(state); }

std::string lua_get_error_message(std::int32_t state) { return Guard<std::string>("", [&] { return luaext::LastErrorMessage(state); }); }

std::string lua_get_traceback(std::int32_t state) { return Guard<std::string>("", [&] { return luaext::LastTraceback(state); }); }

std::string lua_get_output(std::int32_t state, bool clear) { return Guard<std::string>("", [&] { return luaext::Output(state, clear); }); }

std::int32_t lua_set_global(std::int32_t state, std::string_view name, const GMValue& value)
{
    return Guard(kInternal, [&] { return luaext::SetGlobal(state, name, Wire(value)); });
}

bool lua_global_exists(std::int32_t state, std::string_view name)
{
    return Guard(false, [&] { return luaext::GlobalExists(state, name); });
}

std::int32_t lua_add_module(std::int32_t state, std::string_view name, std::string_view source)
{
    return Guard(kInternal, [&] { return luaext::AddModule(state, name, source); });
}

std::int32_t lua_coroutine_create(std::int32_t state, std::string_view name)
{
    return Guard(kInternal, [&] { return luaext::CoroutineCreate(state, name); });
}

std::int32_t lua_coroutine_status(std::int32_t state, std::int32_t coroutine) { return luaext::CoroutineStatus(state, coroutine); }

std::int32_t lua_coroutine_destroy(std::int32_t state, std::int32_t coroutine)
{
    return Guard(kInternal, [&] { return luaext::CoroutineDestroy(state, coroutine); });
}

std::int32_t __lua_register(std::int32_t state, std::string_view name)
{
    return Guard(kInternal, [&] { return luaext::Register(state, name); });
}

std::int32_t __lua_begin_string(std::int32_t state, std::string_view code, std::string_view chunk_name, const GMValue& args)
{
    return Guard(kInternal, [&] { return luaext::BeginString(state, code, chunk_name, Wire(args)); });
}

std::int32_t __lua_begin_call(std::int32_t state, std::string_view name, const GMValue& args)
{
    return Guard(kInternal, [&] { return luaext::BeginCall(state, name, Wire(args)); });
}

std::int32_t __lua_begin_resume(std::int32_t state, std::int32_t coroutine, const GMValue& args)
{
    return Guard(kInternal, [&] { return luaext::BeginResume(state, coroutine, Wire(args)); });
}

std::int32_t __lua_begin_get_global(std::int32_t state, std::string_view name)
{
    return Guard(kInternal, [&] { return luaext::BeginGetGlobal(state, name); });
}

std::int32_t __lua_continue(std::int32_t state, const GMValue& value, bool failed, std::string_view error_message)
{
    return Guard(kInternal, [&] { return luaext::Continue(state, Wire(value), failed, error_message); });
}

std::int32_t __lua_payload(std::int32_t state, GMBuffer out, std::int32_t size)
{
    return Guard(kInternal, [&] {
        const auto cap = static_cast<std::int32_t>(out.length() < static_cast<std::uint64_t>(size) ? out.length() : static_cast<std::uint64_t>(size));
        return luaext::Payload(state, out.data(), cap);
    });
}

std::int32_t __lua_fail(std::int32_t state, std::int32_t code, std::string_view message)
{
    return Guard(kInternal, [&] { return luaext::Fail(state, code, message); });
}
