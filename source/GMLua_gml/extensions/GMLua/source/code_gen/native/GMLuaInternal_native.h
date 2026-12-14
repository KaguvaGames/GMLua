// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class LuaError : std::int32_t
    {
        Ok = 0,
        InvalidState = -1,
        Syntax = -2,
        Runtime = -3,
        Memory = -4,
        InstructionLimit = -5,
        TimeLimit = -6,
        NotFound = -7,
        InvalidArgument = -8,
        Busy = -9,
        TooDeep = -10,
        CoroutineDead = -11,
        Unsupported = -12
    };

    enum class LuaLib : std::int32_t
    {
        Base = 1,
        Coroutine = 2,
        Table = 4,
        String = 8,
        Math = 16,
        Utf8 = 32,
        OsSafe = 64,
        Os = 128,
        Io = 256,
        Debug = 512,
        Package = 1024,
        Safe = 127,
        All = 1983
    };

    enum class LuaCoroutineStatus : std::int32_t
    {
        Suspended = 0,
        Dead = 1,
        Error = 2,
        Running = 3,
        Invalid = -1
    };

    enum class LuaStep : std::int32_t
    {
        Done = 0,
        Callback = 1,
        Yield = 2,
        Failed = 3
    };

}


namespace gm_structs
{
    struct LuaStateOptions;

    struct LuaStateOptions
    {
        std::optional<std::int32_t> libs;
        std::optional<double> max_instructions;
        std::optional<double> max_memory;
        std::optional<double> max_time_ms;
        std::optional<bool> print_to_console;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::LuaStateOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::LuaStateOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.libs);
        gm::wire::codec::writeValue(_buf, obj.max_instructions);
        gm::wire::codec::writeValue(_buf, obj.max_memory);
        gm::wire::codec::writeValue(_buf, obj.max_time_ms);
        gm::wire::codec::writeValue(_buf, obj.print_to_console);
    }

    template<>
    inline gm_structs::LuaStateOptions readValue<gm_structs::LuaStateOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LuaStateOptions obj;
        obj.libs = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_instructions = gm::wire::codec::readOptional<double>(_buf);
        obj.max_memory = gm::wire::codec::readOptional<double>(_buf);
        obj.max_time_ms = gm::wire::codec::readOptional<double>(_buf);
        obj.print_to_console = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::LuaStateOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

}

std::string lua_version();
bool lua_state_exists(std::int32_t state);
std::int32_t lua_state_count();
void lua_shutdown();
std::int32_t __lua_state_create(std::int32_t libs, double max_instructions, double max_memory, double max_time_ms, bool console);
std::string __lua_take_console(std::int32_t state);
std::int32_t __lua_state_destroy(std::int32_t state);
std::int32_t lua_set_instruction_limit(std::int32_t state, double instructions);
std::int32_t lua_set_memory_limit(std::int32_t state, double bytes);
std::int32_t lua_set_time_limit(std::int32_t state, double milliseconds);
double lua_get_memory_used(std::int32_t state);
double lua_get_instruction_count(std::int32_t state);
std::int32_t lua_collect_garbage(std::int32_t state);
std::int32_t lua_get_error(std::int32_t state);
std::string lua_get_error_message(std::int32_t state);
std::string lua_get_traceback(std::int32_t state);
std::string lua_get_output(std::int32_t state, bool clear);
std::int32_t lua_set_global(std::int32_t state, std::string_view name, const gm::wire::GMValue& value);
bool lua_global_exists(std::int32_t state, std::string_view name);
std::int32_t lua_add_module(std::int32_t state, std::string_view name, std::string_view source);
std::int32_t lua_coroutine_create(std::int32_t state, std::string_view name);
std::int32_t lua_coroutine_status(std::int32_t state, std::int32_t coroutine);
std::int32_t lua_coroutine_destroy(std::int32_t state, std::int32_t coroutine);
std::int32_t __lua_register(std::int32_t state, std::string_view name);
std::int32_t __lua_begin_string(std::int32_t state, std::string_view code, std::string_view chunk_name, const gm::wire::GMValue& args);
std::int32_t __lua_begin_call(std::int32_t state, std::string_view name, const gm::wire::GMValue& args);
std::int32_t __lua_begin_resume(std::int32_t state, std::int32_t coroutine, const gm::wire::GMValue& args);
std::int32_t __lua_begin_get_global(std::int32_t state, std::string_view name);
std::int32_t __lua_continue(std::int32_t state, const gm::wire::GMValue& value, bool failed, std::string_view error_message);
std::int32_t __lua_payload(std::int32_t state, gm::wire::GMBuffer out, std::int32_t size);
std::int32_t __lua_fail(std::int32_t state, std::int32_t code, std::string_view message);
