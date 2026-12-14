// Lua demo: small immediate-mode UI (Draw GUI only), shared by every page.

#macro LUA_COL_BG      make_colour_rgb(22, 24, 34)
#macro LUA_COL_PANEL   make_colour_rgb(34, 38, 54)
#macro LUA_COL_BTN     make_colour_rgb(48, 54, 80)
#macro LUA_COL_BTN_HOT make_colour_rgb(66, 76, 112)
#macro LUA_COL_ACCENT  make_colour_rgb(90, 150, 255)
#macro LUA_COL_TEXT    make_colour_rgb(230, 232, 240)
#macro LUA_COL_DIM     make_colour_rgb(140, 146, 165)
#macro LUA_COL_OK      make_colour_rgb(110, 220, 130)
#macro LUA_COL_BAD     make_colour_rgb(255, 110, 100)

function lua_ui_text(_x, _y, _text, _col = LUA_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

/// Wrapped text inside a width; returns its height
function lua_ui_text_ext(_x, _y, _text, _w, _col = LUA_COL_TEXT)
{
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text_ext(_x, _y, _text, 20, _w);
    return string_height_ext(_text, 20, _w);
}

function lua_ui_panel(_x, _y, _w, _h, _title = "")
{
    draw_set_colour(LUA_COL_PANEL);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 10, 10, false);
    if (_title != "") lua_ui_text(_x + 12, _y + 8, _title, LUA_COL_ACCENT);
}

/// A button; returns true on the frame it is clicked (or when _key is pressed)
function lua_ui_button(_x, _y, _w, _h, _label, _on = false, _key = undefined)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? LUA_COL_ACCENT : (_hot ? LUA_COL_BTN_HOT : LUA_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    lua_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : LUA_COL_TEXT, fa_center);
    return (_hot && mouse_check_button_pressed(mb_left)) || (!is_undefined(_key) && keyboard_check_pressed(_key));
}

/// Title and help line, common to every demo page
function lua_draw_header(_title, _help)
{
    lua_ui_text(24, 14, _title, LUA_COL_ACCENT);
    lua_ui_text(24, 38, _help, LUA_COL_DIM);
    lua_ui_text(display_get_gui_width() - 24, 14, "ESC: back to the menu", LUA_COL_DIM, fa_right);
}

/// A readable one-line text of any GML value (for the result panels)
function lua_demo_show(_value)
{
    if (is_string(_value)) return "\"" + _value + "\"";
    if (is_array(_value) || is_struct(_value)) return json_stringify(_value);
    return string(_value);
}

/// Error text after a failed call: "Runtime: chunk:3: message"
function lua_demo_error(_state)
{
    static __names = ["Ok", "InvalidState", "Syntax", "Runtime", "Memory", "InstructionLimit", "TimeLimit", "NotFound",
                      "InvalidArgument", "Busy", "TooDeep", "CoroutineDead", "Unsupported"];
    var _e = lua_get_error(_state);
    var _name = (_e <= 0 && -_e < array_length(__names)) ? __names[-_e] : string(_e);
    return _name + ": " + lua_get_error_message(_state);
}
