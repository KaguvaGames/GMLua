if (keyboard_check_pressed(vk_escape) && !autotest)
{
    if (room != rm_lua_menu) room_goto(rm_lua_menu);
    else game_end();
}

if (autotest && --autotest_timer <= 0)
{
    if (autotest_index == -2)
    {
        test_result = lua_tests_run(global.lua_log);
        autotest_index = -1;
        autotest_timer = 10;
        exit;
    }
    if (autotest_index >= 0)
    {
        var _name = room_get_name(room);
        screen_save(game_save_id + "autotest_" + _name + ".png");
        global.lua_log("page " + _name + ": " + global.lua_page_report);
    }
    autotest_index++;
    if (autotest_index < array_length(autotest_rooms))
    {
        global.lua_page_report = "(no report)";
        room_goto(autotest_rooms[autotest_index]);
        autotest_timer = 150;
    }
    else
    {
        global.lua_log($"autotest finished: done passed={test_result.passed} failed={test_result.failed} states={lua_state_count()}");
        game_end();
    }
}
