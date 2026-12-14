// Lua extension engine: Lua states, runs driven step by step from GML, value conversion, sandbox and limits.
// Everything here runs on GameMaker's main thread (extension calls are synchronous); there are no worker threads.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

namespace luaext {

// Mirrors the LuaError enum of spec.gmidl
enum Err : std::int32_t {
    kOk = 0,
    kInvalidState = -1,
    kSyntax = -2,
    kRuntime = -3,
    kMemory = -4,
    kInstructionLimit = -5,
    kTimeLimit = -6,
    kNotFound = -7,
    kInvalidArgument = -8,
    kBusy = -9,
    kTooDeep = -10,
    kCoroutineDead = -11,
    kUnsupported = -12,
};

// Mirrors LuaStep
enum Step : std::int32_t { kDone = 0, kCallback = 1, kYield = 2, kFailed = 3 };

// Mirrors LuaCoroutineStatus
enum CoStatus : std::int32_t { kCoSuspended = 0, kCoDead = 1, kCoError = 2, kCoRunning = 3, kCoInvalid = -1 };

// Mirrors LuaLib
enum Lib : std::int32_t {
    kLibBase = 1, kLibCoroutine = 2, kLibTable = 4, kLibString = 8, kLibMath = 16, kLibUtf8 = 32,
    kLibOsSafe = 64, kLibOs = 128, kLibIo = 256, kLibDebug = 512, kLibPackage = 1024,
    kLibSafe = 127, kLibAllBits = 2047,
};

// A GML value as the ExtensionCore wire encodes it: the tag byte and a pointer just after it.
struct WireValue {
    std::uint8_t kind = 251;  // GMKind::Undefined
    const std::byte* data = nullptr;
};

std::string Version();

std::int32_t StateCreate(std::int32_t libs, double max_instructions, double max_memory, double max_time_ms, bool console);
std::string TakeConsole(std::int32_t state);
std::int32_t StateDestroy(std::int32_t state);
bool StateExists(std::int32_t state);
std::int32_t StateCount();
void Shutdown();

std::int32_t SetInstructionLimit(std::int32_t state, double instructions);
std::int32_t SetMemoryLimit(std::int32_t state, double bytes);
std::int32_t SetTimeLimit(std::int32_t state, double ms);
double MemoryUsed(std::int32_t state);
double InstructionCount(std::int32_t state);
std::int32_t CollectGarbage(std::int32_t state);

std::int32_t LastError(std::int32_t state);
std::string LastErrorMessage(std::int32_t state);
std::string LastTraceback(std::int32_t state);
std::string Output(std::int32_t state, bool clear);
std::int32_t Fail(std::int32_t state, std::int32_t code, std::string_view message);

std::int32_t SetGlobal(std::int32_t state, std::string_view name, const WireValue& value);
bool GlobalExists(std::int32_t state, std::string_view name);
std::int32_t AddModule(std::int32_t state, std::string_view name, std::string_view source);

std::int32_t CoroutineCreate(std::int32_t state, std::string_view name);
std::int32_t CoroutineStatus(std::int32_t state, std::int32_t co);
std::int32_t CoroutineDestroy(std::int32_t state, std::int32_t co);

std::int32_t Register(std::int32_t state, std::string_view name);
std::int32_t BeginString(std::int32_t state, std::string_view code, std::string_view chunk_name, const WireValue& args);
std::int32_t BeginCall(std::int32_t state, std::string_view name, const WireValue& args);
std::int32_t BeginResume(std::int32_t state, std::int32_t co, const WireValue& args);
std::int32_t BeginGetGlobal(std::int32_t state, std::string_view name);
std::int32_t Continue(std::int32_t state, const WireValue& value, bool failed, std::string_view error_message);
std::int32_t Payload(std::int32_t state, void* out, std::int32_t size);

}  // namespace luaext
