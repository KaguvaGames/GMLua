/// Console: type Lua, press Enter. Shows results, print() output, and errors with their traceback.
var _o = new LuaStateOptions();
_o.print_to_console = false;   // this page shows print() itself (lua_get_output)
_o.max_instructions = 50000000;
L = lua_state_create(_o);
history = [];      // [text, colour]
keyboard_string = "";
examples = [
    "return 1 + 2, 7 // 2, 2^10",
    "print('hello from Lua'); return math.pi",
    "return {name = 'hero', hp = 10, items = {'sword', 'shield'}}",
    "local t = {} for i = 1, 6 do t[i] = i * i end return t",
    "function fib(n) if n < 2 then return n end return fib(n-1) + fib(n-2) end return fib(24)",
    "return ('Lua'):rep(3, '-'), #'héllo', utf8.len('héllo')",
    "local x = nil; return x.field",
    "return +",
    "while true do end",
];

add = function(_text, _col)
{
    array_push(history, [_text, _col]);
    if (array_length(history) > 40) array_delete(history, 0, 1);
};

run = function(_code)
{
    add("> " + _code, LUA_COL_ACCENT);
    var _t0 = get_timer();
    lua_run_string(L, _code, "console");
    var _us = get_timer() - _t0;
    var _out = lua_get_output(L, true);
    if (_out != "") add(string_trim_end(_out), LUA_COL_TEXT);
    if (lua_get_error(L) != LuaError.Ok)
    {
        add(lua_demo_error(L), LUA_COL_BAD);
        var _tb = lua_get_traceback(L);
        if (_tb != "") add(_tb, LUA_COL_DIM);
        return false;
    }
    var _all = lua_get_results(L), _text = "";
    for (var _i = 0; _i < array_length(_all); _i++) _text += (_i > 0 ? ",  " : "") + lua_demo_show(_all[_i]);
    add("= " + (_text == "" ? "(nothing returned)" : _text) + $"   [{round(_us)} us]", LUA_COL_OK);
    return true;
};

add("Lua " + string(lua_version()) + ". Type code and press Enter, or click an example. The instruction limit stops endless loops.", LUA_COL_DIM);
auto_done = false;
