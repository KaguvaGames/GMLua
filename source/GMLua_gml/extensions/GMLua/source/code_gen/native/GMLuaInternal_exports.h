// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMLua_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__lua_version();
GMEXPORT double __EXT_NATIVE__lua_state_exists(double state);
GMEXPORT double __EXT_NATIVE__lua_state_count();
GMEXPORT double __EXT_NATIVE__lua_shutdown();
GMEXPORT double __EXT_NATIVE____lua_state_create(double libs, double max_instructions, double max_memory, double max_time_ms, double console);
GMEXPORT char* __EXT_NATIVE____lua_take_console(double state);
GMEXPORT double __EXT_NATIVE____lua_state_destroy(double state);
GMEXPORT double __EXT_NATIVE__lua_set_instruction_limit(double state, double instructions);
GMEXPORT double __EXT_NATIVE__lua_set_memory_limit(double state, double bytes);
GMEXPORT double __EXT_NATIVE__lua_set_time_limit(double state, double milliseconds);
GMEXPORT double __EXT_NATIVE__lua_get_memory_used(double state);
GMEXPORT double __EXT_NATIVE__lua_get_instruction_count(double state);
GMEXPORT double __EXT_NATIVE__lua_collect_garbage(double state);
GMEXPORT double __EXT_NATIVE__lua_get_error(double state);
GMEXPORT char* __EXT_NATIVE__lua_get_error_message(double state);
GMEXPORT char* __EXT_NATIVE__lua_get_traceback(double state);
GMEXPORT char* __EXT_NATIVE__lua_get_output(double state, double clear);
GMEXPORT double __EXT_NATIVE__lua_set_global(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__lua_global_exists(double state, char* name);
GMEXPORT double __EXT_NATIVE__lua_add_module(double state, char* name, char* source);
GMEXPORT double __EXT_NATIVE__lua_coroutine_create(double state, char* name);
GMEXPORT double __EXT_NATIVE__lua_coroutine_status(double state, double coroutine);
GMEXPORT double __EXT_NATIVE__lua_coroutine_destroy(double state, double coroutine);
GMEXPORT double __EXT_NATIVE____lua_register(double state, char* name);
GMEXPORT double __EXT_NATIVE____lua_begin_string(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____lua_begin_call(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____lua_begin_resume(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____lua_begin_get_global(double state, char* name);
GMEXPORT double __EXT_NATIVE____lua_continue(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____lua_payload(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____lua_fail(double state, double code, char* message);

