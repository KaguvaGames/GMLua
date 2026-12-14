/**
 * @function_partial lua_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial lua_state_exists
 * @param {Real} state
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial lua_state_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_shutdown
 * @function_end
 */

/**
 * @function_partial __lua_state_create
 * @param {Real} libs
 * @param {Real} max_instructions
 * @param {Real} max_memory
 * @param {Real} max_time_ms
 * @param {Bool} console
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_take_console
 * @param {Real} state
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __lua_state_destroy
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_set_instruction_limit
 * @param {Real} state
 * @param {Real} instructions
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_set_memory_limit
 * @param {Real} state
 * @param {Real} bytes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_set_time_limit
 * @param {Real} state
 * @param {Real} milliseconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_get_memory_used
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_get_instruction_count
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_collect_garbage
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_get_error
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_get_error_message
 * @param {Real} state
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial lua_get_traceback
 * @param {Real} state
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial lua_get_output
 * @param {Real} state
 * @param {Bool} clear
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial lua_set_global
 * @param {Real} state
 * @param {String} name
 * @param {Any} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_global_exists
 * @param {Real} state
 * @param {String} name
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial lua_add_module
 * @param {Real} state
 * @param {String} name
 * @param {String} source
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_coroutine_create
 * @param {Real} state
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_coroutine_status
 * @param {Real} state
 * @param {Real} coroutine
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial lua_coroutine_destroy
 * @param {Real} state
 * @param {Real} coroutine
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_register
 * @param {Real} state
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_begin_string
 * @param {Real} state
 * @param {String} code
 * @param {String} chunk_name
 * @param {Any} args
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_begin_call
 * @param {Real} state
 * @param {String} name
 * @param {Any} args
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_begin_resume
 * @param {Real} state
 * @param {Real} coroutine
 * @param {Any} args
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_begin_get_global
 * @param {Real} state
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_continue
 * @param {Real} state
 * @param {Any} value
 * @param {Bool} failed
 * @param {String} error_message
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_payload
 * @param {Real} state
 * @param {Buffer} out
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __lua_fail
 * @param {Real} state
 * @param {Real} code
 * @param {String} message
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial LuaStateOptions
 * @member {Real} [libs]
 * @member {Real} [max_instructions]
 * @member {Real} [max_memory]
 * @member {Real} [max_time_ms]
 * @member {Bool} [print_to_console]
 * @struct_end
 */

/**
 * @enum_partial LuaError
 * @member Ok
 * @member InvalidState
 * @member Syntax
 * @member Runtime
 * @member Memory
 * @member InstructionLimit
 * @member TimeLimit
 * @member NotFound
 * @member InvalidArgument
 * @member Busy
 * @member TooDeep
 * @member CoroutineDead
 * @member Unsupported
 * @enum_end
 */

/**
 * @enum_partial LuaLib
 * @member Base
 * @member Coroutine
 * @member Table
 * @member String
 * @member Math
 * @member Utf8
 * @member OsSafe
 * @member Os
 * @member Io
 * @member Debug
 * @member Package
 * @member Safe
 * @member All
 * @enum_end
 */

/**
 * @enum_partial LuaCoroutineStatus
 * @member Suspended
 * @member Dead
 * @member Error
 * @member Running
 * @member Invalid
 * @enum_end
 */

/**
 * @enum_partial LuaStep
 * @member Done
 * @member Callback
 * @member Yield
 * @member Failed
 * @enum_end
 */

