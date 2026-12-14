// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMLuaInternal_ios.h"
#import "native/GMLuaInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMLuaInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMLuaInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__lua_version
{
    return __EXT_NATIVE__lua_version();
}
- (double)__EXT_NATIVE__lua_state_exists:(double)state
{
    return __EXT_NATIVE__lua_state_exists(state);
}
- (double)__EXT_NATIVE__lua_state_count
{
    return __EXT_NATIVE__lua_state_count();
}
- (double)__EXT_NATIVE__lua_shutdown
{
    return __EXT_NATIVE__lua_shutdown();
}
- (double)__EXT_NATIVE____lua_state_create:(double)libs arg1:(double)max_instructions arg2:(double)max_memory arg3:(double)max_time_ms arg4:(double)console
{
    return __EXT_NATIVE____lua_state_create(libs, max_instructions, max_memory, max_time_ms, console);
}
- (char*)__EXT_NATIVE____lua_take_console:(double)state
{
    return __EXT_NATIVE____lua_take_console(state);
}
- (double)__EXT_NATIVE____lua_state_destroy:(double)state
{
    return __EXT_NATIVE____lua_state_destroy(state);
}
- (double)__EXT_NATIVE__lua_set_instruction_limit:(double)state arg1:(double)instructions
{
    return __EXT_NATIVE__lua_set_instruction_limit(state, instructions);
}
- (double)__EXT_NATIVE__lua_set_memory_limit:(double)state arg1:(double)bytes
{
    return __EXT_NATIVE__lua_set_memory_limit(state, bytes);
}
- (double)__EXT_NATIVE__lua_set_time_limit:(double)state arg1:(double)milliseconds
{
    return __EXT_NATIVE__lua_set_time_limit(state, milliseconds);
}
- (double)__EXT_NATIVE__lua_get_memory_used:(double)state
{
    return __EXT_NATIVE__lua_get_memory_used(state);
}
- (double)__EXT_NATIVE__lua_get_instruction_count:(double)state
{
    return __EXT_NATIVE__lua_get_instruction_count(state);
}
- (double)__EXT_NATIVE__lua_collect_garbage:(double)state
{
    return __EXT_NATIVE__lua_collect_garbage(state);
}
- (double)__EXT_NATIVE__lua_get_error:(double)state
{
    return __EXT_NATIVE__lua_get_error(state);
}
- (char*)__EXT_NATIVE__lua_get_error_message:(double)state
{
    return __EXT_NATIVE__lua_get_error_message(state);
}
- (char*)__EXT_NATIVE__lua_get_traceback:(double)state
{
    return __EXT_NATIVE__lua_get_traceback(state);
}
- (char*)__EXT_NATIVE__lua_get_output:(double)state arg1:(double)clear
{
    return __EXT_NATIVE__lua_get_output(state, clear);
}
- (double)__EXT_NATIVE__lua_set_global:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__lua_set_global(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__lua_global_exists:(double)state arg1:(char*)name
{
    return __EXT_NATIVE__lua_global_exists(state, name);
}
- (double)__EXT_NATIVE__lua_add_module:(double)state arg1:(char*)name arg2:(char*)source
{
    return __EXT_NATIVE__lua_add_module(state, name, source);
}
- (double)__EXT_NATIVE__lua_coroutine_create:(double)state arg1:(char*)name
{
    return __EXT_NATIVE__lua_coroutine_create(state, name);
}
- (double)__EXT_NATIVE__lua_coroutine_status:(double)state arg1:(double)coroutine
{
    return __EXT_NATIVE__lua_coroutine_status(state, coroutine);
}
- (double)__EXT_NATIVE__lua_coroutine_destroy:(double)state arg1:(double)coroutine
{
    return __EXT_NATIVE__lua_coroutine_destroy(state, coroutine);
}
- (double)__EXT_NATIVE____lua_register:(double)state arg1:(char*)name
{
    return __EXT_NATIVE____lua_register(state, name);
}
- (double)__EXT_NATIVE____lua_begin_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____lua_begin_string(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____lua_begin_call:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____lua_begin_call(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____lua_begin_resume:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____lua_begin_resume(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____lua_begin_get_global:(double)state arg1:(char*)name
{
    return __EXT_NATIVE____lua_begin_get_global(state, name);
}
- (double)__EXT_NATIVE____lua_continue:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____lua_continue(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____lua_payload:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____lua_payload(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____lua_fail:(double)state arg1:(double)code arg2:(char*)message
{
    return __EXT_NATIVE____lua_fail(state, code, message);
}
- (double)__EXT_NATIVE__GMLua_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMLua_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

