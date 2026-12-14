/// Callbacks: swarm.lua steers the ships; GameMaker only stores and draws them.
L = lua_state_create();
ships = [];
log_lines = [];
calls = 0;           // GML callbacks made by Lua last step
step_us = 0;

lua_register_function(L, "gm.spawn", function(_x, _y, _colour)
{
    calls++;
    array_push(ships, { x: _x, y: _y, angle: 0, colour: _colour });
    return array_length(ships) - 1;
});
lua_register_function(L, "gm.move", function(_id, _x, _y, _angle)
{
    calls++;
    var _s = ships[_id];
    _s.x = _x;
    _s.y = _y;
    _s.angle = _angle;
});
lua_register_function(L, "gm.target", function()
{
    calls++;
    if (global.lua_autotest) return { x: room_width / 2 + lengthdir_x(250, current_time / 8), y: room_height / 2 + lengthdir_y(180, current_time / 8) };
    return { x: mouse_x, y: mouse_y };
});
lua_register_function(L, "gm.log", function(_text)
{
    calls++;
    array_push(log_lines, _text);
    if (array_length(log_lines) > 6) array_delete(log_lines, 0, 1);
});

load_script = function()
{
    ships = [];
    lua_run_file(L, "swarm.lua");
    if (lua_get_error(L) == LuaError.Ok) lua_call(L, "init", 40, room_width, room_height);
    if (lua_get_error(L) != LuaError.Ok) array_push(log_lines, lua_demo_error(L));
};
load_script();
frames = 0;
