/// Coroutines: cutscene.lua yields one line at a time; a click (or a choice button) resumes it.
L = lua_state_create();
actors = { hero: { x: 200, target: 200, colour: make_colour_rgb(90, 200, 255) },
           guard: { x: 760, target: 760, colour: make_colour_rgb(255, 170, 60) } };
lua_register_function(L, "gm.walk", function(_who, _x)
{
    var _a = actors[$ _who];
    if (!is_undefined(_a)) _a.target = _x;
});
lua_run_file(L, "cutscene.lua");

co = -1;
line = undefined;
finished = "";
lines_seen = 0;
start = function()
{
    if (co > 0) lua_coroutine_destroy(L, co);
    actors.hero.target = 200;
    actors.guard.target = 760;
    co = lua_coroutine_create(L, "cutscene");
    finished = "";
    lines_seen = 0;
    advance("Traveller");
};
advance = function(_value)
{
    var _r = lua_coroutine_resume(L, co, _value);
    if (lua_get_error(L) != LuaError.Ok) { finished = lua_demo_error(L); line = undefined; return; }
    if (lua_coroutine_status(L, co) == LuaCoroutineStatus.Dead) { finished = "The coroutine returned: " + lua_demo_show(_r); line = undefined; return; }
    line = _r;
    lines_seen++;
};
start();
auto_timer = 25;
key_used = false;
