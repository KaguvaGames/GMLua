lua_draw_header("Callbacks", "Lua calls gm.spawn / gm.move / gm.target (GML functions) synchronously; the ships follow the mouse");
for (var _i = 0; _i < array_length(ships); _i++)
{
    var _s = ships[_i];
    draw_set_colour(_s.colour);
    draw_triangle(_s.x + lengthdir_x(14, _s.angle), _s.y + lengthdir_y(14, _s.angle),
                  _s.x + lengthdir_x(9, _s.angle + 140), _s.y + lengthdir_y(9, _s.angle + 140),
                  _s.x + lengthdir_x(9, _s.angle - 140), _s.y + lengthdir_y(9, _s.angle - 140), false);
}
lua_ui_panel(24, 70, 430, 150, "This step");
lua_ui_text(40, 100, $"ships: {array_length(ships)}");
lua_ui_text(40, 124, $"GML callbacks from Lua: {calls}");
lua_ui_text(40, 148, $"lua_call(\"update\") took {string_format(step_us / 1000, 1, 2)} ms");
if (lua_ui_button(40, 176, 180, 34, "Add 40 ships")) lua_call(L, "init", 40, room_width, room_height);
if (lua_ui_button(232, 176, 200, 34, "Reload swarm.lua")) load_script();
var _y = display_get_gui_height() - 60 - array_length(log_lines) * 22;
for (var _i = 0; _i < array_length(log_lines); _i++) lua_ui_text(24, _y + _i * 22, log_lines[_i], LUA_COL_DIM);
