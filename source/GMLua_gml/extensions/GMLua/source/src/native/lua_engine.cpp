// Lua extension engine. See lua_engine.h.
//
// How a run works (lua_run_string, lua_call, lua_coroutine_resume):
//  - Every run executes on its own Lua thread (a coroutine), started with lua_resume.
//  - A GML function registered with lua_register_function is a C closure that YIELDS [kCallMark, id, args...].
//    The run then stops with Step::kCallback; the GML driver (GMLua_Runtime.gml) calls the GML function and answers
//    with __lua_continue, which resumes the thread with the result. To Lua code the call looks synchronous.
//  - coroutine.resume / coroutine.wrap are wrapped (prelude below) so a callback made inside a user coroutine is
//    passed up to the host the same way.
//  - Limits: a count hook every kHookStep instructions checks the instruction and time limits. When one is hit the
//    hook yields (pcall cannot catch a yield), so a script cannot swallow the limit error.
//  - Lua is compiled as C++: its errors are C++ exceptions. Every entry point that can raise one runs inside
//    Protected() (a lua_pcall of a C function), so nothing escapes to GameMaker.

#include "lua_engine.h"

#include "lua.h"
#include "lauxlib.h"
#include "lualib.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <memory>
#include <unordered_map>

static_assert(LUA_VERSION_NUM == 504, "The Lua extension is pinned to Lua 5.4");
static_assert(LUA_VERSION_RELEASE_NUM == 50408, "The Lua extension is pinned to Lua 5.4.8 (third_party/lua)");

namespace luaext {
namespace {

using Clock = std::chrono::steady_clock;

constexpr int kHookStep = 1000;             // instructions between limit checks
constexpr int kMaxDepth = 64;               // nesting of tables / arrays / structs
constexpr std::size_t kMaxRuns = 32;        // nested runs (callbacks that run Lua that calls back...)
constexpr std::size_t kMaxOutput = 1 << 20; // print() text kept per state
constexpr double kMaxExactInt = 9007199254740992.0;  // 2^53

// Unique addresses used as markers
char kCallMark = 0;  // first value of a callback yield
char kErrMark = 0;   // first value of a resume that answers a callback with an error

// Payload tags (decoded by __lua_read_payload in GMLua_Runtime.gml)
enum : std::uint8_t { kTagNil = 0, kTagFalse = 1, kTagTrue = 2, kTagNumber = 3, kTagInt64 = 4, kTagString = 5,
                      kTagArray = 6, kTagStruct = 7 };

// ExtensionCore wire kinds (GMKind)
enum : std::uint8_t { kWU8 = 1, kWS8 = 2, kWU16 = 3, kWS16 = 4, kWU32 = 5, kWS32 = 6, kWF16 = 7, kWF32 = 8, kWF64 = 9,
                      kWBool = 10, kWString = 11, kWU64 = 12, kWText = 13, kWUndefined = 251, kWPointer = 252,
                      kWArray = 254, kWStruct = 255 };

struct Run {
    lua_State* co = nullptr;
    int ref = LUA_NOREF;      // registry ref of the thread (plain runs); coroutine runs are owned by Coro
    std::int32_t coroutine = 0;
    bool waiting = false;     // stopped on a callback, waiting for __lua_continue
};

struct Coro {
    lua_State* th = nullptr;
    int ref = LUA_NOREF;
    bool failed = false;
};

struct VM {
    std::int32_t id = 0;
    lua_State* L = nullptr;
    std::int32_t libs = kLibSafe;

    std::size_t mem = 0;
    std::size_t mem_limit = 0;
    double max_instructions = 0;
    double max_time_ms = 0;

    double instructions = 0;
    Clock::time_point deadline{};
    std::int32_t limit_hit = 0;  // kInstructionLimit / kTimeLimit during the current run

    std::int32_t err = kOk;
    std::string msg;
    std::string traceback;
    std::string output;
    bool console = false;      // also keep print() text for the debug console (GMLua_Runtime shows it)
    std::string console_text;

    std::vector<Run> runs;
    std::vector<std::uint8_t> payload;

    std::int32_t next_callback = 1;
    std::int32_t next_coroutine = 1;
    std::map<std::int32_t, Coro> coroutines;
    int modules_ref = LUA_NOREF;
    bool cleanup = false;      // ending a failed run: the memory limit is lifted so the cleanup itself cannot fail
};

std::unordered_map<std::int32_t, std::unique_ptr<VM>> g_vms;
std::int32_t g_next_id = 1;

VM* Find(std::int32_t id)
{
    auto it = g_vms.find(id);
    return it == g_vms.end() ? nullptr : it->second.get();
}

VM* GetVM(lua_State* L) { return *static_cast<VM**>(lua_getextraspace(L)); }

void SetOk(VM* vm)
{
    vm->err = kOk;
    vm->msg.clear();
    vm->traceback.clear();
}

std::int32_t SetErr(VM* vm, std::int32_t code, std::string msg, std::string tb = {})
{
    vm->err = code;
    vm->msg = std::move(msg);
    vm->traceback = std::move(tb);
    return code;
}

void AppendOutput(VM* vm, const char* s, std::size_t n)
{
    vm->output.append(s, n);
    if (vm->output.size() > kMaxOutput) vm->output.erase(0, vm->output.size() - kMaxOutput / 2);
    if (vm->console) {
        vm->console_text.append(s, n);
        if (vm->console_text.size() > kMaxOutput) vm->console_text.erase(0, vm->console_text.size() - kMaxOutput / 2);
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Allocation, hook
// ---------------------------------------------------------------------------------------------------------------------

void* Alloc(void* ud, void* ptr, std::size_t osize, std::size_t nsize)
{
    VM* vm = static_cast<VM*>(ud);
    const std::size_t old = ptr ? osize : 0;
    if (nsize == 0) {
        std::free(ptr);
        vm->mem -= old;
        return nullptr;
    }
    if (vm->mem_limit > 0 && !vm->cleanup && nsize > old && vm->mem - old + nsize > vm->mem_limit) return nullptr;
    void* p = std::realloc(ptr, nsize);
    if (p) vm->mem = vm->mem - old + nsize;
    return p;
}

std::string LimitMessage(VM* vm)
{
    char buf[96];
    if (vm->limit_hit == kTimeLimit)
        std::snprintf(buf, sizeof buf, "time limit exceeded (%.0f ms)", vm->max_time_ms);
    else
        std::snprintf(buf, sizeof buf, "instruction limit exceeded (%.0f)", vm->max_instructions);
    return buf;
}

void Hook(lua_State* L, lua_Debug*)
{
    VM* vm = GetVM(L);
    if (vm->runs.empty()) return;  // setup, get/set global, __gc at close: not part of a run
    if (vm->limit_hit == 0) {
        vm->instructions += kHookStep;
        if (vm->max_instructions > 0 && vm->instructions > vm->max_instructions) vm->limit_hit = kInstructionLimit;
        else if (vm->max_time_ms > 0 && Clock::now() > vm->deadline) vm->limit_hit = kTimeLimit;
        else return;
    }
    if (lua_isyieldable(L)) {
        lua_yield(L, 0);  // a yield cannot be caught by pcall: the host ends the run
        return;
    }
    luaL_error(L, "%s", LimitMessage(vm).c_str());
}

// Called by the coroutine.resume wrapper: ends the run when a limit was hit inside a user coroutine
int LimitCheck(lua_State* L)
{
    VM* vm = GetVM(L);
    if (vm->limit_hit != 0) {
        if (lua_isyieldable(L)) return lua_yield(L, 0);
        return luaL_error(L, "%s", LimitMessage(vm).c_str());
    }
    return 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Protected execution
// ---------------------------------------------------------------------------------------------------------------------

template<class F>
int ProtectedTrampoline(lua_State* L)
{
    F* f = static_cast<F*>(lua_touserdata(L, 1));
    lua_settop(L, 0);
    (*f)(L);
    return 0;
}

std::string ErrorText(lua_State* S, int idx)
{
    if (lua_type(S, idx) == LUA_TSTRING || lua_type(S, idx) == LUA_TNUMBER) {
        std::size_t n = 0;
        const char* s = lua_tolstring(S, idx, &n);  // a number on the error slot may be converted: harmless
        return std::string(s, n);
    }
    if (luaL_getmetafield(S, idx, "__tostring") != LUA_TNIL) {
        lua_pop(S, 1);
        return "(error object with __tostring)";
    }
    return std::string("(error object is a ") + luaL_typename(S, idx) + " value)";
}

void EndRun(VM* vm, lua_State* L, bool failed);

// Ends the runs above `keep` (they failed while being started or stepped)
int UnwindTrampoline(lua_State* L)
{
    VM* vm = static_cast<VM*>(lua_touserdata(L, 1));
    const auto keep = static_cast<std::size_t>(lua_tointeger(L, 2));
    while (vm->runs.size() > keep) EndRun(vm, L, true);
    return 0;
}

// Runs f(L) inside lua_pcall on the main thread. Returns false (and records the error) when it raised.
// Runs started inside f that are still on the stack after an error are ended.
template<class F>
bool Protected(VM* vm, F&& f)
{
    using Fn = std::remove_reference_t<F>;
    lua_State* L = vm->L;
    const int top = lua_gettop(L);
    const std::size_t runs_before = vm->runs.size();
    lua_pushcfunction(L, &ProtectedTrampoline<Fn>);
    lua_pushlightuserdata(L, static_cast<void*>(&f));
    const int st = lua_pcall(L, 1, 0, 0);
    if (st != LUA_OK) {
        std::string m = lua_gettop(L) > top ? ErrorText(L, -1) : std::string("internal error");
        lua_settop(L, top);
        if (vm->runs.size() > runs_before) {
            vm->cleanup = true;
            lua_pushcfunction(L, &UnwindTrampoline);
            lua_pushlightuserdata(L, vm);
            lua_pushinteger(L, static_cast<lua_Integer>(runs_before));
            if (lua_pcall(L, 2, 0, 0) != LUA_OK) {
                lua_settop(L, top);
                while (vm->runs.size() > runs_before) vm->runs.pop_back();  // last resort: their threads stay referenced
            }
        }
        vm->cleanup = false;
        SetErr(vm, st == LUA_ERRMEM ? kMemory : kRuntime, std::move(m));
        return false;
    }
    lua_settop(L, top);
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Names: "a.b.c"
// ---------------------------------------------------------------------------------------------------------------------

// Pushes the value at the dotted path (nil when a part is missing)
void PushPath(lua_State* L, std::string_view name)
{
    lua_pushglobaltable(L);
    std::size_t start = 0;
    while (true) {
        const std::size_t dot = name.find('.', start);
        const std::string part(name.substr(start, dot == std::string_view::npos ? std::string_view::npos : dot - start));
        if (!lua_istable(L, -1)) {
            lua_pop(L, 1);
            lua_pushnil(L);
            return;
        }
        lua_getfield(L, -1, part.c_str());
        lua_remove(L, -2);
        if (dot == std::string_view::npos) return;
        start = dot + 1;
    }
}

// Pops the value on top and stores it at the dotted path, creating tables on the way. False when a part is not a table
bool SetPath(lua_State* L, std::string_view name)
{
    const int value = lua_gettop(L);
    lua_pushglobaltable(L);
    std::size_t start = 0;
    while (true) {
        const std::size_t dot = name.find('.', start);
        const std::string part(name.substr(start, dot == std::string_view::npos ? std::string_view::npos : dot - start));
        if (dot == std::string_view::npos) {
            lua_pushvalue(L, value);
            lua_setfield(L, -2, part.c_str());
            lua_settop(L, value - 1);
            return true;
        }
        if (lua_getfield(L, -1, part.c_str()) == LUA_TNIL) {
            lua_pop(L, 1);
            lua_newtable(L);
            lua_pushvalue(L, -1);
            lua_setfield(L, -3, part.c_str());
        }
        if (!lua_istable(L, -1)) {
            lua_settop(L, value - 1);
            return false;
        }
        lua_remove(L, -2);
        start = dot + 1;
    }
}

bool ValidName(std::string_view name)
{
    if (name.empty() || name.front() == '.' || name.back() == '.') return false;
    return name.find("..") == std::string_view::npos;
}

// ---------------------------------------------------------------------------------------------------------------------
// GML wire -> Lua
// ---------------------------------------------------------------------------------------------------------------------

template<class T>
T ReadLe(const std::byte* p)
{
    T v;
    std::memcpy(&v, p, sizeof(T));  // every platform GameMaker targets is little-endian
    return v;
}

void PushNumber(lua_State* S, double d)
{
    if (std::floor(d) == d && std::fabs(d) < kMaxExactInt) lua_pushinteger(S, static_cast<lua_Integer>(d));
    else lua_pushnumber(S, d);
}

struct WireReader {
    bool too_deep = false;
    bool bad = false;

    // Pushes one value; returns the bytes read after the tag
    std::size_t Push(lua_State* S, std::uint8_t kind, const std::byte* p, int depth)
    {
        switch (kind) {
        case kWU8: lua_pushinteger(S, ReadLe<std::uint8_t>(p)); return 1;
        case kWS8: lua_pushinteger(S, ReadLe<std::int8_t>(p)); return 1;
        case kWU16: lua_pushinteger(S, ReadLe<std::uint16_t>(p)); return 2;
        case kWS16: lua_pushinteger(S, ReadLe<std::int16_t>(p)); return 2;
        case kWU32: lua_pushinteger(S, ReadLe<std::uint32_t>(p)); return 4;
        case kWS32: lua_pushinteger(S, ReadLe<std::int32_t>(p)); return 4;
        case kWU64: lua_pushinteger(S, static_cast<lua_Integer>(ReadLe<std::uint64_t>(p))); return 8;
        case kWF32: PushNumber(S, ReadLe<float>(p)); return 4;
        case kWF64: PushNumber(S, ReadLe<double>(p)); return 8;
        case kWBool: lua_pushboolean(S, ReadLe<std::uint8_t>(p) != 0); return 1;
        case kWString:
        case kWText: {
            const std::uint32_t n = ReadLe<std::uint32_t>(p);
            lua_pushlstring(S, reinterpret_cast<const char*>(p + 4), n);
            return 4 + static_cast<std::size_t>(n) + 1;
        }
        case kWUndefined: lua_pushnil(S); return 0;
        case kWPointer:
            lua_pushlightuserdata(S, reinterpret_cast<void*>(static_cast<std::uintptr_t>(ReadLe<std::uint64_t>(p))));
            return 8;
        case kWArray: {
            const std::uint16_t n = ReadLe<std::uint16_t>(p);
            std::size_t off = 2;
            if (depth >= kMaxDepth) { too_deep = true; lua_pushnil(S); return SkipCount(p + off, n, false) + off; }
            luaL_checkstack(S, 3, "value nests too deep");
            lua_createtable(S, n, 0);
            for (std::uint16_t i = 0; i < n && !bad; ++i) {
                const std::uint8_t k = ReadLe<std::uint8_t>(p + off);
                off += 1;
                off += Push(S, k, p + off, depth + 1);
                lua_rawseti(S, -2, static_cast<lua_Integer>(i) + 1);
            }
            return off;
        }
        case kWStruct: {
            const std::uint16_t n = ReadLe<std::uint16_t>(p);
            std::size_t off = 2;
            if (depth >= kMaxDepth) { too_deep = true; lua_pushnil(S); return SkipCount(p + off, n, true) + off; }
            luaL_checkstack(S, 4, "value nests too deep");
            lua_createtable(S, 0, n);
            for (std::uint16_t i = 0; i < n && !bad; ++i) {
                const std::uint8_t kk = ReadLe<std::uint8_t>(p + off);
                off += 1;
                if (kk != kWString && kk != kWText) { bad = true; break; }
                off += Push(S, kk, p + off, depth + 1);
                const std::uint8_t vk = ReadLe<std::uint8_t>(p + off);
                off += 1;
                off += Push(S, vk, p + off, depth + 1);
                lua_rawset(S, -3);
            }
            return off;
        }
        default:
            bad = true;  // F16, typed values, buffers: GML never sends them for a gmval
            lua_pushnil(S);
            return 0;
        }
    }

    // Skips n values (pairs when is_struct) without pushing them
    std::size_t SkipCount(const std::byte* p, std::size_t n, bool is_struct)
    {
        std::size_t off = 0;
        const std::size_t count = is_struct ? n * 2 : n;
        for (std::size_t i = 0; i < count && !bad; ++i) {
            const std::uint8_t k = ReadLe<std::uint8_t>(p + off);
            off += 1 + Skip(k, p + off + 1);
        }
        return off;
    }

    std::size_t Skip(std::uint8_t kind, const std::byte* p)
    {
        switch (kind) {
        case kWU8: case kWS8: case kWBool: return 1;
        case kWU16: case kWS16: return 2;
        case kWU32: case kWS32: case kWF32: return 4;
        case kWU64: case kWF64: case kWPointer: return 8;
        case kWString: case kWText: return 4 + static_cast<std::size_t>(ReadLe<std::uint32_t>(p)) + 1;
        case kWUndefined: return 0;
        case kWArray: return 2 + SkipCount(p + 2, ReadLe<std::uint16_t>(p), false);
        case kWStruct: return 2 + SkipCount(p + 2, ReadLe<std::uint16_t>(p), true);
        default: bad = true; return 0;
        }
    }
};

// Pushes one GML value. Returns kOk, kTooDeep or kInvalidArgument (then nothing is left pushed)
std::int32_t PushValue(lua_State* S, const WireValue& v)
{
    WireReader r;
    const int top = lua_gettop(S);
    if (v.data == nullptr) lua_pushnil(S);
    else r.Push(S, v.kind, v.data, 0);
    if (r.too_deep || r.bad) {
        lua_settop(S, top);
        return r.too_deep ? kTooDeep : kInvalidArgument;
    }
    return kOk;
}

// Pushes the elements of a GML array as separate values (undefined = no values; any other value = one).
// Returns the count, or a negative LuaError.
int PushArgs(lua_State* S, const WireValue& v)
{
    if (v.data == nullptr || v.kind == kWUndefined) return 0;
    if (v.kind != kWArray) {
        const std::int32_t e = PushValue(S, v);
        return e == kOk ? 1 : e;
    }
    WireReader r;
    const int top = lua_gettop(S);
    const std::uint16_t n = ReadLe<std::uint16_t>(v.data);
    luaL_checkstack(S, n + 2, "too many arguments");
    std::size_t off = 2;
    for (std::uint16_t i = 0; i < n && !r.bad; ++i) {
        const std::uint8_t k = ReadLe<std::uint8_t>(v.data + off);
        off += 1;
        off += r.Push(S, k, v.data + off, 1);
    }
    if (r.too_deep || r.bad) {
        lua_settop(S, top);
        return r.too_deep ? kTooDeep : kInvalidArgument;
    }
    return n;
}

// ---------------------------------------------------------------------------------------------------------------------
// Lua -> payload
// ---------------------------------------------------------------------------------------------------------------------

struct Encoder {
    std::vector<std::uint8_t>& out;
    bool too_deep = false;

    void U8(std::uint8_t v) { out.push_back(v); }
    void U32(std::uint32_t v) { const auto* b = reinterpret_cast<const std::uint8_t*>(&v); out.insert(out.end(), b, b + 4); }
    void U64(std::uint64_t v) { const auto* b = reinterpret_cast<const std::uint8_t*>(&v); out.insert(out.end(), b, b + 8); }
    void F64(double v) { const auto* b = reinterpret_cast<const std::uint8_t*>(&v); out.insert(out.end(), b, b + 8); }
    void Str(const char* s, std::size_t n)
    {
        U32(static_cast<std::uint32_t>(n));
        out.insert(out.end(), reinterpret_cast<const std::uint8_t*>(s), reinterpret_cast<const std::uint8_t*>(s) + n);
        U8(0);
    }
    void PatchU32(std::size_t at, std::uint32_t v) { std::memcpy(out.data() + at, &v, 4); }

    void Value(lua_State* S, int idx, int depth)
    {
        idx = lua_absindex(S, idx);
        switch (lua_type(S, idx)) {
        case LUA_TBOOLEAN: U8(lua_toboolean(S, idx) ? kTagTrue : kTagFalse); return;
        case LUA_TNUMBER:
            if (lua_isinteger(S, idx)) {
                const lua_Integer i = lua_tointeger(S, idx);
                if (static_cast<double>(i) < kMaxExactInt && static_cast<double>(i) > -kMaxExactInt) {
                    U8(kTagNumber);
                    F64(static_cast<double>(i));
                } else {
                    U8(kTagInt64);
                    U64(static_cast<std::uint64_t>(i));
                }
            } else {
                U8(kTagNumber);
                F64(static_cast<double>(lua_tonumber(S, idx)));
            }
            return;
        case LUA_TSTRING: {
            std::size_t n = 0;
            const char* s = lua_tolstring(S, idx, &n);
            U8(kTagString);
            Str(s, n);
            return;
        }
        case LUA_TTABLE: Table(S, idx, depth); return;
        default: U8(kTagNil); return;  // nil, functions, threads, userdata
        }
    }

    void Table(lua_State* S, int idx, int depth)
    {
        if (depth >= kMaxDepth) {
            too_deep = true;
            U8(kTagNil);
            return;
        }
        luaL_checkstack(S, 4, "table nests too deep");
        const lua_Unsigned border = lua_rawlen(S, idx);
        lua_Unsigned total = 0;
        bool seq = true;
        lua_pushnil(S);
        while (lua_next(S, idx) != 0) {
            ++total;
            if (seq) {
                if (!lua_isinteger(S, -2)) seq = false;
                else {
                    const lua_Integer k = lua_tointeger(S, -2);
                    if (k < 1 || static_cast<lua_Unsigned>(k) > border) seq = false;
                }
            }
            lua_pop(S, 1);
        }
        if (seq && total == border) {  // a sequence (or empty): GML array
            U8(kTagArray);
            U32(static_cast<std::uint32_t>(border));
            for (lua_Unsigned i = 1; i <= border && !too_deep; ++i) {
                lua_rawgeti(S, idx, static_cast<lua_Integer>(i));
                Value(S, -1, depth + 1);
                lua_pop(S, 1);
            }
            return;
        }
        U8(kTagStruct);
        const std::size_t count_at = out.size();
        U32(0);
        std::uint32_t count = 0;
        lua_pushnil(S);
        while (!too_deep && lua_next(S, idx) != 0) {
            char kb[64];
            const char* ks = nullptr;
            std::size_t kn = 0;
            switch (lua_type(S, -2)) {
            case LUA_TSTRING: ks = lua_tolstring(S, -2, &kn); break;  // a string key: no conversion, lua_next stays valid
            case LUA_TNUMBER:
                if (lua_isinteger(S, -2)) kn = static_cast<std::size_t>(std::snprintf(kb, sizeof kb, "%lld", static_cast<long long>(lua_tointeger(S, -2))));
                else kn = static_cast<std::size_t>(std::snprintf(kb, sizeof kb, "%.14g", static_cast<double>(lua_tonumber(S, -2))));
                ks = kb;
                break;
            case LUA_TBOOLEAN: ks = lua_toboolean(S, -2) ? "true" : "false"; kn = std::strlen(ks); break;
            default: break;  // tables, functions... as keys: skipped
            }
            if (ks) {
                Str(ks, kn);
                Value(S, -1, depth + 1);
                ++count;
            }
            lua_pop(S, 1);
        }
        if (too_deep) lua_pop(S, 1);  // the key lua_next left when the loop stopped early
        PatchU32(count_at, count);
    }
};

// Encodes `n` values on top of S as one array payload. False when a value nests too deep
bool EncodeValues(VM* vm, lua_State* S, int n, std::size_t skip = 0)
{
    vm->payload.clear();
    Encoder e{ vm->payload };
    e.U8(kTagArray);
    e.U32(static_cast<std::uint32_t>(n - static_cast<int>(skip)));
    for (int i = static_cast<int>(skip); i < n && !e.too_deep; ++i) e.Value(S, lua_gettop(S) - n + 1 + i, 1);
    if (e.too_deep) vm->payload.clear();
    return !e.too_deep;
}

// ---------------------------------------------------------------------------------------------------------------------
// Lua side functions: print, GML callbacks, loader
// ---------------------------------------------------------------------------------------------------------------------

int Print(lua_State* L)
{
    VM* vm = GetVM(L);
    const int n = lua_gettop(L);
    std::string line;
    for (int i = 1; i <= n; ++i) {
        std::size_t len = 0;
        const char* s = luaL_tolstring(L, i, &len);
        if (i > 1) line += '\t';
        line.append(s, len);
        lua_pop(L, 1);
    }
    line += '\n';
    AppendOutput(vm, line.data(), line.size());
    return 0;
}

int CallbackK(lua_State* L, int, lua_KContext)
{
    if (lua_gettop(L) >= 1 && lua_touserdata(L, 1) == &kErrMark) {
        luaL_where(L, 1);
        if (lua_isstring(L, 2)) lua_pushvalue(L, 2);
        else lua_pushliteral(L, "GML function failed");
        lua_concat(L, 2);
        return lua_error(L);
    }
    return lua_gettop(L);
}

int Callback(lua_State* L)
{
    if (!lua_isyieldable(L))
        return luaL_error(L, "GML function '%s' cannot be called here: Lua cannot pause inside a metamethod, "
                             "table.sort, string.gsub or a C module loader",
                          lua_tostring(L, lua_upvalueindex(2)));
    const int n = lua_gettop(L);
    luaL_checkstack(L, 2, "too many arguments");
    lua_pushlightuserdata(L, &kCallMark);
    lua_insert(L, 1);
    lua_pushvalue(L, lua_upvalueindex(1));
    lua_insert(L, 2);
    return lua_yieldk(L, n + 2, 0, &CallbackK);
}

// loadtext(source, chunkname): text chunks only
int LoadText(lua_State* L)
{
    std::size_t n = 0;
    const char* s = luaL_checklstring(L, 1, &n);
    const char* name = luaL_optstring(L, 2, "=module");
    if (luaL_loadbufferx(L, s, n, name, "t") != LUA_OK) {
        luaL_pushfail(L);
        lua_insert(L, -2);
        return 2;
    }
    return 1;
}

// Installed by every state (see the header comment)
const char kPrelude[] = R"LUA(
local B, MARK, check, loadtext, modules, patch_load = ...
local select, error, tostring = B.select, B.error, B.tostring

if coroutine then
  local co_resume, co_yield, co_create = coroutine.resume, coroutine.yield, coroutine.create
  local function pass(co, ok, ...)
    if ok and select('#', ...) > 0 and (...) == MARK then
      return pass(co, co_resume(co, co_yield(...)))
    end
    check()
    return ok, ...
  end
  coroutine.resume = function(co, ...) return pass(co, co_resume(co, ...)) end
  coroutine.wrap = function(f)
    local co = co_create(f)
    local function finish(ok, ...)
      if ok then return ... end
      error((...), 0)
    end
    return function(...) return finish(pass(co, co_resume(co, ...))) end
  end
end

if patch_load and load then
  local raw = load
  load = function(chunk, name, mode, ...)
    if select('#', ...) > 0 then return raw(chunk, name, "t", (...)) end
    return raw(chunk, name, "t")
  end
end

local orig_require = require
local loaded = {}
require = function(name)
  local v = loaded[name]
  if v ~= nil then return v end
  local src = modules[name]
  if src == nil then
    if orig_require then return orig_require(name) end
    error("module '" .. tostring(name) .. "' not found (add it with lua_add_module)", 2)
  end
  local f, err = loadtext(src, "@" .. tostring(name))
  if not f then error(err, 0) end
  v = f(name)
  if v == nil then v = true end
  loaded[name] = v
  return v
end
)LUA";

void Require(lua_State* L, const char* name, lua_CFunction open)
{
    luaL_requiref(L, name, open, 1);
    lua_pop(L, 1);
}

void OpenLibraries(VM* vm, lua_State* L)
{
    const std::int32_t libs = vm->libs;

    // A private copy of the base library for the prelude (works even when Base is not opened)
    lua_rawgeti(L, LUA_REGISTRYINDEX, LUA_RIDX_GLOBALS);
    const int real_g = lua_gettop(L);
    lua_newtable(L);
    lua_rawseti(L, LUA_REGISTRYINDEX, LUA_RIDX_GLOBALS);
    lua_pushcfunction(L, luaopen_base);
    lua_call(L, 0, 1);
    const int private_base = lua_gettop(L);
    lua_pushvalue(L, real_g);
    lua_rawseti(L, LUA_REGISTRYINDEX, LUA_RIDX_GLOBALS);

    if (libs & kLibBase) {
        Require(L, LUA_GNAME, luaopen_base);
        if (!(libs & kLibIo)) {  // file access only with the io library
            lua_pushnil(L);
            lua_setglobal(L, "dofile");
            lua_pushnil(L);
            lua_setglobal(L, "loadfile");
        }
        lua_pushcfunction(L, &Print);
        lua_setglobal(L, "print");
    }
    if (libs & kLibPackage) Require(L, LUA_LOADLIBNAME, luaopen_package);
    if (libs & kLibCoroutine) Require(L, LUA_COLIBNAME, luaopen_coroutine);
    if (libs & kLibTable) Require(L, LUA_TABLIBNAME, luaopen_table);
    if (libs & kLibString) Require(L, LUA_STRLIBNAME, luaopen_string);
    if (libs & kLibMath) Require(L, LUA_MATHLIBNAME, luaopen_math);
    if (libs & kLibUtf8) Require(L, LUA_UTF8LIBNAME, luaopen_utf8);
    if (libs & kLibIo) Require(L, LUA_IOLIBNAME, luaopen_io);
    if (libs & kLibDebug) Require(L, LUA_DBLIBNAME, luaopen_debug);
    if (libs & kLibOs) {
        Require(L, LUA_OSLIBNAME, luaopen_os);
    } else if (libs & kLibOsSafe) {
        lua_pushcfunction(L, luaopen_os);
        lua_call(L, 0, 1);
        lua_newtable(L);
        for (const char* f : { "time", "clock", "date", "difftime" }) {
            lua_getfield(L, -2, f);
            lua_setfield(L, -2, f);
        }
        lua_setglobal(L, LUA_OSLIBNAME);
        lua_pop(L, 1);
    }

    // Module sources for require()
    lua_newtable(L);
    lua_pushvalue(L, -1);
    vm->modules_ref = luaL_ref(L, LUA_REGISTRYINDEX);
    const int modules = lua_gettop(L);

    if (luaL_loadbufferx(L, kPrelude, sizeof(kPrelude) - 1, "=prelude", "t") != LUA_OK) lua_error(L);
    lua_pushvalue(L, private_base);
    lua_pushlightuserdata(L, &kCallMark);
    lua_pushcfunction(L, &LimitCheck);
    lua_pushcfunction(L, &LoadText);
    lua_pushvalue(L, modules);
    lua_pushboolean(L, !(libs & kLibDebug));  // binary chunks only with the debug library (already unsafe)
    lua_call(L, 6, 0);
    lua_settop(L, real_g - 1);
}

// ---------------------------------------------------------------------------------------------------------------------
// Runs
// ---------------------------------------------------------------------------------------------------------------------

Coro* FindCoro(VM* vm, std::int32_t id)
{
    auto it = vm->coroutines.find(id);
    return it == vm->coroutines.end() ? nullptr : &it->second;
}

bool CoroutineIsRunning(VM* vm, std::int32_t id)
{
    for (const Run& r : vm->runs)
        if (r.coroutine == id) return true;
    return false;
}

// Pops the top run; plain runs give their thread back
void EndRun(VM* vm, lua_State* L, bool failed)
{
    const Run run = vm->runs.back();
    vm->runs.pop_back();
    if (run.coroutine > 0) {
        if (Coro* c = FindCoro(vm, run.coroutine)) {
            if (failed) {
                c->failed = true;
                lua_closethread(run.co, L);
            }
        }
        return;
    }
    lua_closethread(run.co, L);
    luaL_unref(L, LUA_REGISTRYINDEX, run.ref);
}

// Called (inside Protected) after every lua_resume of the top run
std::int32_t Finish(VM* vm, lua_State* L, int status, int nres)
{
    Run& run = vm->runs.back();
    lua_State* co = run.co;

    if (status == LUA_YIELD && vm->limit_hit == 0) {
        if (nres >= 2 && lua_touserdata(co, -nres) == &kCallMark) {
            if (!EncodeValues(vm, co, nres, 1)) {
                lua_pop(co, nres);
                SetErr(vm, kTooDeep, "a callback argument nests deeper than 64 levels or refers to itself");
                EndRun(vm, L, true);
                return kFailed;
            }
            lua_pop(co, nres);
            run.waiting = true;
            return kCallback;
        }
        if (run.coroutine > 0) {
            const bool ok = EncodeValues(vm, co, nres);
            lua_pop(co, nres);
            vm->runs.pop_back();
            if (!ok) {
                SetErr(vm, kTooDeep, "a yielded value nests deeper than 64 levels or refers to itself");
                return kFailed;
            }
            SetOk(vm);
            return kYield;
        }
        lua_pop(co, nres);
        SetErr(vm, kRuntime, "attempt to yield from outside a coroutine");
        EndRun(vm, L, true);
        return kFailed;
    }

    if (status == LUA_OK) {
        const bool ok = EncodeValues(vm, co, nres);
        lua_pop(co, nres);
        EndRun(vm, L, false);
        if (!ok) {
            SetErr(vm, kTooDeep, "a result nests deeper than 64 levels or refers to itself");
            return kFailed;
        }
        SetOk(vm);
        return kDone;
    }

    // An error, or a limit (the hook yielded)
    std::int32_t code = kRuntime;
    std::string msg;
    if (vm->limit_hit != 0) {
        code = vm->limit_hit;
        msg = LimitMessage(vm);
    } else {
        code = status == LUA_ERRMEM ? kMemory : kRuntime;
        msg = ErrorText(co, -1);
    }
    vm->cleanup = true;
    luaL_traceback(L, co, msg.c_str(), 0);
    std::string tb = lua_tostring(L, -1);
    lua_pop(L, 1);
    EndRun(vm, L, true);
    vm->cleanup = false;
    SetErr(vm, code, std::move(msg), std::move(tb));
    return kFailed;
}

// Starts the run whose function and nargs arguments are on co
std::int32_t StartRun(VM* vm, lua_State* L, lua_State* co, int ref, std::int32_t coroutine, int nargs)
{
    if (vm->runs.empty()) {
        vm->instructions = 0;
        vm->limit_hit = 0;
        vm->deadline = Clock::now() + std::chrono::microseconds(static_cast<long long>(vm->max_time_ms * 1000.0));
    }
    vm->payload.clear();
    vm->runs.push_back(Run{ co, ref, coroutine, false });
    int nres = 0;
    const int st = lua_resume(co, L, nargs, &nres);
    return Finish(vm, L, st, nres);
}

// Common checks for the Begin* functions
VM* BeginCheck(std::int32_t state, std::int32_t& err)
{
    VM* vm = Find(state);
    if (!vm) { err = kInvalidState; return nullptr; }
    if (vm->runs.size() >= kMaxRuns) {
        err = SetErr(vm, kBusy, "too many nested runs (a GML callback runs Lua that calls back...)");
        return nullptr;
    }
    err = kOk;
    return vm;
}

}  // namespace

// =====================================================================================================================
// Public API
// =====================================================================================================================

std::string Version() { return LUA_RELEASE; }

std::int32_t StateCreate(std::int32_t libs, double max_instructions, double max_memory, double max_time_ms, bool console)
{
    if (libs < 0 || libs > kLibAllBits || max_instructions < 0 || max_memory < 0 || max_time_ms < 0) return kInvalidArgument;
    auto vm = std::make_unique<VM>();
    vm->libs = libs;
    vm->console = console;
    vm->max_instructions = max_instructions;
    vm->max_time_ms = max_time_ms;
    vm->mem_limit = static_cast<std::size_t>(max_memory);
    lua_State* L = lua_newstate(&Alloc, vm.get());
    if (!L) return kMemory;
    vm->L = L;
    *static_cast<VM**>(lua_getextraspace(L)) = vm.get();
    lua_sethook(L, &Hook, LUA_MASKCOUNT, kHookStep);  // threads inherit it
    VM* raw = vm.get();
    if (!Protected(raw, [raw](lua_State* S) { OpenLibraries(raw, S); })) {
        const std::int32_t e = raw->err;
        lua_close(L);
        return e == kMemory ? kMemory : kRuntime;
    }
    const std::int32_t id = g_next_id++;
    vm->id = id;
    g_vms.emplace(id, std::move(vm));
    return id;
}

std::int32_t StateDestroy(std::int32_t state)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (!vm->runs.empty()) return SetErr(vm, kBusy, "the state is running: destroy it after the run returns");
    lua_close(vm->L);
    g_vms.erase(state);
    return kOk;
}

bool StateExists(std::int32_t state) { return Find(state) != nullptr; }

std::int32_t StateCount() { return static_cast<std::int32_t>(g_vms.size()); }

void Shutdown()
{
    for (auto& kv : g_vms) lua_close(kv.second->L);
    g_vms.clear();
}

std::int32_t SetInstructionLimit(std::int32_t state, double instructions)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (!(instructions >= 0)) return SetErr(vm, kInvalidArgument, "the instruction limit must be 0 or more");
    vm->max_instructions = instructions;
    SetOk(vm);
    return kOk;
}

std::int32_t SetMemoryLimit(std::int32_t state, double bytes)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (!(bytes >= 0)) return SetErr(vm, kInvalidArgument, "the memory limit must be 0 or more");
    vm->mem_limit = static_cast<std::size_t>(bytes);
    SetOk(vm);
    return kOk;
}

std::int32_t SetTimeLimit(std::int32_t state, double ms)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (!(ms >= 0)) return SetErr(vm, kInvalidArgument, "the time limit must be 0 or more");
    vm->max_time_ms = ms;
    SetOk(vm);
    return kOk;
}

double MemoryUsed(std::int32_t state)
{
    VM* vm = Find(state);
    return vm ? static_cast<double>(vm->mem) : static_cast<double>(kInvalidState);
}

double InstructionCount(std::int32_t state)
{
    VM* vm = Find(state);
    return vm ? vm->instructions : static_cast<double>(kInvalidState);
}

std::int32_t CollectGarbage(std::int32_t state)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    lua_gc(vm->L, LUA_GCCOLLECT);
    return kOk;
}

std::int32_t LastError(std::int32_t state)
{
    VM* vm = Find(state);
    return vm ? vm->err : kInvalidState;
}

std::string LastErrorMessage(std::int32_t state)
{
    VM* vm = Find(state);
    return vm ? vm->msg : std::string("invalid Lua state");
}

std::string LastTraceback(std::int32_t state)
{
    VM* vm = Find(state);
    return vm ? vm->traceback : std::string();
}

std::string Output(std::int32_t state, bool clear)
{
    VM* vm = Find(state);
    if (!vm) return {};
    std::string s = vm->output;
    if (clear) vm->output.clear();
    return s;
}

std::string TakeConsole(std::int32_t state)
{
    VM* vm = Find(state);
    if (!vm) return {};
    std::string s;
    s.swap(vm->console_text);
    return s;
}

std::int32_t Fail(std::int32_t state, std::int32_t code, std::string_view message)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (code >= 0) code = kRuntime;
    return SetErr(vm, code, std::string(message));
}

std::int32_t SetGlobal(std::int32_t state, std::string_view name, const WireValue& value)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (!ValidName(name)) return SetErr(vm, kInvalidArgument, "invalid global name '" + std::string(name) + "'");
    std::int32_t result = kOk;
    if (!Protected(vm, [&](lua_State* L) {
            result = PushValue(L, value);
            if (result != kOk) return;
            if (!SetPath(L, name)) result = kInvalidArgument;
        }))
        return vm->err;
    if (result == kTooDeep) return SetErr(vm, kTooDeep, "the value nests deeper than 64 levels");
    if (result == kInvalidArgument) return SetErr(vm, kInvalidArgument, "cannot set '" + std::string(name) + "': a part of the name is not a table, or the value cannot be converted");
    SetOk(vm);
    return kOk;
}

bool GlobalExists(std::int32_t state, std::string_view name)
{
    VM* vm = Find(state);
    if (!vm || !ValidName(name)) return false;
    bool exists = false;
    Protected(vm, [&](lua_State* L) {
        PushPath(L, name);
        exists = !lua_isnil(L, -1);
    });
    return exists;
}

std::int32_t AddModule(std::int32_t state, std::string_view name, std::string_view source)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (name.empty()) return SetErr(vm, kInvalidArgument, "a module needs a name");
    if (!Protected(vm, [&](lua_State* L) {
            lua_rawgeti(L, LUA_REGISTRYINDEX, vm->modules_ref);
            lua_pushlstring(L, name.data(), name.size());
            lua_pushlstring(L, source.data(), source.size());
            lua_rawset(L, -3);
        }))
        return vm->err;
    SetOk(vm);
    return kOk;
}

std::int32_t CoroutineCreate(std::int32_t state, std::string_view name)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (!ValidName(name)) return SetErr(vm, kInvalidArgument, "invalid function name '" + std::string(name) + "'");
    bool found = false;
    Coro c;
    if (!Protected(vm, [&](lua_State* L) {
            PushPath(L, name);
            if (!lua_isfunction(L, -1)) return;
            found = true;
            c.th = lua_newthread(L);
            c.ref = luaL_ref(L, LUA_REGISTRYINDEX);
            lua_xmove(L, c.th, 1);
        }))
        return vm->err;
    if (!found) return SetErr(vm, kNotFound, "no function named '" + std::string(name) + "'");
    const std::int32_t id = vm->next_coroutine++;
    vm->coroutines.emplace(id, c);
    SetOk(vm);
    return id;
}

std::int32_t CoroutineStatus(std::int32_t state, std::int32_t co)
{
    VM* vm = Find(state);
    if (!vm) return kCoInvalid;
    Coro* c = FindCoro(vm, co);
    if (!c) return kCoInvalid;
    if (CoroutineIsRunning(vm, co)) return kCoRunning;
    if (c->failed) return kCoError;
    const int st = lua_status(c->th);
    if (st == LUA_YIELD) return kCoSuspended;
    if (st == LUA_OK && lua_gettop(c->th) > 0) return kCoSuspended;
    return kCoDead;
}

std::int32_t CoroutineDestroy(std::int32_t state, std::int32_t co)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    Coro* c = FindCoro(vm, co);
    if (!c) return SetErr(vm, kNotFound, "no such coroutine");
    if (CoroutineIsRunning(vm, co)) return SetErr(vm, kBusy, "the coroutine is running");
    const Coro copy = *c;
    vm->coroutines.erase(co);
    Protected(vm, [&](lua_State* L) {
        lua_closethread(copy.th, L);
        luaL_unref(L, LUA_REGISTRYINDEX, copy.ref);
    });
    SetOk(vm);
    return kOk;
}

std::int32_t Register(std::int32_t state, std::string_view name)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (!ValidName(name)) return SetErr(vm, kInvalidArgument, "invalid function name '" + std::string(name) + "'");
    const std::int32_t id = vm->next_callback++;
    bool set = false;
    if (!Protected(vm, [&](lua_State* L) {
            lua_pushinteger(L, id);
            lua_pushlstring(L, name.data(), name.size());
            lua_pushcclosure(L, &Callback, 2);
            set = SetPath(L, name);
        }))
        return vm->err;
    if (!set) return SetErr(vm, kInvalidArgument, "cannot register '" + std::string(name) + "': a part of the name is not a table");
    SetOk(vm);
    return id;
}

std::int32_t BeginString(std::int32_t state, std::string_view code, std::string_view chunk_name, const WireValue& args)
{
    std::int32_t err = kOk;
    VM* vm = BeginCheck(state, err);
    if (!vm) return err;
    std::int32_t step = kFailed;
    std::string chunk = chunk_name.empty() ? std::string("=string") : std::string(chunk_name);
    if (!Protected(vm, [&](lua_State* L) {
            lua_State* co = lua_newthread(L);
            const int ref = luaL_ref(L, LUA_REGISTRYINDEX);
            const char* mode = (vm->libs & kLibDebug) ? "bt" : "t";
            const int ls = luaL_loadbufferx(co, code.data(), code.size(), chunk.c_str(), mode);
            if (ls != LUA_OK) {
                SetErr(vm, ls == LUA_ERRMEM ? kMemory : kSyntax, ErrorText(co, -1));
                lua_settop(co, 0);
                luaL_unref(L, LUA_REGISTRYINDEX, ref);
                step = vm->err;
                return;
            }
            const int n = PushArgs(co, args);
            if (n < 0) {
                SetErr(vm, n, n == kTooDeep ? "an argument nests deeper than 64 levels" : "an argument cannot be converted");
                lua_settop(co, 0);
                luaL_unref(L, LUA_REGISTRYINDEX, ref);
                step = n;
                return;
            }
            step = StartRun(vm, L, co, ref, 0, n);
        }))
        return vm->err;
    return step;
}

std::int32_t BeginCall(std::int32_t state, std::string_view name, const WireValue& args)
{
    std::int32_t err = kOk;
    VM* vm = BeginCheck(state, err);
    if (!vm) return err;
    if (!ValidName(name)) return SetErr(vm, kInvalidArgument, "invalid function name '" + std::string(name) + "'");
    std::int32_t step = kFailed;
    if (!Protected(vm, [&](lua_State* L) {
            PushPath(L, name);
            const bool callable = lua_isfunction(L, -1) || luaL_getmetafield(L, -1, "__call") != LUA_TNIL;
            if (!callable) {
                SetErr(vm, kNotFound, "'" + std::string(name) + "' is not a function (a " + luaL_typename(L, -1) + " value)");
                step = kNotFound;
                return;
            }
            lua_settop(L, 1);
            lua_State* co = lua_newthread(L);
            const int ref = luaL_ref(L, LUA_REGISTRYINDEX);
            lua_xmove(L, co, 1);
            const int n = PushArgs(co, args);
            if (n < 0) {
                SetErr(vm, n, n == kTooDeep ? "an argument nests deeper than 64 levels" : "an argument cannot be converted");
                lua_settop(co, 0);
                luaL_unref(L, LUA_REGISTRYINDEX, ref);
                step = n;
                return;
            }
            step = StartRun(vm, L, co, ref, 0, n);
        }))
        return vm->err;
    return step;
}

std::int32_t BeginResume(std::int32_t state, std::int32_t co_id, const WireValue& args)
{
    std::int32_t err = kOk;
    VM* vm = BeginCheck(state, err);
    if (!vm) return err;
    Coro* c = FindCoro(vm, co_id);
    if (!c) return SetErr(vm, kNotFound, "no such coroutine");
    if (CoroutineIsRunning(vm, co_id)) return SetErr(vm, kBusy, "the coroutine is already running");
    const std::int32_t status = CoroutineStatus(state, co_id);
    if (status == kCoDead || status == kCoError)
        return SetErr(vm, kCoroutineDead, status == kCoDead ? "cannot resume a dead coroutine" : "cannot resume a coroutine that failed");
    lua_State* th = c->th;
    std::int32_t step = kFailed;
    if (!Protected(vm, [&](lua_State* L) {
            const int n = PushArgs(th, args);
            if (n < 0) {
                SetErr(vm, n, n == kTooDeep ? "an argument nests deeper than 64 levels" : "an argument cannot be converted");
                step = n;
                return;
            }
            step = StartRun(vm, L, th, LUA_NOREF, co_id, n);
        }))
        return vm->err;
    return step;
}

std::int32_t BeginGetGlobal(std::int32_t state, std::string_view name)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (!ValidName(name)) return SetErr(vm, kInvalidArgument, "invalid global name '" + std::string(name) + "'");
    bool ok = true;
    if (!Protected(vm, [&](lua_State* L) {
            PushPath(L, name);
            ok = EncodeValues(vm, L, 1);
        }))
        return vm->err;
    if (!ok) return SetErr(vm, kTooDeep, "the value nests deeper than 64 levels or refers to itself");
    SetOk(vm);
    return kDone;
}

std::int32_t Continue(std::int32_t state, const WireValue& value, bool failed, std::string_view error_message)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    if (vm->runs.empty() || !vm->runs.back().waiting)
        return SetErr(vm, kInvalidArgument, "no GML callback is waiting for an answer");
    Run& run = vm->runs.back();
    run.waiting = false;
    lua_State* co = run.co;
    std::int32_t step = kFailed;
    if (!Protected(vm, [&](lua_State* L) {
            int nargs = 0;
            if (failed) {
                lua_pushlightuserdata(co, &kErrMark);
                lua_pushlstring(co, error_message.data(), error_message.size());
                nargs = 2;
            } else {
                const std::int32_t e = PushValue(co, value);
                if (e != kOk) {
                    lua_pushlightuserdata(co, &kErrMark);
                    lua_pushstring(co, e == kTooDeep ? "the GML function returned a value nested deeper than 64 levels"
                                                     : "the GML function returned a value that cannot be converted");
                    nargs = 2;
                } else {
                    nargs = 1;
                }
            }
            int nres = 0;
            const int st = lua_resume(co, L, nargs, &nres);
            step = Finish(vm, L, st, nres);
        })) {
        // The protected call itself failed (out of memory): the run cannot continue
        if (!vm->runs.empty() && vm->runs.back().co == co) {
            const std::int32_t e = vm->err;
            std::string m = vm->msg;
            vm->cleanup = true;
            Protected(vm, [&](lua_State* L) { EndRun(vm, L, true); });
            vm->cleanup = false;
            SetErr(vm, e, std::move(m));
        }
        return kFailed;
    }
    return step;
}

std::int32_t Payload(std::int32_t state, void* out, std::int32_t size)
{
    VM* vm = Find(state);
    if (!vm) return kInvalidState;
    const auto n = static_cast<std::int32_t>(vm->payload.size());
    if (n == 0) return 0;
    if (!out || size < n) return -n;
    std::memcpy(out, vm->payload.data(), static_cast<std::size_t>(n));
    return n;
}

}  // namespace luaext
