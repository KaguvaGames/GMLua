// Lua extension: the automated checks. lua_tests_run() is called by the autotest (GMLUA_AUTOTEST=1) and by the
// "Run the tests" button of the menu. Each check logs "PASS name" or "FAIL name: detail".

/// Deep equality of GML values (arrays and structs compared by content)
function lua_test_equal(_a, _b)
{
    if (is_array(_a) || is_array(_b))
    {
        if (!is_array(_a) || !is_array(_b) || array_length(_a) != array_length(_b)) return false;
        for (var _i = 0; _i < array_length(_a); _i++) if (!lua_test_equal(_a[_i], _b[_i])) return false;
        return true;
    }
    if (is_struct(_a) || is_struct(_b))
    {
        if (!is_struct(_a) || !is_struct(_b)) return false;
        var _names = struct_get_names(_a);
        if (array_length(_names) != array_length(struct_get_names(_b))) return false;
        for (var _i = 0; _i < array_length(_names); _i++)
        {
            if (!struct_exists(_b, _names[_i])) return false;
            if (!lua_test_equal(_a[$ _names[_i]], _b[$ _names[_i]])) return false;
        }
        return true;
    }
    if (is_string(_a) || is_string(_b)) return is_string(_a) && is_string(_b) && _a == _b;
    if (is_undefined(_a) || is_undefined(_b)) return is_undefined(_a) && is_undefined(_b);
    if (is_bool(_a) && is_bool(_b)) return _a == _b;
    return _a == _b;
}

/// Runs every check. _log(line) receives each result. Returns { passed, failed, failures: [] }
function lua_tests_run(_log)
{
    var _t = { passed: 0, failed: 0, failures: [], out: _log };
    var _check = method(_t, function(_name, _ok, _detail = "")
    {
        if (_ok) { passed++; out("PASS " + _name); }
        else { failed++; array_push(failures, _name); out("FAIL " + _name + (_detail != "" ? ": " + string(_detail) : "")); }
    });
    var _err = function(_L) { return string(lua_get_error(_L)) + " " + lua_get_error_message(_L); };

    // ----------------------------------------------------------------------------------------------- states
    _check("version", lua_version() == "Lua 5.4.8", lua_version());
    var _count0 = lua_state_count();
    var _L = lua_state_create();
    _check("create", _L > 0 && lua_state_exists(_L) && lua_state_count() == _count0 + 1, _L);
    var _L2 = lua_state_create();
    _check("destroy", lua_state_destroy(_L2) == LuaError.Ok && !lua_state_exists(_L2) && lua_state_destroy(_L2) == LuaError.InvalidState);
    _check("invalid state run", is_undefined(lua_run_string(999999, "return 1")) && lua_get_error(999999) == LuaError.InvalidState);
    var _bad = new LuaStateOptions(); _bad.libs = 99999;
    _check("bad options", lua_state_create(_bad) == LuaError.InvalidArgument);

    // ----------------------------------------------------------------------------------------------- run / values
    _check("arithmetic", lua_run_string(_L, "return 1 + 2") == 3, _err(_L));
    _check("ok after success", lua_get_error(_L) == LuaError.Ok && lua_get_error_message(_L) == "");
    lua_run_string(_L, "return 1, 'a', true, nil, 2.5");
    _check("multiple results", lua_test_equal(lua_get_results(_L), [1, "a", true, undefined, 2.5]), json_stringify(lua_get_results(_L)));
    _check("bool type", is_bool(lua_run_string(_L, "return false")));
    _check("utf8 string", lua_run_string(_L, "return 'héllo ✓ ñ'") == "héllo ✓ ñ");
    _check("float", lua_run_string(_L, "return 7 / 2") == 3.5);
    _check("integer division", lua_run_string(_L, "return 7 // 2") == 3);
    var _big = lua_run_string(_L, "return math.maxinteger");
    _check("int64 result", is_int64(_big) && string(_big) == "9223372036854775807", string(_big));
    _check("sequence -> array", lua_test_equal(lua_run_string(_L, "return {1, 2, 3}"), [1, 2, 3]));
    _check("empty table -> array", lua_test_equal(lua_run_string(_L, "return {}"), []));
    var _s = lua_run_string(_L, "return {a = 1, b = 'x', list = {10, {20, 30}}, inner = {ok = true}}");
    _check("table -> struct", lua_test_equal(_s, { a: 1, b: "x", list: [10, [20, 30]], inner: { ok: true } }), json_stringify(_s));
    var _m = lua_run_string(_L, "return {[1] = 'one', [3] = 'three', [2.5] = 'x', [true] = 'yes'}");
    _check("mixed keys -> struct", is_struct(_m) && _m[$ "1"] == "one" && _m[$ "3"] == "three" && _m[$ "2.5"] == "x" && _m[$ "true"] == "yes", json_stringify(_m));
    _check("function -> undefined", is_undefined(lua_run_string(_L, "return print")) && lua_get_error(_L) == LuaError.Ok);

    // ----------------------------------------------------------------------------------------------- GML -> Lua
    _check("set_global struct", lua_set_global(_L, "cfg", { speed: 5, tags: ["a", "b"], nested: { ok: true }, name: "ü" }) == LuaError.Ok);
    lua_run_string(_L, "return cfg.speed * 2, #cfg.tags, cfg.tags[2], cfg.nested.ok, cfg.name, math.type(cfg.speed)");
    _check("set_global read back", lua_test_equal(lua_get_results(_L), [10, 2, "b", true, "ü", "integer"]), json_stringify(lua_get_results(_L)));
    _check("set_global dotted", lua_set_global(_L, "a.b.c", 7) == LuaError.Ok && lua_run_string(_L, "return a.b.c") == 7);
    _check("get_global dotted", lua_get_global(_L, "a.b.c") == 7 && lua_test_equal(lua_get_global(_L, "cfg.tags"), ["a", "b"]));
    _check("global_exists", lua_global_exists(_L, "cfg.nested.ok") && !lua_global_exists(_L, "nope.x"));
    _check("set_global through non-table", lua_set_global(_L, "cfg.speed.x", 1) == LuaError.InvalidArgument);
    lua_set_global(_L, "flag", true);
    _check("bool arg type", lua_run_string(_L, "return type(flag)") == "boolean");
    lua_set_global(_L, "half", 0.5);
    _check("float arg stays float", lua_run_string(_L, "return math.type(half)") == "float");
    lua_set_global(_L, "huge", int64(1) << 40);
    _check("int64 arg", lua_run_string(_L, "return huge == 1 << 40 and math.type(huge)") == "integer");
    lua_set_global(_L, "nothing", undefined);
    _check("undefined -> nil", lua_run_string(_L, "return nothing == nil") == true);

    // ----------------------------------------------------------------------------------------------- calls
    lua_run_string(_L, "function add(a, b) return a + b end  function identity(...) return ... end  util = { mul = function(a, b) return a * b end }");
    _check("call", lua_call(_L, "add", 2, 3) == 5, _err(_L));
    _check("call dotted", lua_call(_L, "util.mul", 6, 7) == 42);
    _check("call_array", lua_call_array(_L, "add", [10, 20]) == 30);
    var _deep = { name: "bag", items: [{ id: 1, tags: ["x"] }, { id: 2, tags: [] }], meta: { w: 1.25 } };
    _check("round trip", lua_test_equal(lua_call(_L, "identity", _deep), _deep), json_stringify(lua_call(_L, "identity", _deep)));
    lua_call(_L, "identity", 1, "two", [3], undefined, false);
    _check("round trip varargs", lua_test_equal(lua_get_results(_L), [1, "two", [3], undefined, false]), json_stringify(lua_get_results(_L)));
    _check("call missing", is_undefined(lua_call(_L, "missing_fn")) && lua_get_error(_L) == LuaError.NotFound, _err(_L));
    var _arr = array_create(10000, 0);
    for (var _i = 0; _i < 10000; _i++) _arr[_i] = _i;
    _check("big array", lua_test_equal(lua_call(_L, "identity", _arr), _arr));
    var _long = string_repeat("abcdefghij", 20000);
    _check("big string (payload resize)", lua_call(_L, "identity", _long) == _long);

    // ----------------------------------------------------------------------------------------------- callbacks
    lua_register_function(_L, "gml_add", function(_a, _b) { return _a + _b; });
    _check("callback", lua_run_string(_L, "return gml_add(2, 40)") == 42, _err(_L));
    lua_register_function(_L, "gml.make", function(_name, _list) { return { name: _name, count: array_length(_list), first: _list[0] }; });
    _check("callback dotted + struct", lua_test_equal(lua_run_string(_L, "local r = gml.make('box', {7, 8}) return r"), { name: "box", count: 2, first: 7 }), _err(_L));
    var _counter = { n: 0 };
    lua_register_function(_L, "gml_inc", method(_counter, function(_v) { n++; return _v; }));
    _check("1000 callbacks", lua_run_string(_L, "local s = 0 for i = 1, 1000 do s = s + gml_inc(i) end return s") == 500500 && _counter.n == 1000, _err(_L));
    lua_register_function(_L, "gml_nothing", function() { });
    _check("callback returns undefined", lua_run_string(_L, "return gml_nothing() == nil") == true);
    lua_run_string(_L, "local co = coroutine.wrap(function() local v = gml_add(1, 2) coroutine.yield(v) return gml_add(v, 10) end) return co(), co()");
    _check("callback inside Lua coroutine", lua_test_equal(lua_get_results(_L), [3, 13]), _err(_L) + json_stringify(lua_get_results(_L)));
    lua_run_string(_L, "local ok, a = coroutine.resume(coroutine.create(function() return gml_add(5, 5) end)) return ok, a");
    _check("callback via coroutine.resume", lua_test_equal(lua_get_results(_L), [true, 10]), _err(_L));
    lua_register_function(_L, "gml_less", function(_a, _b) { return _a < _b; });
    var _r = lua_run_string(_L, "table.sort({3, 1, 2}, function(a, b) return gml_less(a, b) end)");
    _check("callback where Lua cannot pause", lua_get_error(_L) == LuaError.Runtime && string_pos("cannot be called here", lua_get_error_message(_L)) > 0, _err(_L));
    lua_register_function(_L, "gml_throw", function() { throw "boom"; });
    lua_run_string(_L, "local ok, e = pcall(gml_throw) return ok, e");
    var _res = lua_get_results(_L);
    _check("callback throw caught by pcall", array_length(_res) == 2 && _res[0] == false && string_pos("boom", _res[1]) > 0, json_stringify(_res));
    lua_run_string(_L, "gml_throw()", "thrower");
    _check("callback throw uncaught", lua_get_error(_L) == LuaError.Runtime && string_pos("boom", lua_get_error_message(_L)) > 0 && string_pos("thrower:1:", lua_get_error_message(_L)) == 1, _err(_L));
    var _ctx = { L: _L };
    lua_register_function(_L, "gml_nested", method(_ctx, function() { return lua_run_string(L, "return 5 * 5"); }));
    _check("nested run from callback", lua_run_string(_L, "return gml_nested() + 1") == 26, _err(_L));
    lua_register_function(_L, "gml_destroy_self", method(_ctx, function() { return lua_state_destroy(L); }));
    _check("destroy from callback is Busy", lua_run_string(_L, "return gml_destroy_self()") == LuaError.Busy && lua_state_exists(_L));
    _check("register non-function", lua_register_function(_L, "x", 5) == LuaError.InvalidArgument);
    _check("register script function", lua_register_function(_L, "eq", lua_test_equal) == LuaError.Ok && lua_run_string(_L, "return eq({1, 2}, {1, 2})") == true, typeof(lua_test_equal) + " " + _err(_L));

    // ----------------------------------------------------------------------------------------------- errors
    lua_run_string(_L, "return +");
    _check("syntax error", lua_get_error(_L) == LuaError.Syntax && lua_get_error_message(_L) != "", _err(_L));
    lua_run_string(_L, "local t = nil\nreturn t.x", "chunk");
    _check("runtime error", lua_get_error(_L) == LuaError.Runtime && string_pos("chunk:2:", lua_get_error_message(_L)) == 1, _err(_L));
    _check("traceback", string_pos("stack traceback", lua_get_traceback(_L)) > 0, lua_get_traceback(_L));
    lua_run_string(_L, "error({code = 1})");
    _check("error object table", lua_get_error(_L) == LuaError.Runtime && string_pos("table", lua_get_error_message(_L)) > 0, _err(_L));
    lua_run_string(_L, "local t = {} t.self = t return t");
    _check("self-referencing table", lua_get_error(_L) == LuaError.TooDeep, _err(_L));
    var _nest = [];
    repeat (70) _nest = [_nest];
    _check("too deep GML value", lua_set_global(_L, "deep", _nest) == LuaError.TooDeep);
    lua_run_string(_L, "coroutine.yield(1)");
    _check("yield outside coroutine", lua_get_error(_L) == LuaError.Runtime, _err(_L));
    _check("state usable after errors", lua_run_string(_L, "return 'alive'") == "alive");

    // ----------------------------------------------------------------------------------------------- output
    var _o = new LuaStateOptions(); _o.print_to_console = false;
    var _P = lua_state_create(_o);
    lua_run_string(_P, "print('hi', 1, true, nil) print(2.5)");
    _check("print output", lua_get_output(_P, true) == "hi\t1\ttrue\tnil\n2.5\n", lua_get_output(_P, false));
    _check("output cleared", lua_get_output(_P, false) == "");
    lua_state_destroy(_P);

    // ----------------------------------------------------------------------------------------------- modules and files
    _check("add_module", lua_add_module(_L, "mathx", "local M = {} function M.sq(x) return x * x end return M") == LuaError.Ok);
    var _rq = lua_run_string(_L, "local m = require('mathx') return m.sq(9), require('mathx') == m");
    var _rqr = lua_get_results(_L);
    _check("require module", _rq == 81 && array_length(_rqr) == 2 && _rqr[1] == true, _err(_L));
    lua_run_string(_L, "require('nope')");
    _check("require missing", lua_get_error(_L) == LuaError.Runtime && string_pos("not found", lua_get_error_message(_L)) > 0, _err(_L));
    _check("run_file", lua_run_file(_L, "hello.lua") == "hello from a file" && lua_call(_L, "greet", "GameMaker") == "Hello, GameMaker!", _err(_L));
    lua_run_file(_L, "missing_file.lua");
    _check("run_file missing", lua_get_error(_L) == LuaError.NotFound, _err(_L));

    _check("run_file with capitals", lua_run_file(_L, "CaseTest.lua") == "case file", _err(_L));

    // Lua's own file functions (trusted state) on the same included file. Android keeps included files inside the APK,
    // where only GameMaker can read them: there, the checks use a copy in the save area.
    var _fo = new LuaStateOptions(); _fo.libs = LuaLib.All;
    var _F = lua_state_create(_fo);
    var _dir = working_directory;
    if (os_type == os_android)
    {
        _dir = game_save_id;
        file_copy("CaseTest.lua", _dir + "CaseTest.lua");
    }
    lua_set_global(_F, "dir", _dir);
    _check("dofile with capitals", lua_run_string(_F, "return dofile(dir .. 'CaseTest.lua')") == "case file", _err(_F));
    _check("loadfile with capitals", lua_run_string(_F, "return assert(loadfile(dir .. 'CaseTest.lua'))()") == "case file", _err(_F));
    _check("io.open with capitals", lua_run_string(_F, "local f = assert(io.open(dir .. 'CaseTest.lua', 'r')) local s = f:read('a') f:close() return s:find('case file', 1, true) ~= nil") == true, _err(_F));
    _check("require a file with capitals", lua_run_string(_F, "package.path = dir .. '?.lua' return require('CaseTest')") == "case file", _err(_F));
    _check("missing file still missing", lua_run_string(_F, "local f = io.open(dir .. 'NoSuchFile.lua', 'r') return f == nil") == true, _err(_F));
    lua_state_destroy(_F);

    // ----------------------------------------------------------------------------------------------- sandbox
    lua_run_string(_L, "return io == nil, os.execute == nil, os.getenv == nil, dofile == nil, loadfile == nil, debug == nil, package == nil, type(os.time) == 'function', type(string.format) == 'function'");
    var _sb = lua_get_results(_L), _all_true = array_length(_sb) == 9;
    for (var _i = 0; _i < array_length(_sb); _i++) if (_sb[_i] != true) _all_true = false;
    _check("safe libraries", _all_true, json_stringify(_sb));
    lua_run_string(_L, "local f, e = load(string.dump(function() return 1 end)) return f == nil, e");
    var _bin = lua_get_results(_L);
    _check("no binary chunks", array_length(_bin) == 2 && _bin[0] == true && string_pos("binary", string(_bin[1])) > 0, json_stringify(_bin));
    _check("load text works", lua_run_string(_L, "return load('return 4')()") == 4, _err(_L));
    var _ao = new LuaStateOptions(); _ao.libs = LuaLib.All;
    var _A = lua_state_create(_ao);
    _check("all libraries", lua_run_string(_A, "return io ~= nil and type(os.getenv) == 'function' and debug ~= nil and package ~= nil") == true, _err(_A));
    lua_state_destroy(_A);
    var _no = new LuaStateOptions(); _no.libs = LuaLib.Base;
    var _B = lua_state_create(_no);
    _check("base only", lua_run_string(_B, "return string == nil and math == nil and coroutine == nil and type(print) == 'function'") == true, _err(_B));
    lua_state_destroy(_B);

    // ----------------------------------------------------------------------------------------------- limits
    var _lo = new LuaStateOptions(); _lo.max_instructions = 100000;
    var _I = lua_state_create(_lo);
    lua_run_string(_I, "while true do end");
    _check("instruction limit", lua_get_error(_I) == LuaError.InstructionLimit && lua_get_instruction_count(_I) >= 100000, _err(_I));
    lua_run_string(_I, "while true do pcall(function() while true do end end) end");
    _check("instruction limit not catchable", lua_get_error(_I) == LuaError.InstructionLimit, _err(_I));
    lua_run_string(_I, "local co = coroutine.create(function() while true do end end) coroutine.resume(co) while true do end");
    _check("instruction limit in coroutine", lua_get_error(_I) == LuaError.InstructionLimit, _err(_I));
    _check("usable after limit", lua_run_string(_I, "local s = 0 for i = 1, 100 do s = s + i end return s") == 5050, _err(_I));
    lua_set_instruction_limit(_I, 0);
    _check("limit removed", lua_run_string(_I, "local s = 0 for i = 1, 300000 do s = s + 1 end return s") == 300000, _err(_I));
    lua_set_time_limit(_I, 50);
    var _t0 = get_timer();
    lua_run_string(_I, "while true do end");
    var _ms = (get_timer() - _t0) / 1000;
    _check("time limit", lua_get_error(_I) == LuaError.TimeLimit && _ms < 1000, _err(_I) + " ms=" + string(_ms));
    lua_state_destroy(_I);
    var _mo = new LuaStateOptions(); _mo.max_memory = 2 * 1024 * 1024;
    var _M = lua_state_create(_mo);
    lua_run_string(_M, "local t = {} for i = 1, 1e7 do t[i] = ('x'):rep(100) .. i end");
    _check("memory limit", lua_get_error(_M) == LuaError.Memory, _err(_M));
    lua_collect_garbage(_M);
    _check("memory used under limit", lua_get_memory_used(_M) > 0 && lua_get_memory_used(_M) <= 2 * 1024 * 1024, lua_get_memory_used(_M));
    _check("usable after memory error", lua_run_string(_M, "return 'ok'") == "ok", _err(_M));
    lua_run_string(_M, "local s = {} for i = 1, 1e6 do s[i] = {i} end");
    _check("destroy after memory error", lua_state_destroy(_M) == LuaError.Ok, lua_get_error_message(_M));

    // ----------------------------------------------------------------------------------------------- coroutines
    lua_run_string(_L, "function counter(n) for i = 1, n do coroutine.yield(i) end return 'done' end");
    var _co = lua_coroutine_create(_L, "counter");
    _check("coroutine create", _co > 0 && lua_coroutine_status(_L, _co) == LuaCoroutineStatus.Suspended, _co);
    var _seq = [lua_coroutine_resume(_L, _co, 3)];
    _check("coroutine suspended", lua_coroutine_status(_L, _co) == LuaCoroutineStatus.Suspended);
    repeat (3) array_push(_seq, lua_coroutine_resume(_L, _co));   // one per statement: GML evaluates arguments right to left
    _check("coroutine sequence", lua_test_equal(_seq, [1, 2, 3, "done"]), json_stringify(_seq));
    _check("coroutine dead", lua_coroutine_status(_L, _co) == LuaCoroutineStatus.Dead);
    _check("resume dead", is_undefined(lua_coroutine_resume(_L, _co)) && lua_get_error(_L) == LuaError.CoroutineDead, _err(_L));
    _check("coroutine destroy", lua_coroutine_destroy(_L, _co) == LuaError.Ok && lua_coroutine_status(_L, _co) == LuaCoroutineStatus.Invalid);
    lua_run_string(_L, "function echo() local x = coroutine.yield('ready') return x * 2 end");
    var _e = lua_coroutine_create(_L, "echo");
    _check("coroutine resume values", lua_coroutine_resume(_L, _e) == "ready" && lua_coroutine_resume(_L, _e, 21) == 42, _err(_L));
    lua_coroutine_destroy(_L, _e);
    var _status_inside = { L: _L, co: 0, seen: -99 };
    lua_register_function(_L, "gml_status", method(_status_inside, function() { seen = lua_coroutine_status(L, co); return seen; }));
    lua_run_string(_L, "function with_cb() local s = gml_status() coroutine.yield(s) return gml_add(1, 1) end");
    _status_inside.co = lua_coroutine_create(_L, "with_cb");
    var _y = lua_coroutine_resume(_L, _status_inside.co);
    _check("coroutine callback + Running", _y == LuaCoroutineStatus.Running && lua_coroutine_resume(_L, _status_inside.co) == 2, _err(_L));
    lua_run_string(_L, "function failing() coroutine.yield(1) error('bad') end");
    var _f = lua_coroutine_create(_L, "failing");
    lua_coroutine_resume(_L, _f);
    lua_coroutine_resume(_L, _f);
    _check("coroutine error", lua_coroutine_status(_L, _f) == LuaCoroutineStatus.Error && string_pos("bad", lua_get_error_message(_L)) > 0, _err(_L));
    _check("coroutine of missing function", lua_coroutine_create(_L, "nope") == LuaError.NotFound);

    // ----------------------------------------------------------------------------------------------- independence, memory
    var _X = lua_state_create(), _Y = lua_state_create();
    lua_set_global(_X, "v", "x");
    lua_set_global(_Y, "v", "y");
    _check("states are independent", lua_get_global(_X, "v") == "x" && lua_get_global(_Y, "v") == "y");
    lua_state_destroy(_X);
    lua_state_destroy(_Y);
    _check("memory used", lua_get_memory_used(_L) > 0 && lua_collect_garbage(_L) == LuaError.Ok);

    // ----------------------------------------------------------------------------------------------- speed (logged, not checked)
    lua_run_string(_L, "function step(x) return x + 1 end");
    var _t1 = get_timer();
    repeat (10000) lua_call(_L, "step", 1);
    var _us_call = (get_timer() - _t1) / 10000;
    _t1 = get_timer();
    lua_run_string(_L, "for i = 1, 10000 do gml_add(i, 1) end");
    var _us_cb = (get_timer() - _t1) / 10000;
    var _t2 = get_timer();
    repeat (10000) lua_state_exists(_L);
    var _us_direct = (get_timer() - _t2) / 10000;
    _t2 = get_timer();
    repeat (10000) __lua_take_console(_L);
    var _us_str = (get_timer() - _t2) / 10000;
    _t2 = get_timer();
    repeat (10000) __lua_read_payload(_L);
    var _us_payload = (get_timer() - _t2) / 10000;
    _t2 = get_timer();
    repeat (10000) __lua_begin_call(_L, "step", [1]);
    var _us_begin = (get_timer() - _t2) / 10000;
    _log($"speed parts: direct ext call {string_format(_us_direct, 1, 2)} us, string ext call {string_format(_us_str, 1, 2)} us, read payload {string_format(_us_payload, 1, 2)} us, begin_call alone {string_format(_us_begin, 1, 2)} us");
    _log($"speed: lua_call {string_format(_us_call, 1, 2)} us/call, GML callback {string_format(_us_cb, 1, 2)} us/call");

    lua_state_destroy(_L);
    _check("no leaked states", lua_state_count() == _count0, lua_state_count());
    _log($"tests: passed={_t.passed} failed={_t.failed}");
    return _t;
}
