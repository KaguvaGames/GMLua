// Footer: version, live states, the last message
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
lua_ui_text(12, _h - 25, $"{lua_version()}  |  states alive: {lua_state_count()}", LUA_COL_DIM);
if (global.lua_demo_message != "") lua_ui_text(_w - 12, _h - 25, global.lua_demo_message, LUA_COL_DIM, fa_right);
