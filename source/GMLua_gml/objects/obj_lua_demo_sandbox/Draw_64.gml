lua_draw_header("Sandbox", "Left: LuaLib.Safe + 2M instructions, 8 MB, 200 ms.  Right: LuaLib.All, no limits (trusted code only).");
var _w = display_get_gui_width();
var _cx = 300, _cw = (_w - _cx - 48) / 2;
lua_ui_text(_cx, 66, "Sandboxed state", LUA_COL_ACCENT);
lua_ui_text(_cx + _cw + 24, 66, "Trusted state", LUA_COL_ACCENT);
if (lua_ui_button(24, 62, 120, 30, "Run all")) run_all();
for (var _i = 0; _i < array_length(snippets); _i++)
{
    var _y = 100 + _i * 64;
    if (lua_ui_button(24, _y, 260, 54, snippets[_i][0])) run_one(_i);
    var _r = results[_i];
    if (is_undefined(_r))
    {
        lua_ui_text_ext(_cx, _y + 4, snippets[_i][1], _cw * 2, LUA_COL_DIM);
        continue;
    }
    lua_ui_text_ext(_cx, _y + 4, _r[0][1], _cw - 10, _r[0][0] ? LUA_COL_OK : LUA_COL_BAD);
    lua_ui_text_ext(_cx + _cw + 24, _y + 4, _r[1][1], _cw - 10, _r[1][0] ? LUA_COL_OK : LUA_COL_BAD);
}
