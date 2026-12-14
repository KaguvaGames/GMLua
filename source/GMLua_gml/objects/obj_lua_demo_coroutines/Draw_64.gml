lua_draw_header("Coroutines", "lua_coroutine_create / lua_coroutine_resume: the Lua cutscene yields each line; click or SPACE to go on");
var _w = display_get_gui_width();
var _ground = 430;
draw_set_colour(LUA_COL_PANEL);
draw_rectangle(0, _ground, _w, _ground + 8, false);
var _names = struct_get_names(actors);
for (var _i = 0; _i < array_length(_names); _i++)
{
    var _a = actors[$ _names[_i]];
    draw_set_colour(_a.colour);
    draw_roundrect_ext(_a.x - 22, _ground - 90, _a.x + 22, _ground, 16, 16, false);
    lua_ui_text(_a.x, _ground + 14, _names[_i], LUA_COL_DIM, fa_center);
}

lua_ui_panel(80, 480, _w - 160, 150);
if (is_struct(line))
{
    lua_ui_text(100, 492, string(line[$ "who"]), LUA_COL_ACCENT);
    lua_ui_text_ext(100, 520, string(line[$ "text"]), _w - 200);
    var _choice = line[$ "choice"];
    if (is_array(_choice))
    {
        for (var _i = 0; _i < array_length(_choice); _i++)
            if (lua_ui_button(100 + _i * 180, 574, 160, 40, _choice[_i], _i == 0, (_i == 0 && !key_used) ? vk_space : undefined)) advance(_choice[_i]);
    }
    else lua_ui_text(_w - 100, 600, "click / SPACE", LUA_COL_DIM, fa_right);
}
else
{
    lua_ui_text_ext(100, 500, finished, _w - 200, LUA_COL_OK);
    if (lua_ui_button(100, 574, 200, 40, "Play again", true, key_used ? undefined : vk_space)) start();
}
lua_ui_text(80, 650, $"coroutine {co}: status {lua_coroutine_status(L, co)} (0 Suspended, 1 Dead, 2 Error)", LUA_COL_DIM);
