lua_draw_header("Values", "lua_call(state, \"summarize\", inventory): GML structs and arrays become Lua tables and come back");
var _w = display_get_gui_width();
var _colw = (_w - 72) / 2;

lua_ui_panel(24, 70, _colw, 330, "GML: inventory (struct)");
lua_ui_text_ext(40, 100, json_stringify(inventory, true), _colw - 30, LUA_COL_TEXT);

lua_ui_panel(48 + _colw, 70, _colw, 330, "Lua returned (struct)");
lua_ui_text_ext(64 + _colw, 100, is_string(result) ? result : json_stringify(result, true), _colw - 30, LUA_COL_OK);

if (lua_ui_button(24, 414, 200, 40, "Add an anvil (30 kg)"))
{
    array_push(inventory.items, { name: "anvil", weight: 30, count: 1 });
    summarize();
}
if (lua_ui_button(236, 414, 160, 40, "Reset"))
{
    inventory.items = [{ name: "sword", weight: 6, count: 1 }, { name: "potion", weight: 0.5, count: 6 }];
    summarize();
}

lua_ui_panel(24, 470, _w - 48, 190, "Round trip through identity(...): every GML type in, the same values out");
var _y = 500;
for (var _i = 0; _i < array_length(samples); _i++)
{
    var _back = (is_array(roundtrip) && _i < array_length(roundtrip)) ? roundtrip[_i] : "?";
    var _same = lua_test_equal(samples[_i], _back);
    lua_ui_text(40 + (_i mod 2) * ((_w - 80) / 2), _y + (_i div 2) * 36, $"{typeof(samples[_i])}: {lua_demo_show(samples[_i])}  ->  {lua_demo_show(_back)}", _same ? LUA_COL_OK : LUA_COL_BAD);
}
