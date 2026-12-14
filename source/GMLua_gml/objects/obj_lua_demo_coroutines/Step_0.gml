var _names = struct_get_names(actors);
for (var _i = 0; _i < array_length(_names); _i++)
{
    var _a = actors[$ _names[_i]];
    _a.x += clamp(_a.target - _a.x, -6, 6);
}
var _choice = is_struct(line) ? line[$ "choice"] : undefined;
key_used = false;   // a SPACE that advanced here must not also pick a choice in Draw GUI
if (is_struct(line) && is_undefined(_choice) && (mouse_check_button_pressed(mb_left) || keyboard_check_pressed(vk_space)))
{
    key_used = true;
    advance(undefined);
}

if (global.lua_autotest && --auto_timer <= 0)
{
    auto_timer = 25;
    if (is_struct(line)) advance(is_undefined(_choice) ? undefined : _choice[0]);
    global.lua_page_report = $"lines={lines_seen} finished='{finished}' status={lua_coroutine_status(L, co)}";
}
