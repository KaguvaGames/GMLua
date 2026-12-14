calls = 0;
var _t0 = get_timer();
lua_call(L, "update", min(delta_time / 1000000, 0.05));
step_us = get_timer() - _t0;
if (lua_get_error(L) != LuaError.Ok && frames mod 60 == 0) array_push(log_lines, lua_demo_error(L));
frames++;
if (global.lua_autotest) global.lua_page_report = $"ships={array_length(ships)} callbacks/step={calls} step_us={step_us} error={lua_get_error(L)}";
