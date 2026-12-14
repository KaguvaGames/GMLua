package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMLuaBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMLua");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMLua_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__lua_version();
    public static native double __EXT_JNI__lua_state_exists(double state);
    public static native double __EXT_JNI__lua_state_count();
    public static native double __EXT_JNI__lua_shutdown();
    public static native double __EXT_JNI____lua_state_create(double libs, double max_instructions, double max_memory, double max_time_ms, double console);
    public static native String __EXT_JNI____lua_take_console(double state);
    public static native double __EXT_JNI____lua_state_destroy(double state);
    public static native double __EXT_JNI__lua_set_instruction_limit(double state, double instructions);
    public static native double __EXT_JNI__lua_set_memory_limit(double state, double bytes);
    public static native double __EXT_JNI__lua_set_time_limit(double state, double milliseconds);
    public static native double __EXT_JNI__lua_get_memory_used(double state);
    public static native double __EXT_JNI__lua_get_instruction_count(double state);
    public static native double __EXT_JNI__lua_collect_garbage(double state);
    public static native double __EXT_JNI__lua_get_error(double state);
    public static native String __EXT_JNI__lua_get_error_message(double state);
    public static native String __EXT_JNI__lua_get_traceback(double state);
    public static native String __EXT_JNI__lua_get_output(double state, double clear);
    public static native double __EXT_JNI__lua_set_global(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__lua_global_exists(double state, String name);
    public static native double __EXT_JNI__lua_add_module(double state, String name, String source);
    public static native double __EXT_JNI__lua_coroutine_create(double state, String name);
    public static native double __EXT_JNI__lua_coroutine_status(double state, double coroutine);
    public static native double __EXT_JNI__lua_coroutine_destroy(double state, double coroutine);
    public static native double __EXT_JNI____lua_register(double state, String name);
    public static native double __EXT_JNI____lua_begin_string(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____lua_begin_call(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____lua_begin_resume(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____lua_begin_get_global(double state, String name);
    public static native double __EXT_JNI____lua_continue(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____lua_payload(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____lua_fail(double state, double code, String message);
}