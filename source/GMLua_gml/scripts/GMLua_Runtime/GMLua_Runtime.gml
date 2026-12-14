// GMLua_Runtime: the hand-written part of the GMLua extension's GML API (the generated part is GMLua_API).
//
// It drives runs: when Lua calls a GML function registered with lua_register_function, the native side pauses the
// run and returns LuaStep.Callback; this layer calls the GML function, hands the result back with __lua_continue and
// repeats until the run is done. To the Lua code (and to you) the call is synchronous.
//
// Values: GML -> Lua: numbers (whole numbers become Lua integers), strings, bools, undefined (nil), arrays (1-based
// sequences), structs (tables with string keys). Lua -> GML: nil (undefined), booleans, numbers (reals; integers
// beyond 2^53 as int64), strings, sequences (arrays: keys 1..n, empty tables too) and other tables (structs; number
// keys become strings). Lua functions, threads and userdata come back as undefined.
// Limits: GML arrays and structs sent to Lua hold at most 65535 entries (the ExtensionCore wire format); values nest
// at most 64 levels in both directions; a table that refers to itself fails with LuaError.TooDeep.

/// @ignore
function __lua_runtime()
{
    static __rt = {
        states: {},                                      // string(state) -> record
        buffer: buffer_create(4096, buffer_grow, 1),     // payloads from the native side
    };
    return __rt;
}

/// @ignore
function __lua_record(_state)
{
    return __lua_runtime().states[$ string(_state)];
}

/// @func lua_state_create([options])
/// @desc Creates a Lua state (an independent Lua virtual machine).
/// @param {Struct.LuaStateOptions} [options] libs (LuaLib flags, default LuaLib.Safe), max_instructions, max_memory,
///        max_time_ms (0 = no limit, the default), print_to_console (default true)
/// @returns {Real} The state handle (> 0), or a negative LuaError. undefined where the extension is unavailable.
function lua_state_create(_options = undefined)
{
    var _libs = LuaLib.Safe, _max_instructions = 0, _max_memory = 0, _max_time = 0, _console = true;
    if (is_struct(_options))
    {
        if (!is_undefined(_options[$ "libs"])) _libs = _options[$ "libs"];
        if (!is_undefined(_options[$ "max_instructions"])) _max_instructions = _options[$ "max_instructions"];
        if (!is_undefined(_options[$ "max_memory"])) _max_memory = _options[$ "max_memory"];
        if (!is_undefined(_options[$ "max_time_ms"])) _max_time = _options[$ "max_time_ms"];
        if (!is_undefined(_options[$ "print_to_console"])) _console = bool(_options[$ "print_to_console"]);
    }
    var _state = __lua_state_create(_libs, _max_instructions, _max_memory, _max_time, _console);
    if (is_undefined(_state)) return undefined;
    if (_state > 0)
    {
        __lua_runtime().states[$ string(_state)] = {
            callbacks: {},      // string(callback id) -> GML function / method
            console: _console,
            results: [],
        };
    }
    return _state;
}

/// @func lua_state_destroy(state)
/// @desc Destroys a state and everything in it. Fails with LuaError.Busy from inside one of its own callbacks.
/// @returns {Real} LuaError
function lua_state_destroy(_state)
{
    var _r = __lua_state_destroy(_state);
    if (_r == LuaError.Ok) struct_remove(__lua_runtime().states, string(_state));
    return _r;
}

/// @func lua_register_function(state, name, function)
/// @desc Makes a GML function (or method) callable from Lua as `name` (dotted names such as "game.spawn" create the
///       tables on the way). Lua's arguments arrive as the function's arguments; its return value goes back to Lua.
///       An exception thrown by the function becomes a Lua error (pcall can catch it).
///       Lua cannot pause inside a metamethod, table.sort or string.gsub: calling a GML function there is an error.
/// @returns {Real} LuaError
function lua_register_function(_state, _name, _function)
{
    var _rec = __lua_record(_state);
    if (is_undefined(_rec)) return LuaError.InvalidState;
    if (!is_method(_function) && !(is_callable(_function) && typeof(_function) != "number")) return __lua_fail(_state, LuaError.InvalidArgument, "lua_register_function needs a function or a method");
    var _id = __lua_register(_state, _name);
    if (is_undefined(_id)) return LuaError.Unsupported;
    if (_id <= 0) return _id;
    _rec.callbacks[$ string(_id)] = _function;
    return LuaError.Ok;
}

/// @func lua_run_string(state, code, [chunk_name])
/// @desc Compiles and runs Lua code.
/// @param {String} [chunk_name] Name used in error messages ("chunk:3: ..."). Default "string"
/// @returns {Any} The first value the code returned (all of them: lua_get_results). undefined on failure: check
///          lua_get_error(state), lua_get_error_message(state) and lua_get_traceback(state).
function lua_run_string(_state, _code, _chunk_name = "string")
{
    return __lua_drive(_state, __lua_begin_string(_state, _code, "=" + _chunk_name, undefined));
}

/// @func lua_run_file(state, path)
/// @desc Runs a Lua file: an included file (datafiles) or a file in the save area. Works on every platform,
///       because GameMaker reads the file (the sandbox still has no file access).
/// @returns {Any} Like lua_run_string. A missing file fails with LuaError.NotFound.
function lua_run_file(_state, _path)
{
    if (is_undefined(__lua_record(_state))) return undefined;
    var _buffer = file_exists(_path) ? buffer_load(_path) : -1;
    if (_buffer < 0)
    {
        __lua_fail(_state, LuaError.NotFound, "cannot open " + string(_path));
        __lua_runtime().states[$ string(_state)].results = [];
        return undefined;
    }
    var _code = buffer_get_size(_buffer) > 0 ? buffer_read(_buffer, buffer_string) : "";
    buffer_delete(_buffer);
    if (string_length(_code) > 0 && ord(string_char_at(_code, 1)) == 0xFEFF) _code = string_delete(_code, 1, 1);  // UTF-8 BOM
    return __lua_drive(_state, __lua_begin_string(_state, _code, "=" + filename_name(_path), undefined));
}

/// @func lua_call(state, name, [...args])
/// @desc Calls a Lua function (a global; dotted names such as "ai.think" allowed) with GML values.
/// @returns {Any} Its first return value (all of them: lua_get_results); undefined on failure (see lua_get_error).
function lua_call(_state, _name)
{
    var _args = array_create(max(0, argument_count - 2));
    for (var _i = 2; _i < argument_count; _i++) _args[_i - 2] = argument[_i];
    return __lua_drive(_state, __lua_begin_call(_state, _name, _args));
}

/// @func lua_call_array(state, name, args)
/// @desc lua_call with the arguments in an array.
function lua_call_array(_state, _name, _args)
{
    return __lua_drive(_state, __lua_begin_call(_state, _name, is_array(_args) ? _args : []));
}

/// @func lua_get_global(state, name)
/// @desc Reads a Lua global (dotted names allowed) as a GML value.
function lua_get_global(_state, _name)
{
    return __lua_drive(_state, __lua_begin_get_global(_state, _name));
}

/// @func lua_coroutine_resume(state, coroutine, [...args])
/// @desc Starts or continues a coroutine made with lua_coroutine_create. The first resume passes the arguments to
///       the function; later ones become the results of coroutine.yield inside it.
/// @returns {Any} The first value it yielded or returned (all: lua_get_results). Then lua_coroutine_status says
///          whether it is Suspended (yielded), Dead (returned) or Error. undefined on failure (see lua_get_error).
function lua_coroutine_resume(_state, _coroutine)
{
    var _args = array_create(max(0, argument_count - 2));
    for (var _i = 2; _i < argument_count; _i++) _args[_i - 2] = argument[_i];
    return __lua_drive(_state, __lua_begin_resume(_state, _coroutine, _args));
}

/// @func lua_get_results(state)
/// @desc Every value the last lua_run_*, lua_call, lua_get_global or lua_coroutine_resume returned, as an array.
function lua_get_results(_state)
{
    var _rec = __lua_record(_state);
    return is_undefined(_rec) ? [] : _rec.results;
}

/// @ignore
/// Runs callbacks until the run stops, then returns its first result.
function __lua_drive(_state, _step)
{
    if (is_undefined(_step)) return undefined;  // extension unavailable on this platform
    var _rec = __lua_record(_state);
    var _guard = 0;
    while (_step == LuaStep.Callback && _guard < 1000000000)
    {
        _guard++;
        var _payload = __lua_read_payload(_state);
        var _fn = (is_undefined(_rec) || array_length(_payload) == 0) ? undefined : _rec.callbacks[$ string(_payload[0])];
        if (array_length(_payload) > 0) array_delete(_payload, 0, 1);
        var _ret = undefined, _failed = false, _message = "";
        if (is_undefined(_fn))
        {
            _failed = true;
            _message = "this GML function is no longer registered";
        }
        else
        {
            try
            {
                _ret = method_call(_fn, _payload);
            }
            catch (_e)
            {
                _failed = true;
                _message = (is_struct(_e) && !is_undefined(_e[$ "message"])) ? string(_e[$ "message"]) : string(_e);
            }
            if (is_method(_ret)) _ret = undefined;  // functions cannot cross into Lua
        }
        _step = __lua_continue(_state, _ret, _failed, _message);
    }
    if (!is_undefined(_rec) && _rec.console)
    {
        var _text = __lua_take_console(_state);
        if (_text != "") show_debug_message(string_trim_end(_text));
    }
    if (_step == LuaStep.Done || _step == LuaStep.Yield)
    {
        var _results = __lua_read_payload(_state);
        if (!is_undefined(_rec)) _rec.results = _results;
        return array_length(_results) > 0 ? _results[0] : undefined;
    }
    if (!is_undefined(_rec)) _rec.results = [];
    return undefined;
}

/// @ignore
function __lua_read_payload(_state)
{
    var _buffer = __lua_runtime().buffer;
    var _n = __lua_payload(_state, _buffer, buffer_get_size(_buffer));
    if (_n < 0 && -_n > buffer_get_size(_buffer))
    {
        buffer_resize(_buffer, -_n);
        _n = __lua_payload(_state, _buffer, buffer_get_size(_buffer));
    }
    if (is_undefined(_n) || _n <= 0) return [];
    buffer_seek(_buffer, buffer_seek_start, 0);
    var _value = __lua_decode_value(_buffer, 0);
    return is_array(_value) ? _value : [];
}

/// @ignore
/// Payload format (lua_engine.cpp, Encoder): u8 tag, then 0 nil, 1 false, 2 true, 3 f64, 4 u64 (int64),
/// 5 string (u32 length, bytes, NUL), 6 array (u32 count, values), 7 struct (u32 count, (u32 length, key bytes, NUL, value)...)
function __lua_decode_value(_b, _depth)
{
    if (_depth > 70) return undefined;  // the native side stops at 64
    var _tag = buffer_read(_b, buffer_u8);
    switch (_tag)
    {
        case 1: return false;
        case 2: return true;
        case 3: return buffer_read(_b, buffer_f64);
        case 4: return buffer_read(_b, buffer_u64);
        case 5: return __lua_decode_string(_b);
        case 6:
        {
            var _n = buffer_read(_b, buffer_u32);
            var _array = array_create(_n);
            for (var _i = 0; _i < _n; _i++) _array[_i] = __lua_decode_value(_b, _depth + 1);
            return _array;
        }
        case 7:
        {
            var _n = buffer_read(_b, buffer_u32);
            var _struct = {};
            for (var _i = 0; _i < _n; _i++)
            {
                var _key = __lua_decode_string(_b);
                _struct[$ _key] = __lua_decode_value(_b, _depth + 1);
            }
            return _struct;
        }
    }
    return undefined;
}

/// @ignore
function __lua_decode_string(_b)
{
    var _length = buffer_read(_b, buffer_u32);
    var _start = buffer_tell(_b);
    var _s = buffer_read(_b, buffer_string);  // stops early at a NUL inside a Lua string
    buffer_seek(_b, buffer_seek_start, _start + _length + 1);
    return _s;
}
