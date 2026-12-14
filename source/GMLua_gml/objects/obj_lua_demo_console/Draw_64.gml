lua_draw_header("Console", "lua_run_string, print() via lua_get_output, errors via lua_get_error_message / lua_get_traceback");
var _w = display_get_gui_width(), _h = display_get_gui_height();
var _px = 24, _pw = _w - 400, _top = 70, _bottom = _h - 90;
lua_ui_panel(_px, _top, _pw, _bottom - _top);

// History, newest at the bottom
var _y = _bottom - 10;
for (var _i = array_length(history) - 1; _i >= 0 && _y > _top + 10; _i--)
{
    var _e = history[_i];
    var _hh = string_height_ext(_e[0], 20, _pw - 30);
    _y -= _hh + 4;
    if (_y < _top + 6) break;
    lua_ui_text_ext(_px + 14, _y, _e[0], _pw - 30, _e[1]);
}

// Input line
lua_ui_panel(_px, _h - 80, _pw, 40);
var _caret = (current_time div 500) mod 2 == 0 ? "_" : "";
lua_ui_text(_px + 14, _h - 70, "> " + keyboard_string + _caret, LUA_COL_TEXT);

// Examples
var _ex = _w - 360;
lua_ui_text(_ex, _top, "Examples", LUA_COL_ACCENT);
for (var _i = 0; _i < array_length(examples); _i++)
{
    var _label = examples[_i];
    if (string_length(_label) > 38) _label = string_copy(_label, 1, 36) + "...";
    if (lua_ui_button(_ex, _top + 28 + _i * 46, 340, 38, _label)) run(examples[_i]);
}
