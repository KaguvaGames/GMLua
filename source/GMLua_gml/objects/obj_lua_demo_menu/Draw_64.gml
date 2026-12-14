var _w = display_get_gui_width();
lua_ui_text(_w / 2, 50, "Lua for GameMaker", LUA_COL_ACCENT, fa_center);
lua_ui_text(_w / 2, 78, string(lua_version()) + ": states, sandboxing, GML callbacks, coroutines", LUA_COL_DIM, fa_center);

var _y = 130;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (lua_ui_button(_w / 2 - 420, _y, 240, 52, string(_i + 1) + ".  " + _p[0])) room_goto(_p[1]);
    lua_ui_text_ext(_w / 2 - 160, _y + 4, _p[2], 580, LUA_COL_DIM);
    _y += 72;
}

if (lua_ui_button(_w / 2 - 420, _y + 10, 240, 44, "Run the tests")) tests = lua_tests_run(function(_line) { show_debug_message("[Lua tests] " + _line); });
if (!is_undefined(tests))
{
    var _text = $"{tests.passed} passed, {tests.failed} failed";
    if (tests.failed > 0) _text += ": " + string_join_ext(", ", tests.failures);
    lua_ui_text_ext(_w / 2 - 160, _y + 22, _text, 580, tests.failed == 0 ? LUA_COL_OK : LUA_COL_BAD);
}
lua_ui_text(_w / 2, _y + 90, "ESC quits.  Lua 5.4 (c) Lua.org, PUC-Rio, MIT licence.", LUA_COL_DIM, fa_center);
