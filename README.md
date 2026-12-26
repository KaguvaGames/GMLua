# GMLua

Lua 5.4 scripting for GameMaker: independent Lua states, GML values in and out, GML functions callable from Lua,
errors with tracebacks, sandboxing (library choice, instruction / memory / time limits) and coroutines.

Built with extgen (GMIDL spec + ExtensionCore wire). Functions keep Lua's prefix: `lua_*`.

## When to use it

**A good choice for:**

- Letting players write mods: scripts run in a closed box, with limits for time, memory and steps.
- Changing game rules, quests or enemy behaviour without building the game again.

**Better with something else:**

- Web games: there is no HTML5 version, so keep the logic in GML and load data from JSON files.
- Mods that only change numbers, texts or levels: a JSON file and json_parse are simpler and safer.
- Code that runs thousands of times a frame: one call takes about 7 to 30 microseconds, so write that part in GML.

## Platforms

| Platform | Status |
|---|---|
| Windows x64 | built, autotest 98/98 + all 5 demo pages (VM runner) |
| macOS (x86_64 + arm64) | built, autotest 98/98 + all 5 demo pages (VM runner) |
| Android (arm64-v8a, armeabi-v7a, x86_64) | built (NDK r27c, 16 KB pages); arm64: autotest 98/98 + all 5 demo pages on an Android 15 emulator and on a real Pixel 9 (Android 17, 2026-12-22, 34 s) (VM runner) |
| iOS (device + simulator xcframework) | autotest 98/98 on a real iPhone 13 (VM runner) |
| Linux x64 | built on Ubuntu 22.04 (needs glibc 2.34 / GLIBCXX 3.4.29 or newer), autotest 98/98 + all 5 demo pages on Ubuntu 24.04 (VM runner) |
| HTML5 | not supported (no web path planned) |

Never tried: the armeabi-v7a and x86_64 Android libraries on a device, the iOS simulator, a release (YYC) build.

## Quick start

```gml
var L = lua_state_create();                       // LuaLib.Safe, no limits
lua_register_function(L, "gm.spawn", function(_x, _y) { return instance_create_layer(_x, _y, "Instances", obj_enemy); });
lua_run_string(L, "function hello(name) return 'hi ' .. name end");
show_debug_message(lua_call(L, "hello", "there"));   // "hi there"
if (lua_get_error(L) != LuaError.Ok) show_debug_message(lua_get_traceback(L));
lua_state_destroy(L);
```

## API

States: `lua_state_create([options])` (LuaStateOptions: `libs`, `max_instructions`, `max_memory`, `max_time_ms`,
`print_to_console`), `lua_state_destroy`, `lua_state_exists`, `lua_state_count`, `lua_shutdown`, `lua_version`.

Running: `lua_run_string(state, code, [chunk_name])`, `lua_run_file(state, path)` (GameMaker reads the file, so it
works in the sandbox and on every platform), `lua_call(state, name, ...args)`, `lua_call_array`, `lua_get_global`,
`lua_set_global(state, name, value)`, `lua_global_exists`, `lua_get_results(state)` (all returned values),
`lua_add_module(state, name, source)` (for `require`). Dotted names (`"ai.think"`) work everywhere.

GML from Lua: `lua_register_function(state, name, fn)` with a method or script function. The call is synchronous
for Lua; errors thrown by the GML function become Lua errors (catchable with `pcall`).

Errors: every call returns `undefined` on failure; then `lua_get_error` (LuaError), `lua_get_error_message`,
`lua_get_traceback`. `print` output: `lua_get_output(state, clear)`, and the console when `print_to_console`.

Limits: `lua_set_instruction_limit`, `lua_set_memory_limit`, `lua_set_time_limit` (0 = off),
`lua_get_memory_used`, `lua_get_instruction_count`, `lua_collect_garbage`. A run that hits a limit stops with
`LuaError.InstructionLimit` / `TimeLimit` / `Memory`; Lua's `pcall` cannot catch it, and the state stays usable.

Coroutines: `lua_coroutine_create(state, function_name)`, `lua_coroutine_resume(state, co, ...args)`,
`lua_coroutine_status` (LuaCoroutineStatus), `lua_coroutine_destroy`. GML callbacks work inside coroutines, and
inside `coroutine.wrap` / `coroutine.resume` in Lua.

Sandbox: `LuaLib` flags. `LuaLib.Safe` = base, coroutine, table, string, math, utf8 and the safe part of `os`
(time, clock, date, difftime). `io`, full `os`, `debug` and `package` only when asked for. Without `Io` there is
no `dofile` / `loadfile`; without `Debug`, `load` accepts only text (no bytecode).

## Values

GML → Lua: numbers (whole numbers under 2^53 become Lua integers), strings, bools, `undefined` (nil), arrays
(sequences), structs (tables). Lua → GML: nil, booleans, numbers (integers beyond 2^53 as int64), strings,
sequences (keys 1..n, and empty tables) as arrays, other tables as structs (number keys become strings).
Functions, threads and userdata come back as `undefined`.

Known limits: arrays / structs sent to Lua hold at most 65535 entries (wire format); values nest at most 64 levels;
a self-referencing table fails with `LuaError.TooDeep`; a GML function cannot be called from inside a metamethod,
`table.sort`'s comparator, `string.gsub`'s function or a C module loader (Lua cannot yield there: the call fails
with an "attempt to yield across a C-call boundary" error).

Speed (VM runner): a `lua_call` round trip is about 7-30 us, a GML callback from Lua about 25-50 us.

Included files: use `lua_run_file`, which works on every platform. Lua's own file functions (`dofile`, `io.open`,
`require` with `package.path`; trusted states only) open real files: on Android, included files are inside the APK,
so copy them to the save area first. On Linux GameMaker ships included files with lower-case names; when a file opened
for reading isn't there under its exact name, Lua also tries it in lower case (`third_party/lua_fopen_linux.h`).

## Demo and tests

`source/GMLua_gml/GMLua.yyp`: a menu with five pages (console, values, callbacks, sandbox, coroutines) and a
"Run the tests" button (`scr_lua_tests`, 98 checks). Unattended: set the environment variable `GMLUA_AUTOTEST=1`
(or pass `-autotest`); the game runs the checks, visits every page, saves `autotest_<room>.png` and
`autotest_log.txt` in its save area, then quits.

- `tools/lua_run.ps1` (Windows: native build + Igor + autotest), `tools/sync_win.sh` (copy to the Windows PC and run there).
- `tools/lua_run_mac.sh` (Mac: universal dylib + Igor + autotest).
- `tools/build_android.cmd <NDK folder>` (the three Android ABIs), then `tools/windows/build_apk.ps1 -Autotest` (an arm64
  test APK that runs the checks as it opens and writes the results to logcat).

## Building the native libraries

In `source/GMLua_gml/extensions/GMLua/source`:

- Windows: `cmake --preset win-x64-release && cmake --build --preset win-x64-release`
- macOS: `cmake --preset macos-release && cmake --build --preset macos-release`
- Linux: `tools/build_linux.sh` (preset `linux-clang-x64-release`); build on Ubuntu 22.04 so the library loads there too
- Android: `ANDROID_NDK_HOME=<ndk>`, presets `android-<abi>-release`
- iOS: `cmake --preset ios-xcframework-native-release`, then
  `cmake --build out/build/ios-xcframework-native-release --target package_ios_xcframework --config Release`

The GML wrappers, `code_gen/` and the extension `.yy` come from extgen: edit only `spec.gmidl` and `src/`, then run
`extgen --config config.json`.

## Lua version

Pinned to **Lua 5.4.8** (`third_party/lua/src`, unmodified upstream files; `LUA_PINNED_VERSION` in
`third_party/CMakeLists.txt`; `lua_engine.cpp` static_asserts `LUA_VERSION_RELEASE_NUM == 50408`). Lua is compiled
as C++ so errors unwind with exceptions. To upgrade: replace `third_party/lua/src` with the new release's `src`
folder (without `lua.c`, `luac.c`, `onelua.c` being compiled: the CMake list excludes them), update the version in
both places, rebuild and run the autotest.

## Support

GMLua is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## License

GMLua: free to use, also in games you sell. Your game's credits must say "Uses GMLua by Kaguva Games". See [LICENSE](LICENSE).
Lua is MIT, Copyright (C) 1994-2025 Lua.org, PUC-Rio.
