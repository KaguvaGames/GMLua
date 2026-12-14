/// Lua demo app: footer, ESC navigation and the unattended autotest. Persistent: lives across every page.
window_set_caption("GMLua demo");
global.lua_demo_message = "";
global.lua_page_report = "";

// Unattended run (test machines): GMLUA_AUTOTEST=1 (or the command-line argument -autotest) runs every check (scr_lua_tests), visits every page (each one
// exercises itself), saves a screenshot of each, writes <save folder>/autotest_log.txt and quits.
autotest = environment_get_variable("GMLUA_AUTOTEST") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-autotest") autotest = true;
if (file_exists("gmlua_run_autotest.txt")) autotest = true;   // phones have neither: tools/windows/build_apk.ps1 adds this file
global.lua_autotest = autotest;
autotest_rooms = [rm_lua_console, rm_lua_values, rm_lua_callbacks, rm_lua_sandbox, rm_lua_coroutines];
autotest_index = -2;   // -2: the checks first
autotest_timer = 20;
test_result = undefined;

/// Appends a line to <save folder>/autotest_log.txt (show_debug_message does not reach -debugoutput reliably)
global.lua_log = function(_line)
{
    show_debug_message("[Lua demo] " + _line);
    if (!global.lua_autotest) return;
    var _f = file_text_open_append(game_save_id + "autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};
if (autotest && file_exists(game_save_id + "autotest_log.txt")) file_delete(game_save_id + "autotest_log.txt");
if (autotest) global.lua_log("start " + string(lua_version()) + " os=" + string(os_type));
