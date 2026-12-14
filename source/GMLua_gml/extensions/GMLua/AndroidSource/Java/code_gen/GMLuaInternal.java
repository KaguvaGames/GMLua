package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMLuaBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMLuaInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMLua_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMLua_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__lua_version()
    {
        return __EXT_JNI__lua_version();
    }
    public double __EXT_NATIVE__lua_state_exists(double state)
    {
        return __EXT_JNI__lua_state_exists(state);
    }
    public double __EXT_NATIVE__lua_state_count()
    {
        return __EXT_JNI__lua_state_count();
    }
    public double __EXT_NATIVE__lua_shutdown()
    {
        return __EXT_JNI__lua_shutdown();
    }
    public double __EXT_NATIVE____lua_state_create(double libs, double max_instructions, double max_memory, double max_time_ms, double console)
    {
        return __EXT_JNI____lua_state_create(libs, max_instructions, max_memory, max_time_ms, console);
    }
    public String __EXT_NATIVE____lua_take_console(double state)
    {
        return __EXT_JNI____lua_take_console(state);
    }
    public double __EXT_NATIVE____lua_state_destroy(double state)
    {
        return __EXT_JNI____lua_state_destroy(state);
    }
    public double __EXT_NATIVE__lua_set_instruction_limit(double state, double instructions)
    {
        return __EXT_JNI__lua_set_instruction_limit(state, instructions);
    }
    public double __EXT_NATIVE__lua_set_memory_limit(double state, double bytes)
    {
        return __EXT_JNI__lua_set_memory_limit(state, bytes);
    }
    public double __EXT_NATIVE__lua_set_time_limit(double state, double milliseconds)
    {
        return __EXT_JNI__lua_set_time_limit(state, milliseconds);
    }
    public double __EXT_NATIVE__lua_get_memory_used(double state)
    {
        return __EXT_JNI__lua_get_memory_used(state);
    }
    public double __EXT_NATIVE__lua_get_instruction_count(double state)
    {
        return __EXT_JNI__lua_get_instruction_count(state);
    }
    public double __EXT_NATIVE__lua_collect_garbage(double state)
    {
        return __EXT_JNI__lua_collect_garbage(state);
    }
    public double __EXT_NATIVE__lua_get_error(double state)
    {
        return __EXT_JNI__lua_get_error(state);
    }
    public String __EXT_NATIVE__lua_get_error_message(double state)
    {
        return __EXT_JNI__lua_get_error_message(state);
    }
    public String __EXT_NATIVE__lua_get_traceback(double state)
    {
        return __EXT_JNI__lua_get_traceback(state);
    }
    public String __EXT_NATIVE__lua_get_output(double state, double clear)
    {
        return __EXT_JNI__lua_get_output(state, clear);
    }
    public double __EXT_NATIVE__lua_set_global(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__lua_set_global(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__lua_global_exists(double state, String name)
    {
        return __EXT_JNI__lua_global_exists(state, name);
    }
    public double __EXT_NATIVE__lua_add_module(double state, String name, String source)
    {
        return __EXT_JNI__lua_add_module(state, name, source);
    }
    public double __EXT_NATIVE__lua_coroutine_create(double state, String name)
    {
        return __EXT_JNI__lua_coroutine_create(state, name);
    }
    public double __EXT_NATIVE__lua_coroutine_status(double state, double coroutine)
    {
        return __EXT_JNI__lua_coroutine_status(state, coroutine);
    }
    public double __EXT_NATIVE__lua_coroutine_destroy(double state, double coroutine)
    {
        return __EXT_JNI__lua_coroutine_destroy(state, coroutine);
    }
    public double __EXT_NATIVE____lua_register(double state, String name)
    {
        return __EXT_JNI____lua_register(state, name);
    }
    public double __EXT_NATIVE____lua_begin_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____lua_begin_string(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____lua_begin_call(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____lua_begin_call(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____lua_begin_resume(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____lua_begin_resume(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____lua_begin_get_global(double state, String name)
    {
        return __EXT_JNI____lua_begin_get_global(state, name);
    }
    public double __EXT_NATIVE____lua_continue(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____lua_continue(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____lua_payload(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____lua_payload(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____lua_fail(double state, double code, String message)
    {
        return __EXT_JNI____lua_fail(state, code, message);
    }
}