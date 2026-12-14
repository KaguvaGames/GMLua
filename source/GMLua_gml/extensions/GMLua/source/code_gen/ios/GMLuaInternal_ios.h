// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMLuaInternal : NSObject
- (char*)__EXT_NATIVE__lua_version;
- (double)__EXT_NATIVE__lua_state_exists:(double)state;
- (double)__EXT_NATIVE__lua_state_count;
- (double)__EXT_NATIVE__lua_shutdown;
- (double)__EXT_NATIVE____lua_state_create:(double)libs arg1:(double)max_instructions arg2:(double)max_memory arg3:(double)max_time_ms arg4:(double)console;
- (char*)__EXT_NATIVE____lua_take_console:(double)state;
- (double)__EXT_NATIVE____lua_state_destroy:(double)state;
- (double)__EXT_NATIVE__lua_set_instruction_limit:(double)state arg1:(double)instructions;
- (double)__EXT_NATIVE__lua_set_memory_limit:(double)state arg1:(double)bytes;
- (double)__EXT_NATIVE__lua_set_time_limit:(double)state arg1:(double)milliseconds;
- (double)__EXT_NATIVE__lua_get_memory_used:(double)state;
- (double)__EXT_NATIVE__lua_get_instruction_count:(double)state;
- (double)__EXT_NATIVE__lua_collect_garbage:(double)state;
- (double)__EXT_NATIVE__lua_get_error:(double)state;
- (char*)__EXT_NATIVE__lua_get_error_message:(double)state;
- (char*)__EXT_NATIVE__lua_get_traceback:(double)state;
- (char*)__EXT_NATIVE__lua_get_output:(double)state arg1:(double)clear;
- (double)__EXT_NATIVE__lua_set_global:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__lua_global_exists:(double)state arg1:(char*)name;
- (double)__EXT_NATIVE__lua_add_module:(double)state arg1:(char*)name arg2:(char*)source;
- (double)__EXT_NATIVE__lua_coroutine_create:(double)state arg1:(char*)name;
- (double)__EXT_NATIVE__lua_coroutine_status:(double)state arg1:(double)coroutine;
- (double)__EXT_NATIVE__lua_coroutine_destroy:(double)state arg1:(double)coroutine;
- (double)__EXT_NATIVE____lua_register:(double)state arg1:(char*)name;
- (double)__EXT_NATIVE____lua_begin_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____lua_begin_call:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____lua_begin_resume:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____lua_begin_get_global:(double)state arg1:(char*)name;
- (double)__EXT_NATIVE____lua_continue:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____lua_payload:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____lua_fail:(double)state arg1:(double)code arg2:(char*)message;
- (double)__EXT_NATIVE__GMLua_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

