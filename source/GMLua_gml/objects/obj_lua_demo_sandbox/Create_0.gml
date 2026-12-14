/// Sandbox: the same snippets in a sandboxed state (LuaLib.Safe + limits) and a trusted one (LuaLib.All).
var _so = new LuaStateOptions();
_so.max_instructions = 2000000;
_so.max_memory = 8 * 1024 * 1024;
_so.max_time_ms = 200;
_so.print_to_console = false;
safe = lua_state_create(_so);
var _to = new LuaStateOptions();
_to.libs = LuaLib.All;
_to.print_to_console = false;
trusted = lua_state_create(_to);

// [label, code, run in the trusted state too?]
snippets = [
    ["Open a file for writing",      "return io.open('lua_sandbox_test.txt', 'w')", false],
    ["Run a shell command",          "return os.execute('echo hi')", false],
    ["Read an environment variable", "return os.getenv('PATH') ~= nil", true],
    ["Run a file with dofile",       "return dofile('hello.lua')", false],
    ["Load a binary chunk",          "return load(string.dump(function() return 1 end))", true],
    ["Read the clock",               "return os.date('%Y'), os.clock() >= 0", true],
    ["Endless loop",                 "while true do end", false],
    ["Eat all the memory",           "local t = {} while true do t[#t + 1] = ('x'):rep(1000) end", false],
    ["Slow but finite work",         "local s = 0 for i = 1, 2e5 do s = s + i end return s", true],
];
results = array_create(array_length(snippets), undefined);   // [safe text, trusted text]

describe = function(_L, _code)
{
    var _t0 = get_timer();
    lua_run_string(_L, _code, "snippet");
    var _ms = (get_timer() - _t0) / 1000;
    if (lua_get_error(_L) != LuaError.Ok) return [false, lua_demo_error(_L) + $"  ({string_format(_ms, 1, 1)} ms)"];
    var _all = lua_get_results(_L), _text = "";
    for (var _i = 0; _i < array_length(_all); _i++) _text += (_i > 0 ? ", " : "") + lua_demo_show(_all[_i]);
    return [true, "ok: " + (_text == "" ? "(nothing)" : _text) + $"  ({string_format(_ms, 1, 1)} ms)"];
};
run_one = function(_i)
{
    var _s = snippets[_i];
    results[_i] = [describe(safe, _s[1]), _s[2] ? describe(trusted, _s[1]) : [true, "not run here (would harm the machine or never end)"]];
};
run_all = function() { for (var _i = 0; _i < array_length(snippets); _i++) run_one(_i); };
if (global.lua_autotest)
{
    run_all();
    var _blocked = 0;
    for (var _i = 0; _i < array_length(results); _i++) if (!results[_i][0][0]) _blocked++;
    global.lua_page_report = $"sandbox blocked {_blocked}/{array_length(snippets)} snippets (expected 6); endless loop: {results[6][0][1]}; memory: {results[7][0][1]}";
}
