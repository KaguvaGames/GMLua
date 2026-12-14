if (string_length(keyboard_string) > 400) keyboard_string = string_copy(keyboard_string, 1, 400);
if (keyboard_check_pressed(vk_enter) && keyboard_string != "")
{
    run(keyboard_string);
    keyboard_string = "";
}

if (global.lua_autotest && !auto_done)
{
    auto_done = true;
    var _ok = 0;
    for (var _i = 0; _i < array_length(examples); _i++) if (run(examples[_i])) _ok++;
    // 6 examples succeed; the last 3 fail on purpose (runtime error, syntax error, instruction limit)
    global.lua_page_report = $"{_ok}/{array_length(examples)} examples ran ok (expected 6), last error: {lua_demo_error(L)}";
}
