// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum LuaError
{
    Ok = 0,
    InvalidState = -1,
    Syntax = -2,
    Runtime = -3,
    Memory = -4,
    InstructionLimit = -5,
    TimeLimit = -6,
    NotFound = -7,
    InvalidArgument = -8,
    Busy = -9,
    TooDeep = -10,
    CoroutineDead = -11,
    Unsupported = -12
}

enum LuaLib
{
    Base = 1,
    Coroutine = 2,
    Table = 4,
    String = 8,
    Math = 16,
    Utf8 = 32,
    OsSafe = 64,
    Os = 128,
    Io = 256,
    Debug = 512,
    Package = 1024,
    Safe = 127,
    All = 1983
}

enum LuaCoroutineStatus
{
    Suspended = 0,
    Dead = 1,
    Error = 2,
    Running = 3,
    Invalid = -1
}

enum LuaStep
{
    Done = 0,
    Callback = 1,
    Yield = 2,
    Failed = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.LuaStateOptions}
 */
function LuaStateOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2702965500;

    self.libs = undefined;
    self.max_instructions = undefined;
    self.max_memory = undefined;
    self.max_time_ms = undefined;
    self.print_to_console = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __LuaStateOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LuaStateOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LuaStateOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: libs, type: optional<Int32>
        if (is_undefined(self.libs))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.libs)) show_error($"{_where} :: self.libs expected number", true);
            buffer_write(_buffer, buffer_s32, self.libs);
        }

        // field: max_instructions, type: optional<Float64>
        if (is_undefined(self.max_instructions))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_instructions)) show_error($"{_where} :: self.max_instructions expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_instructions);
        }

        // field: max_memory, type: optional<Float64>
        if (is_undefined(self.max_memory))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_memory)) show_error($"{_where} :: self.max_memory expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_memory);
        }

        // field: max_time_ms, type: optional<Float64>
        if (is_undefined(self.max_time_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_time_ms)) show_error($"{_where} :: self.max_time_ms expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_time_ms);
        }

        // field: print_to_console, type: optional<Bool>
        if (is_undefined(self.print_to_console))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.print_to_console)) show_error($"{_where} :: self.print_to_console expected bool", true);
            buffer_write(_buffer, buffer_bool, self.print_to_console);
        }

    }
}

/**
 * @func __LuaStateOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LuaStateOptions}
 * @ignore
 */
function __LuaStateOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LuaStateOptions();
    with (_inst)
    {
        // field: libs, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.libs = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.libs = undefined;
        }

        // field: max_instructions, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_instructions = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_instructions = undefined;
        }

        // field: max_memory, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_memory = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_memory = undefined;
        }

        // field: max_time_ms, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_time_ms = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_time_ms = undefined;
        }

        // field: print_to_console, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.print_to_console = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.print_to_console = undefined;
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function lua_version (no wrapper is required)


// Skipping function lua_state_exists (no wrapper is required)


// Skipping function lua_state_count (no wrapper is required)


// Skipping function lua_shutdown (no wrapper is required)


// Skipping function __lua_state_create (no wrapper is required)


// Skipping function __lua_take_console (no wrapper is required)


// Skipping function __lua_state_destroy (no wrapper is required)


// Skipping function lua_set_instruction_limit (no wrapper is required)


// Skipping function lua_set_memory_limit (no wrapper is required)


// Skipping function lua_set_time_limit (no wrapper is required)


// Skipping function lua_get_memory_used (no wrapper is required)


// Skipping function lua_get_instruction_count (no wrapper is required)


// Skipping function lua_collect_garbage (no wrapper is required)


// Skipping function lua_get_error (no wrapper is required)


// Skipping function lua_get_error_message (no wrapper is required)


// Skipping function lua_get_traceback (no wrapper is required)


// Skipping function lua_get_output (no wrapper is required)


/**
 * @param {Real} _state
 * @param {String} _name
 * @param {Any} _value
 * @returns {Real}
 */
function lua_set_global(_state, _name, _value)
{
    var __available__ = __GMLua_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _state, type: Int32
    if (!is_numeric(_state)) show_error($"{_GMFUNCTION_} :: _state expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _state);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _value, type: Any

    __ext_core_buffer_marshal_value(__args_buffer__, _value);

    var __return_value__ = __lua_set_global(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function lua_global_exists (no wrapper is required)


// Skipping function lua_add_module (no wrapper is required)


// Skipping function lua_coroutine_create (no wrapper is required)


// Skipping function lua_coroutine_status (no wrapper is required)


// Skipping function lua_coroutine_destroy (no wrapper is required)


// Skipping function __lua_register (no wrapper is required)


/**
 * @param {Real} _state
 * @param {String} _code
 * @param {String} _chunk_name
 * @param {Any} _args
 * @returns {Real}
 */
function __lua_begin_string(_state, _code, _chunk_name, _args)
{
    var __available__ = __GMLua_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _state, type: Int32
    if (!is_numeric(_state)) show_error($"{_GMFUNCTION_} :: _state expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _state);

    // param: _code, type: String
    if (!is_string(_code)) show_error($"{_GMFUNCTION_} :: _code expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_code));
    buffer_write(__args_buffer__, buffer_string, _code);

    // param: _chunk_name, type: String
    if (!is_string(_chunk_name)) show_error($"{_GMFUNCTION_} :: _chunk_name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_chunk_name));
    buffer_write(__args_buffer__, buffer_string, _chunk_name);

    // param: _args, type: Any

    __ext_core_buffer_marshal_value(__args_buffer__, _args);

    var __return_value__ = ____lua_begin_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _state
 * @param {String} _name
 * @param {Any} _args
 * @returns {Real}
 */
function __lua_begin_call(_state, _name, _args)
{
    var __available__ = __GMLua_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _state, type: Int32
    if (!is_numeric(_state)) show_error($"{_GMFUNCTION_} :: _state expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _state);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _args, type: Any

    __ext_core_buffer_marshal_value(__args_buffer__, _args);

    var __return_value__ = ____lua_begin_call(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _state
 * @param {Real} _coroutine
 * @param {Any} _args
 * @returns {Real}
 */
function __lua_begin_resume(_state, _coroutine, _args)
{
    var __available__ = __GMLua_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _state, type: Int32
    if (!is_numeric(_state)) show_error($"{_GMFUNCTION_} :: _state expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _state);

    // param: _coroutine, type: Int32
    if (!is_numeric(_coroutine)) show_error($"{_GMFUNCTION_} :: _coroutine expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _coroutine);

    // param: _args, type: Any

    __ext_core_buffer_marshal_value(__args_buffer__, _args);

    var __return_value__ = ____lua_begin_resume(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __lua_begin_get_global (no wrapper is required)


/**
 * @param {Real} _state
 * @param {Any} _value
 * @param {Bool} _failed
 * @param {String} _error_message
 * @returns {Real}
 */
function __lua_continue(_state, _value, _failed, _error_message)
{
    var __available__ = __GMLua_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _state, type: Int32
    if (!is_numeric(_state)) show_error($"{_GMFUNCTION_} :: _state expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _state);

    // param: _value, type: Any

    __ext_core_buffer_marshal_value(__args_buffer__, _value);

    // param: _failed, type: Bool
    if (!is_bool(_failed)) show_error($"{_GMFUNCTION_} :: _failed expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _failed);

    // param: _error_message, type: String
    if (!is_string(_error_message)) show_error($"{_GMFUNCTION_} :: _error_message expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_error_message));
    buffer_write(__args_buffer__, buffer_string, _error_message);

    var __return_value__ = ____lua_continue(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _state
 * @param {Id.Buffer} _out
 * @param {Real} _size
 * @returns {Real}
 */
function __lua_payload(_state, _out, _size)
{
    var __available__ = __GMLua_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _state, type: Int32
    if (!is_numeric(_state)) show_error($"{_GMFUNCTION_} :: _state expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _state);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMLua_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = ____lua_payload(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __lua_fail (no wrapper is required)


/// @ignore
function __GMLua_get_decoders()
{
    static __decoders__ = [
        __LuaStateOptions_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMLua_is_available()
{
    static __available__ = extension_exists("GMLua");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export LuaError, LuaLib, LuaCoroutineStatus, LuaStep, LuaStateOptions, lua_set_global, __lua_begin_string, __lua_begin_call, __lua_begin_resume, __lua_continue, __lua_payload
